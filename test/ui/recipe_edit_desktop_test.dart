// © 2026 Affluent Labs LLC. All rights reserved.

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
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/theme/app_colors.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_edit_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<AppDatabase> _makeDb() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  await db.select(db.cookbooks).get();
  return db;
}

Future<void> _seedRecipe(
  AppDatabase db, {
  String id = 'r_bread',
  String cookbookId = 'starter',
  String title = 'Country Loaf',
  String? myNotes,
  List<({String id, String name, String? amount, String? unit})> ingredients = const [
    (id: 'ing_1', name: 'flour', amount: '2', unit: 'cups'),
  ],
}) async {
  if (cookbookId != 'starter') {
    await db.into(db.cookbooks).insert(
          CookbooksCompanion.insert(id: cookbookId, name: 'Shared Cookbook'),
          mode: drift.InsertMode.insertOrIgnore,
        );
  }
  await db.recipeDao.insertRecipe(
    RecipesCompanion.insert(
      id: id,
      cookbookId: cookbookId,
      title: title,
      servings: const drift.Value('4'),
      prepTimeMinutes: const drift.Value(15),
      cookTimeMinutes: const drift.Value(35),
      extrasJson: myNotes == null
          ? const drift.Value.absent()
          : drift.Value(RecipeExtras(myNotes: myNotes).encode()),
    ),
  );
  for (var i = 0; i < ingredients.length; i++) {
    final ing = ingredients[i];
    await db.recipeDao.insertIngredient(
      IngredientsCompanion.insert(
        id: ing.id,
        recipeId: id,
        sortOrder: i,
        name: ing.name,
        amount: drift.Value(ing.amount),
        unit: drift.Value(ing.unit),
      ),
    );
  }
  await db.recipeDao.insertStep(
    StepsCompanion.insert(
      id: '${id}_step_0',
      recipeId: id,
      sortOrder: 0,
      instruction: 'Mix everything together and let rise.',
    ),
  );
}

Future<void> _pumpEditor(
  WidgetTester tester, {
  required AppDatabase db,
  required Size size,
  String? recipeId,
  String cookbookId = 'starter',
  Locale locale = const Locale('en'),
  bool dark = false,
  AppColorTheme? colorTheme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final resolvedTheme = colorTheme ?? AppColorTheme.values.first;
  final theme = dark
      ? AppTheme.darkTheme(resolvedTheme)
      : AppTheme.lightTheme(resolvedTheme);
  final desktopTheme = size.width >= 900
      ? theme.copyWith(appBarTheme: theme.appBarTheme.copyWith(toolbarHeight: 64))
      : theme;

  final router = GoRouter(
    initialLocation: '/edit',
    routes: [
      GoRoute(
        path: '/edit',
        builder: (_, _) => RecipeEditScreen(recipeId: recipeId, cookbookId: cookbookId),
      ),
      GoRoute(
        path: '/recipe/:id',
        builder: (_, state) => Scaffold(
          body: Center(child: Text('Viewed ${state.pathParameters['id']}')),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        theme: desktopTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await _settle(tester, rounds: 10);
}

Future<void> _teardown(WidgetTester tester, AppDatabase db) async {
  await tester.pump(const Duration(seconds: 5));
  await _settle(tester, rounds: 4);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(
    () => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}),
  );
}

void main() {
  setUpAll(() => drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CollabService.instance.resetForTesting();
  });
  tearDown(() => CollabService.instance.resetForTesting());

  testWidgets('1024px EN light renders 2-column Kitchen Table edit with zero overflow',
      (tester) async {
    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await _seedRecipe(db);
      return db;
    });
    await _pumpEditor(tester, db: db!, size: const Size(1024, 768), recipeId: 'r_bread');

    expect(tester.takeException(), isNull);
    expect(find.byType(TabBar), findsNothing);
    expect(find.byKey(const Key('desktop_edit_details_column')), findsOneWidget);
    expect(find.byKey(const Key('desktop_edit_content_column')), findsOneWidget);
    expect(find.byKey(const Key('desktop_edit_ingredients_section')), findsOneWidget);
    expect(find.byKey(const Key('desktop_edit_instructions_section')), findsOneWidget);
    expect(find.byKey(const Key('desktop_ingredient_quick_add')), findsOneWidget);

    final detailsRect = tester.getRect(find.byKey(const Key('desktop_edit_details_column')));
    final contentRect = tester.getRect(find.byKey(const Key('desktop_edit_content_column')));
    expect(detailsRect.right, lessThanOrEqualTo(contentRect.left + 1.0));
    expect((detailsRect.top - contentRect.top).abs(), lessThan(2.0));

    // At laptop width (< 1800px), ingredients and instructions stack inside the right column.
    final ingRect = tester.getRect(find.byKey(const Key('desktop_edit_ingredients_section')));
    final stepsRect = tester.getRect(find.byKey(const Key('desktop_edit_instructions_section')));
    expect(ingRect.top, lessThan(stepsRect.top));

    // Semantic Kitchen Table surfaces are used.
    final ctx = tester.element(find.byKey(const Key('desktop_edit_details_column')));
    final c = ctx.appColors;
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, c.desktopPage);

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('1280px DE light renders cleanly with zero overflow', (tester) async {
    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await _seedRecipe(db);
      return db;
    });
    await _pumpEditor(
      tester,
      db: db!,
      size: const Size(1280, 860),
      recipeId: 'r_bread',
      locale: const Locale('de'),
      dark: false,
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('desktop_edit_details_column')), findsOneWidget);
    expect(find.byKey(const Key('desktop_edit_content_column')), findsOneWidget);
    expect(find.byKey(const Key('desktop_ingredient_quick_add')), findsOneWidget);

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('1920px DE dark splits into 3 side-by-side columns with zero overflow',
      (tester) async {
    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await _seedRecipe(db);
      return db;
    });
    await _pumpEditor(
      tester,
      db: db!,
      size: const Size(1920, 1080),
      recipeId: 'r_bread',
      locale: const Locale('de'),
      dark: true,
      colorTheme: AppColorTheme.values[2],
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('desktop_edit_details_column')), findsOneWidget);
    expect(find.byKey(const Key('desktop_edit_ingredients_section')), findsOneWidget);
    expect(find.byKey(const Key('desktop_edit_instructions_section')), findsOneWidget);

    final detailsRect = tester.getRect(find.byKey(const Key('desktop_edit_details_column')));
    final ingRect = tester.getRect(find.byKey(const Key('desktop_edit_ingredients_section')));
    final stepsRect = tester.getRect(find.byKey(const Key('desktop_edit_instructions_section')));
    expect(detailsRect.right, lessThanOrEqualTo(ingRect.left + 1.0));
    expect(ingRect.right, lessThanOrEqualTo(stepsRect.left + 1.0));
    expect((ingRect.top - stepsRect.top).abs(), lessThan(2.0));

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets(
      'typing into an ingredient row, pressing Enter, and using quick-add saves cleanly to DB',
      (tester) async {
    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await _seedRecipe(db);
      return db;
    });
    await _pumpEditor(tester, db: db!, size: const Size(1280, 900), recipeId: 'r_bread');

    // Clean initially: no unsaved dot.
    expect(find.byKey(const Key('recipe_edit_unsaved_dot')), findsNothing);

    // Edit existing ingredient row directly.
    final firstRow = find.widgetWithText(TextField, '2 cups flour');
    expect(firstRow, findsOneWidget);
    await tester.tap(firstRow);
    await tester.pump();
    await tester.enterText(firstRow, '3 cups bread flour');
    await tester.pump();

    // Unsaved dot lights up immediately.
    expect(find.byKey(const Key('recipe_edit_unsaved_dot')), findsOneWidget);

    // Press Enter on the last ingredient row -> inserts a new row below and focuses it.
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    // Type straight into the newly focused row.
    tester.testTextInput.enterText('1 tsp yeast');
    await tester.pump();

    // Also use the always-ready inline quick-add row with Enter.
    final quickAdd = find.byKey(const Key('desktop_ingredient_quick_add'));
    await tester.tap(quickAdd);
    await tester.pump();
    await tester.enterText(quickAdd, '1 cup warm water');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    // Leave one more item typed in quick-add without pressing Enter; Save must commit it too.
    await tester.enterText(quickAdd, '1 tbsp olive oil');
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await _settle(tester, rounds: 12);

    final savedIngredients = await tester.runAsync(
      () => db.recipeDao.getIngredientsForRecipe('r_bread'),
    );
    expect(savedIngredients, isNotNull);
    expect(savedIngredients!.length, 4);
    expect(savedIngredients[0].name, contains('bread flour'));
    expect(savedIngredients[1].name, contains('yeast'));
    expect(savedIngredients[2].name, contains('warm water'));
    expect(savedIngredients[3].name, contains('olive oil'));

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('Ctrl+S saves recipe on desktop', (tester) async {
    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await _seedRecipe(db);
      return db;
    });
    await _pumpEditor(tester, db: db!, size: const Size(1280, 900), recipeId: 'r_bread');

    await tester.enterText(find.byKey(const Key('recipeTitleField')), 'Sourdough Loaf');
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 12);

    final saved = await tester.runAsync(() => db.recipeDao.getRecipeById('r_bread'));
    expect(saved?.title, 'Sourdough Loaf');

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('unrelated desktop edit preserves newer DB myNotes', (tester) async {
    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await _seedRecipe(db, myNotes: 'Original private note');
      return db;
    });
    await _pumpEditor(tester, db: db!, size: const Size(1280, 900), recipeId: 'r_bread');

    // Simulate a newer myNotes write in SQLite while the editor is open.
    await tester.runAsync(() async {
      await db.recipeDao.updateRecipeFields(
        'r_bread',
        RecipesCompanion(
          extrasJson: drift.Value(
            const RecipeExtras(myNotes: 'Fresh note saved elsewhere').encode(),
          ),
        ),
      );
    });

    // Make an unrelated ingredient edit on desktop and save.
    final quickAdd = find.byKey(const Key('desktop_ingredient_quick_add'));
    await tester.enterText(quickAdd, '1 tsp sea salt');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await _settle(tester, rounds: 12);

    final saved = await tester.runAsync(() => db.recipeDao.getRecipeById('r_bread'));
    final extras = RecipeExtras.parse(saved?.extrasJson);
    expect(extras.myNotes, 'Fresh note saved elsewhere');

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('phone (< 900px) keeps original 3-tab edit layout untouched', (tester) async {
    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await _seedRecipe(db);
      return db;
    });
    await _pumpEditor(tester, db: db!, size: const Size(390, 844), recipeId: 'r_bread');

    expect(tester.takeException(), isNull);
    expect(find.byType(TabBar), findsOneWidget);
    expect(find.byKey(const Key('desktop_edit_details_column')), findsNothing);
    expect(find.byKey(const Key('desktop_ingredient_quick_add')), findsNothing);

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('permission downgrade while editor is open refuses Save and Ctrl+S with zero DB writes',
      (tester) async {
    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await _seedRecipe(
        db,
        id: 'r_shared',
        cookbookId: 'cb_shared',
        title: 'Shared Soup',
      );
      return db;
    });
    await tester.runAsync(
      () => CollabService.instance.markCollabCookbook('cb_shared', 'edit'),
    );

    await _pumpEditor(
      tester,
      db: db!,
      size: const Size(1280, 900),
      recipeId: 'r_shared',
      cookbookId: 'cb_shared',
    );

    // Edit title while allowed.
    await tester.enterText(find.byKey(const Key('recipeTitleField')), 'Hijacked Soup');
    await tester.pump();

    // Owner downgrades collaborator to read-only while the editor stays open.
    await tester.runAsync(
      () => CollabService.instance.markCollabCookbook('cb_shared', 'read'),
    );

    // Try Ctrl+S first.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 6);

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const Key('recipeTitleField'))),
    )!;
    final afterShortcut = await tester.runAsync(() => db.recipeDao.getRecipeById('r_shared'));
    expect(afterShortcut?.title, 'Shared Soup');
    expect(find.text(l10n.bookScanReadOnly), findsOneWidget);
    // Still on the editor screen (did not pop).
    expect(find.byKey(const Key('recipeTitleField')), findsOneWidget);

    // Let the top-right error banner dismiss before tapping Save directly.
    await tester.pump(const Duration(seconds: 5));
    await _settle(tester, rounds: 3);

    // Try tapping Save button too.
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await _settle(tester, rounds: 4);

    expect(find.text(l10n.bookScanReadOnly), findsOneWidget);
    final afterSave = await tester.runAsync(() => db.recipeDao.getRecipeById('r_shared'));
    expect(afterSave?.title, 'Shared Soup');
    final dbIngredients = await tester.runAsync(
      () => db.recipeDao.getIngredientsForRecipe('r_shared'),
    );
    expect(dbIngredients?.length, 1);

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('typing pending quick-add text at 1280px then resizing to 700px commits it into mobile list',
      (tester) async {
    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await _seedRecipe(db);
      return db;
    });
    await _pumpEditor(tester, db: db!, size: const Size(1280, 900), recipeId: 'r_bread');

    final quickAdd = find.byKey(const Key('desktop_ingredient_quick_add'));
    expect(quickAdd, findsOneWidget);
    await tester.enterText(quickAdd, '2 cloves garlic');
    await tester.pump();

    // Resize below 900px without pressing Enter on quick-add.
    tester.view.physicalSize = const Size(700, 900);
    await _settle(tester, rounds: 6);

    expect(find.byKey(const Key('desktop_edit_details_column')), findsNothing);
    expect(find.byKey(const Key('desktop_ingredient_quick_add')), findsNothing);
    expect(find.byType(TabBar), findsOneWidget);

    // Switch to Ingredients tab -> pending text must be visible as an editable row.
    await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Ingredients')));
    await _settle(tester, rounds: 5);

    expect(find.widgetWithText(TextField, '2 cloves garlic'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('1024px DE light renders cleanly with zero overflow', (tester) async {
    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await _seedRecipe(db);
      return db;
    });
    await _pumpEditor(
      tester,
      db: db!,
      size: const Size(1024, 768),
      recipeId: 'r_bread',
      locale: const Locale('de'),
      dark: false,
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('desktop_edit_details_column')), findsOneWidget);
    expect(find.byKey(const Key('desktop_edit_content_column')), findsOneWidget);
    expect(find.byKey(const Key('desktop_ingredient_quick_add')), findsOneWidget);

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets(
      'moving an open recipe to trash aborts Save and Ctrl+S without touching trashed row or extras',
      (tester) async {
    final originalExtras = RecipeExtras(
      myNotes: 'Keep simmer gentle',
      cookLog: [CookEntry(id: 'log_1', at: DateTime.utc(2026, 5, 1), note: 'Great depth')],
    ).encode();

    final db = await tester.runAsync(() async {
      final db = await _makeDb();
      await db.recipeDao.insertRecipe(
        RecipesCompanion.insert(
          id: 'r_trashed',
          cookbookId: 'starter',
          title: 'Heirloom Broth',
          extrasJson: drift.Value(originalExtras),
        ),
      );
      await db.recipeDao.insertIngredient(
        IngredientsCompanion.insert(
          id: 'ing_stock',
          recipeId: 'r_trashed',
          sortOrder: 0,
          name: 'stock',
          amount: const drift.Value('2'),
          unit: const drift.Value('cups'),
        ),
      );
      await db.recipeDao.insertStep(
        StepsCompanion.insert(
          id: 'step_broth_0',
          recipeId: 'r_trashed',
          sortOrder: 0,
          instruction: 'Simmer gently.',
        ),
      );
      return db;
    });

    await _pumpEditor(tester, db: db!, size: const Size(1280, 900), recipeId: 'r_trashed');

    // Move the recipe to trash while the editor stays open.
    await tester.runAsync(() => db.recipeDao.deleteRecipe('r_trashed'));

    // Edit title and add an ingredient, then try Ctrl+S and Save.
    await tester.enterText(find.byKey(const Key('recipeTitleField')), 'Overwritten Title');
    await tester.enterText(find.byKey(const Key('desktop_ingredient_quick_add')), '1 tbsp salt');
    await tester.pump();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await _settle(tester, rounds: 4);

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const Key('recipeTitleField'))),
    )!;
    expect(find.text(l10n.enhanceRecipeDeleted), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await _settle(tester, rounds: 3);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await _settle(tester, rounds: 4);
    expect(find.text(l10n.enhanceRecipeDeleted), findsOneWidget);

    // Inspect raw DB row (including trashed rows) and verify zero mutations.
    final rawRow = await tester.runAsync(
      () => (db.select(db.recipes)..where((r) => r.id.equals('r_trashed'))).getSingle(),
    );
    expect(rawRow, isNotNull);
    expect(rawRow!.deletedAt, isNotNull);
    expect(rawRow.title, 'Heirloom Broth');
    final parsedExtras = RecipeExtras.parse(rawRow.extrasJson);
    expect(parsedExtras.myNotes, 'Keep simmer gentle');
    expect(parsedExtras.cookLog.length, 1);
    expect(parsedExtras.cookLog.first.note, 'Great depth');

    final rawIngredients = await tester.runAsync(
      () => db.recipeDao.getIngredientsForRecipe('r_trashed'),
    );
    expect(rawIngredients?.length, 1);
    expect(rawIngredients!.first.name, 'stock');

    final rawSteps = await tester.runAsync(
      () => db.recipeDao.getStepsForRecipe('r_trashed'),
    );
    expect(rawSteps?.length, 1);
    expect(rawSteps!.first.instruction, 'Simmer gently.');

    await _teardown(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
