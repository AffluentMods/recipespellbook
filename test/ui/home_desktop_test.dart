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
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/settings_provider.dart';
import 'package:recipespellbook/providers/today_provider.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/home/home_desktop.dart';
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
  final List<String> routes;

  _Harness(this.db, this.container, this.router, this.routes);
}

Future<_Harness> _open(
  WidgetTester tester, {
  Size size = const Size(1280, 900),
  Locale? locale,
  bool darkMode = false,
  bool emptyCookbook = false,
  bool withTodayMeals = true,
  Map<String, Object> prefs = const {},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);

  late Cookbook cookbook;
  final db = (await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.cookbooks).insert(
          CookbooksCompanion.insert(id: 'cb1', name: 'Family Cookbook'),
        );
    cookbook = await (db.select(db.cookbooks)..where((c) => c.id.equals('cb1'))).getSingle();

    if (!emptyCookbook) {
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_dinner',
            cookbookId: 'cb1',
            title: 'Roast Chicken',
            servings: const drift.Value('4 servings'),
            prepTimeMinutes: const drift.Value(15),
            cookTimeMinutes: const drift.Value(60),
            isFavorite: const drift.Value(true),
          ));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_chef',
            cookbookId: 'cb1',
            title: 'Roast Chicken Chef',
            servings: const drift.Value('4 servings'),
            prepTimeMinutes: const drift.Value(30),
            cookTimeMinutes: const drift.Value(90),
          ));
      await db.recipeDao.pairRecipes('r_dinner', 'r_chef');
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_lunch',
            cookbookId: 'cb1',
            title: 'Tomato Soup',
            prepTimeMinutes: const drift.Value(10),
            cookTimeMinutes: const drift.Value(20),
          ));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_idea',
            cookbookId: 'cb1',
            title: 'Lemon Salmon',
            prepTimeMinutes: const drift.Value(10),
            cookTimeMinutes: const drift.Value(15),
          ));

      if (withTodayMeals) {
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'mp_dinner',
          date: _monday,
          mealType: const drift.Value('Dinner'),
          recipeId: const drift.Value('r_dinner'),
          time: drift.Value(DateTime(2026, 11, 16, 18, 0)),
        ));
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'mp_lunch',
          date: _monday,
          mealType: const drift.Value('Lunch'),
          recipeId: const drift.Value('r_lunch'),
          time: drift.Value(DateTime(2026, 11, 16, 12, 0)),
        ));
      }
    }

    await db.shoppingDao.addLines(
      listId: 'list_default',
      lines: [
        ShoppingLine.typed('2 lemons'),
        ShoppingLine.typed('1 bunch thyme'),
      ],
    );
    return db;
  }))!;

  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 16, 14, 0)),
    ],
  );
  addTearDown(container.dispose);
  container.read(settingsProvider);

  final routes = <String>[];
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => DesktopHome(
          cookbook: cookbook,
          cookbookId: 'cb1',
          emptyState: const Center(child: Text('EMPTY_COOKBOOK_PLACEHOLDER')),
        ),
      ),
      GoRoute(
        path: '/planner',
        builder: (context, state) {
          routes.add('/planner');
          return const Scaffold(body: Text('PlannerRoute'));
        },
      ),
      GoRoute(
        path: '/shopping',
        builder: (context, state) {
          routes.add('/shopping');
          return const Scaffold(body: Text('ShoppingRoute'));
        },
      ),
      GoRoute(
        path: '/recipe/:id',
        builder: (context, state) {
          final uri = state.uri.toString();
          routes.add(uri);
          return Scaffold(body: Text('RecipeRoute:$uri'));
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
        theme: darkMode
            ? AppTheme.darkTheme(AppColorTheme.values.first)
            : AppTheme.lightTheme(AppColorTheme.values.first),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await _settle(tester, rounds: 7);
  return _Harness(db, container, router, routes);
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

  setUp(() {
    CollabService.instance.resetForTesting();
  });

  tearDown(() {
    CollabService.instance.resetForTesting();
  });

  testWidgets('renders all 4 sections cleanly across 1024px, 1280px (2-col), and 1920px (3-col) with version badges',
      (tester) async {
    for (final (width, expectedLayoutKey, expectedShoppingWidth) in [
      (1024.0, const ValueKey('home-layout-2col'), 264.0),
      (1280.0, const ValueKey('home-layout-2col'), 312.0),
      (1920.0, const ValueKey('home-layout-3col'), 400.0),
    ]) {
      final h = await _open(tester, size: Size(width, 960));

      expect(find.text('Good afternoon'), findsOneWidget);
      expect(find.byKey(expectedLayoutKey), findsOneWidget);
      expect(find.byKey(const ValueKey('home-section-today')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-section-week')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-section-shopping')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-section-ideas')), findsOneWidget);

      // Shopping card width matches Kitchen Table breakpoints.
      final shopSize =
          tester.getSize(find.byKey(const ValueKey('home-section-shopping')));
      expect(shopSize.width, expectedShoppingWidth);

      // Paired idea card shows version badge.
      expect(find.text('At home'), findsWidgets);
      expect(find.text('Chef'), findsWidgets);

      expect(tester.takeException(), isNull);
      await _close(tester, h);
    }
  });

  testWidgets('drag idea card onto a day in Your week schedules it and Undo removes it',
      (tester) async {
    final h = await _open(tester, size: const Size(1280, 960));

    final ideaCard = find.byKey(const ValueKey('home-idea-r_idea'));
    final wednesdayCol =
        find.byKey(const ValueKey('home-week-day-2026-11-18'));

    final gesture = await tester.startGesture(
      tester.getCenter(ideaCard),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(tester.getCenter(wednesdayCol));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await _settle(tester);

    final wedMeals = await tester.runAsync(() => h.db.mealPlanDao
        .getMealPlansWithRecipesInRange(DateTime(2026, 11, 18), DateTime(2026, 11, 19)));
    expect(wedMeals, hasLength(1));
    expect(wedMeals!.single.mealPlan.recipeId, 'r_idea');

    // Undo removes the newly scheduled meal.
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    final afterUndo = await tester.runAsync(() => h.db.mealPlanDao
        .getMealPlansWithRecipesInRange(DateTime(2026, 11, 18), DateTime(2026, 11, 19)));
    expect(afterUndo, isEmpty);
    await _drainSnackbars(tester);

    // Drag existing meal chip from Monday to Thursday + Undo.
    final chip = find.byKey(const ValueKey('home-meal-chip-mp_dinner'));
    final thursdayCol = find.byKey(const ValueKey('home-week-day-2026-11-19'));
    final moveGesture = await tester.startGesture(
      tester.getCenter(chip),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 50));
    await moveGesture.moveTo(tester.getCenter(thursdayCol));
    await tester.pump(const Duration(milliseconds: 100));
    await moveGesture.up();
    await _settle(tester);

    var moved = await tester.runAsync(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('mp_dinner'))).getSingle(),
    );
    expect(
      DateTime(moved!.date.year, moved.date.month, moved.date.day),
      DateTime(2026, 11, 19),
    );
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    moved = await tester.runAsync(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('mp_dinner'))).getSingle(),
    );
    expect(
      DateTime(moved!.date.year, moved.date.month, moved.date.day),
      _monday,
    );

    await _close(tester, h, drainSnackbars: true);
  });

  testWidgets('Shopping card quick-adds an item and checks off an existing item',
      (tester) async {
    final h = await _open(tester, size: const Size(1280, 960));

    expect(find.text('2 lemons'), findsOneWidget);
    // Check off '2 lemons'.
    await tester.tap(find.text('2 lemons'));
    await _settle(tester);

    var items = await tester.runAsync(() => h.db.shoppingDao.getItemsForList('list_default'));
    final lemons = items!.firstWhere((i) => i.name == '2 lemons');
    expect(lemons.isChecked, isTrue);

    // Quick-add 'Olive oil' inline.
    final addField = find.byKey(const ValueKey('home-shopping-add-field'));
    await tester.enterText(addField, 'Olive oil');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _settle(tester);

    expect(find.text('Olive oil'), findsOneWidget);
    items = await tester.runAsync(() => h.db.shoppingDao.getItemsForList('list_default'));
    expect(items!.any((i) => i.name == 'Olive oil'), isTrue);

    await _close(tester, h);
  });

  testWidgets('Open planner, Open list, Start cooking, and Open recipe navigate correctly',
      (tester) async {
    final h = await _open(tester, size: const Size(1280, 960));

    await tester.tap(find.byKey(const ValueKey('home-start-cooking')));
    await _settle(tester);
    expect(h.routes.last, '/recipe/r_dinner?cook=1');

    h.router.go('/');
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('home-open-recipe')));
    await _settle(tester);
    expect(h.routes.last, '/recipe/r_dinner');

    h.router.go('/');
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('home-open-planner')));
    await _settle(tester);
    expect(h.routes.last, '/planner');

    h.router.go('/');
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('home-open-shopping')));
    await _settle(tester);
    expect(h.routes.last, '/shopping');

    await _close(tester, h);
  });

  testWidgets('renders empty cookbook state and calm no-meals-today prompt cleanly',
      (tester) async {
    final emptyH = await _open(tester, size: const Size(1280, 900), emptyCookbook: true);
    expect(find.text('EMPTY_COOKBOOK_PLACEHOLDER'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester, emptyH);

    final noMealsH = await _open(tester, size: const Size(1280, 900), withTodayMeals: false);
    expect(find.text('Nothing planned for today yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _close(tester, noMealsH);
  });

  testWidgets('German locale renders cleanly without overflow at 1024px and 1280px',
      (tester) async {
    for (final width in [1024.0, 1280.0]) {
      final h = await _open(
        tester,
        size: Size(width, 960),
        locale: const Locale('de'),
      );

      expect(find.text('Guten Tag'), findsOneWidget);
      expect(find.text('Deine Woche'), findsOneWidget);
      expect(find.text('Planer öffnen'), findsOneWidget);
      expect(find.text('Ideen für freie Tage'), findsOneWidget);
      expect(find.text('Einkaufsliste'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _close(tester, h);
    }
  });

  testWidgets('shared shopping list enforces read-only and check-only permissions',
      (tester) async {
    // 1. Read-only shared list: no inline add field, tapping items does not toggle.
    final readH = await _open(tester, size: const Size(1280, 960));
    await tester.runAsync(() => CollabService.instance.markCollab('list_default', 'read'));
    await _settle(tester);

    expect(find.byKey(const ValueKey('home-shopping-add-field')), findsNothing);
    expect(find.text('2 lemons'), findsOneWidget);
    await tester.tap(find.text('2 lemons'));
    await _settle(tester);

    var items = await tester.runAsync(
      () => readH.db.shoppingDao.getItemsForList('list_default'),
    );
    expect(items!.firstWhere((i) => i.name == '2 lemons').isChecked, isFalse);
    expect(tester.takeException(), isNull);
    await _close(tester, readH);

    // 2. Check-only shared list: no inline add field, but tapping items toggles check state.
    CollabService.instance.resetForTesting();
    final checkH = await _open(tester, size: const Size(1280, 960));
    await tester.runAsync(() => CollabService.instance.markCollab('list_default', 'check'));
    await _settle(tester);

    expect(find.byKey(const ValueKey('home-shopping-add-field')), findsNothing);
    await tester.tap(find.text('2 lemons'));
    await _settle(tester);

    items = await tester.runAsync(
      () => checkH.db.shoppingDao.getItemsForList('list_default'),
    );
    expect(items!.firstWhere((i) => i.name == '2 lemons').isChecked, isTrue);
    expect(tester.takeException(), isNull);
    await _close(tester, checkH);
  });

  testWidgets('1920px layout renders cleanly when only shoppingList section is visible',
      (tester) async {
    final h = await _open(tester, size: const Size(1920, 1080));
    final notifier = h.container.read(settingsProvider.notifier);
    for (final s in HomeSection.values) {
      if (s != HomeSection.shoppingList) {
        await tester.runAsync(() => notifier.setHomeSectionShown(s, false));
      }
    }
    await _settle(tester);

    expect(find.byKey(const ValueKey('home-layout-3col')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-section-shopping')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-section-today')), findsNothing);
    expect(find.byKey(const ValueKey('home-section-week')), findsNothing);
    expect(find.byKey(const ValueKey('home-section-ideas')), findsNothing);
    expect(tester.takeException(), isNull);

    await _close(tester, h);
  });

  testWidgets('right-click context menus move/remove week meals and schedule ideas with Undo',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final h = await _open(tester, size: const Size(1280, 960));

    // 1. Right-click planned meal chip -> Move to date (Nov 19) -> Undo.
    final chip = find.byKey(const ValueKey('home-meal-chip-mp_dinner'));
    await tester.tapAt(tester.getCenter(chip), buttons: kSecondaryMouseButton);
    await _settle(tester, rounds: 3);

    expect(
      find.descendant(
        of: find.byType(PopupMenuItem<void>),
        matching: find.text('Open recipe'),
      ),
      findsOneWidget,
    );
    expect(find.text('Move to date'), findsOneWidget);
    expect(find.text('Remove meal'), findsOneWidget);

    await tester.tap(find.text('Move to date'));
    await _settle(tester, rounds: 3);
    await tester.tap(find.text('19'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await _settle(tester);

    var moved = await tester.runAsync(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('mp_dinner'))).getSingle(),
    );
    expect(
      DateTime(moved!.date.year, moved.date.month, moved.date.day),
      DateTime(2026, 11, 19),
    );
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    moved = await tester.runAsync(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('mp_dinner'))).getSingle(),
    );
    expect(DateTime(moved!.date.year, moved.date.month, moved.date.day), _monday);
    await _drainSnackbars(tester);

    // 2. Right-click planned meal chip -> Remove meal -> Undo.
    await tester.tapAt(tester.getCenter(chip), buttons: kSecondaryMouseButton);
    await _settle(tester, rounds: 3);
    await tester.tap(find.text('Remove meal'));
    await _settle(tester);

    var deleted = await tester.runAsync<MealPlan?>(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('mp_dinner'))).getSingleOrNull(),
    );
    expect(deleted, isNull);
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    deleted = await tester.runAsync<MealPlan?>(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('mp_dinner'))).getSingleOrNull(),
    );
    expect(deleted, isNotNull);
    expect(deleted!.deletedAt, isNull);
    await _drainSnackbars(tester);

    // 3. Right-click idea card -> Add to a day (Nov 18) -> Undo.
    final ideaCard = find.byKey(const ValueKey('home-idea-r_idea'));
    await tester.tapAt(tester.getCenter(ideaCard), buttons: kSecondaryMouseButton);
    await _settle(tester, rounds: 3);

    expect(
      find.descendant(
        of: find.byType(PopupMenuItem<void>),
        matching: find.text('Open recipe'),
      ),
      findsOneWidget,
    );
    expect(find.text('Add to a day'), findsOneWidget);

    await tester.tap(find.text('Add to a day'));
    await _settle(tester, rounds: 3);
    await tester.tap(find.text('18'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await _settle(tester);

    var wedMeals = await tester.runAsync(
      () => h.db.mealPlanDao.getMealPlansWithRecipesInRange(
        DateTime(2026, 11, 18),
        DateTime(2026, 11, 19),
      ),
    );
    expect(wedMeals, hasLength(1));
    expect(wedMeals!.single.mealPlan.recipeId, 'r_idea');

    await tester.tap(find.text('Undo'));
    await _settle(tester);
    wedMeals = await tester.runAsync(
      () => h.db.mealPlanDao.getMealPlansWithRecipesInRange(
        DateTime(2026, 11, 18),
        DateTime(2026, 11, 19),
      ),
    );
    expect(wedMeals, isEmpty);
    expect(tester.takeException(), isNull);

    await _close(tester, h, drainSnackbars: true);
  });

  testWidgets('dark theme, Sunday weekStartDay, and empty cookbook header top padding render cleanly',
      (tester) async {
    final h = await _open(
      tester,
      size: const Size(1280, 960),
      darkMode: true,
      prefs: const {'week_start_day': DateTime.sunday},
    );

    // Monday Nov 16 with Sunday start puts Sun Nov 15 first and Sat Nov 21 last.
    expect(find.byKey(const ValueKey('home-week-day-2026-11-15')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-week-day-2026-11-21')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-week-day-2026-11-22')), findsNothing);
    expect(tester.takeException(), isNull);
    await _close(tester, h);

    // Empty cookbook branch keeps the same top padding (18px laptop, 24px >=1800px).
    final emptyLaptop = await _open(
      tester,
      size: const Size(1280, 900),
      emptyCookbook: true,
    );
    expect(tester.getTopLeft(find.text('Good afternoon')).dy, closeTo(18.0, 1.0));
    expect(tester.takeException(), isNull);
    await _close(tester, emptyLaptop);

    final emptyWide = await _open(
      tester,
      size: const Size(1920, 1080),
      emptyCookbook: true,
    );
    expect(tester.getTopLeft(find.text('Good afternoon')).dy, closeTo(24.0, 1.0));
    expect(tester.takeException(), isNull);
    await _close(tester, emptyWide);
  });
}
