// The planner's "More options": copy a day or a week, menus, nutrition and
// the calendar file, each with Undo; repeating a meal; editing a meal in the
// desktop week; the day that rolls over; translated meal types; the picker's
// search.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/l10n/app_localizations_de.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/today_provider.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/planner/planner_calendar_sheet.dart';
import 'package:recipespellbook/ui/screens/planner/planner_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester, {int rounds = 5}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Monday 16 November 2026.
final _monday = DateTime(2026, 11, 16);

class _Planner {
  final AppDatabase db;
  final ProviderContainer container;
  DateTime now = DateTime(2026, 11, 16, 9);
  _Planner(this.db, this.container);
}

Future<_Planner> _open(WidgetTester tester, {Size size = const Size(400, 900), Locale? locale}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'plannerViewMode': 'week'});
  final db = (await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'c', name: 'Cookbook'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: 'stew',
          cookbookId: 'c',
          title: 'Bean Stew',
          servings: const Value('4'),
          nutritionJson: const Value('{"calories":500,"protein":20,"carbohydrates":60,"fat":10}'),
        ));
    await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'wrap', cookbookId: 'c', title: 'Tortilla Wrap'));
    await db.into(db.ingredients).insert(
        IngredientsCompanion.insert(id: 'i', recipeId: 'wrap', sortOrder: 0, name: 'chicken'));
    Future<void> meal(String id, DateTime day, String type, {String? recipe, String? name}) =>
        db.into(db.mealPlans).insert(MealPlansCompanion.insert(
              id: id,
              date: day,
              mealType: Value(type),
              recipeId: Value(recipe),
              customMeal: Value(name),
            ));
    await meal('m1', _monday, 'Dinner', recipe: 'stew');
    await meal('m2', _monday, 'Lunch', name: 'Leftovers');
    await meal('m3', DateTime(2026, 11, 18), 'Dinner', recipe: 'stew');
    return db;
  }))!;
  late _Planner planner;
  final container = ProviderContainer(overrides: [
    databaseProvider.overrideWithValue(db),
    clockProvider.overrideWithValue(() => planner.now),
  ]);
  planner = _Planner(db, container);
  addTearDown(container.dispose);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const PlannerScreen()),
    GoRoute(path: '/recipe/:id', builder: (_, s) => Text('recipe ${s.pathParameters['id']}')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      routerConfig: router,
      locale: locale,
      theme: AppTheme.lightTheme(AppColorTheme.values.first),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  ));
  await _settle(tester);
  return planner;
}

Future<void> _close(WidgetTester tester, _Planner planner) async {
  await tester.pump(const Duration(seconds: 7));
  await _settle(tester);
  await tester.pumpWidget(const SizedBox());
  await _settle(tester);
  await tester.runAsync(() => planner.db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
}

Future<void> _more(WidgetTester tester, String action) async {
  await tester.tap(find.byTooltip('More options'));
  await _settle(tester, rounds: 3);
  await tester.ensureVisible(find.text(action));
  await tester.pump();
  await tester.tap(find.text(action));
  await _settle(tester, rounds: 3);
}

Future<List<String>> _days(WidgetTester tester, _Planner planner) async {
  final all = (await tester.runAsync(() => planner.db.select(planner.db.mealPlans).get()))!;
  return [for (final m in all) '${m.date.month}/${m.date.day} ${m.mealType}']..sort();
}

const _start = ['11/16 Dinner', '11/16 Lunch', '11/18 Dinner'];

void main() {
  testWidgets('copies a day to another date, and Undo takes it all back', (tester) async {
    final planner = await _open(tester);
    await _more(tester, 'Copy this day');
    expect(find.text('Copy to'), findsOneWidget);
    await tester.tap(find.text('20').last);
    await tester.tap(find.text('OK'));
    await _settle(tester);
    expect(find.text('2 meals added'), findsOneWidget);
    expect(await _days(tester, planner), [..._start, '11/20 Dinner', '11/20 Lunch']);
    expect(planner.container.read(selectedPlannerDateProvider), DateTime(2026, 11, 20));
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    expect(await _days(tester, planner), _start);
    await _close(tester, planner);
  });

  testWidgets('copies a week to the week of the chosen day', (tester) async {
    final planner = await _open(tester);
    await _more(tester, 'Copy this week');
    // A Thursday: the copy still starts on that week's Monday.
    await tester.tap(find.text('26'));
    await tester.tap(find.text('OK'));
    await _settle(tester);
    expect(await _days(tester, planner), [..._start, '11/23 Dinner', '11/23 Lunch', '11/25 Dinner']);
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    expect(await _days(tester, planner), _start);
    await _close(tester, planner);
  });

  testWidgets('saves a week as a menu, plans it again, and a deleted menu can come back', (tester) async {
    final planner = await _open(tester);
    await _more(tester, 'Save this week as a menu');
    await tester.enterText(find.byType(TextField), 'Winter week');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await _settle(tester);
    expect(find.text('"Winter week" saved to your menus'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await _settle(tester);

    await _more(tester, 'My menus');
    expect(find.text('3 meals'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete'));
    await _settle(tester);
    expect(find.text('Winter week'), findsNothing);
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    await tester.tap(find.text('Winter week'));
    await _settle(tester);
    await tester.tap(find.text('30'));
    await tester.tap(find.text('OK'));
    await _settle(tester);
    expect(await _days(tester, planner), [..._start, '11/30 Dinner', '11/30 Lunch', '12/2 Dinner']);
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    expect(await _days(tester, planner), _start);
    await _close(tester, planner);
  });

  testWidgets('nutrition for one person, by day and by week, says what is not counted', (tester) async {
    final planner = await _open(tester, size: const Size(320, 900));
    await _more(tester, 'Nutrition');
    // The week first: two stews, and lunch that nobody knows anything about.
    expect(find.text('1000 kcal'), findsOneWidget);
    expect(find.text('1 of 3 meals has no nutrition and is not counted'), findsOneWidget);
    expect(find.text('Wednesday'), findsOneWidget);
    await tester.tap(find.text('Mon, Nov 16'));
    await _settle(tester);
    expect(find.text('500 kcal'), findsNWidgets(2));
    expect(find.text('20 g'), findsOneWidget);
    expect(find.text('Leftovers'), findsWidgets);
    expect(find.text('No nutrition data'), findsOneWidget);
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.text('For one person'))).pop();
    await _settle(tester);
    await _close(tester, planner);
  });

  testWidgets('repeats a meal every week for the chosen number of weeks', (tester) async {
    final planner = await _open(tester);
    await tester.tap(find.text('Leftovers'));
    await _settle(tester);
    await tester.tap(find.text('Repeat every week'));
    await _settle(tester);
    expect(find.text('4 weeks'), findsOneWidget);
    await tester.tap(find.byTooltip('3 weeks'));
    await tester.pump();
    await tester.tap(find.byTooltip('2 weeks'));
    await tester.pump();
    await tester.tap(find.text('Add'));
    await _settle(tester);
    expect(await _days(tester, planner), [..._start, '11/23 Lunch', '11/30 Lunch']);
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    expect(await _days(tester, planner), _start);
    await _close(tester, planner);
  });

  testWidgets('the desktop week can edit a meal, and removing it can be undone', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final planner = await _open(tester, size: const Size(1000, 800));
    final pencils = find.byIcon(Icons.edit_outlined);
    final count = pencils.evaluate().length;
    final named = find.text('Leftovers').evaluate().length;
    await tester.tap(pencils.first);
    await _settle(tester);
    final sheet = find.text('Change meal type').evaluate().length;
    await tester.ensureVisible(find.text('Remove meal'));
    await tester.pump();
    await tester.tap(find.text('Remove meal'));
    await _settle(tester);
    final removed = await _days(tester, planner);
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    final back = await _days(tester, planner);
    final error = tester.takeException();
    await _close(tester, planner);
    debugDefaultTargetPlatformOverride = null;

    expect(error, isNull);
    expect(count, 3);
    expect(named, 1);
    expect(sheet, 1);
    expect(removed, hasLength(2));
    expect(back, _start);
  });

  testWidgets('an open planner moves on to the new day at midnight', (tester) async {
    final planner = await _open(tester);
    expect(find.text('Monday, November 16'), findsOneWidget);
    planner.now = DateTime(2026, 11, 17, 0, 1);
    planner.container.read(todayProvider.notifier).refresh();
    await _settle(tester);
    expect(find.text('Tuesday, November 17'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    await _close(tester, planner);
  });

  testWidgets('the picker finds a recipe by an ingredient, and the note names the meal in the app language',
      (tester) async {
    final planner = await _open(tester, locale: const Locale('de'));
    await tester.tap(find.byIcon(Icons.add_rounded).last);
    await _settle(tester);
    await tester.enterText(find.byType(TextField), 'CHICKEN');
    await _settle(tester);
    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('Bean Stew')), findsNothing);
    await tester.tap(find.text('Tortilla Wrap'));
    await _settle(tester);
    final note = AppLocalizationsDe().plannerMealAdded('Tortilla Wrap', AppLocalizationsDe().mealTypeDinner);
    expect(note, isNot(contains('Dinner')));
    expect(find.text(note), findsOneWidget);
    await _close(tester, planner);
  });

  testWidgets('the calendar file has every meal at its time, in the app language', (tester) async {
    final planner = await _open(tester);
    final meals = (await tester.runAsync(
        () => planner.db.mealPlanDao.getMealPlansWithRecipesInRange(_monday, DateTime(2026, 11, 23))))!;
    final file = plannerCalendarFile(AppLocalizationsDe(), meals);
    expect('BEGIN:VEVENT'.allMatches(file), hasLength(3));
    expect(file, contains('UID:m1@recipespellbook.app'));
    expect(file, contains('SUMMARY:Abendessen: Bean Stew'));
    final six = DateTime(2026, 11, 16, 18).toUtc();
    expect(file, contains('DTSTART:202611${'${six.day}'.padLeft(2, '0')}T${'${six.hour}'.padLeft(2, '0')}0000Z'));

    // The sheet offers the day, the week and other dates.
    await _more(tester, 'Send to calendar');
    expect(find.text('This day'), findsOneWidget);
    expect(find.text('Nov 16 to Nov 22'), findsOneWidget);
    expect(find.text('Choose dates'), findsOneWidget);
    await _close(tester, planner);
  });
}
