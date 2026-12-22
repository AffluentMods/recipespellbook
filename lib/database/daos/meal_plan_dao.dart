import 'package:drift/drift.dart';
import '../database.dart';
import '../sync_journal.dart';
import '../tables/meal_plans.dart';
import '../tables/recipes.dart';

part 'meal_plan_dao.g.dart';

@DriftAccessor(tables: [MealPlans, Recipes])
class MealPlanDao extends DatabaseAccessor<AppDatabase> with _$MealPlanDaoMixin {
  MealPlanDao(super.db);

  Stream<List<MealPlanWithRecipe>> watchMealPlansWithRecipesForDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    // The next midnight by the calendar: a day is 23 or 25 hours long when
    // the clocks change, and adding 24 hours missed or doubled a meal.
    final endOfDay = DateTime(date.year, date.month, date.day + 1);

    final query = select(mealPlans).join([
      leftOuterJoin(recipes, recipes.id.equalsExp(mealPlans.recipeId)),
    ])
      ..where(mealPlans.deletedAt.isNull())
      ..where(mealPlans.date.isBiggerOrEqualValue(startOfDay))
      ..where(mealPlans.date.isSmallerThanValue(endOfDay))
      ..orderBy([OrderingTerm(expression: mealPlans.time)]);

    return query.map((row) => MealPlanWithRecipe(
      mealPlan: row.readTable(mealPlans),
      recipe: row.readTableOrNull(recipes),
    )).watch();
  }

  /// Range variant of [watchMealPlansWithRecipesForDate]: all meals (recipe
  /// left-joined) with `date` in [start, end) — [start] inclusive at midnight,
  /// [end] exclusive at midnight. Lets the month / week views load a whole span
  /// in a single stream instead of one watch per day.
  Stream<List<MealPlanWithRecipe>> watchMealPlansWithRecipesForRange(
      DateTime start, DateTime end) {
    final startOfRange = DateTime(start.year, start.month, start.day);
    final endOfRange = DateTime(end.year, end.month, end.day);

    final query = select(mealPlans).join([
      leftOuterJoin(recipes, recipes.id.equalsExp(mealPlans.recipeId)),
    ])
      ..where(mealPlans.deletedAt.isNull())
      ..where(mealPlans.date.isBiggerOrEqualValue(startOfRange))
      ..where(mealPlans.date.isSmallerThanValue(endOfRange))
      ..orderBy([OrderingTerm(expression: mealPlans.time)]);

    return query.map((row) => MealPlanWithRecipe(
      mealPlan: row.readTable(mealPlans),
      recipe: row.readTableOrNull(recipes),
    )).watch();
  }

  /// Meals with their recipes for [start, end): [start] inclusive at
  /// midnight, [end] exclusive at midnight. The one-shot form of
  /// [watchMealPlansWithRecipesForRange], for "add the week to the list".
  Future<List<MealPlanWithRecipe>> getMealPlansWithRecipesInRange(
      DateTime start, DateTime end) {
    final query = select(mealPlans).join([
      leftOuterJoin(recipes, recipes.id.equalsExp(mealPlans.recipeId)),
    ])
      ..where(mealPlans.deletedAt.isNull())
      ..where(mealPlans.date.isBiggerOrEqualValue(DateTime(start.year, start.month, start.day)))
      ..where(mealPlans.date.isSmallerThanValue(DateTime(end.year, end.month, end.day)))
      ..orderBy([OrderingTerm(expression: mealPlans.date)]);
    return query
        .map((row) => MealPlanWithRecipe(
              mealPlan: row.readTable(mealPlans),
              recipe: row.readTableOrNull(recipes),
            ))
        .get();
  }

  /// Adds a meal, or puts back one that was deleted (Undo).
  Future<void> insertMealPlan(MealPlansCompanion mealPlan) => transaction(() async {
        final at = await SyncJournal.putBack(attachedDatabase, SyncJournal.mealPlans, mealPlan.id.value,
            again: mealPlan.updatedAt.present);
        await into(mealPlans).insert(at == null ? mealPlan : mealPlan.copyWith(updatedAt: Value(at)));
      });

  /// Plans several meals at once.
  Future<void> insertMealPlans(Iterable<MealPlansCompanion> meals) =>
      batch((b) => b.insertAll(mealPlans, meals.toList()));

  /// Puts deleted meals back (Undo). Dated after their deletion and taken off
  /// the list of deletions, or the next sync would delete them again.
  Future<void> restoreMealPlans(Iterable<MealPlan> meals) => transaction(() async {
        for (final m in meals) {
          final at = await SyncJournal.putBack(attachedDatabase, SyncJournal.mealPlans, m.id, again: true);
          await into(mealPlans)
              .insertOnConflictUpdate(m.toCompanion(false).copyWith(updatedAt: Value(at ?? DateTime.now())));
        }
      });

  Future<void> deleteMealPlans(Iterable<String> ids) => transaction(() async {
        final all = ids.toList();
        await (delete(mealPlans)..where((t) => t.id.isIn(all))).go();
        await SyncJournal.recordDeletions(attachedDatabase, SyncJournal.mealPlans, all);
      });

  /// Whether [recipeId] is already planned as [mealType] on [date]'s day.
  Future<bool> isRecipePlanned({
    required String recipeId,
    required DateTime date,
    required String mealType,
  }) async {
    final day = DateTime(date.year, date.month, date.day);
    final next = DateTime(date.year, date.month, date.day + 1);
    final row = await (select(mealPlans)
          ..where((t) =>
              t.recipeId.equals(recipeId) &
              t.mealType.equals(mealType) &
              t.date.isBiggerOrEqualValue(day) &
              t.date.isSmallerThanValue(next) &
              t.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  /// For each of [recipeIds] that is planned on [from]'s day or later, the
  /// first day it is planned for (at midnight). Recipes with nothing planned
  /// from then on are left out.
  Future<Map<String, DateTime>> nextPlannedDays(
      Iterable<String> recipeIds, DateTime from) async {
    final ids = recipeIds.toSet();
    if (ids.isEmpty) return const {};
    final start = DateTime(from.year, from.month, from.day);
    final rows = await (select(mealPlans)
          ..where((t) =>
              t.recipeId.isIn(ids) &
              t.date.isBiggerOrEqualValue(start) &
              t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.date)]))
        .get();
    final firstDay = <String, DateTime>{};
    for (final r in rows) {
      final d = r.date;
      firstDay.putIfAbsent(r.recipeId!, () => DateTime(d.year, d.month, d.day));
    }
    return firstDay;
  }

  Future<void> deleteMealPlan(String id) async {
    await transaction(() async {
      await (delete(mealPlans)..where((t) => t.id.equals(id))).go();
      await SyncJournal.recordDeletion(attachedDatabase, SyncJournal.mealPlans, id);
    });
  }

  Future<void> deletePastMealPlans() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    await transaction(() async {
      final ids = await (selectOnly(mealPlans)
            ..addColumns([mealPlans.id])
            ..where(mealPlans.date.isSmallerThanValue(startOfDay)))
          .map((r) => r.read(mealPlans.id)!)
          .get();
      await (delete(mealPlans)..where((t) => t.date.isSmallerThanValue(startOfDay))).go();
      await SyncJournal.recordDeletions(attachedDatabase, SyncJournal.mealPlans, ids);
    });
  }

  Stream<List<MealPlan>> watchMealPlansForDate(String cookbookId, DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    // The next midnight by the calendar: a day is 23 or 25 hours long when
    // the clocks change, and adding 24 hours missed or doubled a meal.
    final endOfDay = DateTime(date.year, date.month, date.day + 1);

    return (select(mealPlans)
      ..where((t) => t.deletedAt.isNull())
      ..where((t) => t.date.isBiggerOrEqualValue(startOfDay))
      ..where((t) => t.date.isSmallerThanValue(endOfDay))
      ..orderBy([(t) => OrderingTerm(expression: t.time)]))
        .watch();
  }

  /// Get meal plans within a date range (inclusive)
  Future<List<MealPlan>> getMealPlansForDateRange(DateTime start, DateTime end) {
    final startNormalized = DateTime(start.year, start.month, start.day);
    final endNormalized = DateTime(end.year, end.month, end.day, 23, 59, 59);

    return (select(mealPlans)
      ..where((t) => t.deletedAt.isNull())
      ..where((t) => t.date.isBiggerOrEqualValue(startNormalized))
      ..where((t) => t.date.isSmallerOrEqualValue(endNormalized))
      ..orderBy([(t) => OrderingTerm(expression: t.date)]))
        .get();
  }

  Future<List<MealPlan>> getMealPlansInRange(String cookbookId, DateTime start, DateTime end) {
    return (select(mealPlans)
      ..where((t) => t.deletedAt.isNull())
      ..where((t) => t.date.isBiggerOrEqualValue(start))
      ..where((t) => t.date.isSmallerThanValue(end)))
        .get();
  }

  Future<void> updateMealPlanDate(String id, DateTime newDate) {
    return (update(mealPlans)..where((t) => t.id.equals(id)))
        .write(MealPlansCompanion(date: Value(newDate), updatedAt: Value(DateTime.now())));
  }

  Future<void> updateMealPlanNotes(String id, String? notes) {
    return (update(mealPlans)..where((t) => t.id.equals(id)))
        .write(MealPlansCompanion(notes: Value(notes), updatedAt: Value(DateTime.now())));
  }

  Future<void> updateMealPlanType(String id, String mealType) {
    return (update(mealPlans)..where((t) => t.id.equals(id)))
        .write(MealPlansCompanion(mealType: Value(mealType), updatedAt: Value(DateTime.now())));
  }

  /// Update the explicit clock time (null clears it, falling back to the
  /// meal-type's default slot on the timeline).
  Future<void> updateMealPlanTime(String id, DateTime? time) {
    return (update(mealPlans)..where((t) => t.id.equals(id)))
        .write(MealPlansCompanion(time: Value(time), updatedAt: Value(DateTime.now())));
  }

  /// Move a meal to a new day, carrying its clock time (hour/minute) over.
  Future<void> updateMealPlanSchedule(String id, DateTime date, DateTime? time) {
    return (update(mealPlans)..where((t) => t.id.equals(id)))
        .write(MealPlansCompanion(date: Value(date), time: Value(time), updatedAt: Value(DateTime.now())));
  }

  /// Swap the recipe a meal points at (used by "Replace meal").
  Future<void> updateMealPlanRecipe(String id, String recipeId) {
    return (update(mealPlans)..where((t) => t.id.equals(id)))
        .write(MealPlansCompanion(recipeId: Value(recipeId), updatedAt: Value(DateTime.now())));
  }

  /// Set (or clear, with null) the per-meal card colour override. Stores a
  /// palette key — see [MealPlans.cardColor].
  Future<void> updateMealPlanCardColor(String id, String? cardColor) {
    return (update(mealPlans)..where((t) => t.id.equals(id)))
        .write(MealPlansCompanion(cardColor: Value(cardColor), updatedAt: Value(DateTime.now())));
  }

  /// Set how many people a meal is for. Null = as many as the recipe serves.
  Future<void> updateMealPlanServings(String id, int? servings) {
    return (update(mealPlans)..where((t) => t.id.equals(id)))
        .write(MealPlansCompanion(servings: Value(servings), updatedAt: Value(DateTime.now())));
  }

  Stream<Map<DateTime, int>> watchMealCountsForDateRangeAlt(DateTime startDate, DateTime endDate) {
    // Watch all meal plans in the date range
    final query = select(mealPlans)
      ..where((mp) => mp.deletedAt.isNull())
      ..where((mp) => mp.date.isBiggerOrEqualValue(startDate))
      ..where((mp) => mp.date.isSmallerOrEqualValue(endDate));

    return query.watch().map((plans) {
      final Map<DateTime, int> result = {};
      for (final plan in plans) {
        final normalizedDate = DateTime(plan.date.year, plan.date.month, plan.date.day);
        result[normalizedDate] = (result[normalizedDate] ?? 0) + 1;
      }
      return result;
    });
  }
}

class MealPlanWithRecipe {
  final MealPlan mealPlan;
  final Recipe? recipe;

  MealPlanWithRecipe({required this.mealPlan, this.recipe});
}