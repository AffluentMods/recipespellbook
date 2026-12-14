import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/nutrition_data.dart';
import '../database/database.dart';

/// USDA FoodData Central nutrition data, bundled with the app and cached on device
class UsdaService {
  final UsdaDao _usdaDao;

  /// Whether bundled data has been loaded into the database
  bool _bundledDataLoaded = false;
  Future<void>? _initializing;

  UsdaService({required UsdaDao usdaDao}) : _usdaDao = usdaDao;

  // ============ INITIALIZATION ============

  /// Initialize the service, loading bundled data if needed.
  /// Deduplicates concurrent calls so bundled data is only loaded once.
  Future<void> initialize() {
    if (_bundledDataLoaded) return Future.value();
    return _initializing ??= _doInitialize().catchError((Object e, StackTrace st) {
      _initializing = null;
      Error.throwWithStackTrace(e, st);
    });
  }

  Future<void> _doInitialize() async {
    final hasBundled = await _usdaDao.hasBundledData();
    if (!hasBundled) {
      await _loadBundledData();
    }
    _bundledDataLoaded = true;
  }

  /// Load bundled common ingredients from assets
  Future<void> _loadBundledData() async {
    try {
      debugPrint('Loading bundled USDA data...');
      final jsonString = await rootBundle.loadString('assets/data/common_ingredients.json');
      final List<dynamic> data = jsonDecode(jsonString);

      final foods = data.map((item) {
        final Map<String, dynamic> json = item as Map<String, dynamic>;
        return UsdaFoodsCompanion(
          fdcId: Value(json['fdcId'] as int),
          description: Value(json['description'] as String),
          dataType: Value(json['dataType'] as String?),
          servingSize: Value((json['servingSize'] as num?)?.toDouble()),
          servingSizeUnit: Value(json['servingSizeUnit'] as String?),
          householdServing: Value(json['householdServing'] as String?),
          nutrientsJson: Value(jsonEncode(json['nutrients'] ?? {})),
          foodCategory: Value(json['foodCategory'] as String?),
          isBundled: const Value(true),
          searchKeywords: Value(json['searchKeywords'] as String?),
        );
      }).toList();

      await _usdaDao.insertBundledFoods(foods);
      debugPrint('Loaded ${foods.length} bundled ingredients');
    } catch (e) {
      debugPrint('Failed to load bundled USDA data: $e');
      // Non-fatal: search just returns fewer results
    }
  }

  // ============ SEARCH ============

  /// Search the on-device food data: the bundled common ingredients plus
  /// anything cached earlier. There is no server lookup.
  Future<List<UsdaFoodResult>> searchFoods(String query, {int limit = 20}) async {
    await initialize();
    final localResults = await _usdaDao.searchLocalFoods(query, limit: limit);
    return localResults.map((f) => UsdaFoodResult.fromDatabase(f)).toList();
  }

  /// Get detailed food data by FDC ID from the on-device data.
  Future<UsdaFoodResult?> getFoodDetails(int fdcId) async {
    await initialize();
    final cached = await _usdaDao.getFoodById(fdcId);
    return cached == null ? null : UsdaFoodResult.fromDatabase(cached);
  }

  // ============ INGREDIENT MATCHING ============

  /// Auto-match an ingredient name to a USDA food
  /// Returns null if no confident match is found
  Future<UsdaFoodResult?> autoMatchIngredient(String ingredientName) async {
    // Check if user has a saved mapping
    final savedMapping = await _usdaDao.getMappingWithFood(ingredientName);
    if (savedMapping != null && savedMapping.food != null) {
      return UsdaFoodResult.fromDatabase(savedMapping.food!);
    }

    // Try to find a match in local cache / server
    final results = await searchFoods(ingredientName, limit: 10);

    if (results.isEmpty) return null;

    // Score all results and pick the best one
    final normalizedQuery = ingredientName.toLowerCase().trim();
    final queryWords = normalizedQuery.split(RegExp(r'\s+')).where((w) => w.length > 1).toSet();

    UsdaFoodResult? bestResult;
    double bestScore = -1;

    for (final result in results) {
      final score = _scoreMatch(normalizedQuery, queryWords, result);
      if (score > bestScore) {
        bestScore = score;
        bestResult = result;
      }
    }

    if (bestResult == null) return null;

    // Require a minimum score to avoid garbage matches
    if (bestScore < 0.15) {
      debugPrint('USDA: No good match for "$ingredientName" (best: "${bestResult.description}" score: ${bestScore.toStringAsFixed(2)})');
      return null;
    }

    // Mark as uncertain if score is mediocre
    if (bestScore < 0.4) {
      return bestResult.copyWith(isUncertainMatch: true);
    }

    return bestResult;
  }

  /// Score how well a USDA result matches an ingredient query.
  /// Returns 0.0 (no match) to 1.0+ (perfect match).
  double _scoreMatch(String query, Set<String> queryWords, UsdaFoodResult result) {
    final desc = result.description.toLowerCase();
    // Split on commas first to get the primary name vs modifiers
    final descParts = desc.split(',').map((s) => s.trim()).toList();
    final primaryDesc = descParts.first;
    final descWords = desc.split(RegExp(r'[\s,]+'))
        .where((w) => w.length > 1)
        .toSet();

    double score = 0;

    // ── Exact match bonus ──
    if (desc == query || primaryDesc == query) {
      score += 1.0;
    }
    // Primary description contains the full query
    else if (primaryDesc.contains(query)) {
      score += 0.8;
    }
    // Full description contains the full query
    else if (desc.contains(query)) {
      score += 0.6;
    }
    // Query contains the primary description (e.g., query "chicken broth" contains "chicken")
    else if (query.contains(primaryDesc)) {
      score += 0.5;
    }

    // ── Word overlap scoring ──
    // What fraction of query words appear in the description?
    int matchedWords = 0;
    for (final qWord in queryWords) {
      if (descWords.any((dWord) => dWord.contains(qWord) || qWord.contains(dWord))) {
        matchedWords++;
      }
    }
    if (queryWords.isNotEmpty) {
      score += 0.3 * (matchedWords / queryWords.length);
    }

    // ── Data type preference ──
    // Prefer standard reference data over branded/survey
    final dataType = (result.dataType ?? '').toLowerCase();
    if (dataType.contains('sr legacy') || dataType.contains('foundation')) {
      score += 0.15;
    } else if (dataType.contains('survey')) {
      score += 0.05;
    } else if (dataType.contains('branded')) {
      score -= 0.1; // Branded items are often specific products, less useful as defaults
    }

    // ── Penalty: description has many extra irrelevant words ──
    // If the result has lots of words the query doesn't mention, penalize
    final extraWords = descWords.difference(queryWords);
    // Don't penalize common USDA descriptor words
    const ignoredDescWords = {'raw', 'cooked', 'fresh', 'plain', 'regular',
      'ns', 'as', 'to', 'or', 'with', 'without', 'and', 'in', 'of', 'the',
      'nfs', 'upc', 'gtin'};
    final meaningfulExtra = extraWords.where((w) => !ignoredDescWords.contains(w) && w.length > 2).length;
    if (meaningfulExtra > 4) {
      score -= 0.1 * (meaningfulExtra - 4) / 5;
    }

    // ── Category penalty: reject known bad categories ──
    score += _categoryBonus(query, result);

    return score;
  }

  /// Apply category-based bonuses/penalties to avoid systematic mismatches
  double _categoryBonus(String query, UsdaFoodResult result) {
    final desc = result.description.toLowerCase();
    final cat = (result.foodCategory ?? '').toLowerCase();
    double bonus = 0;

    // Broth/stock queries should match broth/stock results
    if (query.contains('broth') || query.contains('stock')) {
      if (desc.contains('broth') || desc.contains('stock') || desc.contains('soup')) {
        bonus += 0.2;
      } else {
        bonus -= 0.5; // Heavy penalty for matching "chicken" when looking for "chicken broth"
      }
    }

    // Milk queries (without qualifier) should prefer cow's milk
    if (query.contains('milk') && !query.contains('coconut') &&
        !query.contains('almond') && !query.contains('oat') &&
        !query.contains('soy') && !query.contains('sheep') &&
        !query.contains('goat')) {
      if (desc.contains('sheep') || desc.contains('goat') ||
          desc.contains('buffalo') || desc.contains('camel')) {
        bonus -= 0.6;
      }
      if (desc.contains('cow') || cat.contains('dairy') ||
          (!desc.contains('sheep') && !desc.contains('goat') && desc.contains('milk'))) {
        bonus += 0.1;
      }
    }

    // Pepper as spice vs vegetable
    if ((query == 'pepper' || query == 'black pepper' || query == 'ground pepper' ||
        query.contains('pepper') && query.contains('spice')) &&
        !query.contains('bell') && !query.contains('chili') && !query.contains('hot')) {
      if (desc.contains('peppermint') || desc.contains('bell pepper') ||
          desc.contains('sweet pepper')) {
        bonus -= 0.5;
      }
      if (desc.contains('spice') || desc.contains('black pepper') || desc.contains('ground')) {
        bonus += 0.2;
      }
    }

    // Chicken/beef/pork — avoid processed products when looking for whole meat
    if ((query == 'chicken' || query == 'shredded chicken' || query == 'cooked chicken' ||
        query == 'chicken breast') &&
        !query.contains('spread') && !query.contains('nugget') && !query.contains('patty')) {
      if (desc.contains('spread') || desc.contains('nugget') || desc.contains('patty') ||
          desc.contains('frankfurter') || desc.contains('lunch meat') || desc.contains('deli')) {
        bonus -= 0.4;
      }
      if (desc.contains('breast') || desc.contains('thigh') || desc.contains('meat') ||
          desc.contains('roasted') || desc.contains('grilled')) {
        bonus += 0.15;
      }
    }

    // Cream — avoid ice cream, cream soda, etc.
    if (query.contains('cream') && !query.contains('ice')) {
      if (desc.contains('ice cream') || desc.contains('soda') || desc.contains('candy') ||
          desc.contains('cookie') || desc.contains('pie')) {
        bonus -= 0.5;
      }
    }

    // Oil — result should actually be an oil
    if (query.endsWith('oil') || query.contains('oil ')) {
      if (!desc.contains('oil')) {
        bonus -= 0.4;
      }
    }

    // Flour — result should be flour
    if (query.contains('flour')) {
      if (!desc.contains('flour')) {
        bonus -= 0.3;
      }
    }

    // Sugar — prefer granulated, avoid sugary products
    if (query == 'sugar' || query == 'white sugar' || query == 'granulated sugar') {
      if (desc.contains('granulated') || desc.contains('white sugar')) {
        bonus += 0.2;
      }
      if (desc.contains('candy') || desc.contains('cereal') || desc.contains('beverage')) {
        bonus -= 0.3;
      }
    }

    return bonus;
  }

  /// Save a user's ingredient to USDA mapping
  Future<void> saveIngredientMapping({
    required String ingredientName,
    required int fdcId,
    double? gramsPerUnit,
    String? portionDescription,
  }) {
    return _usdaDao.saveMapping(
      ingredientName: ingredientName,
      fdcId: fdcId,
      gramsPer: gramsPerUnit,
      portionDescription: portionDescription,
    );
  }

  // ============ NUTRITION CALCULATION ============

  /// Calculate nutrition for an amount of a USDA food
  /// All USDA data is per 100g, so we scale by grams
  NutritionData calculateNutrition(
      Map<int, double> nutrients,
      double grams,
      ) {
    final factor = grams / 100.0;

    double? get(int id) {
      final value = nutrients[id];
      return value != null ? value * factor : null;
    }

    return NutritionData(
      calories: get(UsdaNutrientIds.energy),
      protein: get(UsdaNutrientIds.protein),
      fat: get(UsdaNutrientIds.totalFat),
      carbohydrates: get(UsdaNutrientIds.carbohydrates),
      fiber: get(UsdaNutrientIds.fiber),
      sugar: get(UsdaNutrientIds.sugars),
      saturatedFat: get(UsdaNutrientIds.saturatedFat),
      transFat: get(UsdaNutrientIds.transFat),
      monounsaturatedFat: get(UsdaNutrientIds.monounsaturatedFat),
      polyunsaturatedFat: get(UsdaNutrientIds.polyunsaturatedFat),
      cholesterol: get(UsdaNutrientIds.cholesterol),
      sodium: get(UsdaNutrientIds.sodium),
      potassium: get(UsdaNutrientIds.potassium),
      calcium: get(UsdaNutrientIds.calcium),
      iron: get(UsdaNutrientIds.iron),
      magnesium: get(UsdaNutrientIds.magnesium),
      phosphorus: get(UsdaNutrientIds.phosphorus),
      zinc: get(UsdaNutrientIds.zinc),
      copper: get(UsdaNutrientIds.copper),
      manganese: get(UsdaNutrientIds.manganese),
      selenium: get(UsdaNutrientIds.selenium),
      vitaminA: get(UsdaNutrientIds.vitaminA),
      vitaminC: get(UsdaNutrientIds.vitaminC),
      vitaminD: get(UsdaNutrientIds.vitaminD),
      vitaminE: get(UsdaNutrientIds.vitaminE),
      vitaminK: get(UsdaNutrientIds.vitaminK),
      vitaminB1: get(UsdaNutrientIds.thiamin),
      vitaminB2: get(UsdaNutrientIds.riboflavin),
      vitaminB3: get(UsdaNutrientIds.niacin),
      vitaminB5: get(UsdaNutrientIds.pantothenicAcid),
      vitaminB6: get(UsdaNutrientIds.vitaminB6),
      vitaminB12: get(UsdaNutrientIds.vitaminB12),
      folate: get(UsdaNutrientIds.folate),
      choline: get(UsdaNutrientIds.choline),
      water: get(UsdaNutrientIds.water),
    );
  }
}

/// Result from USDA food search
class UsdaFoodResult {
  final int fdcId;
  final String description;
  final String? dataType;
  final String? brandName;
  final String? brandOwner;
  final double? servingSize;
  final String? servingSizeUnit;
  final String? householdServing;
  final String? foodCategory;
  final String? searchKeywords;
  final Map<int, double> nutrients;
  final bool isUncertainMatch;

  UsdaFoodResult({
    required this.fdcId,
    required this.description,
    this.dataType,
    this.brandName,
    this.brandOwner,
    this.servingSize,
    this.servingSizeUnit,
    this.householdServing,
    this.foodCategory,
    this.searchKeywords,
    required this.nutrients,
    this.isUncertainMatch = false,
  });

  factory UsdaFoodResult.fromJson(Map<String, dynamic> json) {
    // Parse nutrients from USDA API format
    final Map<int, double> nutrients = {};
    final foodNutrients = json['foodNutrients'] as List<dynamic>? ?? [];

    for (final nutrient in foodNutrients) {
      final id = nutrient['nutrientId'] as int? ?? nutrient['nutrient']?['id'] as int?;
      final amount = (nutrient['amount'] as num?)?.toDouble() ??
          (nutrient['value'] as num?)?.toDouble();
      if (id != null && amount != null) {
        nutrients[id] = amount;
      }
    }

    return UsdaFoodResult(
      fdcId: json['fdcId'] as int,
      description: json['description'] as String,
      dataType: json['dataType'] as String?,
      brandName: json['brandName'] as String?,
      brandOwner: json['brandOwner'] as String?,
      servingSize: (json['servingSize'] as num?)?.toDouble(),
      servingSizeUnit: json['servingSizeUnit'] as String?,
      householdServing: json['householdServingFullText'] as String?,
      foodCategory: json['foodCategory'] as String?,
      searchKeywords: json['searchKeywords'] as String?,
      nutrients: nutrients,
    );
  }

  factory UsdaFoodResult.fromDatabase(UsdaFood food) {
    Map<int, double> nutrients = {};
    try {
      final json = jsonDecode(food.nutrientsJson) as Map<String, dynamic>;
      nutrients = json.map((key, value) =>
          MapEntry(int.parse(key), (value as num).toDouble())
      );
    } catch (e) {
      // Ignore parse errors
    }

    return UsdaFoodResult(
      fdcId: food.fdcId,
      description: food.description,
      dataType: food.dataType,
      brandName: food.brandName,
      brandOwner: food.brandOwner,
      servingSize: food.servingSize,
      servingSizeUnit: food.servingSizeUnit,
      householdServing: food.householdServing,
      foodCategory: food.foodCategory,
      searchKeywords: food.searchKeywords,
      nutrients: nutrients,
    );
  }

  UsdaFoodResult copyWith({
    int? fdcId,
    String? description,
    String? dataType,
    String? brandName,
    String? brandOwner,
    double? servingSize,
    String? servingSizeUnit,
    String? householdServing,
    String? foodCategory,
    String? searchKeywords,
    Map<int, double>? nutrients,
    bool? isUncertainMatch,
  }) {
    return UsdaFoodResult(
      fdcId: fdcId ?? this.fdcId,
      description: description ?? this.description,
      dataType: dataType ?? this.dataType,
      brandName: brandName ?? this.brandName,
      brandOwner: brandOwner ?? this.brandOwner,
      servingSize: servingSize ?? this.servingSize,
      servingSizeUnit: servingSizeUnit ?? this.servingSizeUnit,
      householdServing: householdServing ?? this.householdServing,
      foodCategory: foodCategory ?? this.foodCategory,
      searchKeywords: searchKeywords ?? this.searchKeywords,
      nutrients: nutrients ?? this.nutrients,
      isUncertainMatch: isUncertainMatch ?? this.isUncertainMatch,
    );
  }

  /// Get calories per 100g
  double? get calories => nutrients[UsdaNutrientIds.energy];

  /// Get protein per 100g
  double? get protein => nutrients[UsdaNutrientIds.protein];

  /// Get a display string for the food
  String get displayName {
    if (brandName != null) {
      return '$description ($brandName)';
    }
    return description;
  }
}