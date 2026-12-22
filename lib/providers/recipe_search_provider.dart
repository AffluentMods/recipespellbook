import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database.dart';
import '../models/recipe_filter.dart';
import '../models/user_doc_items.dart';
import '../services/recipe_search.dart';
import '../utils/recipe_taxonomy.dart';
import 'allergy_provider.dart';
import 'database_provider.dart';
import 'recipe_taxonomy_provider.dart';
import 'settings_provider.dart';

/// Tells whether a recipe is free of the user's allergies, or null while they
/// have set none: the "free of my allergies" filter is offered only when this
/// gives a check. Until the library has been read, no recipe counts as free.
final recipeAllergyCheckProvider = Provider<RecipeAllergyCheck?>((ref) {
  if (ref.watch(settingsProvider.select((s) => s.allergens.isEmpty))) return null;
  final clear = ref.watch(libraryAllergiesProvider).valueOrNull?.clear ?? const <String>{};
  return (recipe) => clear.contains(recipe.id);
});

/// Counts up with every change to what the search index is made from.
final _libraryChangesProvider = StreamProvider<int>((ref) {
  final db = ref.watch(databaseProvider);
  var n = 0;
  return db
      .tableUpdates(TableUpdateQuery.onAllTables([db.recipes, db.ingredients, db.recipeTags, db.tags]))
      .map((_) => ++n);
});

/// The folded text of the last read, so that opening a recipe (which stamps
/// it as viewed) does not fold the whole library again.
final _foldedProvider = Provider<Map<String, (List<Object?>, RecipeSearchDoc)>>((ref) {
  ref.watch(databaseProvider);
  return {};
});

/// Every recipe that is not in the trash, with the text it is found by.
/// Read only while something shows it, and read again after a change.
final recipeSearchIndexProvider = FutureProvider<List<RecipeSearchDoc>>((ref) async {
  ref.watch(_libraryChangesProvider);
  final db = ref.watch(databaseProvider);
  final folded = ref.watch(_foldedProvider);

  final recipes = await (db.select(db.recipes)..where((r) => r.deletedAt.isNull())).get();
  final names = <String, List<String>>{};
  final rows = await db.customSelect(
    'SELECT i.recipe_id AS rid, i.name AS iname FROM ingredients i '
    'INNER JOIN recipes r ON r.id = i.recipe_id '
    "WHERE r.deleted_at IS NULL AND (i.notes IS NULL OR i.notes <> '__header__') "
    'ORDER BY i.recipe_id, i.sort_order',
  ).get();
  for (final row in rows) {
    (names[row.data['rid'] as String] ??= []).add(row.data['iname'] as String? ?? '');
  }

  // A recipe tag is the tag of the same id, or the one whose id it ends with
  // after a ':' (a shared cookbook keeps its owner's ids, see TagsDao).
  final tags = {for (final t in await (db.select(db.tags)..where((t) => t.deletedAt.isNull())).get()) t.id: t};
  final tagged = <String, List<Tag>>{};
  for (final rt in await db.select(db.recipeTags).get()) {
    final tag = tags[rt.tagId] ?? tags[rt.tagId.substring(rt.tagId.lastIndexOf(':') + 1)];
    if (tag != null) (tagged[rt.recipeId] ??= []).add(tag);
  }

  final docs = <RecipeSearchDoc>[];
  for (final recipe in recipes) {
    final ingredients = names[recipe.id] ?? const <String>[];
    final own = tagged[recipe.id] ?? const <Tag>[];
    final key = <Object?>[
      recipe.title,
      recipe.description,
      recipe.notes,
      ...ingredients,
      null,
      for (final t in own) ...[t.id, t.name],
    ];
    final before = folded[recipe.id];
    final doc = before != null && _same(before.$1, key)
        ? before.$2.withRecipe(recipe)
        : RecipeSearchDoc(
            recipe: recipe,
            ingredientNames: ingredients,
            tagIds: {for (final t in own) t.id},
            tagNames: [for (final t in own) t.name],
          );
    folded[recipe.id] = (key, doc);
    docs.add(doc);
  }
  if (folded.length > docs.length) {
    final here = {for (final d in docs) d.recipe.id};
    folded.removeWhere((id, _) => !here.contains(id));
  }
  return docs;
});

bool _same(List<Object?> a, List<Object?> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// The course and category rule over every cookbook.
final recipeTaxonomyProvider = Provider.autoDispose<RecipeTaxonomy>((ref) {
  final (courses, categories) =
      ref.watch(allCustomTaxonomyProvider).valueOrNull ?? (const <CustomCourse>[], const <CustomCategory>[]);
  return RecipeTaxonomy(courses: courses, categories: categories);
});

/// A filter the user kept under a name.
typedef SavedRecipeFilter = ({String id, String name, RecipeFilter filter});

/// The filters the user kept, A to Z.
final savedFiltersProvider = StreamProvider.autoDispose<List<SavedRecipeFilter>>((ref) {
  return ref.watch(userDocsDaoProvider).watchItems(UserDocKeys.savedFilters).map((items) {
    final saved = [
      for (final i in items)
        if (i.data['name'] case final String name)
          (id: i.id, name: name, filter: RecipeFilter.fromJson(i.data['filter'])),
    ];
    return saved..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  });
});
