import '../database/database.dart';
import '../services/recipe_search.dart';
import '../utils/recipe_taxonomy.dart';

/// Whether [recipe] was read to the last line and holds nothing the user is
/// allergic to. One that could not be read is not free of anything.
typedef RecipeAllergyCheck = bool Function(Recipe recipe);

/// What a recipe list is narrowed to. Everything set has to hold at once.
class RecipeFilter {
  /// Ingredients a recipe must have, all of them.
  final List<String> withIngredients;

  /// Ingredients it must not have, none of them.
  final List<String> withoutIngredients;

  /// Preparation and cooking together. A recipe without a time is left out.
  final int? maxMinutes;

  /// Tags it must carry, all of them.
  final Set<String> tagIds;

  /// Any of these courses, and any of these categories.
  final Set<String> courseIds;
  final Set<String> categoryIds;

  /// At least this many stars.
  final int? minRating;
  final bool favoritesOnly;
  final bool allergyFree;

  const RecipeFilter({
    this.withIngredients = const [],
    this.withoutIngredients = const [],
    this.maxMinutes,
    this.tagIds = const {},
    this.courseIds = const {},
    this.categoryIds = const {},
    this.minRating,
    this.favoritesOnly = false,
    this.allergyFree = false,
  });

  static const none = RecipeFilter();

  /// How many things are set, for the badge on the filter button.
  int get count =>
      withIngredients.length +
      withoutIngredients.length +
      tagIds.length +
      courseIds.length +
      categoryIds.length +
      (maxMinutes == null ? 0 : 1) +
      (minRating == null ? 0 : 1) +
      (favoritesOnly ? 1 : 0) +
      (allergyFree ? 1 : 0);

  bool get isEmpty => count == 0;

  RecipeFilter copyWith({
    List<String>? withIngredients,
    List<String>? withoutIngredients,
    int? Function()? maxMinutes,
    Set<String>? tagIds,
    Set<String>? courseIds,
    Set<String>? categoryIds,
    int? Function()? minRating,
    bool? favoritesOnly,
    bool? allergyFree,
  }) =>
      RecipeFilter(
        withIngredients: withIngredients ?? this.withIngredients,
        withoutIngredients: withoutIngredients ?? this.withoutIngredients,
        maxMinutes: maxMinutes == null ? this.maxMinutes : maxMinutes(),
        tagIds: tagIds ?? this.tagIds,
        courseIds: courseIds ?? this.courseIds,
        categoryIds: categoryIds ?? this.categoryIds,
        minRating: minRating == null ? this.minRating : minRating(),
        favoritesOnly: favoritesOnly ?? this.favoritesOnly,
        allergyFree: allergyFree ?? this.allergyFree,
      );

  /// Whether every word of [term] is in one ingredient of [doc].
  static bool _has(RecipeSearchDoc doc, String term) {
    final words = foldForSearch(term).split(' ').where((w) => w.isNotEmpty).toList();
    return words.isNotEmpty && doc.ingredients.any((line) => words.every(line.contains));
  }

  /// [allergies] is null while the user has set none: the allergy switch then
  /// filters nothing, and is not offered.
  bool matches(RecipeSearchDoc doc, RecipeTaxonomy taxonomy, {RecipeAllergyCheck? allergies}) {
    final r = doc.recipe;
    if (favoritesOnly && !r.isFavorite) return false;
    if (minRating case final stars? when (r.rating ?? 0) < stars) return false;
    if (maxMinutes case final max?) {
      final minutes = recipeMinutes(r);
      if (minutes == null || minutes > max) return false;
    }
    if (!doc.tagIds.containsAll(tagIds)) return false;
    if (courseIds.isNotEmpty && !courseIds.contains(taxonomy.courseOf(r))) return false;
    if (categoryIds.isNotEmpty && !taxonomy.categoriesOf(r).any(categoryIds.contains)) return false;
    if (!withIngredients.every((t) => _has(doc, t))) return false;
    if (withoutIngredients.any((t) => _has(doc, t))) return false;
    if (allergyFree && allergies != null && !allergies(r)) return false;
    return true;
  }

  Map<String, dynamic> toJson() => {
        if (withIngredients.isNotEmpty) 'with': withIngredients,
        if (withoutIngredients.isNotEmpty) 'without': withoutIngredients,
        'maxMinutes': ?maxMinutes,
        if (tagIds.isNotEmpty) 'tags': tagIds.toList()..sort(),
        if (courseIds.isNotEmpty) 'courses': courseIds.toList()..sort(),
        if (categoryIds.isNotEmpty) 'categories': categoryIds.toList()..sort(),
        'minRating': ?minRating,
        if (favoritesOnly) 'favorites': true,
        if (allergyFree) 'allergyFree': true,
      };

  /// Reads what [toJson] wrote. Anything unreadable counts as not set.
  factory RecipeFilter.fromJson(Object? json) {
    if (json is! Map) return none;
    List<String> strings(String key) => switch (json[key]) {
          final List list => [for (final v in list) if (v is String && v.isNotEmpty) v],
          _ => const [],
        };
    int? number(String key) => switch (json[key]) {
          final num n when n > 0 => n.toInt(),
          _ => null,
        };
    return RecipeFilter(
      withIngredients: strings('with'),
      withoutIngredients: strings('without'),
      maxMinutes: number('maxMinutes'),
      tagIds: strings('tags').toSet(),
      courseIds: strings('courses').toSet(),
      categoryIds: strings('categories').toSet(),
      minRating: number('minRating'),
      favoritesOnly: json['favorites'] == true,
      allergyFree: json['allergyFree'] == true,
    );
  }
}

/// Preparation and cooking together, or null when the recipe gives neither.
int? recipeMinutes(Recipe r) {
  final minutes = (r.prepTimeMinutes ?? 0) + (r.cookTimeMinutes ?? 0);
  return minutes > 0 ? minutes : null;
}

/// Quickest first; recipes that give no time come last, not first.
int compareByTime(Recipe a, Recipe b) {
  final x = recipeMinutes(a);
  final y = recipeMinutes(b);
  if (x == null || y == null) return x == y ? 0 : (x == null ? 1 : -1);
  return x.compareTo(y);
}
