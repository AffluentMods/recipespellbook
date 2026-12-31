// © 2026 Affluent Labs LLC. All rights reserved.

import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/cookbook_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/today_provider.dart';
import 'package:recipespellbook/services/pantry_service.dart';
import 'package:recipespellbook/theme/app_colors.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/community/community_screen.dart';
import 'package:recipespellbook/ui/screens/cookbooks/cookbooks_screen.dart';
import 'package:recipespellbook/ui/screens/pantry_cooking/pantry_cooking_screen.dart';
import 'package:recipespellbook/ui/screens/search/search_screen.dart';
import 'package:recipespellbook/ui/screens/settings/settings_screen.dart';
import 'package:recipespellbook/ui/widgets/desktop_week_dock.dart';
import 'package:recipespellbook/ui/widgets/recipe_cards.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester, {int rounds = 5}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _drainSnackbars(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
}

Future<void> _close(WidgetTester tester, AppDatabase db) async {
  await _drainSnackbars(tester);
  await tester.pumpWidget(const SizedBox());
  await _settle(tester, rounds: 2);
  await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
}

Future<AppDatabase> _seedDb(WidgetTester tester) async {
  final db = await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(
          id: 'cb1',
          name: 'Weeknight Favorites',
        ));
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(
          id: 'cb2',
          name: 'Sunday Baking & Sweets',
        ));

    Future<void> addRecipe(
      String id,
      String title,
      List<(String, String?, String?)> ings, {
      String cookbookId = 'cb1',
    }) async {
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: id,
            cookbookId: cookbookId,
            title: title,
            prepTimeMinutes: const drift.Value(10),
            cookTimeMinutes: const drift.Value(20),
          ));
      for (var i = 0; i < ings.length; i++) {
        await db.into(db.ingredients).insert(IngredientsCompanion.insert(
              id: '${id}_$i',
              recipeId: id,
              sortOrder: i,
              name: ings[i].$1,
              amount: drift.Value(ings[i].$2),
              unit: drift.Value(ings[i].$3),
            ));
      }
    }

    await addRecipe('r1', 'Garlic Herb Omelette', [
      ('eggs', '3', null),
      ('butter', '1', 'tbsp'),
      ('salt', null, null),
    ]);
    await addRecipe('r2', 'Buttermilk Pancakes', [
      ('flour', '1', 'cup'),
      ('eggs', '2', null),
      ('milk', '1', 'cup'),
    ]);
    await addRecipe('r3', 'Crispy Potato Hash', [
      ('eggs', '2', null),
      ('butter', '1', 'tbsp'),
      ('potatoes', '2', null),
    ]);
    await addRecipe('r4', 'Warm Cinnamon Toast', [
      ('butter', '1', 'tbsp'),
      ('flour', '1', 'cup'),
      ('cinnamon', '1', 'tsp'),
    ], cookbookId: 'cb2');
    return db;
  });
  return db!;
}

class _FixedTodayNotifier extends TodayNotifier {
  final DateTime value;
  _FixedTodayNotifier(this.value);

  @override
  DateTime build() => value;
}

Widget _wrap({
  required AppDatabase db,
  required Widget home,
  Locale locale = const Locale('en'),
  bool dark = false,
  String? selectedCookbookId = 'cb1',
  DateTime? today,
}) {
  final theme = dark
      ? AppTheme.darkTheme(AppColorTheme.values.first)
      : AppTheme.lightTheme(AppColorTheme.values.first);
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(path: '/recipe/:id', builder: (_, s) => Scaffold(body: Text('Recipe ${s.pathParameters['id']}'))),
      GoRoute(path: '/recipe/:id/edit', builder: (_, _) => const Scaffold(body: Text('Edit'))),
      GoRoute(path: '/cookbook/:id/edit', builder: (_, _) => const Scaffold(body: Text('CookbookEdit'))),
      GoRoute(path: '/cookbooks', builder: (_, _) => const Scaffold(body: Text('Cookbooks'))),
      GoRoute(path: '/community/my-publications', builder: (_, _) => const Scaffold(body: Text('MyPubs'))),
      GoRoute(path: '/community/publish', builder: (_, _) => const Scaffold(body: Text('Publish'))),
      GoRoute(path: '/community/:id', builder: (_, _) => const Scaffold(body: Text('CommunityDetail'))),
      GoRoute(path: '/settings/account', builder: (_, _) => const Scaffold(body: Text('Account'))),
      GoRoute(path: '/settings/appearance', builder: (_, _) => const Scaffold(body: Text('Appearance'))),
      GoRoute(path: '/upgrade', builder: (_, _) => const Scaffold(body: Text('Upgrade'))),
    ],
  );
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      selectedCookbookIdProvider.overrideWith((ref) => selectedCookbookId),
      if (today != null) todayProvider.overrideWith(() => _FixedTodayNotifier(today)),
    ],
    child: MaterialApp.router(
      locale: locale,
      theme: theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

MockClient _mockCommunityClient() => MockClient((request) async {
      final path = request.url.path;
      if (path == '/v1/community/recipes') {
        return http.Response(
          jsonEncode({
            'recipes': [
              {
                'id': 'cr1',
                'title': 'Hausgemachte Kuerbissuppe mit geroesteten Kernen',
                'prepTimeMinutes': 15,
                'cookTimeMinutes': 30,
                'cookbook': {
                  'id': 'pub1',
                  'title': 'Herbstkueche',
                  'publisherName': 'Chef Ada',
                  'isSingleRecipe': false,
                },
              },
              {
                'id': 'cr2',
                'title': 'Sauerteigbrot vom Blech',
                'prepTimeMinutes': 20,
                'cookTimeMinutes': 45,
                'cookbook': {
                  'id': 'pub1',
                  'title': 'Herbstkueche',
                  'publisherName': 'Chef Ada',
                  'isSingleRecipe': false,
                },
              },
              {
                'id': 'cr3',
                'title': 'Zitronen-Ricotta-Pasta',
                'prepTimeMinutes': 10,
                'cookTimeMinutes': 15,
                'cookbook': {
                  'id': 'pub2',
                  'title': 'Schnelle Feierabendkueche',
                  'publisherName': 'Chef Ben',
                  'isSingleRecipe': false,
                },
              },
            ],
            'page': 1,
            'total': 3,
            'totalPages': 1,
          }),
          200,
        );
      }
      if (path == '/v1/community' ||
          path == '/v1/community/publications' ||
          path == '/v1/community/browse') {
        return http.Response(
          jsonEncode({
            'publications': [
              {
                'id': 'pub1',
                'title': 'Herbstkueche fuer jeden Tag',
                'recipeCount': 18,
                'downloadCount': 42,
                'isSingleRecipe': false,
                'publisher': {'id': 'u1', 'displayName': 'Chef Ada'},
              },
              {
                'id': 'pub2',
                'title': 'Schnelle Feierabendkueche',
                'recipeCount': 12,
                'downloadCount': 19,
                'isSingleRecipe': false,
                'publisher': {'id': 'u2', 'displayName': 'Chef Ben'},
              },
              {
                'id': 'pub3',
                'title': 'Wochenend-Backbuch',
                'recipeCount': 24,
                'downloadCount': 31,
                'isSingleRecipe': false,
                'publisher': {'id': 'u3', 'displayName': 'Chef Clara'},
              },
            ],
            'page': 1,
            'total': 3,
            'totalPages': 1,
          }),
          200,
        );
      }
      return http.Response('{}', 200);
    });

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('de');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'pantry_items': jsonEncode(['eggs', 'butter', 'flour']),
      kWeekDockVisiblePrefKey: true,
    });
    PantryService.resetForTesting();
  });

  testWidgets(
      'PantryCookingScreen desktop renders Kitchen Table surfaces and multi-column grid at 1280px & 1920px (EN/DE, light/dark) and leaves phone untouched',
      (tester) async {
    final db = await _seedDb(tester);

    for (final cfg in [
      (const Size(1280, 900), const Locale('en'), false, 2),
      (const Size(1920, 1080), const Locale('de'), true, 3),
    ]) {
      tester.view.physicalSize = cfg.$1;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(
        db: db,
        home: const PantryCookingScreen(),
        locale: cfg.$2,
        dark: cfg.$3,
        selectedCookbookId: null,
      ));
      await _settle(tester, rounds: 6);

      expect(find.byKey(const ValueKey('pantry-cooking-desktop')), findsOneWidget);
      expect(find.byKey(const ValueKey('pantry-desktop-side-panel')), findsOneWidget);
      expect(find.byKey(ValueKey('pantry-desktop-grid-${cfg.$4}')), findsOneWidget);
      expect(find.text('Garlic Herb Omelette'), findsOneWidget);

      final scaffold = tester.widget<Scaffold>(find.byKey(const ValueKey('pantry-cooking-desktop')));
      final ctx = tester.element(find.byKey(const ValueKey('pantry-cooking-desktop')));
      expect(scaffold.backgroundColor, ctx.appColors.desktopPage);

      final panel = tester.widget<Material>(find.byKey(const ValueKey('pantry-desktop-side-panel')));
      expect(panel.color, ctx.appColors.desktopWell);
      expect(tester.takeException(), isNull);
    }

    // Phone (<900px) remains untouched without desktop side panel.
    tester.view.physicalSize = const Size(420, 900);
    await tester.pumpWidget(_wrap(
      db: db,
      home: const PantryCookingScreen(),
      selectedCookbookId: null,
    ));
    await _settle(tester, rounds: 6);
    expect(find.byKey(const ValueKey('pantry-cooking-desktop')), findsNothing);
    expect(find.byKey(const ValueKey('pantry-desktop-side-panel')), findsNothing);
    expect(tester.takeException(), isNull);

    await _close(tester, db);
  });

  testWidgets(
      'CommunityScreen desktop renders Kitchen Table surfaces cleanly at 1280px & 1920px (EN/DE, light/dark) and leaves phone untouched',
      (tester) async {
    final db = await _seedDb(tester);
    final client = _mockCommunityClient();

    await http.runWithClient(() async {
      for (final cfg in [
        (const Size(1280, 900), const Locale('en'), false),
        (const Size(1920, 1080), const Locale('de'), true),
      ]) {
        tester.view.physicalSize = cfg.$1;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_wrap(
          db: db,
          home: const CommunityScreen(),
          locale: cfg.$2,
          dark: cfg.$3,
        ));
        await _settle(tester, rounds: 6);

        expect(find.byKey(const ValueKey('community-desktop')), findsOneWidget);
        expect(find.byKey(const ValueKey('community-desktop-filter-well')), findsOneWidget);
        expect(find.text('Hausgemachte Kuerbissuppe mit geroesteten Kernen'), findsOneWidget);

        final scaffold = tester.widget<Scaffold>(find.byKey(const ValueKey('community-desktop')));
        final ctx = tester.element(find.byKey(const ValueKey('community-desktop')));
        expect(scaffold.backgroundColor, ctx.appColors.desktopPage);
        expect(tester.takeException(), isNull);
      }

      // Phone (<900px) remains untouched.
      tester.view.physicalSize = const Size(420, 900);
      await tester.pumpWidget(_wrap(
        db: db,
        home: const CommunityScreen(),
      ));
      await _settle(tester, rounds: 6);
      expect(find.byKey(const ValueKey('community-desktop')), findsNothing);
      expect(tester.takeException(), isNull);
    }, () => client);

    await _close(tester, db);
  });

  testWidgets(
      'SettingsScreen desktop renders Kitchen Table rail & well cards at 1280px & 1920px (EN/DE, light/dark) and leaves phone untouched',
      (tester) async {
    final db = await _seedDb(tester);

    for (final cfg in [
      (const Size(1280, 900), const Locale('en'), false),
      (const Size(1920, 1080), const Locale('de'), true),
    ]) {
      tester.view.physicalSize = cfg.$1;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(
        db: db,
        home: const SettingsScreen(),
        locale: cfg.$2,
        dark: cfg.$3,
      ));
      await _settle(tester, rounds: 5);

      expect(find.byKey(const ValueKey('settings-desktop')), findsOneWidget);
      expect(find.byKey(const ValueKey('settings-desktop-rail')), findsOneWidget);

      final scaffold = tester.widget<Scaffold>(find.byKey(const ValueKey('settings-desktop')));
      final rail = tester.widget<ColoredBox>(find.byKey(const ValueKey('settings-desktop-rail')));
      final ctx = tester.element(find.byKey(const ValueKey('settings-desktop')));
      expect(scaffold.backgroundColor, ctx.appColors.desktopPage);
      expect(rail.color, ctx.appColors.desktopWell);
      expect(tester.takeException(), isNull);
    }

    // Phone (<900px) remains untouched without desktop rail.
    tester.view.physicalSize = const Size(420, 900);
    await tester.pumpWidget(_wrap(
      db: db,
      home: const SettingsScreen(),
    ));
    await _settle(tester, rounds: 4);
    expect(find.byKey(const ValueKey('settings-desktop')), findsNothing);
    expect(find.byKey(const ValueKey('settings-desktop-rail')), findsNothing);
    expect(tester.takeException(), isNull);

    await _close(tester, db);
  });

  testWidgets(
      'SearchScreen desktop shows Kitchen Table surface + DesktopWeekDock, drags a search result onto a day with Undo, and leaves phone untouched',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final db = await _seedDb(tester);
    final fixedToday = DateTime(2026, 12, 30);

    // 1280px light English: verify dock + drag search result onto day with Undo.
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      db: db,
      home: const SearchScreen(initialQuery: 'Omelette'),
      today: fixedToday,
    ));
    await _settle(tester, rounds: 6);

    expect(find.byKey(const ValueKey('search-desktop')), findsOneWidget);
    expect(find.byType(DesktopWeekDock), findsOneWidget);
    expect(find.byKey(const ValueKey('week-dock-open')), findsOneWidget);
    expect(find.byType(RecipeListRow), findsOneWidget);

    final rowFinder = find.byType(RecipeListRow).first;
    final dayCellFinder = find.byKey(const ValueKey('week-dock-day-2026-12-30'));
    expect(dayCellFinder, findsOneWidget);

    final drag = await tester.startGesture(tester.getCenter(rowFinder));
    await tester.pump(const Duration(milliseconds: 60));
    await drag.moveTo(tester.getCenter(dayCellFinder));
    await tester.pump(const Duration(milliseconds: 60));
    await drag.up();
    await _settle(tester, rounds: 5);

    final plansAfterDrop = await tester.runAsync(
      () => db.mealPlanDao.getMealPlansForDateRange(
        DateTime(2026, 12, 28),
        DateTime(2027, 1, 3),
      ),
    );
    expect(plansAfterDrop!.length, 1);
    expect(plansAfterDrop.first.recipeId, 'r1');

    // Undo snackbar removes the scheduled meal.
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await _settle(tester, rounds: 4);

    final plansAfterUndo = await tester.runAsync(
      () => db.mealPlanDao.getMealPlansForDateRange(
        DateTime(2026, 12, 28),
        DateTime(2027, 1, 3),
      ),
    );
    expect(plansAfterUndo!, isEmpty);

    // Ctrl+J toggles DesktopWeekDock cleanly once (open -> collapsed -> open).
    // Clear focus from search TextField first so Ctrl+J is not blocked by EditableText.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);
    expect(find.byKey(const ValueKey('week-dock-collapsed')), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyJ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 2);
    expect(find.byKey(const ValueKey('week-dock-open')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 1920px German dark mode check.
    tester.view.physicalSize = const Size(1920, 1080);
    await tester.pumpWidget(_wrap(
      db: db,
      home: const SearchScreen(initialQuery: 'Omelette'),
      locale: const Locale('de'),
      dark: true,
      today: fixedToday,
    ));
    await _settle(tester, rounds: 6);
    expect(find.byType(DesktopWeekDock), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Phone (<900px) has NO DesktopWeekDock.
    tester.view.physicalSize = const Size(420, 900);
    await tester.pumpWidget(_wrap(
      db: db,
      home: const SearchScreen(initialQuery: 'Omelette'),
      today: fixedToday,
    ));
    await _settle(tester, rounds: 6);
    expect(find.byType(DesktopWeekDock), findsNothing);
    expect(find.byKey(const ValueKey('search-desktop')), findsNothing);
    expect(tester.takeException(), isNull);

    await _close(tester, db);
  });

  testWidgets(
      'CookbooksScreen desktop shows Kitchen Table cards + DesktopWeekDock at 1280px & 1920px (EN/DE, light/dark) and leaves phone untouched',
      (tester) async {
    final db = await _seedDb(tester);
    final fixedToday = DateTime(2026, 12, 30);

    for (final cfg in [
      (const Size(1280, 900), const Locale('en'), false),
      (const Size(1920, 1080), const Locale('de'), true),
    ]) {
      tester.view.physicalSize = cfg.$1;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(
        db: db,
        home: const CookbooksScreen(),
        locale: cfg.$2,
        dark: cfg.$3,
        today: fixedToday,
      ));
      await _settle(tester, rounds: 6);

      expect(find.byKey(const ValueKey('cookbooks-desktop')), findsOneWidget);
      expect(find.byType(DesktopWeekDock), findsOneWidget);
      expect(find.text('Weeknight Favorites'), findsOneWidget);
      expect(find.text('Sunday Baking & Sweets'), findsOneWidget);

      final scaffold = tester.widget<Scaffold>(find.byKey(const ValueKey('cookbooks-desktop')));
      final ctx = tester.element(find.byKey(const ValueKey('cookbooks-desktop')));
      expect(scaffold.backgroundColor, ctx.appColors.desktopPage);
      expect(tester.takeException(), isNull);
    }

    // Phone (<900px) has NO DesktopWeekDock.
    tester.view.physicalSize = const Size(420, 900);
    await tester.pumpWidget(_wrap(
      db: db,
      home: const CookbooksScreen(),
      today: fixedToday,
    ));
    await _settle(tester, rounds: 6);
    expect(find.byKey(const ValueKey('cookbooks-desktop')), findsNothing);
    expect(find.byType(DesktopWeekDock), findsNothing);
    expect(tester.takeException(), isNull);

    await _close(tester, db);
  });

  testWidgets('all five Step 9 screens render cleanly at 1024px in German with zero overflow',
      (tester) async {
    final db = await _seedDb(tester);
    final client = _mockCommunityClient();
    final fixedToday = DateTime(2026, 12, 30);
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await http.runWithClient(() async {
      for (final screen in [
        const PantryCookingScreen(),
        const CommunityScreen(),
        const SettingsScreen(),
        const SearchScreen(initialQuery: 'Omelette'),
        const CookbooksScreen(),
      ]) {
        await tester.pumpWidget(_wrap(
          db: db,
          home: screen,
          locale: const Locale('de'),
          selectedCookbookId: screen is PantryCookingScreen ? null : 'cb1',
          today: fixedToday,
        ));
        await _settle(tester, rounds: 5);
        expect(tester.takeException(), isNull, reason: 'Overflow or error on ${screen.runtimeType} at 1024px DE');
      }
    }, () => client);

    await _close(tester, db);
  });
}
