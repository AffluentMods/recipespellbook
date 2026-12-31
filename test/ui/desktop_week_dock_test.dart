// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/settings_provider.dart';
import 'package:recipespellbook/providers/today_provider.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/layouts/master_detail_layout.dart';
import 'package:recipespellbook/ui/widgets/desktop_week_dock.dart';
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

class _DockHarness {
  final AppDatabase db;
  final ProviderContainer container;
  final GoRouter router;
  final List<String> routes;
  final Recipe dragRecipe;

  _DockHarness(
    this.db,
    this.container,
    this.router,
    this.routes,
    this.dragRecipe,
  );
}

Future<_DockHarness> _openDock(
  WidgetTester tester, {
  Size size = const Size(1280, 900),
  Locale? locale,
  Map<String, Object> prefs = const {},
  Future<void> Function(AppDatabase db)? seed,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);

  late Recipe dragRecipe;
  final db = (await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.cookbooks).insert(
          CookbooksCompanion.insert(id: 'cb1', name: 'Kitchen'),
        );
    await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: 'r_drag',
          cookbookId: 'cb1',
          title: 'Lemon Pasta',
          servings: const drift.Value('4 servings'),
        ));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: 'r_lunch',
          cookbookId: 'cb1',
          title: 'Tomato Soup',
        ));
    dragRecipe = await (db.select(db.recipes)..where((r) => r.id.equals('r_drag'))).getSingle();
    if (seed != null) {
      await seed(db);
    }
    return db;
  }))!;

  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 16, 11, 0)),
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
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              Expanded(
                child: Center(
                  child: Draggable<RecipeDragPayload>(
                    key: const ValueKey('source-recipe-drag'),
                    data: RecipeDragPayload.recipe(dragRecipe),
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    feedback: const Material(
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Lemon Pasta'),
                      ),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Drag Lemon Pasta'),
                    ),
                  ),
                ),
              ),
              const DesktopWeekDock(),
            ],
          ),
        ),
      ),
      GoRoute(
        path: '/recipe/:id',
        builder: (context, state) {
          final uri = state.uri.toString();
          routes.add(uri);
          return Scaffold(body: Text('Recipe:$uri'));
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
  return _DockHarness(db, container, router, routes, dragRecipe);
}

Future<void> _closeDock(
  WidgetTester tester,
  _DockHarness h, {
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

  testWidgets('toggles open and collapsed states, persists via SharedPreferences, and responds to Ctrl+J',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final h = await _openDock(
      tester,
      size: const Size(1280, 900),
      seed: (db) async {
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'm1',
          date: _monday,
          mealType: const drift.Value('Dinner'),
          recipeId: const drift.Value('r_lunch'),
        ));
      },
    );

    // Starts expanded at 92px height.
    expect(find.byKey(const ValueKey('week-dock-open')), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('week-dock-open'))).height, 92.0);
    expect(find.text('Your week'), findsOneWidget);

    // Click Hide -> collapses to 36px slim bar showing meal count and persists false.
    await tester.tap(find.byKey(const ValueKey('week-dock-hide')));
    await _settle(tester, rounds: 3);
    expect(find.byKey(const ValueKey('week-dock-collapsed')), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('week-dock-collapsed'))).height, 36.0);
    expect(find.text('1 meal'), findsOneWidget);
    expect(find.text('Show the week'), findsOneWidget);

    final prefs = await tester.runAsync(SharedPreferences.getInstance);
    expect(prefs!.getBool(kWeekDockVisiblePrefKey), isFalse);

    // Ctrl+J re-opens the dock and persists true.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 3);
    expect(find.byKey(const ValueKey('week-dock-open')), findsOneWidget);
    expect(prefs.getBool(kWeekDockVisiblePrefKey), isTrue);

    // Clicking a meal thumbnail opens its recipe route.
    await tester.tap(find.byKey(const ValueKey('week-dock-meal-m1')));
    await _settle(tester);
    expect(h.routes.last, '/recipe/r_lunch');

    await _closeDock(tester, h);
  });

  testWidgets('restores collapsed state from SharedPreferences and renders 7 days at 1024px, 1280px, and 1920px respecting weekStartDay',
      (tester) async {
    // Saved collapsed preference starts collapsed.
    final collapsedH = await _openDock(
      tester,
      size: const Size(1280, 900),
      prefs: {kWeekDockVisiblePrefKey: false},
    );
    expect(find.byKey(const ValueKey('week-dock-collapsed')), findsOneWidget);
    await _closeDock(tester, collapsedH);

    // Sunday week start -> Nov 15 .. Nov 21 around Monday Nov 16.
    for (final (width, expectedHeight) in [
      (1024.0, 92.0),
      (1280.0, 92.0),
      (1920.0, 116.0),
    ]) {
      final h = await _openDock(
        tester,
        size: Size(width, 900),
        prefs: {'week_start_day': DateTime.sunday},
      );
      expect(tester.getSize(find.byKey(const ValueKey('week-dock-open'))).height, expectedHeight);
      expect(find.byKey(const ValueKey('week-dock-day-2026-11-15')), findsOneWidget);
      expect(find.byKey(const ValueKey('week-dock-day-2026-11-21')), findsOneWidget);
      expect(find.byKey(const ValueKey('week-dock-day-2026-11-22')), findsNothing);
      expect(tester.takeException(), isNull);
      await _closeDock(tester, h);
    }
  });

  testWidgets('dropping a recipe schedules Dinner with 6s Undo and dropping an existing meal moves it preserving mealType and time with Undo',
      (tester) async {
    final h = await _openDock(
      tester,
      size: const Size(1280, 900),
      seed: (db) async {
        await db.mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
          id: 'm_lunch',
          date: _monday,
          mealType: const drift.Value('Lunch'),
          recipeId: const drift.Value('r_lunch'),
          time: drift.Value(DateTime(2026, 11, 16, 12, 30)),
        ));
      },
    );

    // 1. Drag RecipeDragPayload.recipe onto Wednesday (Nov 18).
    final dragSrc = find.byKey(const ValueKey('source-recipe-drag'));
    final wedCell = find.byKey(const ValueKey('week-dock-day-2026-11-18'));
    final g1 = await tester.startGesture(
      tester.getCenter(dragSrc),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 50));
    await g1.moveTo(tester.getCenter(wedCell));
    await tester.pump(const Duration(milliseconds: 100));
    await g1.up();
    await _settle(tester);

    var wedMeals = await tester.runAsync(() => h.db.mealPlanDao
        .getMealPlansWithRecipesInRange(DateTime(2026, 11, 18), DateTime(2026, 11, 19)));
    expect(wedMeals, hasLength(1));
    expect(wedMeals!.single.mealPlan.recipeId, 'r_drag');
    expect(wedMeals.single.mealPlan.mealType, 'Dinner');

    await tester.tap(find.text('Undo'));
    await _settle(tester);
    wedMeals = await tester.runAsync(() => h.db.mealPlanDao
        .getMealPlansWithRecipesInRange(DateTime(2026, 11, 18), DateTime(2026, 11, 19)));
    expect(wedMeals, isEmpty);
    await _drainSnackbars(tester);

    // 2. Drag existing Monday Lunch (12:30) onto Thursday (Nov 19) -> preserves Lunch & 12:30.
    final lunchThumb = find.byKey(const ValueKey('week-dock-meal-m_lunch'));
    final thuCell = find.byKey(const ValueKey('week-dock-day-2026-11-19'));
    final g2 = await tester.startGesture(
      tester.getCenter(lunchThumb),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 50));
    await g2.moveTo(tester.getCenter(thuCell));
    await tester.pump(const Duration(milliseconds: 100));
    await g2.up();
    await _settle(tester);

    var moved = await tester.runAsync(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('m_lunch'))).getSingle(),
    );
    expect(
      DateTime(moved!.date.year, moved.date.month, moved.date.day),
      DateTime(2026, 11, 19),
    );
    expect(moved.mealType, 'Lunch');
    expect(moved.time?.hour, 12);
    expect(moved.time?.minute, 30);

    // Undo restores Monday Lunch (12:30).
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    moved = await tester.runAsync(
      () => (h.db.select(h.db.mealPlans)..where((m) => m.id.equals('m_lunch'))).getSingle(),
    );
    expect(
      DateTime(moved!.date.year, moved.date.month, moved.date.day),
      _monday,
    );
    expect(moved.mealType, 'Lunch');
    expect(moved.time?.hour, 12);
    expect(moved.time?.minute, 30);

    await _closeDock(tester, h, drainSnackbars: true);
  });

  testWidgets('German locale renders cleanly without overflow at 1024px and 1280px',
      (tester) async {
    for (final width in [1024.0, 1280.0]) {
      final h = await _openDock(
        tester,
        size: Size(width, 900),
        locale: const Locale('de'),
      );
      expect(find.text('Deine Woche'), findsOneWidget);
      expect(find.text('Ausblenden'), findsOneWidget);
      expect(find.text('Noch nichts'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const ValueKey('week-dock-hide')));
      await _settle(tester, rounds: 3);
      expect(find.text('Woche anzeigen'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _closeDock(tester, h);
    }
  });

  testWidgets('PaneSplitter supports keyboard ArrowLeft/ArrowRight resizing and MasterDetailLayout wide defaults',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(AppColorTheme.values.first),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: MasterDetailLayout(
            masterWidth: 340,
            wideMasterWidth: 760,
            wideMaxMasterWidth: 920,
            master: ColoredBox(key: ValueKey('master-pane'), color: Colors.amber),
            detail: ColoredBox(key: ValueKey('detail-pane'), color: Colors.blue),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byKey(const ValueKey('master-pane'))).width, 340.0);

    // Focus the splitter and resize with ArrowRight (+16) and ArrowLeft (-16).
    await tester.tap(find.byType(PaneSplitter));
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(tester.getSize(find.byKey(const ValueKey('master-pane'))).width, 356.0);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(tester.getSize(find.byKey(const ValueKey('master-pane'))).width, 372.0);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(tester.getSize(find.byKey(const ValueKey('master-pane'))).width, 356.0);

    // Wide window (>= 1800px) uses wideMasterWidth (760px) when no custom width is set.
    tester.view.physicalSize = const Size(1920, 1000);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(AppColorTheme.values.first),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: MasterDetailLayout(
            key: ValueKey('wide-split'),
            masterWidth: 340,
            wideMasterWidth: 760,
            wideMaxMasterWidth: 920,
            master: ColoredBox(key: ValueKey('master-pane-wide'), color: Colors.amber),
            detail: ColoredBox(key: ValueKey('detail-pane-wide'), color: Colors.blue),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const ValueKey('master-pane-wide'))).width, 760.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'nested WeekDockShortcutScope + DesktopWeekDock toggles once on Ctrl+J, ignores TextField focus and opposite modifier, and stops after dispose',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});

    final db = (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.into(db.cookbooks).insert(
            CookbooksCompanion.insert(id: 'cb1', name: 'Kitchen'),
          );
      return db;
    }))!;

    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 16, 11, 0)),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const WeekDockShortcutScope(
            child: Scaffold(
              body: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: TextField(key: ValueKey('dock-shortcut-textfield')),
                  ),
                  Spacer(),
                  DesktopWeekDock(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);

    expect(container.read(weekDockVisibleProvider), isTrue);
    expect(find.byKey(const ValueKey('week-dock-open')), findsOneWidget);

    // Ctrl+J toggles ONCE (open -> collapsed), not twice.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 3);
    expect(container.read(weekDockVisibleProvider), isFalse);
    expect(find.byKey(const ValueKey('week-dock-collapsed')), findsOneWidget);

    // Opposite primary modifier (Ctrl+Meta+J) is ignored.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);
    expect(container.read(weekDockVisibleProvider), isFalse);

    // Focusing the TextField suppresses Ctrl+J.
    await tester.tap(find.byKey(const ValueKey('dock-shortcut-textfield')));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);
    expect(container.read(weekDockVisibleProvider), isFalse);

    // Unfocus -> Ctrl+J toggles back open once.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 3);
    expect(container.read(weekDockVisibleProvider), isTrue);

    // After disposing the scope and dock, Ctrl+J no longer fires.
    await tester.pumpWidget(const SizedBox());
    await _settle(tester, rounds: 2);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);
    expect(container.read(weekDockVisibleProvider), isTrue);

    await tester.runAsync(
      () => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}),
    );
  });

  testWidgets('WeekDockVisibleNotifier persists early set(true) even before initial load finishes',
      (tester) async {
    SharedPreferences.setMockInitialValues({kWeekDockVisiblePrefKey: false});

    final notifier = WeekDockVisibleNotifier();
    addTearDown(notifier.dispose);

    // Call set(true) synchronously before _load() resolves: must still persist true.
    await tester.runAsync(() async {
      await notifier.set(true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final prefs = await SharedPreferences.getInstance();
      expect(notifier.state, isTrue);
      expect(prefs.getBool(kWeekDockVisiblePrefKey), isTrue);
    });
  });

  testWidgets(
      'MasterDetailLayout mouse drag + double-click reset clears persisted width, returns to wideMasterWidth at 1920px, and ignores Alt+ArrowLeft',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});

    Widget buildSplit(Key splitKey) => MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MasterDetailLayout(
              key: splitKey,
              persistKey: 'test_reset',
              masterWidth: 340,
              wideMasterWidth: 760,
              wideMaxMasterWidth: 920,
              master: const ColoredBox(key: ValueKey('m-pane'), color: Colors.amber),
              detail: const ColoredBox(key: ValueKey('d-pane'), color: Colors.blue),
            ),
          ),
        );

    const splitKey = ValueKey('split-reset-test');
    await tester.pumpWidget(buildSplit(splitKey));
    await _settle(tester, rounds: 3);
    expect(tester.getSize(find.byKey(const ValueKey('m-pane'))).width, 340.0);

    // Mouse drag +40px -> width increases and persists.
    await tester.drag(
      find.byType(PaneSplitter),
      const Offset(40, 0),
      kind: PointerDeviceKind.mouse,
    );
    await _settle(tester, rounds: 3);
    final draggedWidth =
        tester.getSize(find.byKey(const ValueKey('m-pane'))).width;
    expect(draggedWidth, greaterThan(340.0));
    final savedAfterDrag = await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble('master_detail_width_test_reset');
    });
    expect(savedAfterDrag, draggedWidth);

    // Double-click splitter -> resets to responsive default and clears persisted key.
    final center = tester.getCenter(find.byType(PaneSplitter));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await _settle(tester, rounds: 3);
    expect(tester.getSize(find.byKey(const ValueKey('m-pane'))).width, 340.0);
    final savedAfterReset = await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey('master_detail_width_test_reset');
    });
    expect(savedAfterReset, isFalse);

    // Resize window to 1920px -> returns to wideMasterWidth (760px).
    tester.view.physicalSize = const Size(1920, 1000);
    await tester.pumpWidget(buildSplit(splitKey));
    await _settle(tester, rounds: 3);
    expect(tester.getSize(find.byKey(const ValueKey('m-pane'))).width, 760.0);

    // Focus splitter: Alt+ArrowLeft is ignored, plain ArrowRight resizes to 776px.
    await tester.tap(find.byType(PaneSplitter));
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pump();
    expect(tester.getSize(find.byKey(const ValueKey('m-pane'))).width, 760.0);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getSize(find.byKey(const ValueKey('m-pane'))).width, 776.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('day with more than 4 meals sorts chronologically and shows +N overflow badge',
      (tester) async {
    final h = await _openDock(
      tester,
      size: const Size(1024, 900),
      seed: (db) async {
        // Insert 6 meals on Monday in reverse/mixed chronological order.
        Future<void> addMeal(
          String id,
          String mealType,
          int? hour,
          int? minute,
        ) =>
            db.mealPlanDao.insertMealPlan(
              MealPlansCompanion.insert(
                id: id,
                date: _monday,
                mealType: drift.Value(mealType),
                recipeId: const drift.Value('r_lunch'),
                time: drift.Value(
                  hour == null
                      ? null
                      : DateTime(2026, 11, 16, hour, minute ?? 0),
                ),
              ),
            );
        await addMeal('m_late', 'Dinner', 20, 0);
        await addMeal('m_noon', 'Lunch', 12, 30);
        await addMeal('m_early', 'Breakfast', 7, 30);
        await addMeal('m_snack_pm', 'Snack', 15, 0);
        await addMeal('m_dinner_default', 'Dinner', null, null); // 18:00 fallback
        await addMeal('m_mid_morning', 'Snack', 10, 0);
      },
    );

    // First 4 chronological meals render in order: 07:30, 10:00, 12:30, 15:00.
    final xEarly = tester.getTopLeft(find.byKey(const ValueKey('week-dock-meal-m_early'))).dx;
    final xMid = tester.getTopLeft(find.byKey(const ValueKey('week-dock-meal-m_mid_morning'))).dx;
    final xNoon = tester.getTopLeft(find.byKey(const ValueKey('week-dock-meal-m_noon'))).dx;
    final xSnack = tester.getTopLeft(find.byKey(const ValueKey('week-dock-meal-m_snack_pm'))).dx;
    expect(xEarly, lessThan(xMid));
    expect(xMid, lessThan(xNoon));
    expect(xNoon, lessThan(xSnack));

    // Remaining 2 meals (18:00 default Dinner and 20:00 Dinner) collapse to "+2".
    expect(find.byKey(const ValueKey('week-dock-meal-m_dinner_default')), findsNothing);
    expect(find.byKey(const ValueKey('week-dock-meal-m_late')), findsNothing);
    final overflowFinder = find.byKey(const ValueKey('week-dock-overflow-2026-11-16'));
    expect(overflowFinder, findsOneWidget);
    expect(find.descendant(of: overflowFinder, matching: find.text('+2')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _closeDock(tester, h);
  });
}
