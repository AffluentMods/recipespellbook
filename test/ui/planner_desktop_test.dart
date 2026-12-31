// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/l10n/app_localizations_en.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/today_provider.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/planner/planner_screen.dart';
import 'package:recipespellbook/ui/screens/shopping/shopping_list_generator_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fixed Monday so week columns are deterministic: Mon Nov 16 .. Sun Nov 22, 2026.
final _monday = DateTime(2026, 11, 16);

Future<void> _settle(WidgetTester tester, {int rounds = 5}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _drainSnackbars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 7));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(milliseconds: 500));
}

class _Harness {
  final AppDatabase db;
  final ProviderContainer container;
  final GoRouter router;
  final List<String> openedRoutes;

  _Harness(this.db, this.container, this.router, this.openedRoutes);
}

Future<_Harness> _open(
  WidgetTester tester, {
  Size size = const Size(1280, 900),
  Locale? locale,
  DateTime? day,
  Map<String, Object> prefs = const {},
  Future<void> Function(AppDatabase db)? seed,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(() => debugPlannerPrintHook = null);

  SharedPreferences.setMockInitialValues(prefs);

  final db = (await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.cookbooks).insert(
          CookbooksCompanion.insert(id: 'cb1', name: 'Kitchen'),
        );
    await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: 'pasta_home',
          cookbookId: 'cb1',
          title: 'Weeknight Bolognese',
          isFavorite: const drift.Value(true),
          prepTimeMinutes: const drift.Value(10),
          cookTimeMinutes: const drift.Value(25),
        ));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: 'pasta_chef',
          cookbookId: 'cb1',
          title: 'Slow Ragu Bolognese',
          prepTimeMinutes: const drift.Value(30),
          cookTimeMinutes: const drift.Value(180),
        ));
    await db.recipeDao.pairRecipes('pasta_home', 'pasta_chef');
    await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: 'oats',
          cookbookId: 'cb1',
          title: 'Apple Cinnamon Oats',
          prepTimeMinutes: const drift.Value(5),
          cookTimeMinutes: const drift.Value(10),
        ));
    await db.into(db.ingredients).insert(IngredientsCompanion.insert(
          id: 'ing_b1',
          recipeId: 'pasta_home',
          sortOrder: 0,
          name: 'ground beef',
          amount: const drift.Value('500'),
          unit: const drift.Value('g'),
        ));
    await db.into(db.ingredients).insert(IngredientsCompanion.insert(
          id: 'ing_o1',
          recipeId: 'oats',
          sortOrder: 0,
          name: 'rolled oats',
          amount: const drift.Value('1'),
          unit: const drift.Value('cup'),
        ));
    if (seed != null) {
      await seed(db);
    }
    return db;
  }))!;

  final anchorDay = day ?? _monday;
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(
        () => DateTime(anchorDay.year, anchorDay.month, anchorDay.day, 10),
      ),
      selectedPlannerDateProvider.overrideWith((ref) => anchorDay),
    ],
  );
  addTearDown(container.dispose);

  final opened = <String>[];
  final router = GoRouter(
    initialLocation: '/planner',
    routes: [
      GoRoute(
        path: '/planner',
        builder: (context, state) => const PlannerScreen(),
      ),
      GoRoute(
        path: '/recipe/:id',
        builder: (context, state) {
          final loc = state.uri.toString();
          opened.add(loc);
          return Scaffold(body: Text('Opened:$loc'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: locale,
        theme: AppTheme.lightTheme(AppColorTheme.values.first),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await _settle(tester, rounds: 6);
  return _Harness(db, container, router, opened);
}

Future<void> _close(
  WidgetTester tester,
  _Harness h, {
  bool drainSnackbars = false,
}) async {
  if (drainSnackbars) {
    await _drainSnackbars(tester);
  }
  await tester.pumpWidget(const SizedBox());
  await _settle(tester, rounds: 3);
  await tester.runAsync(
    () => h.db.close().timeout(const Duration(seconds: 2), onTimeout: () {}),
  );
}

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('defaults to By meal, switches to By time and Month, and filters shelf with favorites first and version labels',
      (tester) async {
    final h = await _open(
      tester,
      size: const Size(1280, 900),
      seed: (db) async {
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'm_dinner',
          date: _monday,
          mealType: const drift.Value('Dinner'),
          recipeId: const drift.Value('pasta_home'),
          time: drift.Value(DateTime(2026, 11, 16, 18, 0)),
        ));
      },
    );

    // Default first view is By meal with week date range and Breakfast/Lunch/Dinner cells.
    expect(find.byKey(const ValueKey('planner-view-byMeal')), findsOneWidget);
    expect(find.text('By meal'), findsOneWidget);
    expect(find.text('By time'), findsOneWidget);
    expect(find.text('Month'), findsOneWidget);
    expect(find.text('Nov 16 to Nov 22'), findsOneWidget);
    expect(find.byKey(const ValueKey('meal-cell-2026-11-16-Breakfast')), findsOneWidget);
    expect(find.byKey(const ValueKey('meal-cell-2026-11-16-Dinner')), findsOneWidget);
    expect(find.byKey(const ValueKey('meal-card-m_dinner')), findsOneWidget);

    // Shelf shows favorite first (Weeknight Bolognese above Apple Cinnamon Oats)
    // and shows version labels for paired recipes.
    final favY = tester.getTopLeft(find.byKey(const ValueKey('shelf-recipe-pasta_home'))).dy;
    final oatsY = tester.getTopLeft(find.byKey(const ValueKey('shelf-recipe-oats'))).dy;
    expect(favY, lessThan(oatsY));
    expect(find.textContaining('At home', findRichText: true), findsWidgets);
    expect(find.textContaining('Chef', findRichText: true), findsWidgets);

    // Filter shelf live.
    await tester.enterText(find.byKey(const ValueKey('planner-shelf-search')), 'Oats');
    await _settle(tester, rounds: 3);
    expect(find.byKey(const ValueKey('shelf-recipe-oats')), findsOneWidget);
    expect(find.byKey(const ValueKey('shelf-recipe-pasta_home')), findsNothing);

    // Switch to By time.
    await tester.tap(find.byKey(const ValueKey('planner-view-byTime')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('time-col-2026-11-16')), findsOneWidget);
    expect(find.byKey(const ValueKey('time-block-m_dinner')), findsOneWidget);

    // Switch to Month.
    await tester.tap(find.byKey(const ValueKey('planner-view-month')));
    await _settle(tester);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.textContaining('Weeknight Bolognese'), findsWidgets);

    expect(tester.takeException(), isNull);
    await _close(tester, h);
  });

  testWidgets('drag recipe from shelf to day/meal schedules it and Undo removes it',
      (tester) async {
    final h = await _open(tester, size: const Size(1280, 900));

    final shelfItem = find.byKey(const ValueKey('shelf-recipe-oats'));
    final tuesdayBreakfast =
        find.byKey(const ValueKey('meal-cell-2026-11-17-Breakfast'));

    final start = tester.getCenter(shelfItem);
    final end = tester.getCenter(tuesdayBreakfast);
    final gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(end);
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await _settle(tester);

    final plans = await tester.runAsync(() => h.db.select(h.db.mealPlans).get());
    expect(plans, hasLength(1));
    expect(plans!.single.recipeId, 'oats');
    expect(plans.single.mealType, 'Breakfast');
    expect(
      DateTime(plans.single.date.year, plans.single.date.month, plans.single.date.day),
      DateTime(2026, 11, 17),
    );
    expect(find.textContaining('1 meal this week'), findsOneWidget);

    // Undo removes the dropped meal.
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    final afterUndo = await tester.runAsync(() => h.db.select(h.db.mealPlans).get());
    expect(afterUndo, isEmpty);

    await _close(tester, h, drainSnackbars: true);
  });

  testWidgets('drag existing meal card to another day and meal type moves it with Undo',
      (tester) async {
    final h = await _open(
      tester,
      size: const Size(1280, 900),
      seed: (db) async {
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'm1',
          date: _monday,
          mealType: const drift.Value('Lunch'),
          recipeId: const drift.Value('pasta_home'),
        ));
      },
    );

    final card = find.byKey(const ValueKey('meal-card-m1'));
    final wedDinner = find.byKey(const ValueKey('meal-cell-2026-11-18-Dinner'));

    final gesture = await tester.startGesture(tester.getCenter(card));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(tester.getCenter(wedDinner));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await _settle(tester);

    var moved = await tester.runAsync(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('m1'))).getSingle(),
    );
    expect(
      DateTime(moved!.date.year, moved.date.month, moved.date.day),
      DateTime(2026, 11, 18),
    );
    expect(moved.mealType, 'Dinner');

    // Undo moves it back to Monday Lunch.
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    moved = await tester.runAsync(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('m1'))).getSingle(),
    );
    expect(
      DateTime(moved!.date.year, moved.date.month, moved.date.day),
      _monday,
    );
    expect(moved.mealType, 'Lunch');

    await _close(tester, h, drainSnackbars: true);
  });

  testWidgets('right-click context menu moves meal slot and removes meal with Undo',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final h = await _open(
      tester,
      size: const Size(1280, 900),
      seed: (db) async {
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'm1',
          date: _monday,
          mealType: const drift.Value('Lunch'),
          recipeId: const drift.Value('pasta_home'),
        ));
      },
    );

    // Right-click a shelf recipe row shows non-drag schedule / open options.
    await tester.tapAt(
      tester.getCenter(find.byKey(const ValueKey('shelf-recipe-oats'))),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await _settle(tester);
    expect(find.text('Add to a day'), findsOneWidget);
    expect(find.text('Open recipe'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await _settle(tester);

    // Right-click the meal card and move it to Dinner.
    await tester.tapAt(
      tester.getCenter(find.byKey(const ValueKey('meal-card-m1'))),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await _settle(tester);
    expect(find.text('Open recipe'), findsOneWidget);
    expect(find.text('Change servings'), findsOneWidget);
    expect(find.text('Move to Dinner'), findsOneWidget);
    await tester.tap(find.text('Move to Dinner'));
    await _settle(tester);

    var meal = await tester.runAsync<MealPlan?>(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('m1'))).getSingleOrNull(),
    );
    expect(meal!.mealType, 'Dinner');
    await _drainSnackbars(tester);

    // Right-click again and Remove meal -> Undo brings it back.
    await tester.tapAt(
      tester.getCenter(find.byKey(const ValueKey('meal-card-m1'))),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await _settle(tester);
    await tester.tap(find.text('Remove meal'));
    await _settle(tester);

    meal = await tester.runAsync<MealPlan?>(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('m1'))).getSingleOrNull(),
    );
    expect(meal, isNull);

    await tester.tap(find.text('Undo'));
    await _settle(tester);
    meal = await tester.runAsync<MealPlan?>(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('m1'))).getSingleOrNull(),
    );
    expect(meal, isNotNull);

    await _close(tester, h, drainSnackbars: true);
  });

  testWidgets('footer Print and Add week to shopping list buttons work',
      (tester) async {
    final h = await _open(
      tester,
      size: const Size(1280, 900),
      seed: (db) async {
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'm1',
          date: _monday,
          mealType: const drift.Value('Dinner'),
          recipeId: const drift.Value('pasta_home'),
        ));
      },
    );

    DateTime? printedWeek;
    int printedCount = 0;
    debugPlannerPrintHook = (weekStart, meals) async {
      printedWeek = weekStart;
      printedCount = meals.length;
    };

    await tester.tap(find.byKey(const ValueKey('planner-print-button')));
    await _settle(tester, rounds: 3);
    expect(printedWeek, _monday);
    expect(printedCount, 1);

    // Also verify buildPlannerWeekPdf produces valid PDF bytes.
    final pdfBytes = await tester.runAsync(() async {
      final meals = await h.db.mealPlanDao
          .getMealPlansWithRecipesInRange(_monday, DateTime(2026, 11, 23));
      final doc = await buildPlannerWeekPdf(
        weekStart: _monday,
        meals: meals,
        l10n: AppLocalizationsEn(),
        locale: 'en',
      );
      return doc.save();
    });
    expect(pdfBytes, isNotNull);
    expect(pdfBytes!.length, greaterThan(500));

    // Add week to shopping list launches ShoppingListGeneratorScreen with Weeknight Bolognese.
    await tester.tap(find.byKey(const ValueKey('planner-add-week-shopping')));
    await _settle(tester);
    expect(find.byType(ShoppingListGeneratorScreen), findsOneWidget);
    expect(find.textContaining('ground beef'), findsWidgets);

    await _close(tester, h);
  });

  testWidgets('German locale renders cleanly without overflow at 1024px, 1280px, and 1920px',
      (tester) async {
    for (final (width, expectedShelfWidth) in [
      (1024.0, 200.0),
      (1280.0, 232.0),
      (1920.0, 340.0),
    ]) {
      final h = await _open(
        tester,
        size: Size(width, 900),
        locale: const Locale('de'),
        seed: (db) async {
          await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
            id: 'm_de',
            date: _monday,
            mealType: const drift.Value('Breakfast'),
            recipeId: const drift.Value('pasta_home'),
          ));
        },
      );

      expect(find.text('Nach Mahlzeit'), findsOneWidget);
      expect(find.text('Nach Uhrzeit'), findsOneWidget);
      expect(find.text('Monat'), findsOneWidget);
      expect(find.text('Frühstück'), findsWidgets);

      // Verify responsive shelf width.
      final shelfBox = tester.getSize(
        find.ancestor(
          of: find.byKey(const ValueKey('planner-shelf-search')),
          matching: find.byType(SizedBox),
        ).at(1),
      );
      expect(shelfBox.width, expectedShelfWidth);
      expect(tester.takeException(), isNull);

      // Cycle By time and Month at this width too.
      await tester.tap(find.byKey(const ValueKey('planner-view-byTime')));
      await _settle(tester);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('planner-view-month')));
      await _settle(tester);
      expect(tester.takeException(), isNull);

      await _close(tester, h);
    }
  });

  testWidgets('phone view (<900px) stays untouched without desktop shelf or desktop switcher',
      (tester) async {
    final h = await _open(
      tester,
      size: const Size(400, 850),
      seed: (db) async {
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'm_phone',
          date: _monday,
          mealType: const drift.Value('Dinner'),
          recipeId: const drift.Value('pasta_home'),
        ));
      },
    );

    expect(find.byKey(const ValueKey('planner-shelf-search')), findsNothing);
    expect(find.byKey(const ValueKey('planner-view-byMeal')), findsNothing);
    expect(find.byKey(const ValueKey('planner-add-week-shopping')), findsNothing);
    expect(find.text('Add meal'), findsOneWidget);
    expect(find.text('Weeknight Bolognese'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _close(tester, h);
  });

  testWidgets('3 concurrent meals in By time view render with positive non-overlapping widths and zero errors',
      (tester) async {
    final h = await _open(
      tester,
      size: const Size(1280, 900),
      prefs: {'plannerViewMode': 'byTime'},
      seed: (db) async {
        final noon = DateTime(2026, 11, 16, 12, 0);
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'c1',
          date: _monday,
          mealType: const drift.Value('Lunch'),
          recipeId: const drift.Value('pasta_home'),
          time: drift.Value(noon),
        ));
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'c2',
          date: _monday,
          mealType: const drift.Value('Appetizer'),
          recipeId: const drift.Value('oats'),
          time: drift.Value(noon),
        ));
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'c3',
          date: _monday,
          mealType: const drift.Value('Snack'),
          recipeId: const drift.Value('pasta_chef'),
          time: drift.Value(noon),
        ));
      },
    );

    expect(tester.takeException(), isNull);

    final r1 = tester.getRect(find.byKey(const ValueKey('time-block-c1')));
    final r2 = tester.getRect(find.byKey(const ValueKey('time-block-c2')));
    final r3 = tester.getRect(find.byKey(const ValueKey('time-block-c3')));

    for (final rect in [r1, r2, r3]) {
      expect(rect.width, greaterThan(0), reason: 'every concurrent meal must have positive width');
      expect(rect.height, greaterThan(0));
    }
    // Sorted left-to-right, adjacent blocks do not overlap horizontally.
    final sorted = [r1, r2, r3]..sort((a, b) => a.left.compareTo(b.left));
    expect(sorted[0].right, lessThanOrEqualTo(sorted[1].left + 0.01));
    expect(sorted[1].right, lessThanOrEqualTo(sorted[2].left + 0.01));

    await _close(tester, h);
  });

  testWidgets('dragging a Snack horizontally across the Lunch row preserves Snack and its time, while dragging to Dinner changes it',
      (tester) async {
    final h = await _open(
      tester,
      size: const Size(1280, 900),
      seed: (db) async {
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'm_snack',
          date: _monday,
          mealType: const drift.Value('Snack'),
          recipeId: const drift.Value('oats'),
          time: drift.Value(DateTime(2026, 11, 16, 15, 30)),
        ));
      },
    );

    // Drag Snack from Monday's Lunch row horizontally to Tuesday's Lunch row.
    final card = find.byKey(const ValueKey('meal-card-m_snack'));
    final tuesdayLunch =
        find.byKey(const ValueKey('meal-cell-2026-11-17-Lunch'));

    final g1 = await tester.startGesture(tester.getCenter(card));
    await tester.pump(const Duration(milliseconds: 50));
    await g1.moveTo(tester.getCenter(tuesdayLunch));
    await tester.pump(const Duration(milliseconds: 100));
    await g1.up();
    await _settle(tester);

    var meal = await tester.runAsync(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('m_snack'))).getSingle(),
    );
    expect(
      DateTime(meal!.date.year, meal.date.month, meal.date.day),
      DateTime(2026, 11, 17),
    );
    expect(meal.mealType, 'Snack');
    expect(meal.time?.hour, 15);
    expect(meal.time?.minute, 30);
    await _drainSnackbars(tester);

    // Dragging the same Snack vertically into Tuesday's Dinner row changes it to Dinner.
    final tuesdayDinner =
        find.byKey(const ValueKey('meal-cell-2026-11-17-Dinner'));
    final g2 = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('meal-card-m_snack'))),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await g2.moveTo(tester.getCenter(tuesdayDinner));
    await tester.pump(const Duration(milliseconds: 100));
    await g2.up();
    await _settle(tester);

    meal = await tester.runAsync(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('m_snack'))).getSingle(),
    );
    expect(meal!.mealType, 'Dinner');
    expect(meal.time?.hour, 18);
    expect(meal.time?.minute, 0);

    await _close(tester, h, drainSnackbars: true);
  });
}
