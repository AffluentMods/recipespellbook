// Copying days and weeks, menus, weekly repeats, the calendar file and the
// nutrition of a plan.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/sync_journal.dart';
import 'package:recipespellbook/services/meal_plan_actions.dart';
import 'package:recipespellbook/services/meal_plan_calendar.dart';
import 'package:recipespellbook/services/meal_plan_nutrition.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late MealPlanActions actions;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    actions = MealPlanActions(db);
    for (final id in ['stew', 'soup']) {
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: id, cookbookId: 'c', title: id));
    }
  });
  tearDown(() => db.close());

  Future<void> plan(String id, DateTime day, {String? recipe, String? name, String type = 'Dinner', DateTime? time, int? servings}) =>
      db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
        id: id,
        date: day,
        recipeId: Value(recipe),
        customMeal: Value(name),
        mealType: Value(type),
        time: Value(time),
        servings: Value(servings),
      ));

  Future<List<String>> shown() async {
    final all = await (db.select(db.mealPlans)..orderBy([(m) => OrderingTerm(expression: m.date)])).get();
    return [for (final m in all) '${m.date.month}/${m.date.day} ${m.mealType} ${m.recipeId ?? m.customMeal}'];
  }

  test('a day is copied with its times and people, and undone', () async {
    await plan('a', DateTime(2026, 11, 2), recipe: 'stew', time: DateTime(2026, 11, 2, 19, 30), servings: 6);
    await plan('b', DateTime(2026, 11, 3), recipe: 'soup');
    final batch = await actions.copyDays(from: DateTime(2026, 11, 2, 15), to: DateTime(2026, 12, 25));
    expect(await shown(), ['11/2 Dinner stew', '11/3 Dinner soup', '12/25 Dinner stew']);
    final copy = await (db.select(db.mealPlans)..where((m) => m.id.equals(batch.ids.single))).getSingle();
    expect(copy.time, DateTime(2026, 12, 25, 19, 30));
    expect(copy.servings, 6);
    await batch.undo();
    expect(await shown(), ['11/2 Dinner stew', '11/3 Dinner soup']);
  });

  test('a week lands on the same weekdays, also across a clock change, and not twice', () async {
    // The clocks change in between, in the US as well as in Europe.
    await plan('mon', DateTime(2026, 10, 19), recipe: 'stew');
    await plan('sun', DateTime(2026, 10, 25), recipe: 'soup');
    await plan('next', DateTime(2026, 10, 26), recipe: 'soup');
    final first = await actions.copyDays(from: DateTime(2026, 10, 19), to: DateTime(2026, 11, 9), length: 7);
    expect(first.ids, hasLength(2));
    expect((await shown()).skip(3), ['11/9 Dinner stew', '11/15 Dinner soup']);
    final again = await actions.copyDays(from: DateTime(2026, 10, 19), to: DateTime(2026, 11, 9), length: 7);
    expect(again.ids, isEmpty);
    expect(again.alreadyThere, 2);
  });

  test('a meal repeats every week for as long as asked', () async {
    await plan('a', DateTime(2026, 11, 4), name: 'Pizza out', type: 'Lunch');
    final meal = await db.select(db.mealPlans).getSingle();
    final batch = await actions.repeatWeekly(meal, weeks: 3);
    expect(await shown(),
        ['11/4 Lunch Pizza out', '11/11 Lunch Pizza out', '11/18 Lunch Pizza out', '11/25 Lunch Pizza out']);
    await batch.undo();
    expect(await shown(), hasLength(1));
  });

  test('a week saved as a menu is planned again later, a deleted recipe by its name', () async {
    await plan('a', DateTime(2026, 11, 2), recipe: 'stew', time: DateTime(2026, 11, 2, 18, 15), servings: 2);
    await plan('b', DateTime(2026, 11, 8), recipe: 'soup', type: 'Lunch');
    await plan('c', DateTime(2026, 11, 9), recipe: 'soup');
    expect(await actions.saveWeekAsMenu(DateTime(2026, 11, 2), ' Busy week '), isNotNull);
    expect(await actions.saveWeekAsMenu(DateTime(2026, 3, 2), 'Empty'), isNull);
    await db.recipeDao.softDeleteRecipe('soup');

    final menu = (await actions.watchMenus().first).single;
    expect(menu.name, 'Busy week');
    expect(menu.meals, hasLength(2));
    final batch = await actions.applyMenu(menu, DateTime(2027, 1, 4));
    final planned = [
      for (final m in await db.select(db.mealPlans).get())
        if (batch.ids.contains(m.id)) m,
    ]..sort((a, b) => a.date.compareTo(b.date));
    expect(planned[0].recipeId, 'stew');
    expect(planned[0].time, DateTime(2027, 1, 4, 18, 15));
    expect(planned[0].servings, 2);
    expect(planned[1].recipeId, isNull);
    expect(planned[1].customMeal, 'soup');
    expect(planned[1].date, DateTime(2027, 1, 10));

    await actions.deleteMenu(menu.id);
    expect(await actions.watchMenus().first, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await actions.restoreMenu(menu);
    expect((await actions.watchMenus().first).single.meals, hasLength(2));
  });

  test('a meal put back is no longer on the list of deletions', () async {
    await plan('a', DateTime(2026, 11, 2), recipe: 'stew');
    final meal = await db.select(db.mealPlans).getSingle();
    await db.mealPlanDao.deleteMealPlan('a');
    expect(await SyncJournal.pendingDeletions(db), hasLength(1));
    await db.mealPlanDao.restoreMealPlans([meal]);
    expect(await SyncJournal.pendingDeletions(db), isEmpty);
    expect(await shown(), hasLength(1));
  });

  group('calendar file', () {
    MealEvent event({String title = 'Dinner: Stew', String details = '', DateTime? start, DateTime? updated}) => MealEvent(
          id: 'meal_1',
          title: title,
          details: details,
          start: start ?? DateTime(2026, 11, 2, 18),
          updatedAt: updated ?? DateTime.utc(2026, 11, 1),
        );
    String line(String ics, String name) =>
        ics.replaceAll('\r\n ', '').split('\r\n').firstWhere((l) => l.startsWith('$name:')).substring(name.length + 1);

    test('the same meal keeps its id, and a later change gets a higher number', () {
      final a = buildMealCalendar([event()], calendarName: 'Meals');
      final b = buildMealCalendar([event(updated: DateTime.utc(2026, 11, 3))], calendarName: 'Meals');
      expect(line(a, 'UID'), 'meal_1@recipespellbook.app');
      expect(line(b, 'UID'), line(a, 'UID'));
      expect(int.parse(line(b, 'SEQUENCE')), greaterThan(int.parse(line(a, 'SEQUENCE'))));
      expect(int.parse(line(b, 'SEQUENCE')), lessThan(1 << 31));
    });

    test('times are the exact moment in UTC, on both sides of a clock change', () {
      for (final start in [DateTime(2026, 7, 1, 18), DateTime(2026, 12, 1, 18)]) {
        final ics = buildMealCalendar([event(start: start)], calendarName: 'Meals');
        final t = line(ics, 'DTSTART');
        final read = DateTime.parse('${t.substring(0, 8)}T${t.substring(9)}');
        expect(read.isUtc, isTrue);
        expect(read.toLocal(), start);
        final end = line(ics, 'DTEND');
        expect(DateTime.parse('${end.substring(0, 8)}T${end.substring(9)}').difference(read), const Duration(hours: 1));
      }
    });

    test('text is escaped, and long lines are folded without cutting a letter', () {
      final ics = buildMealCalendar(
          [event(title: 'Stew; beef, carrots', details: 'One\nTwo \\ ${'\u00e9\u{1F372}' * 40}')],
          calendarName: 'Meals');
      expect(line(ics, 'SUMMARY'), r'Stew\; beef\, carrots');
      expect(line(ics, 'DESCRIPTION'), 'One\\nTwo \\\\ ${'\u00e9\u{1F372}' * 40}');
      for (final l in ics.split('\r\n')) {
        expect(utf8.encode(l).length, lessThanOrEqualTo(75));
      }
      expect(ics.startsWith('BEGIN:VCALENDAR\r\n'), isTrue);
      expect(ics.endsWith('END:VCALENDAR\r\n'), isTrue);
    });

    test('a meal without a time sits at its usual hour', () async {
      await plan('a', DateTime(2026, 11, 2), recipe: 'stew');
      final meal = await db.select(db.mealPlans).getSingle();
      expect(mealStart(meal, 18 * 60), DateTime(2026, 11, 2, 18));
    });
  });

  group('nutrition', () {
    Future<MealPlanWithRecipe> meal(String? servings, Map<String, Object?>? nutrition, {int? people}) async {
      await db.delete(db.mealPlans).go();
      await (db.update(db.recipes)..where((r) => r.id.equals('stew'))).write(RecipesCompanion(
          servings: Value(servings), nutritionJson: Value(nutrition == null ? null : jsonEncode(nutrition))));
      await plan('a', DateTime(2026, 11, 2), recipe: 'stew', servings: people);
      return (await db.mealPlanDao.getMealPlansWithRecipesInRange(DateTime(2026, 11, 2), DateTime(2026, 11, 3))).single;
    }

    test('one person gets a serving, however many are planned for', () async {
      const total = {'calories': 2000, 'protein': 80, 'carbohydrates': 100, 'fat': 40, 'calculatedServings': 4};
      expect(nutritionPerPerson(await meal('4', total))!.calories, 500);
      expect(nutritionPerPerson(await meal('4', total, people: 6))!.calories, closeTo(500, 0.001));
      // Entered by hand long ago: one serving, not the whole recipe.
      expect(nutritionPerPerson(await meal('4', {'calories': 300}, people: 2))!.calories, closeTo(300, 0.001));
    });

    test('a recipe that makes cookies is shared between the people planned', () async {
      final m = await meal('12 cookies', {'calories': 1200, 'calculatedServings': 12}, people: 4);
      expect(nutritionPerPerson(m)!.calories, closeTo(300, 0.001));
    });

    test('meals without nutrition are named, not counted as zero', () async {
      final with_ = await meal('2', {'calories': 800, 'protein': 20, 'calculatedServings': 2});
      final without = await meal('2', null);
      final sum = PlannedNutrition.of([with_, without]);
      expect(sum.calories, 400);
      expect(sum.protein, 10);
      expect(sum.meals, 2);
      expect(sum.counted, 1);
      expect(sum.missing.single, without);
    });
  });
}
