import 'dart:collection';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database.dart';
import 'auth_service.dart';
import 'collab_service.dart';
import 'community_service.dart';

/// A language that recipes can be translated into.
class TranslationLanguage {
  final String code;
  final String nativeName;
  final String englishName;

  const TranslationLanguage({
    required this.code,
    required this.nativeName,
    required this.englishName,
  });

  String get displayLabel =>
      nativeName == englishName ? nativeName : '$nativeName ($englishName)';
}

/// Supported target languages: the 12 app locales first, followed by common
/// culinary languages users may want to pick explicitly.
const List<TranslationLanguage> kTranslationLanguages = [
  TranslationLanguage(code: 'en', nativeName: 'English', englishName: 'English'),
  TranslationLanguage(code: 'es', nativeName: 'Español', englishName: 'Spanish'),
  TranslationLanguage(code: 'fr', nativeName: 'Français', englishName: 'French'),
  TranslationLanguage(code: 'de', nativeName: 'Deutsch', englishName: 'German'),
  TranslationLanguage(code: 'it', nativeName: 'Italiano', englishName: 'Italian'),
  TranslationLanguage(code: 'pt', nativeName: 'Português', englishName: 'Portuguese'),
  TranslationLanguage(code: 'nl', nativeName: 'Nederlands', englishName: 'Dutch'),
  TranslationLanguage(code: 'pl', nativeName: 'Polski', englishName: 'Polish'),
  TranslationLanguage(code: 'ru', nativeName: 'Русский', englishName: 'Russian'),
  TranslationLanguage(code: 'ja', nativeName: '日本語', englishName: 'Japanese'),
  TranslationLanguage(code: 'ko', nativeName: '한국어', englishName: 'Korean'),
  TranslationLanguage(code: 'zh', nativeName: '中文', englishName: 'Chinese'),
  // Additional common languages
  TranslationLanguage(code: 'ar', nativeName: 'العربية', englishName: 'Arabic'),
  TranslationLanguage(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
  TranslationLanguage(code: 'th', nativeName: 'ไทย', englishName: 'Thai'),
  TranslationLanguage(code: 'vi', nativeName: 'Tiếng Việt', englishName: 'Vietnamese'),
  TranslationLanguage(code: 'tr', nativeName: 'Türkçe', englishName: 'Turkish'),
  TranslationLanguage(code: 'sv', nativeName: 'Svenska', englishName: 'Swedish'),
  TranslationLanguage(code: 'el', nativeName: 'Ελληνικά', englishName: 'Greek'),
  TranslationLanguage(code: 'uk', nativeName: 'Українська', englishName: 'Ukrainian'),
  TranslationLanguage(code: 'id', nativeName: 'Bahasa Indonesia', englishName: 'Indonesian'),
];

/// Look up a [TranslationLanguage] by normalized ISO 639-1 code.
TranslationLanguage? translationLanguageForCode(String? code) {
  final norm = normalizeLanguageCode(code);
  if (norm == null) return null;
  for (final lang in kTranslationLanguages) {
    if (lang.code == norm) return lang;
  }
  return null;
}

/// Normalize locale strings like "en_US", "pt-BR", "zh-Hans" to a 2-letter code.
String? normalizeLanguageCode(String? code) {
  if (code == null) return null;
  final trimmed = code.trim().toLowerCase();
  if (trimmed.isEmpty || trimmed == 'system' || trimmed == 'auto') return null;
  final sep = trimmed.indexOf(RegExp(r'[-_]'));
  return sep > 0 ? trimmed.substring(0, sep) : trimmed;
}

/// A translated view of a recipe, ready to display or save over the original.
class TranslatedRecipe {
  final String recipeId;
  final String? sourceLang;
  final String targetLang;
  final String fingerprint;
  final String title;
  final String? description;
  final String? notes;
  final List<Ingredient> ingredients;
  final List<Step> steps;
  final DateTime translatedAt;

  const TranslatedRecipe({
    required this.recipeId,
    required this.sourceLang,
    required this.targetLang,
    required this.fingerprint,
    required this.title,
    required this.description,
    required this.notes,
    required this.ingredients,
    required this.steps,
    required this.translatedAt,
  });

  /// Return a copy of [original] with translated title, description, and notes.
  Recipe applyToRecipe(Recipe original) => original.copyWith(
        title: title,
        description: Value(description),
        notes: Value(notes),
      );
}

/// Thrown when both the backend proxy and fallback translator fail.
class RecipeTranslationException implements Exception {
  final String message;
  const RecipeTranslationException(this.message);

  @override
  String toString() => message;
}

/// Detects recipe language offline and translates full recipes on demand.
///
/// Strategy:
/// 1. Try the app backend (`POST /v1/translate`) when signed in. If the server
///    does not expose the route yet (404/405/501), remember that for this
///    session and fall through immediately.
/// 2. Fall back to Google Translate's public web endpoint
///    (`translate.googleapis.com/translate_a/single`), batching recipe strings
///    into 1-3 requests with sentinel separators.
/// 3. Cache translations in memory (and persist recent ones in
///    SharedPreferences keyed by recipe content fingerprint) so toggling
///    between Original and Translated is instant and offline.
class RecipeTranslationService {
  RecipeTranslationService._();
  static final RecipeTranslationService instance = RecipeTranslationService._();

  static const _maxMemoryEntries = 50;
  static const _maxDiskEntries = 20;
  static const _prefsKey = 'recipe_translations_cache_v1';
  static const _requestTimeout = Duration(seconds: 15);
  static const _maxChunkChars = 3200;
  static const _sepToken = '[[[RSB_SEP]]]';
  static final _sepRegex = RegExp(r'\s*\[\[\[\s*RSB_SEP\s*\]\]\]\s*', caseSensitive: false);

  final LinkedHashMap<String, TranslatedRecipe> _memoryCache = LinkedHashMap();
  final LinkedHashMap<String, CommunityRecipe> _communityMemoryCache = LinkedHashMap();
  bool _backendUnavailable = false;
  int _cacheGeneration = 0;

  /// Optional test hook to override HTTP calls.
  @visibleForTesting
  http.Client? debugHttpClient;

  /// Clear all in-memory cached translations (e.g. on sign-out or device wipe)
  /// and invalidate any in-flight translation requests so they cannot
  /// repopulate the cache after clearing.
  void clearCache() {
    _cacheGeneration++;
    _memoryCache.clear();
    _communityMemoryCache.clear();
    _backendUnavailable = false;
  }

  /// Reset caches and backend-availability flag for tests.
  @visibleForTesting
  void resetForTesting() {
    clearCache();
    debugHttpClient = null;
  }

  // ════════════════════════════════════════════════════════════════
  //  OFFLINE LANGUAGE DETECTION
  // ════════════════════════════════════════════════════════════════

  /// Detect the primary language of a recipe from its title, description,
  /// ingredients, steps, and notes. Returns an ISO 639-1 code (e.g. 'en', 'es',
  /// 'ja') or null when the text is too short or ambiguous.
  static String? detectRecipeLanguage({
    required String title,
    String? description,
    List<Ingredient> ingredients = const [],
    List<Step> steps = const [],
    String? notes,
  }) {
    final buffer = StringBuffer(title);
    if (description != null && description.isNotEmpty) {
      buffer.write(' ');
      buffer.write(description);
    }
    for (final ing in ingredients) {
      buffer.write(' ');
      buffer.write(ing.name);
      if (ing.unit != null && ing.unit!.isNotEmpty) {
        buffer.write(' ');
        buffer.write(ing.unit);
      }
    }
    for (final step in steps) {
      buffer.write(' ');
      buffer.write(step.instruction);
    }
    if (notes != null && notes.isNotEmpty) {
      buffer.write(' ');
      buffer.write(notes);
    }
    return detectTextLanguage(buffer.toString());
  }

  /// Detect the primary language of [text]. Returns an ISO 639-1 code or null.
  static String? detectTextLanguage(String text) {
    final trimmed = text.trim();
    if (trimmed.length < 12) return null;

    // 1. Non-Latin script detection (high accuracy by Unicode block).
    int hiraganaKatakana = 0;
    int hangul = 0;
    int cjk = 0;
    int cyrillic = 0;
    int ukrainianSpecific = 0;
    int arabic = 0;
    int devanagari = 0;
    int thai = 0;
    int greek = 0;
    int latin = 0;

    for (final rune in trimmed.runes) {
      if ((rune >= 0x3040 && rune <= 0x309F) || (rune >= 0x30A0 && rune <= 0x30FF)) {
        hiraganaKatakana++;
      } else if ((rune >= 0xAC00 && rune <= 0xD7AF) || (rune >= 0x1100 && rune <= 0x11FF)) {
        hangul++;
      } else if (rune >= 0x4E00 && rune <= 0x9FFF) {
        cjk++;
      } else if (rune >= 0x0400 && rune <= 0x04FF) {
        cyrillic++;
        if (rune == 0x0404 || rune == 0x0454 || rune == 0x0406 || rune == 0x0456 ||
            rune == 0x0407 || rune == 0x0457 || rune == 0x0490 || rune == 0x0491) {
          ukrainianSpecific++;
        }
      } else if (rune >= 0x0600 && rune <= 0x06FF) {
        arabic++;
      } else if (rune >= 0x0900 && rune <= 0x097F) {
        devanagari++;
      } else if (rune >= 0x0E00 && rune <= 0x0E7F) {
        thai++;
      } else if (rune >= 0x0370 && rune <= 0x03FF) {
        greek++;
      } else if ((rune >= 0x0041 && rune <= 0x007A) || (rune >= 0x00C0 && rune <= 0x024F)) {
        latin++;
      }
    }

    if (hiraganaKatakana >= 3) return 'ja';
    if (hangul >= 3) return 'ko';
    if (cjk >= 4 && hiraganaKatakana == 0 && hangul == 0) return 'zh';
    if (cyrillic >= 4) return ukrainianSpecific >= 2 ? 'uk' : 'ru';
    if (arabic >= 4) return 'ar';
    if (devanagari >= 4) return 'hi';
    if (thai >= 4) return 'th';
    if (greek >= 4) return 'el';

    if (latin < 10) return null;

    // 2. Latin-script language scoring using stop-words, culinary words, and diacritics.
    final lower = trimmed.toLowerCase();
    final words = RegExp(r"[\p{L}']+", unicode: true)
        .allMatches(lower)
        .map((m) => m.group(0)!)
        .toList();
    if (words.length < 3) return null;

    final scores = <String, double>{
      'en': 0,
      'es': 0,
      'fr': 0,
      'de': 0,
      'it': 0,
      'pt': 0,
      'nl': 0,
      'pl': 0,
    };

    for (final w in words) {
      for (final entry in _stopWords.entries) {
        if (entry.value.contains(w)) {
          scores[entry.key] = scores[entry.key]! + 2.0;
        }
      }
      for (final entry in _culinaryWords.entries) {
        if (entry.value.contains(w)) {
          scores[entry.key] = scores[entry.key]! + 1.5;
        }
      }
    }

    // Diacritic signals (strong disambiguators between Latin languages).
    if (lower.contains('ñ') || lower.contains('¿') || lower.contains('¡')) {
      scores['es'] = scores['es']! + 4.0;
    }
    if (lower.contains('ß')) {
      scores['de'] = scores['de']! + 5.0;
    }
    if (RegExp(r'[äöü]').hasMatch(lower)) {
      scores['de'] = scores['de']! + 2.5;
    }
    if (RegExp(r'[ãõ]').hasMatch(lower)) {
      scores['pt'] = scores['pt']! + 4.5;
    }
    if (lower.contains('ç')) {
      scores['fr'] = scores['fr']! + 1.5;
      scores['pt'] = scores['pt']! + 1.5;
    }
    if (RegExp(r'[œêèëîïôùû]').hasMatch(lower)) {
      scores['fr'] = scores['fr']! + 2.0;
    }
    if (RegExp(r'[łżźśćńąę]').hasMatch(lower)) {
      scores['pl'] = scores['pl']! + 5.0;
    }
    if (RegExp(r'\bij\b|ij[a-z]').hasMatch(lower)) {
      scores['nl'] = scores['nl']! + 1.5;
    }

    String? bestLang;
    double bestScore = 0;
    double secondScore = 0;
    for (final entry in scores.entries) {
      if (entry.value > bestScore) {
        secondScore = bestScore;
        bestScore = entry.value;
        bestLang = entry.key;
      } else if (entry.value > secondScore) {
        secondScore = entry.value;
      }
    }

    // Require a clear minimum score and margin over the runner-up.
    if (bestLang == null || bestScore < 3.0) return null;
    if (secondScore > 0 && bestScore < secondScore * 1.2) return null;
    return bestLang;
  }

  static const Map<String, Set<String>> _stopWords = {
    'en': {
      'the', 'and', 'with', 'into', 'until', 'about', 'minutes', 'heat',
      'add', 'stir', 'cook', 'bake', 'serve', 'over', 'from', 'then',
      'bowl', 'pan', 'large', 'medium', 'small', 'tender', 'golden',
    },
    'es': {
      'el', 'la', 'los', 'las', 'con', 'para', 'por', 'una', 'unos', 'del',
      'hasta', 'minutos', 'fuego', 'agregar', 'mezclar', 'cocinar', 'servir',
      'sartén', 'olla', 'cucharada', 'cucharadas', 'cucharadita', 'taza', 'tazas',
    },
    'fr': {
      'le', 'la', 'les', 'des', 'avec', 'dans', 'pour', 'une', 'sur', 'puis',
      'jusqu', 'faire', 'ajouter', 'mélanger', 'cuire', 'servir', 'feu',
      'cuillère', 'cuillères', 'soupe', 'café', 'poêle', 'casserole', 'beurre',
    },
    'de': {
      'der', 'die', 'das', 'und', 'mit', 'für', 'eine', 'einen', 'einem',
      'bis', 'minuten', 'hitze', 'geben', 'rühren', 'kochen', 'backen', 'servieren',
      'pfanne', 'topf', 'schüssel', 'esslöffel', 'teelöffel', 'zwiebel', 'knoblauch',
    },
    'it': {
      'il', 'lo', 'gli', 'delle', 'degli', 'con', 'per', 'una', 'nel', 'nella',
      'fino', 'minuti', 'fuoco', 'aggiungere', 'mescolare', 'cuocere', 'servire',
      'padella', 'pentola', 'cucchiaio', 'cucchiai', 'cucchiaino', 'aglio', 'cipolla',
    },
    'pt': {
      'os', 'as', 'com', 'para', 'uma', 'uns', 'dos', 'das', 'pelo', 'pela',
      'até', 'minutos', 'fogo', 'adicionar', 'misturar', 'cozinhar', 'servir',
      'frigideira', 'panela', 'colher', 'colheres', 'xícara', 'xícaras', 'alho',
    },
    'nl': {
      'de', 'het', 'een', 'en', 'met', 'voor', 'van', 'tot', 'minuten', 'vuur',
      'voeg', 'roer', 'kook', 'bak', 'serveer', 'pan', 'kom', 'eetlepel',
      'eetlepels', 'theelepel', 'knoflook', 'ui', 'peper', 'zout', 'boter',
    },
    'pl': {
      'w', 'z', 'do', 'na', 'oraz', 'przez', 'aż', 'minut', 'minuty', 'ogień',
      'dodaj', 'wymieszaj', 'gotuj', 'piecz', 'podawaj', 'patelni', 'garnku',
      'łyżka', 'łyżki', 'łyżeczka', 'szklanka', 'czosnek', 'cebula', 'sól', 'pieprz',
    },
  };

  static const Map<String, Set<String>> _culinaryWords = {
    'en': {'cup', 'cups', 'tbsp', 'tsp', 'tablespoon', 'teaspoon', 'garlic', 'onion', 'butter', 'flour', 'salt', 'pepper', 'chicken', 'beef', 'oil'},
    'es': {'sal', 'pimienta', 'ajo', 'cebolla', 'aceite', 'mantequilla', 'harina', 'pollo', 'carne', 'agua', 'leche', 'huevo', 'huevos', 'queso'},
    'fr': {'sel', 'poivre', 'ail', 'oignon', 'huile', 'farine', 'poulet', 'boeuf', 'eau', 'lait', 'oeuf', 'oeufs', 'fromage', 'crème'},
    'de': {'salz', 'pfeffer', 'öl', 'butter', 'mehl', 'hähnchen', 'rindfleisch', 'wasser', 'milch', 'ei', 'eier', 'käse', 'sahne', 'zucker'},
    'it': {'sale', 'pepe', 'olio', 'burro', 'farina', 'pollo', 'manzo', 'acqua', 'latte', 'uovo', 'uova', 'formaggio', 'panna', 'zucchero'},
    'pt': {'sal', 'pimenta', 'cebola', 'azeite', 'óleo', 'manteiga', 'farinha', 'frango', 'carne', 'água', 'leite', 'ovo', 'ovos', 'queijo'},
    'nl': {'olie', 'bloem', 'kip', 'rundvlees', 'water', 'melk', 'ei', 'eieren', 'kaas', 'room', 'suiker', 'saus'},
    'pl': {'olej', 'masło', 'mąka', 'kurczak', 'wołowina', 'woda', 'mleko', 'jajko', 'jajka', 'ser', 'śmietana', 'cukier'},
  };

  // ════════════════════════════════════════════════════════════════
  //  TRANSLATION + CACHING
  // ════════════════════════════════════════════════════════════════

  /// Stable fingerprint of a recipe's translatable text so cache invalidates
  /// automatically if the recipe is edited.
  static String fingerprintFor(
    Recipe recipe,
    List<Ingredient> ingredients,
    List<Step> steps,
  ) {
    final buf = StringBuffer()
      ..writeln(recipe.title)
      ..writeln(recipe.description ?? '')
      ..writeln(recipe.notes ?? '');
    for (final ing in ingredients) {
      buf
        ..write(ing.id)
        ..write('|')
        ..write(ing.name)
        ..write('|')
        ..write(ing.unit ?? '')
        ..write('|')
        ..writeln(ing.notes ?? '');
    }
    for (final s in steps) {
      buf
        ..write(s.id)
        ..write('|')
        ..write(s.instruction)
        ..write('|')
        ..writeln(s.notes ?? '');
    }
    return sha256.convert(utf8.encode(buf.toString())).toString().substring(0, 16);
  }

  /// Re-apply cached translated text fields onto the current [ingredients] and
  /// [steps] so non-text edits (amounts, durations, photos) are never clobbered
  /// by an older cached copy.
  static TranslatedRecipe _rehydrateOnCurrent(
    TranslatedRecipe cached,
    List<Ingredient> currentIngredients,
    List<Step> currentSteps,
  ) {
    final ingById = {for (final i in cached.ingredients) i.id: i};
    final stepById = {for (final s in cached.steps) s.id: s};
    return TranslatedRecipe(
      recipeId: cached.recipeId,
      sourceLang: cached.sourceLang,
      targetLang: cached.targetLang,
      fingerprint: cached.fingerprint,
      title: cached.title,
      description: cached.description,
      notes: cached.notes,
      ingredients: [
        for (final cur in currentIngredients)
          ingById[cur.id] == null
              ? cur
              : cur.copyWith(
                  name: ingById[cur.id]!.name,
                  unit: Value(ingById[cur.id]!.unit),
                  notes: Value(ingById[cur.id]!.notes),
                ),
      ],
      steps: [
        for (final cur in currentSteps)
          stepById[cur.id] == null
              ? cur
              : cur.copyWith(
                  instruction: stepById[cur.id]!.instruction,
                  notes: Value(stepById[cur.id]!.notes),
                ),
      ],
      translatedAt: cached.translatedAt,
    );
  }

  /// Return a cached translation for [recipe] into [targetLang], if one exists
  /// and still matches the recipe's current content.
  Future<TranslatedRecipe?> getCached({
    required Recipe recipe,
    required List<Ingredient> ingredients,
    required List<Step> steps,
    required String targetLang,
  }) async {
    final normTarget = normalizeLanguageCode(targetLang) ?? targetLang;
    final fp = fingerprintFor(recipe, ingredients, steps);
    final key = _cacheKey(recipe.id, normTarget, fp);

    final mem = _memoryCache[key];
    if (mem != null) {
      return _rehydrateOnCurrent(mem, ingredients, steps);
    }

    final disk = await _readFromDisk(key, recipe, ingredients, steps);
    if (disk != null) {
      _putMemory(key, disk);
      return disk;
    }
    return null;
  }

  /// Translate [recipe], [ingredients], and [steps] into [targetLang].
  /// Uses the cache unless [forceRefresh] is true.
  Future<TranslatedRecipe> translateRecipe({
    required Recipe recipe,
    required List<Ingredient> ingredients,
    required List<Step> steps,
    required String targetLang,
    String? sourceLang,
    bool forceRefresh = false,
  }) async {
    final gen = _cacheGeneration;
    final normTarget = normalizeLanguageCode(targetLang) ?? targetLang;
    final normSource = normalizeLanguageCode(sourceLang);
    final fp = fingerprintFor(recipe, ingredients, steps);
    final key = _cacheKey(recipe.id, normTarget, fp);

    if (!forceRefresh) {
      final cached = await getCached(
        recipe: recipe,
        ingredients: ingredients,
        steps: steps,
        targetLang: normTarget,
      );
      if (cached != null) return cached;
    }

    // Collect every non-empty translatable string and record where it goes back.
    final slots = <String>[];
    int addSlot(String text) {
      final idx = slots.length;
      slots.add(text);
      return idx;
    }

    final titleIdx = addSlot(recipe.title);
    final descIdx = (recipe.description != null && recipe.description!.trim().isNotEmpty)
        ? addSlot(recipe.description!)
        : null;
    final notesIdx = (recipe.notes != null && recipe.notes!.trim().isNotEmpty)
        ? addSlot(recipe.notes!)
        : null;

    final ingIndices = <({int? name, int? unit, int? notes})>[];
    for (final ing in ingredients) {
      final isHeader = ing.notes == '__header__';
      final nameIdx = ing.name.trim().isNotEmpty ? addSlot(ing.name) : null;
      final unitIdx = (!isHeader && ing.unit != null && ing.unit!.trim().isNotEmpty)
          ? addSlot(ing.unit!)
          : null;
      final noteIdx = (!isHeader && ing.notes != null && ing.notes!.trim().isNotEmpty)
          ? addSlot(ing.notes!)
          : null;
      ingIndices.add((name: nameIdx, unit: unitIdx, notes: noteIdx));
    }

    final stepIndices = <({int? instruction, int? notes})>[];
    for (final step in steps) {
      final isHeader = step.notes == '__header__';
      final instrIdx = step.instruction.trim().isNotEmpty ? addSlot(step.instruction) : null;
      final noteIdx = (!isHeader && step.notes != null && step.notes!.trim().isNotEmpty)
          ? addSlot(step.notes!)
          : null;
      stepIndices.add((instruction: instrIdx, notes: noteIdx));
    }

    final translatedTexts = await _translateBatch(
      slots,
      targetLang: normTarget,
      sourceLang: normSource,
    );

    final translatedIngredients = <Ingredient>[];
    for (var i = 0; i < ingredients.length; i++) {
      final orig = ingredients[i];
      final idx = ingIndices[i];
      translatedIngredients.add(orig.copyWith(
        name: idx.name != null ? translatedTexts[idx.name!] : orig.name,
        unit: Value(idx.unit != null ? translatedTexts[idx.unit!] : orig.unit),
        notes: Value(idx.notes != null ? translatedTexts[idx.notes!] : orig.notes),
      ));
    }

    final translatedSteps = <Step>[];
    for (var i = 0; i < steps.length; i++) {
      final orig = steps[i];
      final idx = stepIndices[i];
      translatedSteps.add(orig.copyWith(
        instruction: idx.instruction != null ? translatedTexts[idx.instruction!] : orig.instruction,
        notes: Value(idx.notes != null ? translatedTexts[idx.notes!] : orig.notes),
      ));
    }

    final result = TranslatedRecipe(
      recipeId: recipe.id,
      sourceLang: normSource,
      targetLang: normTarget,
      fingerprint: fp,
      title: translatedTexts[titleIdx],
      description: descIdx != null ? translatedTexts[descIdx] : recipe.description,
      notes: notesIdx != null ? translatedTexts[notesIdx] : recipe.notes,
      ingredients: translatedIngredients,
      steps: translatedSteps,
      translatedAt: DateTime.now(),
    );

    if (_cacheGeneration == gen) {
      _putMemory(key, result);
      await _saveToDisk(key, result);
    }
    return result;
  }

  /// Overwrite [recipe] and its ingredients/steps in the local database with
  /// [translated], preserving amounts, durations, photos, links, tags, and
  /// section-header sentinels.
  ///
  /// Returns false without writing if the recipe in the database was modified
  /// or deleted since [translated] was produced (fingerprint mismatch).
  Future<bool> saveTranslationToDatabase(
    AppDatabase db,
    Recipe recipe,
    TranslatedRecipe translated,
  ) async {
    final saved = await db.transaction(() async {
      final current = await db.recipeDao.getRecipeById(recipe.id);
      if (current == null) return false;
      final currentIngs = await db.recipeDao.getIngredientsForRecipe(recipe.id);
      final currentSteps = await db.recipeDao.getStepsForRecipe(recipe.id);
      final currentFp = fingerprintFor(current, currentIngs, currentSteps);
      if (currentFp != translated.fingerprint) {
        debugPrint('[Translate] Aborting save: recipe ${recipe.id} changed since translation');
        return false;
      }

      await (db.update(db.recipes)..where((r) => r.id.equals(recipe.id))).write(
        RecipesCompanion(
          title: Value(translated.title),
          description: Value(translated.description),
          notes: Value(translated.notes),
          updatedAt: Value(DateTime.now()),
        ),
      );

      for (final ing in translated.ingredients) {
        await (db.update(db.ingredients)..where((i) => i.id.equals(ing.id))).write(
          IngredientsCompanion(
            name: Value(ing.name),
            unit: Value(ing.unit),
            notes: Value(ing.notes),
          ),
        );
      }

      for (final step in translated.steps) {
        await (db.update(db.steps)..where((s) => s.id.equals(step.id))).write(
          StepsCompanion(
            instruction: Value(step.instruction),
            notes: Value(step.notes),
          ),
        );
      }
      return true;
    });

    if (!saved) return false;

    // If this recipe belongs to a shared cookbook the user can edit, mark it
    // dirty so collaborators receive the saved translation on the next collab push.
    if (CollabService.instance.canEditCookbook(recipe.cookbookId)) {
      await CollabService.instance.markRecipeDirty(recipe.id);
    }

    await invalidateForRecipe(recipe.id);
    return true;
  }

  /// Detect the primary language of a Community recipe preview offline.
  static String? detectCommunityRecipeLanguage(CommunityRecipe recipe) {
    final buffer = StringBuffer(recipe.title);
    if (recipe.description != null && recipe.description!.isNotEmpty) {
      buffer.write(' ');
      buffer.write(recipe.description);
    }
    for (final ing in recipe.ingredients) {
      buffer.write(' ');
      buffer.write(ing.name);
      if (ing.unit != null && ing.unit!.isNotEmpty) {
        buffer.write(' ');
        buffer.write(ing.unit);
      }
    }
    for (final step in recipe.steps) {
      buffer.write(' ');
      buffer.write(step.instruction);
    }
    if (recipe.notes != null && recipe.notes!.isNotEmpty) {
      buffer.write(' ');
      buffer.write(recipe.notes);
    }
    return detectTextLanguage(buffer.toString());
  }

  /// Stable fingerprint for a Community recipe's translatable text.
  static String fingerprintForCommunity(CommunityRecipe recipe) {
    final buf = StringBuffer()
      ..writeln(recipe.title)
      ..writeln(recipe.description ?? '')
      ..writeln(recipe.notes ?? '');
    for (final ing in recipe.ingredients) {
      buf
        ..write(ing.amount ?? '')
        ..write('|')
        ..write(ing.name)
        ..write('|')
        ..write(ing.unit ?? '')
        ..write('|')
        ..writeln(ing.notes ?? '');
    }
    for (final s in recipe.steps) {
      buf
        ..write(s.durationMinutes ?? '')
        ..write('|')
        ..write(s.instruction)
        ..write('|')
        ..writeln(s.notes ?? '');
    }
    return sha256.convert(utf8.encode(buf.toString())).toString().substring(0, 16);
  }

  /// Translate a read-only [CommunityRecipe] into [targetLang], preserving
  /// amounts, durations, images, tags, links, and `__header__` sentinels.
  Future<CommunityRecipe> translateCommunityRecipe({
    required CommunityRecipe recipe,
    required String publicationId,
    required String targetLang,
    String? sourceLang,
  }) async {
    final gen = _cacheGeneration;
    final normTarget = normalizeLanguageCode(targetLang) ?? targetLang;
    final normSource = normalizeLanguageCode(sourceLang);
    final fp = fingerprintForCommunity(recipe);
    final cacheKey = 'community::$publicationId::${recipe.id ?? recipe.title}::$normTarget::$fp';
    final cached = _communityMemoryCache[cacheKey];
    if (cached != null) return cached;

    final slots = <String>[];
    int addSlot(String text) {
      final idx = slots.length;
      slots.add(text);
      return idx;
    }

    final titleIdx = addSlot(recipe.title);
    final descIdx = (recipe.description != null && recipe.description!.trim().isNotEmpty)
        ? addSlot(recipe.description!)
        : null;
    final notesIdx = (recipe.notes != null && recipe.notes!.trim().isNotEmpty)
        ? addSlot(recipe.notes!)
        : null;

    final ingIndices = <({int? name, int? unit, int? notes})>[];
    for (final ing in recipe.ingredients) {
      final isHeader = ing.notes == '__header__';
      final nameIdx = ing.name.trim().isNotEmpty ? addSlot(ing.name) : null;
      final unitIdx = (!isHeader && ing.unit != null && ing.unit!.trim().isNotEmpty)
          ? addSlot(ing.unit!)
          : null;
      final noteIdx = (!isHeader && ing.notes != null && ing.notes!.trim().isNotEmpty)
          ? addSlot(ing.notes!)
          : null;
      ingIndices.add((name: nameIdx, unit: unitIdx, notes: noteIdx));
    }

    final stepIndices = <({int? instruction, int? notes})>[];
    for (final step in recipe.steps) {
      final isHeader = step.notes == '__header__';
      final instrIdx = step.instruction.trim().isNotEmpty ? addSlot(step.instruction) : null;
      final noteIdx = (!isHeader && step.notes != null && step.notes!.trim().isNotEmpty)
          ? addSlot(step.notes!)
          : null;
      stepIndices.add((instruction: instrIdx, notes: noteIdx));
    }

    final translatedTexts = await _translateBatch(
      slots,
      targetLang: normTarget,
      sourceLang: normSource,
    );

    final translatedIngredients = <CommunityIngredient>[
      for (var i = 0; i < recipe.ingredients.length; i++)
        CommunityIngredient(
          sortOrder: recipe.ingredients[i].sortOrder,
          amount: recipe.ingredients[i].amount,
          unit: ingIndices[i].unit != null
              ? translatedTexts[ingIndices[i].unit!]
              : recipe.ingredients[i].unit,
          name: ingIndices[i].name != null
              ? translatedTexts[ingIndices[i].name!]
              : recipe.ingredients[i].name,
          notes: ingIndices[i].notes != null
              ? translatedTexts[ingIndices[i].notes!]
              : recipe.ingredients[i].notes,
        ),
    ];

    final translatedSteps = <CommunityStep>[
      for (var i = 0; i < recipe.steps.length; i++)
        CommunityStep(
          sortOrder: recipe.steps[i].sortOrder,
          instruction: stepIndices[i].instruction != null
              ? translatedTexts[stepIndices[i].instruction!]
              : recipe.steps[i].instruction,
          durationMinutes: recipe.steps[i].durationMinutes,
          imagePath: recipe.steps[i].imagePath,
          notes: stepIndices[i].notes != null
              ? translatedTexts[stepIndices[i].notes!]
              : recipe.steps[i].notes,
        ),
    ];

    final result = CommunityRecipe(
      id: recipe.id,
      title: translatedTexts[titleIdx],
      description: descIdx != null ? translatedTexts[descIdx] : recipe.description,
      servings: recipe.servings,
      prepTimeMinutes: recipe.prepTimeMinutes,
      cookTimeMinutes: recipe.cookTimeMinutes,
      sourceUrl: recipe.sourceUrl,
      imagePath: recipe.imagePath,
      categoryId: recipe.categoryId,
      courseId: recipe.courseId,
      rating: recipe.rating,
      notes: notesIdx != null ? translatedTexts[notesIdx] : recipe.notes,
      nutritionJson: recipe.nutritionJson,
      ingredients: translatedIngredients,
      steps: translatedSteps,
      tags: recipe.tags,
      recipeLinks: recipe.recipeLinks,
      cookCount: recipe.cookCount,
    );

    if (_cacheGeneration == gen) {
      _communityMemoryCache.remove(cacheKey);
      _communityMemoryCache[cacheKey] = result;
      while (_communityMemoryCache.length > _maxMemoryEntries) {
        _communityMemoryCache.remove(_communityMemoryCache.keys.first);
      }
    }
    return result;
  }

  /// Remove cached translations for [recipeId].
  Future<void> invalidateForRecipe(String recipeId) async {
    final prefix = '$recipeId::';
    _memoryCache.removeWhere((k, _) => k.startsWith(prefix));
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final map = Map<String, dynamic>.from(decoded);
      final before = map.length;
      map.removeWhere((k, _) => k.startsWith(prefix));
      if (map.length != before) {
        await prefs.setString(_prefsKey, jsonEncode(map));
      }
    } catch (e) {
      debugPrint('[Translate] invalidateForRecipe error: $e');
    }
  }

  // ════════════════════════════════════════════════════════════════
  //  ENGINES: 1. BACKEND /v1/translate  ->  2. GOOGLE GTX FALLBACK
  // ════════════════════════════════════════════════════════════════

  Future<List<String>> _translateBatch(
    List<String> texts, {
    required String targetLang,
    String? sourceLang,
  }) async {
    if (texts.isEmpty) return const [];

    // Engine 1: Backend proxy (/v1/translate) when signed in and available.
    if (!_backendUnavailable && AuthService.instance.isSignedIn) {
      final fromBackend = await _tryBackendTranslate(
        texts,
        targetLang: targetLang,
        sourceLang: sourceLang,
      );
      if (fromBackend != null) return fromBackend;
    }

    // Engine 2: Free Google Translate web endpoint (chunked with separator).
    return _translateViaGoogleWeb(
      texts,
      targetLang: targetLang,
      sourceLang: sourceLang,
    );
  }

  Future<List<String>?> _tryBackendTranslate(
    List<String> texts, {
    required String targetLang,
    String? sourceLang,
  }) async {
    try {
      final resp = await AuthService.instance.post(
        '/v1/translate',
        {
          'source': sourceLang ?? 'auto',
          'target': targetLang,
          'texts': texts,
        },
        timeout: _requestTimeout,
      );
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is Map && decoded['translations'] is List) {
          final list = (decoded['translations'] as List)
              .map((e) => e?.toString() ?? '')
              .toList();
          if (list.length == texts.length) return list;
        }
      } else if (resp.statusCode == 404 ||
          resp.statusCode == 405 ||
          resp.statusCode == 501) {
        _backendUnavailable = true;
      }
    } catch (e) {
      debugPrint('[Translate] Backend /v1/translate unavailable, falling back: $e');
    }
    return null;
  }

  Future<List<String>> _translateViaGoogleWeb(
    List<String> texts, {
    required String targetLang,
    String? sourceLang,
  }) async {
    final client = debugHttpClient ?? http.Client();
    final ownsClient = debugHttpClient == null;
    try {
      final results = List<String>.filled(texts.length, '');
      var start = 0;

      while (start < texts.length) {
        // Pack as many strings as fit within _maxChunkChars.
        final chunkIndices = <int>[];
        var charCount = 0;
        while (start < texts.length) {
          final nextLen = texts[start].length + _sepToken.length + 2;
          if (chunkIndices.isNotEmpty && charCount + nextLen > _maxChunkChars) {
            break;
          }
          chunkIndices.add(start);
          charCount += nextLen;
          start++;
        }

        if (chunkIndices.length == 1) {
          final idx = chunkIndices.first;
          results[idx] = await _googleTranslateSingle(
            client,
            texts[idx],
            targetLang: targetLang,
            sourceLang: sourceLang,
          );
          continue;
        }

        final joined = chunkIndices
            .map((i) => texts[i])
            .join('\n$_sepToken\n');
        final translatedChunk = await _googleTranslateSingle(
          client,
          joined,
          targetLang: targetLang,
          sourceLang: sourceLang,
        );
        final parts = translatedChunk.split(_sepRegex);

        if (parts.length == chunkIndices.length) {
          for (var j = 0; j < chunkIndices.length; j++) {
            results[chunkIndices[j]] = parts[j].trim();
          }
        } else {
          // Separator was altered by MT; fall back to per-item requests for this chunk.
          for (final idx in chunkIndices) {
            results[idx] = await _googleTranslateSingle(
              client,
              texts[idx],
              targetLang: targetLang,
              sourceLang: sourceLang,
            );
          }
        }
      }
      return results;
    } finally {
      if (ownsClient) client.close();
    }
  }

  Future<String> _googleTranslateSingle(
    http.Client client,
    String text, {
    required String targetLang,
    String? sourceLang,
  }) async {
    final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
      'client': 'gtx',
      'sl': sourceLang ?? 'auto',
      'tl': targetLang,
      'dt': 't',
      'q': text,
    });
    final response = await client.get(uri).timeout(_requestTimeout);
    if (response.statusCode != 200) {
      throw RecipeTranslationException(
        'Translation service returned HTTP ${response.statusCode}',
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List || decoded.isEmpty || decoded[0] is! List) {
      throw const RecipeTranslationException('Unexpected translation response');
    }
    final buf = StringBuffer();
    for (final seg in decoded[0] as List) {
      if (seg is List && seg.isNotEmpty && seg[0] is String) {
        buf.write(seg[0] as String);
      }
    }
    return buf.toString();
  }

  // ════════════════════════════════════════════════════════════════
  //  CACHE HELPERS
  // ════════════════════════════════════════════════════════════════

  static String _cacheKey(String recipeId, String targetLang, String fp) =>
      '$recipeId::$targetLang::$fp';

  void _putMemory(String key, TranslatedRecipe value) {
    _memoryCache.remove(key);
    _memoryCache[key] = value;
    while (_memoryCache.length > _maxMemoryEntries) {
      _memoryCache.remove(_memoryCache.keys.first);
    }
  }

  Future<void> _saveToDisk(String key, TranslatedRecipe value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      final map = raw != null
          ? LinkedHashMap<String, dynamic>.from(jsonDecode(raw) as Map)
          : LinkedHashMap<String, dynamic>();
      map.remove(key);
      map[key] = {
        'src': value.sourceLang,
        'tgt': value.targetLang,
        'fp': value.fingerprint,
        't': value.title,
        'd': value.description,
        'n': value.notes,
        'ing': {
          for (final i in value.ingredients)
            i.id: [i.name, i.unit, i.notes],
        },
        'stp': {
          for (final s in value.steps)
            s.id: [s.instruction, s.notes],
        },
        'at': value.translatedAt.millisecondsSinceEpoch,
      };
      while (map.length > _maxDiskEntries) {
        map.remove(map.keys.first);
      }
      await prefs.setString(_prefsKey, jsonEncode(map));
    } catch (e) {
      debugPrint('[Translate] cache save failed: $e');
    }
  }

  Future<TranslatedRecipe?> _readFromDisk(
    String key,
    Recipe recipe,
    List<Ingredient> ingredients,
    List<Step> steps,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final entry = decoded[key];
      if (entry is! Map) return null;

      final ingMap = entry['ing'] is Map ? entry['ing'] as Map : const {};
      final stpMap = entry['stp'] is Map ? entry['stp'] as Map : const {};

      final translatedIngredients = <Ingredient>[
        for (final orig in ingredients)
          () {
            final row = ingMap[orig.id];
            if (row is List && row.length >= 3) {
              return orig.copyWith(
                name: row[0] is String ? row[0] as String : orig.name,
                unit: Value(row[1] as String?),
                notes: Value(row[2] as String?),
              );
            }
            return orig;
          }(),
      ];

      final translatedSteps = <Step>[
        for (final orig in steps)
          () {
            final row = stpMap[orig.id];
            if (row is List && row.length >= 2) {
              return orig.copyWith(
                instruction: row[0] is String ? row[0] as String : orig.instruction,
                notes: Value(row[1] as String?),
              );
            }
            return orig;
          }(),
      ];

      return TranslatedRecipe(
        recipeId: recipe.id,
        sourceLang: entry['src'] as String?,
        targetLang: entry['tgt'] as String? ?? '',
        fingerprint: entry['fp'] as String? ?? '',
        title: entry['t'] as String? ?? recipe.title,
        description: entry['d'] as String?,
        notes: entry['n'] as String?,
        ingredients: translatedIngredients,
        steps: translatedSteps,
        translatedAt: DateTime.fromMillisecondsSinceEpoch(
          (entry['at'] as num?)?.toInt() ?? 0,
        ),
      );
    } catch (e) {
      debugPrint('[Translate] cache read failed: $e');
      return null;
    }
  }
}
