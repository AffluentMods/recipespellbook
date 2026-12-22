import '../data/course_category_data.dart' as taxonomy;
import '../database/database.dart';

/// Which course and categories a recipe counts under. The one rule behind
/// Browse, Home, the recipe lists and "Uncategorized", so that a number shown
/// is always the number of recipes behind it.
///
/// A stored value is the id or the English name of a built-in one, in any
/// case, or the id of one of the user's own. Anything else (one that was
/// deleted) counts as none.
class RecipeTaxonomy {
  final Set<String> _customCourses;
  final Set<String> _customCategories;

  RecipeTaxonomy({
    Iterable<CustomCourse> courses = const [],
    Iterable<CustomCategory> categories = const [],
  })  : _customCourses = {for (final c in courses) c.id},
        _customCategories = {for (final c in categories) c.id};

  static final Map<String, String> _courses = {
    for (final c in taxonomy.CourseData.courses) ...{c.id.toLowerCase(): c.id, c.name.toLowerCase(): c.id},
  };
  static final Map<String, String> _categories = {
    for (final c in taxonomy.CategoryData.categories) ...{c.id.toLowerCase(): c.id, c.name.toLowerCase(): c.id},
  };

  static String? _match(String stored, Map<String, String> builtIn, Set<String> custom) {
    final value = stored.trim();
    if (value.isEmpty) return null;
    final id = builtIn[value.toLowerCase()];
    if (id != null) return id;
    if (custom.contains(value)) return value;
    final lower = value.toLowerCase();
    return custom.where((c) => c.toLowerCase() == lower).firstOrNull;
  }

  /// The id of the course [recipe] is in, or null for none.
  String? courseOf(Recipe recipe) => _match(recipe.courseId ?? '', _courses, _customCourses);

  /// The ids of the categories [recipe] is in (several, comma separated).
  Set<String> categoriesOf(Recipe recipe) => {
        for (final part in (recipe.categoryId ?? '').split(',')) ?_match(part, _categories, _customCategories),
      };

  /// How many of [recipes] each course and each category holds, by id.
  ({Map<String, int> courses, Map<String, int> categories}) count(Iterable<Recipe> recipes) {
    final courses = <String, int>{};
    final categories = <String, int>{};
    for (final r in recipes) {
      if (courseOf(r) case final id?) courses[id] = (courses[id] ?? 0) + 1;
      for (final id in categoriesOf(r)) {
        categories[id] = (categories[id] ?? 0) + 1;
      }
    }
    return (courses: courses, categories: categories);
  }

  /// Whether [recipe] belongs in a list opened for [courseId] and
  /// [categoryId]; null asks nothing of that one.
  bool matches(Recipe recipe, {String? courseId, String? categoryId}) {
    if (courseId != null) {
      final want = _match(courseId, _courses, _customCourses) ?? courseId;
      if ((courseOf(recipe) ?? recipe.courseId) != want) return false;
    }
    if (categoryId != null) {
      final want = _match(categoryId, _categories, _customCategories);
      if (want == null) {
        // One that was deleted since the list was opened.
        return (recipe.categoryId ?? '').split(',').contains(categoryId);
      }
      if (!categoriesOf(recipe).contains(want)) return false;
    }
    return true;
  }
}
