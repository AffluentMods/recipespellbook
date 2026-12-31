// © 2026 Affluent Labs LLC. All rights reserved.

import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' hide Step;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/cookbook_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/today_provider.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/theme/tokens.dart';
import 'package:recipespellbook/ui/layouts/master_detail_layout.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_list_screen.dart';
import 'package:recipespellbook/ui/widgets/app_controls.dart';
import 'package:recipespellbook/ui/widgets/desktop_week_dock.dart';
import 'package:recipespellbook/ui/widgets/recipe_cards.dart';
import 'package:recipespellbook/ui/widgets/version_switch.dart';
import 'package:recipespellbook/utils/responsive_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _fixedToday = DateTime(2026, 12, 30); // Wednesday

class _FixedTodayNotifier extends TodayNotifier {
  final DateTime _value;
  _FixedTodayNotifier(this._value);

  @override
  DateTime build() => _value;
}

Future<void> _settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 80));
  }
}

Future<void> _drainSnackbars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 7));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<AppDatabase> _makeDb(WidgetTester tester) async {
  final db = (await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.select(db.cookbooks).get();
    await db.into(db.cookbooks).insertOnConflictUpdate(
          CookbooksCompanion.insert(id: 'cb1', name: 'Everyday'),
        );
    return db;
  }))!;
  return db;
}

Future<void> _closeDb(
  WidgetTester tester,
  AppDatabase db, {
  bool drainSnackbars = false,
}) async {
  if (drainSnackbars) {
    await _drainSnackbars(tester);
  }
  await tester.pumpWidget(const SizedBox());
  await _settle(tester, rounds: 3);
  await tester.runAsync(
    () => db.close().timeout(
      const Duration(seconds: 2),
      onTimeout: () {},
    ),
  );
}

Future<void> _seedRecipe(
  AppDatabase db, {
  required String id,
  required String title,
  String cookbookId = 'cb1',
  String servings = '4 servings',
  int? prepMinutes = 10,
  int? cookMinutes = 15,
  bool isFavorite = false,
  List<String> steps = const ['Cook and serve'],
}) async {
  await db.into(db.recipes).insertOnConflictUpdate(
        RecipesCompanion.insert(
          id: id,
          cookbookId: cookbookId,
          title: title,
          servings: drift.Value(servings),
          prepTimeMinutes: drift.Value(prepMinutes),
          cookTimeMinutes: drift.Value(cookMinutes),
          isFavorite: drift.Value(isFavorite),
        ),
      );
  await db.recipeDao.insertIngredient(
    IngredientsCompanion.insert(
      id: '${id}_ing_0',
      recipeId: id,
      sortOrder: 0,
      name: 'salt',
      amount: const drift.Value('1'),
      unit: const drift.Value('tsp'),
    ),
  );
  for (var i = 0; i < steps.length; i++) {
    await db.recipeDao.insertStep(
      StepsCompanion.insert(
        id: '${id}_step_$i',
        recipeId: id,
        sortOrder: i,
        instruction: steps[i],
      ),
    );
  }
}

Widget _wrapApp({
  required AppDatabase db,
  required Widget child,
  double? shellContentWidth,
  bool constrainToShellWidth = true,
  bool dark = false,
  String selectedCookbookId = 'cb1',
  Locale locale = const Locale('en'),
  Key? scopeKey,
}) {
  Widget body = child;
  if (shellContentWidth != null) {
    body = ShellMetrics(contentWidth: shellContentWidth, child: body);
    if (constrainToShellWidth) {
      body = Align(
        alignment: Alignment.topRight,
        child: SizedBox(width: shellContentWidth, child: body),
      );
    }
  }
  final baseTheme = dark
      ? AppTheme.darkTheme(AppColorTheme.values.first)
      : AppTheme.lightTheme(AppColorTheme.values.first);
  return ProviderScope(
    key: scopeKey,
    overrides: [
      databaseProvider.overrideWithValue(db),
      selectedCookbookIdProvider.overrideWith((ref) => selectedCookbookId),
      todayProvider.overrideWith(() => _FixedTodayNotifier(_fixedToday)),
    ],
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.forDesktopPage(baseTheme),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: body,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CollabService.instance.resetForTesting();
  });

  tearDown(() {
    CollabService.instance.resetForTesting();
  });

  testWidgets(
      'responsive list pane widths (304 / 348 / 760) and list rows at 1280px vs photo tiles at 1920px',
      (tester) async {
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'r1',
        title: 'Garlic Pasta',
        prepMinutes: 10,
        cookMinutes: 15,
        isFavorite: true,
        steps: ['Boil pasta and toss with garlic oil'],
      );
      await _seedRecipe(
        db,
        id: 'r2',
        title: 'Sunday Roast',
        prepMinutes: 20,
        cookMinutes: 120,
        steps: ['Roast slowly until tender'],
      );
      await _seedRecipe(
        db,
        id: 'r3',
        title: 'Tomato Toast',
        prepMinutes: 5,
        cookMinutes: 5,
        steps: ['Rub toast with garlic and tomato'],
      );
    });

    // 1024px: narrow desktop -> 304px master list pane with compact RecipeListRow.
    tester.view.physicalSize = const Size(1024, 800);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      _wrapApp(
        scopeKey: const ValueKey('w-1024'),
        db: db,
        shellContentWidth: 1024 - DesktopMetrics.sidebarCollapsedWidth,
        child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
      ),
    );
    await _settle(tester);

    expect(tester.takeException(), isNull);
    final size1024 =
        tester.getSize(find.byKey(const ValueKey('recipe-list-master-pane')));
    expect(size1024.width, closeTo(304.0, 0.5));
    expect(find.byType(RecipeListRow), findsNWidgets(3));
    expect(find.byType(RecipePhotoTile), findsNothing);
    expect(find.byType(DesktopWeekDock), findsOneWidget);

    // 1280px: standard laptop -> 348px master list pane with RecipeListRow
    // and open detail pane wide enough for two-column ingredients (>= 236px).
    // (real 232px sidebar width -> 1048px content -> 691px detail pane).
    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpWidget(
      _wrapApp(
        scopeKey: const ValueKey('w-1280'),
        db: db,
        shellContentWidth: 1280 - DesktopMetrics.sidebarWidth,
        child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
      ),
    );
    await _settle(tester);

    expect(tester.takeException(), isNull);
    final size1280 =
        tester.getSize(find.byKey(const ValueKey('recipe-list-master-pane')));
    expect(size1280.width, closeTo(348.0, 0.5));
    expect(find.byType(RecipeListRow), findsNWidgets(3));
    expect(find.byType(RecipePhotoTile), findsNothing);
    final rowSize = tester.getSize(find.byKey(const ValueKey('r1')));
    expect(rowSize.height, greaterThanOrEqualTo(60.0));
    final detailSize1280 =
        tester.getSize(find.byKey(const ValueKey('recipe-list-detail-pane')));
    expect(detailSize1280.width, greaterThanOrEqualTo(640.0));

    // 1920px: wide window -> 760px master list pane with RecipePhotoTile grid.
    tester.view.physicalSize = const Size(1920, 1080);
    await tester.pumpWidget(
      _wrapApp(
        scopeKey: const ValueKey('w-1920'),
        db: db,
        shellContentWidth: 1920 - DesktopMetrics.sidebarWidth,
        child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
      ),
    );
    await _settle(tester);

    expect(tester.takeException(), isNull);
    final size1920 =
        tester.getSize(find.byKey(const ValueKey('recipe-list-master-pane')));
    expect(size1920.width, closeTo(760.0, 0.5));
    expect(find.byType(RecipePhotoTile), findsNWidgets(3));
    expect(find.byType(RecipeListRow), findsNothing);
    final tileSize = tester.getSize(find.byKey(const ValueKey('r1')));
    expect(tileSize.width, greaterThanOrEqualTo(RecipePhotoTile.minTileWidth));
    final detailSize1920 =
        tester.getSize(find.byKey(const ValueKey('recipe-list-detail-pane')));
    expect(detailSize1920.width, greaterThanOrEqualTo(640.0));

    await _closeDb(tester, db);
  });

  testWidgets('quick filter chip (Under 30 min), sort, and keyboard navigation work',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'fast',
        title: 'Quick Omelette',
        prepMinutes: 5,
        cookMinutes: 5,
        steps: ['Whisk and cook eggs'],
      );
      await _seedRecipe(
        db,
        id: 'slow',
        title: 'Slow Brisket',
        prepMinutes: 30,
        cookMinutes: 240,
        steps: ['Smoke brisket low and slow'],
      );
    });

    await tester.pumpWidget(
      _wrapApp(
        db: db,
        shellContentWidth: 1280 - DesktopMetrics.sidebarWidth,
        child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
      ),
    );
    await _settle(tester);

    expect(find.byType(RecipeListRow), findsNWidgets(2));
    // First recipe alphabetically is auto-selected.
    expect(
      tester.widget<RecipeListRow>(find.byKey(const ValueKey('fast'))).active,
      isTrue,
    );

    // ArrowDown moves active selection to Slow Brisket.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await _settle(tester);
    expect(
      tester.widget<RecipeListRow>(find.byKey(const ValueKey('slow'))).active,
      isTrue,
    );
    expect(find.text('Smoke brisket low and slow'), findsOneWidget);

    // Under 30 min quick chip filters out Slow Brisket.
    await tester.tap(find.byKey(const ValueKey('desktop-quick-filter-chip')));
    await _settle(tester);
    expect(find.byType(RecipeListRow), findsOneWidget);
    expect(find.byKey(const ValueKey('fast')), findsOneWidget);
    expect(find.byKey(const ValueKey('slow')), findsNothing);

    // Tapping again restores both recipes.
    await tester.tap(find.byKey(const ValueKey('desktop-quick-filter-chip')));
    await _settle(tester);
    expect(find.byType(RecipeListRow), findsNWidgets(2));

    await _closeDb(tester, db);
  });

  testWidgets('dragging a recipe from list onto DesktopWeekDock schedules it with 6s Undo',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'pasta',
        title: 'Lemon Pasta',
        prepMinutes: 10,
        cookMinutes: 12,
      );
    });

    await tester.pumpWidget(
      _wrapApp(
        db: db,
        shellContentWidth: 1280 - DesktopMetrics.sidebarWidth,
        child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
      ),
    );
    await _settle(tester);

    final sourceCenter = tester.getCenter(find.byKey(const ValueKey('pasta')));
    final targetCell = find.byKey(const ValueKey('week-dock-day-2026-12-31'));
    expect(targetCell, findsOneWidget);
    final targetCenter = tester.getCenter(targetCell);

    final gesture = await tester.startGesture(sourceCenter);
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(sourceCenter + const Offset(0, 30));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.moveTo(targetCenter);
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.up();
    await _settle(tester);

    final planned = await tester.runAsync(
      () => db.mealPlanDao.getMealPlansForDateRange(
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 1),
      ),
    );
    expect(planned, hasLength(1));
    expect(planned!.first.recipeId, 'pasta');
    expect(planned.first.mealType, 'Dinner');

    // Undo snackbar is visible and restores the empty day on tap.
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await _settle(tester);

    final afterUndo = await tester.runAsync(
      () => db.mealPlanDao.getMealPlansForDateRange(
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 1),
      ),
    );
    expect(afterUndo, isEmpty);

    // 1920px wide tile drag onto DesktopWeekDock also schedules a meal.
    tester.view.physicalSize = const Size(1920, 1080);
    await tester.pumpWidget(
      _wrapApp(
        scopeKey: const ValueKey('drag-wide-1920'),
        db: db,
        shellContentWidth: 1920 - DesktopMetrics.sidebarWidth,
        child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
      ),
    );
    await _settle(tester);

    final tileCenter = tester.getCenter(find.byKey(const ValueKey('pasta')));
    final wideTarget = tester.getCenter(
      find.byKey(const ValueKey('week-dock-day-2026-12-31')),
    );
    final wideGesture = await tester.startGesture(tileCenter);
    await tester.pump(const Duration(milliseconds: 50));
    await wideGesture.moveTo(tileCenter + const Offset(0, 30));
    await tester.pump(const Duration(milliseconds: 50));
    await wideGesture.moveTo(wideTarget);
    await tester.pump(const Duration(milliseconds: 50));
    await wideGesture.up();
    await _settle(tester);

    final plannedWide = await tester.runAsync(
      () => db.mealPlanDao.getMealPlansForDateRange(
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 1),
      ),
    );
    expect(plannedWide, hasLength(1));
    expect(plannedWide!.first.recipeId, 'pasta');

    await _closeDb(tester, db, drainSnackbars: true);
  });

  testWidgets(
      'Del trashes editable recipe with 6s Undo and still blocks read-only shared recipes',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await db.into(db.cookbooks).insertOnConflictUpdate(
            CookbooksCompanion.insert(
              id: 'shared_ro',
              name: 'Friend Book',
              sharedOwnerId: const drift.Value('owner1'),
            ),
          );
      await _seedRecipe(
        db,
        id: 'own_home',
        cookbookId: 'cb1',
        title: 'Bolognese Home',
        steps: ['Simmer sauce'],
      );
      await _seedRecipe(
        db,
        id: 'own_other',
        cookbookId: 'cb1',
        title: 'Caesar Salad',
        steps: ['Toss romaine'],
      );
      await _seedRecipe(
        db,
        id: 'ro_chef',
        cookbookId: 'shared_ro',
        title: 'Bolognese Chef',
        steps: ['Slow braise'],
      );
      await db.recipeDao.pairRecipes('own_home', 'ro_chef');
    });

    SharedPreferences.setMockInitialValues({
      'collabCookbookPerms': jsonEncode({'shared_ro': 'read'}),
    });
    await tester.runAsync(() => CollabService.instance.load());

    await tester.pumpWidget(
      _wrapApp(
        db: db,
        shellContentWidth: 1280 - DesktopMetrics.sidebarWidth,
        child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
      ),
    );
    await _settle(tester);

    // Select editable Caesar Salad and press Del -> trashed immediately with Undo.
    await tester.tap(find.byKey(const ValueKey('own_other')));
    await _settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester);

    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('own_other')),
      isNull,
    );
    expect(find.text('Undo'), findsOneWidget);

    // Tap Undo -> Caesar Salad is restored.
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('own_other')),
      isNotNull,
    );
    await _drainSnackbars(tester);

    // Select paired own_home, switch to read-only partner ro_chef, press Del.
    await tester.tap(find.byKey(const ValueKey('own_home')));
    await _settle(tester);
    await tester.tap(
      find.descendant(of: find.byType(VersionSwitch), matching: find.text('Chef')),
    );
    await _settle(tester);
    expect(find.text('Slow braise'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester);

    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('ro_chef')),
      isNotNull,
    );
    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('own_home')),
      isNotNull,
    );
    expect(find.textContaining('only view this cookbook'), findsOneWidget);

    await _closeDb(tester, db, drainSnackbars: true);
  });

  testWidgets('Ctrl+J hides and shows DesktopWeekDock', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'r1', title: 'Herb Chicken');
    });

    await tester.pumpWidget(
      _wrapApp(
        db: db,
        shellContentWidth: 1280 - DesktopMetrics.sidebarWidth,
        child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
      ),
    );
    await _settle(tester);

    expect(find.byKey(const ValueKey('week-dock-open')), findsOneWidget);
    expect(find.byKey(const ValueKey('week-dock-collapsed')), findsNothing);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester);

    expect(find.byKey(const ValueKey('week-dock-collapsed')), findsOneWidget);
    expect(find.byKey(const ValueKey('week-dock-open')), findsNothing);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester);

    expect(find.byKey(const ValueKey('week-dock-open')), findsOneWidget);

    await _closeDb(tester, db);
  });

  testWidgets('German locale renders cleanly at 1024px, 1280px, and 1920px with zero overflow',
      (tester) async {
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'de1',
        title: 'Geschmorte Rinderrouladen mit Rotkohl',
        prepMinutes: 25,
        cookMinutes: 90,
        steps: ['Langsam schmoren und servieren'],
      );
      await _seedRecipe(
        db,
        id: 'de2',
        title: 'Schnelle Kartoffelsuppe',
        prepMinutes: 10,
        cookMinutes: 15,
        steps: ['Kartoffeln weich kochen'],
      );
      await db.recipeDao.pairRecipes('de2', 'de1');
    });

    for (final width in [1024.0, 1280.0, 1920.0]) {
      tester.view.physicalSize = Size(width, 960);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        _wrapApp(
          scopeKey: ValueKey('de-$width'),
          db: db,
          locale: const Locale('de'),
          shellContentWidth: width -
              (width < 1180
                  ? DesktopMetrics.sidebarCollapsedWidth
                  : DesktopMetrics.sidebarWidth),
          child: const RecipeListScreen(cookbookId: 'cb1', title: 'Alle Rezepte'),
        ),
      );
      await _settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Unter 30 Min.'), findsOneWidget);
      expect(find.text('Filter'), findsOneWidget);
    }

    await _closeDb(tester, db);
  });

  testWidgets('phone (<900px) layout remains untouched without split pane or week dock',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'p1', title: 'Berry Smoothie');
      await _seedRecipe(db, id: 'p2', title: 'Avocado Toast');
    });

    await tester.pumpWidget(
      _wrapApp(
        db: db,
        child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
      ),
    );
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(DesktopWeekDock), findsNothing);
    expect(find.byType(MasterDetailLayout), findsNothing);
    expect(find.byType(RecipePhotoTile), findsNothing);
    expect(find.byType(TouchSearchField), findsOneWidget);
    expect(find.byType(RecipeGridCard), findsNWidgets(2));

    await _closeDb(tester, db);
  });

  testWidgets('dark mode renders cleanly at 1280px and 1920px, and empty read-only cookbook hides Add recipe',
      (tester) async {
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'd1', title: 'Midnight Ramen', isFavorite: true);
      await _seedRecipe(db, id: 'd2', title: 'Crispy Tofu');
      await db.into(db.cookbooks).insertOnConflictUpdate(
            CookbooksCompanion.insert(
              id: 'shared_empty_ro',
              name: 'View Only Empty',
              sharedOwnerId: const drift.Value('owner1'),
            ),
          );
    });

    SharedPreferences.setMockInitialValues({
      'collabCookbookPerms': jsonEncode({'shared_empty_ro': 'read'}),
    });
    await tester.runAsync(() => CollabService.instance.load());

    for (final size in [const Size(1280, 900), const Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        _wrapApp(
          scopeKey: ValueKey('dark-${size.width}'),
          db: db,
          dark: true,
          shellContentWidth: size.width - DesktopMetrics.sidebarWidth,
          child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
        ),
      );
      await _settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(DesktopWeekDock), findsOneWidget);
      if (size.width >= 1800) {
        expect(find.byType(RecipePhotoTile), findsNWidgets(2));
      } else {
        expect(find.byType(RecipeListRow), findsNWidgets(2));
      }
    }

    // Empty read-only shared cookbook hides the "Add recipe" button.
    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpWidget(
      _wrapApp(
        scopeKey: const ValueKey('ro-empty'),
        db: db,
        dark: true,
        selectedCookbookId: 'shared_empty_ro',
        shellContentWidth: 1280 - DesktopMetrics.sidebarWidth,
        child: const RecipeListScreen(
          cookbookId: 'shared_empty_ro',
          title: 'View Only Empty',
        ),
      ),
    );
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(FilledButton), findsNothing);

    await _closeDb(tester, db);
  });

  testWidgets(
      'multi-select Del trashes selected editable recipes with 6s Undo, updates detail pane, skips add-only/read-only, and guards modified keys',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'a_pasta', title: 'Alfredo Pasta', steps: ['Boil fettuccine']);
      await _seedRecipe(db, id: 'b_soup', title: 'Broccoli Soup', steps: ['Blend florets']);
      await _seedRecipe(db, id: 'c_salad', title: 'Cobb Salad', steps: ['Arrange greens']);
      await db.into(db.cookbooks).insertOnConflictUpdate(
            CookbooksCompanion.insert(
              id: 'cb_add',
              name: 'Add Only Book',
              sharedOwnerId: const drift.Value('owner1'),
            ),
          );
      await _seedRecipe(db, id: 'add_1', cookbookId: 'cb_add', title: 'Add Only Pie', steps: ['Bake']);
    });

    SharedPreferences.setMockInitialValues({
      'collabCookbookPerms': jsonEncode({'cb_add': 'add'}),
    });
    await tester.runAsync(() => CollabService.instance.load());

    await tester.pumpWidget(
      _wrapApp(
        scopeKey: const ValueKey('multi-del-own'),
        db: db,
        shellContentWidth: 1280 - DesktopMetrics.sidebarWidth,
        child: const RecipeListScreen(cookbookId: 'cb1', title: 'Everyday'),
      ),
    );
    await _settle(tester);

    // Open Alfredo Pasta explicitly so _selectedRecipeId == 'a_pasta'.
    await tester.tap(find.byKey(const ValueKey('a_pasta')));
    await _settle(tester);
    expect(find.text('Boil fettuccine'), findsOneWidget);

    // Modifier guards: Alt+ArrowDown, Ctrl+Delete, and Ctrl+Shift+A are ignored.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await _settle(tester, rounds: 2);
    expect(
      tester.widget<RecipeListRow>(find.byKey(const ValueKey('a_pasta'))).active,
      isTrue,
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.delete);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.delete);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);
    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('a_pasta')),
      isNotNull,
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);
    expect(
      tester.widget<RecipeListRow>(find.byKey(const ValueKey('a_pasta'))).selecting,
      isFalse,
    );

    // Multi-select Alfredo Pasta + Broccoli Soup via Ctrl-click, then press Del.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.tap(find.byKey(const ValueKey('a_pasta')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('b_soup')));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 3);

    expect(
      tester.widget<RecipeListRow>(find.byKey(const ValueKey('a_pasta'))).selected,
      isTrue,
    );
    expect(
      tester.widget<RecipeListRow>(find.byKey(const ValueKey('b_soup'))).selected,
      isTrue,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester);

    // Both selected recipes are trashed, Cobb Salad stays live, and detail pane
    // advances off trashed Alfredo Pasta to Cobb Salad.
    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('a_pasta')),
      isNull,
    );
    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('b_soup')),
      isNull,
    );
    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('c_salad')),
      isNotNull,
    );
    expect(find.text('Arrange greens'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    // Undo restores both trashed recipes.
    await tester.tap(find.text('Undo'));
    await _settle(tester);
    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('a_pasta')),
      isNotNull,
    );
    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('b_soup')),
      isNotNull,
    );
    await _drainSnackbars(tester);

    // Ctrl+A selects all and Del clears the detail pane cleanly when empty.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester);

    expect(find.byKey(const ValueKey('recipe-list-detail-pane')), findsNothing);
    await _drainSnackbars(tester);

    // Multi-select + Del on an 'add'-only shared cookbook skips all recipes.
    await tester.pumpWidget(
      _wrapApp(
        scopeKey: const ValueKey('multi-del-add-only'),
        db: db,
        selectedCookbookId: 'cb_add',
        shellContentWidth: 1280 - DesktopMetrics.sidebarWidth,
        child: const RecipeListScreen(cookbookId: 'cb_add', title: 'Add Only Book'),
      ),
    );
    await _settle(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester);

    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('add_1')),
      isNotNull,
    );
    expect(find.textContaining('only view this cookbook'), findsOneWidget);

    await _closeDb(tester, db, drainSnackbars: true);
  });
}
