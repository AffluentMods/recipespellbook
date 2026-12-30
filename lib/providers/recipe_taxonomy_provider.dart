import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database.dart';
import 'database_provider.dart';

/// The user's own courses of a cookbook, as they change.
final customCoursesProvider = StreamProvider.autoDispose
    .family<List<CustomCourse>, String>((ref, cookbookId) => ref.watch(customTaxonomyDaoProvider).watchCustomCourses(cookbookId));

/// The user's own categories of a cookbook, as they change.
final customCategoriesProvider = StreamProvider.autoDispose
    .family<List<CustomCategory>, String>((ref, cookbookId) => ref.watch(customTaxonomyDaoProvider).watchCustomCategories(cookbookId));

/// Every custom course and category, for lists that cross cookbooks. Not those
/// of a cookbook in the trash, unless it holds a recipe that is not in there
/// (CookbookDao.emptyCookbookTrash): that one still shows in such lists.
final allCustomTaxonomyProvider = StreamProvider.autoDispose<(List<CustomCourse>, List<CustomCategory>)>((ref) {
  final db = ref.watch(databaseProvider);
  return db.customSelect(
    'SELECT c.id AS id FROM cookbooks c WHERE c.deleted_at IS NOT NULL '
    'AND NOT EXISTS (SELECT 1 FROM recipes r WHERE r.cookbook_id = c.id AND r.deleted_at IS NULL)',
    readsFrom: {db.customCourses, db.customCategories, db.cookbooks, db.recipes},
  ).watch().asyncMap((rows) async {
    final trashed = [for (final row in rows) row.read<String>('id')];
    return (
      await (db.select(db.customCourses)..where((t) => t.cookbookId.isNotIn(trashed))).get(),
      await (db.select(db.customCategories)..where((t) => t.cookbookId.isNotIn(trashed))).get(),
    );
  });
});
