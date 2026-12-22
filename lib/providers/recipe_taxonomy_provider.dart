import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database.dart';
import 'database_provider.dart';

/// The user's own courses of a cookbook, as they change.
final customCoursesProvider = StreamProvider.autoDispose
    .family<List<CustomCourse>, String>((ref, cookbookId) => ref.watch(customTaxonomyDaoProvider).watchCustomCourses(cookbookId));

/// The user's own categories of a cookbook, as they change.
final customCategoriesProvider = StreamProvider.autoDispose
    .family<List<CustomCategory>, String>((ref, cookbookId) => ref.watch(customTaxonomyDaoProvider).watchCustomCategories(cookbookId));

/// Every custom course and category, for lists that cross cookbooks.
final allCustomTaxonomyProvider = StreamProvider.autoDispose<(List<CustomCourse>, List<CustomCategory>)>((ref) {
  final db = ref.watch(databaseProvider);
  return db.customSelect(
    'SELECT 1',
    readsFrom: {db.customCourses, db.customCategories},
  ).watch().asyncMap((_) async => (
        await db.select(db.customCourses).get(),
        await db.select(db.customCategories).get(),
      ));
});
