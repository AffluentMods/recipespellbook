// © 2026 Affluent Labs LLC. All rights reserved.

import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/services/cooking_service.dart';
import 'package:recipespellbook/theme/app_colors.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/theme/tokens.dart';
import 'package:recipespellbook/ui/widgets/cooking_mode_screen.dart';
import 'package:recipespellbook/ui/widgets/recipe_image.dart' show FileExistsCache;
import 'package:recipespellbook/utils/unit_conversion.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal valid 1x1 PNG bytes for testing real photo rendering cleanly.
const _tinyPng = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53, 0xDE, 0x00, 0x00, 0x00,
  0x0C, 0x49, 0x44, 0x41, 0x54, 0x08, 0xD7, 0x63, 0xF8, 0xCF, 0xC0, 0x00,
  0x00, 0x03, 0x01, 0x01, 0x00, 0x18, 0xDD, 0x8D, 0xB0, 0x00, 0x00, 0x00,
  0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
];

void _fakePlatform() {
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  for (final name in ['toggle', 'isEnabled']) {
    messenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.$name',
      (_) async => const StandardMessageCodec().encodeMessage(<Object?>[false]),
    );
  }
}

Future<void> _settle(WidgetTester tester, {int rounds = 5}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Future<AppDatabase> _seedDb(
  WidgetTester tester, {
  String? recipePhotoPath,
  String? stepPhotoPath,
}) async {
  return (await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.cookbooks).insert(
          CookbooksCompanion.insert(id: 'cb1', name: 'Test Cookbook'),
        );
    await db.into(db.recipes).insert(
          RecipesCompanion.insert(
            id: 'r1',
            cookbookId: 'cb1',
            title: 'Herb Roast Chicken',
            servings: const drift.Value('4 servings'),
            imagePath: drift.Value(recipePhotoPath),
          ),
        );

    final ingredients = [
      ('h1', 'For the Marinade', null, null, '__header__'),
      ('i_olive', 'olive oil', '2', 'tbsp', null),
      ('i_garlic', 'garlic cloves', '4', null, null),
      ('h2', 'For the Glaze', null, null, '__header__'),
      ('i_honey', 'honey', '1', 'tbsp', null),
      ('i_sesame', 'sesame oil', '1', 'tsp', null),
    ];
    for (var i = 0; i < ingredients.length; i++) {
      final (id, name, amount, unit, notes) = ingredients[i];
      await db.into(db.ingredients).insert(
            IngredientsCompanion.insert(
              id: id,
              recipeId: 'r1',
              sortOrder: i,
              name: name,
              amount: drift.Value(amount),
              unit: drift.Value(unit),
              notes: drift.Value(notes),
            ),
          );
    }

    final steps = [
      ('sh1', 'For the Marinade', '__header__', null),
      ('s1', 'Rub the chicken with olive oil and garlic cloves.', 'Pat the skin dry first.', stepPhotoPath),
      ('sh2', 'For the Glaze', '__header__', null),
      ('s2', 'Brush with honey and roast for 10 minutes until golden.', null, null),
      ('s3', 'Finish with sesame oil and rest before carving.', null, null),
    ];
    for (var i = 0; i < steps.length; i++) {
      final (id, instruction, notes, imagePath) = steps[i];
      await db.into(db.steps).insert(
            StepsCompanion.insert(
              id: id,
              recipeId: 'r1',
              sortOrder: i,
              instruction: instruction,
              notes: drift.Value(notes),
              imagePath: drift.Value(imagePath),
            ),
          );
    }
    return db;
  }))!;
}

Future<void> _tearDownDb(WidgetTester tester, AppDatabase db, {GoRouter? router}) async {
  await tester.pumpWidget(const SizedBox());
  await _settle(tester, rounds: 3);
  router?.dispose();
  await tester.runAsync(
    () => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}),
  );
}

Color? _rowBg(WidgetTester tester, String ingId) {
  final widget = tester.widget<AnimatedContainer>(
    find.byKey(ValueKey('cook-ing-row-$ingId')),
  );
  return (widget.decoration as BoxDecoration?)?.color;
}

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FileExistsCache.clear();
    _fakePlatform();
  });

  testWidgets('launchCookingMode pushes onto root navigator so shell sidebar is hidden',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDb(tester);
    final rootKey = GlobalKey<NavigatorState>();
    final shellKey = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: rootKey,
      initialLocation: '/home',
      routes: [
        ShellRoute(
          navigatorKey: shellKey,
          builder: (context, state, child) => Scaffold(
            body: Row(
              children: [
                const SizedBox(
                  key: Key('shell-sidebar'),
                  width: 232,
                  child: Center(child: Text('SIDEBAR_NAV')),
                ),
                Expanded(child: child),
              ],
            ),
          ),
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => Center(
                child: FilledButton(
                  onPressed: () => launchCookingMode(context, 'r1'),
                  child: const Text('Start cooking'),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp.router(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await _settle(tester);

      // Shell sidebar is visible before launching cooking mode.
      expect(find.byKey(const Key('shell-sidebar')), findsOneWidget);
      expect(find.text('SIDEBAR_NAV'), findsOneWidget);

      await tester.tap(find.text('Start cooking'));
      await _settle(tester, rounds: 7);

      // Cooking mode occupies the root navigator: sidebar is gone.
      expect(find.byKey(const Key('cooking_mode_desktop_scaffold')), findsOneWidget);
      expect(find.byKey(const Key('shell-sidebar')), findsNothing);
      expect(find.text('SIDEBAR_NAV'), findsNothing);

      // Esc closes cooking mode and returns cleanly to the shell with sidebar.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _settle(tester, rounds: 7);
      expect(find.byKey(const Key('cooking_mode_desktop_scaffold')), findsNothing);
      expect(find.byKey(const Key('shell-sidebar')), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db, router: router);
    }
  });

  testWidgets('1280px and 1920px render 2-column Kitchen Table layout with matched highlights, photos, notes, and German locale',
      (tester) async {
    final tmpDir = Directory.systemTemp.createTempSync('cook_mode_photo_test_');
    addTearDown(() => tmpDir.deleteSync(recursive: true));
    final recipePhoto = File('${tmpDir.path}/recipe.png')..writeAsBytesSync(_tinyPng);
    final stepPhoto = File('${tmpDir.path}/step1.png')..writeAsBytesSync(_tinyPng);

    final db = await _seedDb(
      tester,
      recipePhotoPath: recipePhoto.path,
      stepPhotoPath: stepPhoto.path,
    );

    try {
      for (final (width, expectedIngWidth, locale, dark) in [
        (1280.0, 320.0, const Locale('en'), false),
        (1920.0, 400.0, const Locale('de'), true),
      ]) {
        tester.view.physicalSize = Size(width, 960);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [databaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              locale: locale,
              theme: dark
                  ? AppTheme.darkTheme(AppColorTheme.values.first)
                  : AppTheme.lightTheme(AppColorTheme.values.first),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const CookingModeScreen(recipeId: 'r1'),
            ),
          ),
        );
        await _settle(tester, rounds: 6);

        expect(find.byKey(const Key('cooking_mode_desktop_scaffold')), findsOneWidget);
        expect(
          tester.getSize(find.byKey(const Key('cooking_mode_ingredients_column'))).width,
          closeTo(expectedIngWidth, 0.5),
        );

        // Recipe photo, step photo, and step notes are all shown cleanly.
        expect(find.byKey(const Key('cooking_mode_recipe_photo')), findsOneWidget);
        expect(find.byKey(const Key('cooking_mode_step_photo')), findsOneWidget);
        expect(find.byKey(const Key('cooking_mode_step_notes')), findsOneWidget);
        expect(find.text('Pat the skin dry first.'), findsOneWidget);

        // All ingredients and section headers are present in the left column.
        expect(find.text('For the Marinade'), findsOneWidget);
        expect(find.text('For the Glaze'), findsOneWidget);
        expect(
          find.text(locale.languageCode == 'de' ? '2 EL olive oil' : '2 tbsp olive oil'),
          findsOneWidget,
        );
        expect(
          find.text(locale.languageCode == 'de' ? '1 TL sesame oil' : '1 tsp sesame oil'),
          findsOneWidget,
        );

        // Step 1 highlights olive oil and garlic, NOT honey or sesame oil.
        final ctx = tester.element(find.byKey(const Key('cooking_mode_ingredients_column')));
        final tint = ctx.appColors.selectedFill;
        expect(_rowBg(tester, 'i_olive'), tint);
        expect(_rowBg(tester, 'i_garlic'), tint);
        expect(_rowBg(tester, 'i_honey'), Colors.transparent);
        expect(_rowBg(tester, 'i_sesame'), Colors.transparent);
        expect(tester.takeException(), isNull);
      }
    } finally {
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('checking ingredients, keyboard and button navigation, timer chip, and photo-less omission work on desktop',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDb(tester);
    final handle = tester.ensureSemantics();

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CookingModeScreen(recipeId: 'r1'),
          ),
        ),
      );
      await _settle(tester, rounds: 6);

      // No recipe photo -> photo widget omitted cleanly.
      expect(find.byKey(const Key('cooking_mode_recipe_photo')), findsNothing);
      expect(find.byKey(const Key('cooking_mode_step_photo')), findsNothing);

      // Check off an ingredient in the sticky left column.
      final oliveText = find.descendant(
        of: find.byType(ListView),
        matching: find.text('2 tbsp olive oil'),
      );
      expect(
        tester.getSemantics(oliveText),
        isSemantics(hasCheckedState: true, isChecked: false),
      );
      await tester.tap(oliveText);
      await tester.pump();
      expect(
        tester.getSemantics(oliveText),
        isSemantics(hasCheckedState: true, isChecked: true),
      );

      // Advance via ArrowRight -> Step 2 highlights honey (not olive oil or sesame oil).
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settle(tester, rounds: 4);
      final ctx = tester.element(find.byKey(const Key('cooking_mode_ingredients_column')));
      final tint = ctx.appColors.selectedFill;
      expect(_rowBg(tester, 'i_honey'), tint);
      expect(_rowBg(tester, 'i_olive'), Colors.transparent);
      expect(_rowBg(tester, 'i_sesame'), Colors.transparent);

      // Start the inline 10-minute timer chip on Step 2.
      await tester.tap(find.text('Start a 10 min timer'));
      await _settle(tester, rounds: 2);
      expect(find.text('Step 2, 10 min'), findsOneWidget);
      expect(find.byTooltip('Stop timer'), findsOneWidget);

      // Advance via Next button -> Step 3 highlights sesame oil.
      await tester.tap(find.byTooltip('Next'));
      await _settle(tester, rounds: 4);
      expect(_rowBg(tester, 'i_sesame'), tint);
      expect(_rowBg(tester, 'i_honey'), Colors.transparent);

      // Retreat via ArrowLeft -> back to Step 2 with olive oil still checked.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await _settle(tester, rounds: 4);
      expect(_rowBg(tester, 'i_honey'), tint);
      expect(
        tester.getSemantics(oliveText),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      expect(tester.takeException(), isNull);
    } finally {
      handle.dispose();
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('phone (<900px) keeps original mobile cooking mode layout untouched',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDb(tester);
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CookingModeScreen(recipeId: 'r1'),
          ),
        ),
      );
      await _settle(tester, rounds: 6);

      expect(find.byKey(const Key('cooking_mode_desktop_scaffold')), findsNothing);
      expect(find.byKey(const Key('cooking_mode_ingredients_column')), findsNothing);
      expect(find.text('Rub the chicken with olive oil and garlic cloves.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('900px German renders desktop layout with zero overflow and narrow box on wide window falls back cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(900, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDb(tester);
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            locale: const Locale('de'),
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CookingModeScreen(recipeId: 'r1'),
          ),
        ),
      );
      await _settle(tester, rounds: 6);

      expect(find.byKey(const Key('cooking_mode_desktop_scaffold')), findsOneWidget);
      expect(find.byKey(const Key('cooking_mode_ingredients_column')), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Hosted inside a <619px box on a >=900px window must not throw clamp ArgumentError.
      tester.view.physicalSize = const Size(1280, 900);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            locale: const Locale('de'),
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 520,
                height: 760,
                child: CookingModeScreen(recipeId: 'r1'),
              ),
            ),
          ),
        ),
      );
      await _settle(tester, rounds: 6);

      expect(find.byKey(const Key('cooking_mode_desktop_scaffold')), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('advancing to Step 2 at 1280px, resizing to 800px, and back to 1280px keeps Step 2 visible and synced',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDb(tester);
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CookingModeScreen(recipeId: 'r1'),
          ),
        ),
      );
      await _settle(tester, rounds: 6);

      // Advance to Step 2.
      await tester.tap(find.byTooltip('Next'));
      await _settle(tester, rounds: 5);
      expect(find.text('Brush with honey and roast for 10 minutes until golden.'), findsOneWidget);

      // Resize across the 900px threshold down to 800px (mobile/tablet layout).
      tester.view.physicalSize = const Size(800, 900);
      await _settle(tester, rounds: 4);
      expect(find.byKey(const Key('cooking_mode_desktop_scaffold')), findsNothing);
      expect(find.text('Brush with honey and roast for 10 minutes until golden.'), findsOneWidget);
      expect(find.text('Rub the chicken with olive oil and garlic cloves.'), findsNothing);

      // Resize back above 900px to 1280px (desktop layout).
      tester.view.physicalSize = const Size(1280, 900);
      await _settle(tester, rounds: 4);
      expect(find.byKey(const Key('cooking_mode_desktop_scaffold')), findsOneWidget);
      expect(find.text('Brush with honey and roast for 10 minutes until golden.'), findsOneWidget);
      expect(find.text('Rub the chicken with olive oil and garlic cloves.'), findsNothing);

      final ctx = tester.element(find.byKey(const Key('cooking_mode_ingredients_column')));
      expect(_rowBg(tester, 'i_honey'), ctx.appColors.selectedFill);
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('empty ingredients and empty steps render cleanly on desktop', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.into(db.cookbooks).insert(
            CookbooksCompanion.insert(id: 'cb1', name: 'Test Cookbook'),
          );
      await db.into(db.recipes).insert(
            RecipesCompanion.insert(
              id: 'r_empty',
              cookbookId: 'cb1',
              title: 'Blank Dish',
            ),
          );
      return db;
    }))!;

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CookingModeScreen(recipeId: 'r_empty'),
          ),
        ),
      );
      await _settle(tester, rounds: 6);

      final l10n = AppLocalizations.of(
        tester.element(find.byKey(const Key('cooking_mode_desktop_scaffold'))),
      )!;
      expect(find.byKey(const Key('cooking_mode_desktop_scaffold')), findsOneWidget);
      expect(find.text(l10n.ingredientsEmpty), findsOneWidget);
      expect(find.text(l10n.instructionsEmpty), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('Space on a focused ingredient row does not advance step and Alt+ArrowRight is ignored',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDb(tester);
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CookingModeScreen(recipeId: 'r1'),
          ),
        ),
      );
      await _settle(tester, rounds: 6);

      expect(find.text('Rub the chicken with olive oil and garlic cloves.'), findsOneWidget);

      // Alt+ArrowRight must be ignored (does not advance to Step 2).
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await _settle(tester, rounds: 3);
      expect(find.text('Rub the chicken with olive oil and garlic cloves.'), findsOneWidget);
      expect(find.text('Brush with honey and roast for 10 minutes until golden.'), findsNothing);

      // Ctrl+ArrowRight must also be ignored.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await _settle(tester, rounds: 3);
      expect(find.text('Rub the chicken with olive oil and garlic cloves.'), findsOneWidget);

      // Focus the olive oil ingredient row (its InkWell child focus) and press Space
      // -> toggles check, stays on Step 1.
      final oliveRowContent = find.descendant(
        of: find.byKey(const ValueKey('cook-ing-row-i_olive')),
        matching: find.byType(Row),
      );
      final focus = Focus.of(tester.element(oliveRowContent.first));
      focus.requestFocus();
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await _settle(tester, rounds: 3);

      // Still on Step 1!
      expect(find.text('Rub the chicken with olive oil and garlic cloves.'), findsOneWidget);
      expect(find.text('Brush with honey and roast for 10 minutes until golden.'), findsNothing);
      final oliveText = find.descendant(
        of: find.byType(ListView),
        matching: find.text('2 tbsp olive oil'),
      );
      expect(
        tester.getSemantics(oliveText),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      expect(tester.takeException(), isNull);
    } finally {
      handle.dispose();
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('switching recipes resets desktop ingredients sidebar scroll offset to 0',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.into(db.cookbooks).insert(
            CookbooksCompanion.insert(id: 'cb1', name: 'Test Cookbook'),
          );
      await db.into(db.recipes).insert(
            RecipesCompanion.insert(id: 'r_long', cookbookId: 'cb1', title: 'Long Stew'),
          );
      for (var i = 0; i < 30; i++) {
        await db.into(db.ingredients).insert(
              IngredientsCompanion.insert(
                id: 'long_ing_$i',
                recipeId: 'r_long',
                sortOrder: i,
                name: 'Ingredient $i',
                amount: const drift.Value('1'),
                unit: const drift.Value('cup'),
              ),
            );
      }
      await db.into(db.steps).insert(
            StepsCompanion.insert(
              id: 'long_s1',
              recipeId: 'r_long',
              sortOrder: 0,
              instruction: 'Simmer slowly.',
            ),
          );

      await db.into(db.recipes).insert(
            RecipesCompanion.insert(id: 'r_two', cookbookId: 'cb1', title: 'Quick Salad'),
          );
      for (var i = 0; i < 30; i++) {
        await db.into(db.ingredients).insert(
              IngredientsCompanion.insert(
                id: 'two_ing_$i',
                recipeId: 'r_two',
                sortOrder: i,
                name: 'Salad Item $i',
              ),
            );
      }
      await db.into(db.steps).insert(
            StepsCompanion.insert(
              id: 'two_s1',
              recipeId: 'r_two',
              sortOrder: 0,
              instruction: 'Toss everything gently.',
            ),
          );
      return db;
    }))!;

    final service = CookingService();
    service.open('r_two', scale: 1.0, conversion: UnitConversion.none).title = 'Quick Salad';

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            cookingServiceProvider.overrideWith((_) => service),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CookingModeScreen(recipeId: 'r_long'),
          ),
        ),
      );
      await _settle(tester, rounds: 6);

      // Scroll the ingredients sidebar down on Recipe 1.
      final listFinder = find.descendant(
        of: find.byKey(const Key('cooking_mode_ingredients_column')),
        matching: find.byType(ListView),
      );
      final listWidget = tester.widget<ListView>(listFinder);
      listWidget.controller!.jumpTo(400);
      await tester.pump();
      expect(listWidget.controller!.offset, greaterThan(200));

      // Switch to Recipe 2 via the recipe switcher chip.
      await tester.tap(find.widgetWithText(ChoiceChip, 'Quick Salad'));
      await _settle(tester, rounds: 6);

      expect(find.text('Toss everything gently.'), findsOneWidget);
      final newList = tester.widget<ListView>(listFinder);
      expect(newList.controller!.offset, closeTo(0.0, 0.5));
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db);
    }
  });
}
