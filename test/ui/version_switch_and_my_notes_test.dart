// © 2026 Affluent Labs LLC. All rights reserved.

import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' hide Step;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/models/recipe_pair.dart';
import 'package:recipespellbook/providers/cookbook_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/router/router.dart' show recipeRouteScreen;
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/services/ingredient_resolver_service.dart';
import 'package:recipespellbook/services/my_notes_service.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_edit_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_list_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/uncategorized_recipes_screen.dart';
import 'package:recipespellbook/ui/screens/search/search_screen.dart';
import 'package:recipespellbook/ui/screens/shopping/shopping_list_generator_screen.dart';
import 'package:recipespellbook/ui/widgets/my_notes_card.dart';
import 'package:recipespellbook/ui/widgets/recipe_cards.dart';
import 'package:recipespellbook/ui/widgets/version_switch.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 80));
  }
}

/// Wraps [RecipeDao] so a test can pause `getRecipeById` for one target id
/// behind a [Completer] to test mid-swap fast taps and mid-swap deletion.
class _SlowGetRecipeDao extends RecipeDao {
  final String gatedId;
  final Completer<void> gate;
  bool hit = false;

  _SlowGetRecipeDao(super.db, {required this.gatedId, required this.gate});

  @override
  Future<Recipe?> getRecipeById(String id) async {
    if (id == gatedId) {
      hit = true;
      await gate.future;
    }
    return super.getRecipeById(id);
  }
}

/// Wraps [RecipeDao] so tests can verify that [PairVersionsSheet] runs
/// permission checks, [duplicateRecipe], and [pairRecipes] inside one outer
/// transaction, and that a failure inside [pairRecipes] rolls back any copy.
class _RecordingTxRecipeDao extends RecipeDao {
  bool throwOnPair = false;
  int _txDepth = 0;
  int _txCounter = 0;
  int? _currentOuterTx;
  final List<(String op, int? outerTx)> ops = [];

  _RecordingTxRecipeDao(super.db);

  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) {
    return super.transaction(() async {
      final isOuter = _txDepth == 0;
      if (isOuter) {
        _txCounter++;
        _currentOuterTx = _txCounter;
      }
      _txDepth++;
      try {
        return await action();
      } finally {
        _txDepth--;
        if (_txDepth == 0) {
          _currentOuterTx = null;
        }
      }
    }, requireNew: requireNew);
  }

  @override
  Future<Recipe?> getRecipeById(String id) {
    if (_txDepth > 0) {
      ops.add(('get:$id', _currentOuterTx));
    }
    return super.getRecipeById(id);
  }

  @override
  Future<void> duplicateRecipe(
    String recipeId, {
    String? targetCookbookId,
    String? newId,
  }) {
    ops.add(('duplicate:$recipeId', _currentOuterTx));
    return super.duplicateRecipe(
      recipeId,
      targetCookbookId: targetCookbookId,
      newId: newId,
    );
  }

  @override
  Future<void> pairRecipes(String homeId, String chefId) {
    ops.add(('pair:$homeId:$chefId', _currentOuterTx));
    if (throwOnPair) {
      throw StateError('Simulated pair failure');
    }
    return super.pairRecipes(homeId, chefId);
  }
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

Future<void> _drainSnackbars(WidgetTester tester) async {
  // Advance past the toast's display duration, then pump past its exit animation.
  await tester.pump(const Duration(seconds: 6));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _closeDb(
  WidgetTester tester,
  AppDatabase db, {
  GoRouter? router,
  bool drainSnackbars = false,
}) async {
  if (drainSnackbars) {
    await _drainSnackbars(tester);
  }
  await tester.pumpWidget(const SizedBox());
  await _settle(tester, rounds: 3);
  router?.dispose();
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
  int? prepMinutes = 15,
  int? cookMinutes = 30,
  String? notes,
  String? extrasJson,
  List<(String name, String? amount, String? unit)> ingredients = const [],
  List<String> steps = const [],
  DateTime? deletedAt,
}) async {
  await db.into(db.recipes).insertOnConflictUpdate(
        RecipesCompanion.insert(
          id: id,
          cookbookId: cookbookId,
          title: title,
          servings: drift.Value(servings),
          prepTimeMinutes: drift.Value(prepMinutes),
          cookTimeMinutes: drift.Value(cookMinutes),
          notes: drift.Value(notes),
          extrasJson: drift.Value(extrasJson),
          deletedAt: drift.Value(deletedAt),
        ),
      );
  for (var i = 0; i < ingredients.length; i++) {
    final (name, amount, unit) = ingredients[i];
    await db.recipeDao.insertIngredient(
      IngredientsCompanion.insert(
        id: '${id}_ing_$i',
        recipeId: id,
        sortOrder: i,
        name: name,
        amount: drift.Value(amount),
        unit: drift.Value(unit),
      ),
    );
  }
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

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CollabService.instance.resetForTesting();
  });

  tearDown(() {
    CollabService.instance.resetForTesting();
  });

  testWidgets(
      'VersionSwitch shows only on valid mutual pair and hides on unpaired, one-sided, or trashed partner',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'home', title: 'Bolognese (Home)', steps: ['Simmer sauce']);
      await _seedRecipe(db, id: 'chef', title: 'Bolognese (Chef)', steps: ['Reduce stock']);
      await db.recipeDao.pairRecipes('home', 'chef');

      await _seedRecipe(db, id: 'solo', title: 'Plain Toast', steps: ['Toast bread']);
      await _seedRecipe(
        db,
        id: 'one_sided',
        title: 'One Sided Stew',
        extrasJson: RecipeExtras(
          pair: const RecipePair(withId: 'solo', role: PairRole.home),
        ).encode(),
        steps: ['Cook stew'],
      );
      await _seedRecipe(db, id: 'trashed_a', title: 'Soup Home', steps: ['Boil']);
      await _seedRecipe(db, id: 'trashed_b', title: 'Soup Chef', steps: ['Simmer']);
      await db.recipeDao.pairRecipes('trashed_a', 'trashed_b');
      await db.recipeDao.moveToTrash('trashed_b');
    });

    Future<void> pumpRecipe(String id) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RecipeScreen(key: ValueKey(id), recipeId: id),
          ),
        ),
      );
      await _settle(tester);
    }

    await pumpRecipe('home');
    expect(find.byType(VersionSwitch), findsOneWidget);
    expect(find.text('At home'), findsOneWidget);
    expect(find.text('Chef'), findsOneWidget);

    await pumpRecipe('solo');
    expect(find.byType(VersionSwitch), findsNothing);

    await pumpRecipe('one_sided');
    expect(find.byType(VersionSwitch), findsNothing);

    await pumpRecipe('trashed_a');
    expect(find.byType(VersionSwitch), findsNothing);

    await _closeDb(tester, db);
  });

  testWidgets('full-page swap replaces route in place without spinner flash and Back returns to list',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'home',
        title: 'Carbonara',
        ingredients: [('bacon', '200', 'g')],
        steps: ['Cook bacon'],
      );
      await _seedRecipe(
        db,
        id: 'chef',
        title: 'Carbonara',
        ingredients: [('guanciale', '250', 'g')],
        steps: ['Render guanciale'],
      );
      await db.recipeDao.pairRecipes('home', 'chef');
    });

    final router = GoRouter(
      initialLocation: '/list',
      routes: [
        GoRoute(
          path: '/list',
          builder: (context, state) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => context.push('/recipe/home'),
                child: const Text('Open Home Carbonara'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/recipe/:id',
          builder: (context, state) => recipeRouteScreen(state),
        ),
      ],
    );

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

    await tester.tap(find.text('Open Home Carbonara'));
    await _settle(tester);
    expect(find.text('Cook bacon'), findsOneWidget);

    // Swap to Chef and verify no full-screen spinner appears on the transition.
    await tester.tap(find.text('Chef'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await _settle(tester);

    expect(find.text('Render guanciale'), findsOneWidget);
    expect(find.text('Cook bacon'), findsNothing);

    // Back returns straight to the list, not to the At home version.
    await tester.tap(find.byTooltip('Back'));
    await _settle(tester);
    expect(find.text('Open Home Carbonara'), findsOneWidget);

    await _closeDb(tester, db, router: router);
  });

  testWidgets('fast tap on Groceries during a slow swap is blocked and cannot act on wrong version',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'home',
        title: 'Ramen Home',
        ingredients: [('instant noodles', '2', 'packs')],
        steps: ['Boil noodles'],
      );
      await _seedRecipe(
        db,
        id: 'chef',
        title: 'Ramen Chef',
        ingredients: [('pork trotters', '1', 'kg')],
        steps: ['Simmer 12 hours'],
      );
      await db.recipeDao.pairRecipes('home', 'chef');
    });

    final gate = Completer<void>();
    final slowDao = _SlowGetRecipeDao(db, gatedId: 'chef', gate: gate);

    final router = GoRouter(
      initialLocation: '/recipe/home',
      routes: [
        GoRoute(
          path: '/recipe/:id',
          builder: (context, state) => recipeRouteScreen(state),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          recipeDaoProvider.overrideWithValue(slowDao),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await _settle(tester);
    expect(find.text('Ramen Home'), findsWidgets);

    // Start slow swap to Chef.
    await tester.tap(find.text('Chef'));
    await tester.pump();
    expect(slowDao.hit, isTrue);

    // Old version stays visible with NO spinner flash while swap is in flight.
    expect(find.text('Ramen Home'), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // Fast tap on Groceries during slow swap must NOT open ShoppingListGeneratorScreen.
    await tester.tap(find.text('Groceries'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(ShoppingListGeneratorScreen), findsNothing);

    // Release swap gate; Chef loads cleanly.
    gate.complete();
    await _settle(tester);
    expect(find.text('Ramen Chef'), findsWidgets);
    expect(find.textContaining('Simmer', findRichText: true), findsWidgets);

    // Now tapping Groceries opens the generator for Chef (only Chef ingredients).
    await tester.tap(find.text('Groceries'));
    await _settle(tester);
    expect(find.byType(ShoppingListGeneratorScreen), findsOneWidget);
    expect(find.textContaining('pork trotters'), findsWidgets);
    expect(find.textContaining('instant noodles'), findsNothing);

    await _closeDb(tester, db, router: router);
  });

  testWidgets('partner deleted mid-swap stays on current recipe and shows calm message',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'home', title: 'Chili Home', steps: ['Simmer']);
      await _seedRecipe(db, id: 'chef', title: 'Chili Chef', steps: ['Smoke beef']);
      await db.recipeDao.pairRecipes('home', 'chef');
    });

    final gate = Completer<void>();
    final slowDao = _SlowGetRecipeDao(db, gatedId: 'chef', gate: gate);

    final router = GoRouter(
      initialLocation: '/list',
      routes: [
        GoRoute(
          path: '/list',
          builder: (context, state) => Scaffold(
            body: FilledButton(
              onPressed: () => context.push('/recipe/home'),
              child: const Text('Go Home'),
            ),
          ),
        ),
        GoRoute(
          path: '/recipe/:id',
          builder: (context, state) => recipeRouteScreen(state),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          recipeDaoProvider.overrideWithValue(slowDao),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await _settle(tester);

    await tester.tap(find.text('Go Home'));
    await _settle(tester);
    expect(find.text('Chili Home'), findsWidgets);

    await tester.tap(find.text('Chef'));
    await tester.pump();
    expect(slowDao.hit, isTrue);

    // Partner is deleted before the slow read finishes.
    await tester.runAsync(() => db.recipeDao.moveToTrash('chef'));
    gate.complete();
    await _settle(tester);

    // Still on Chili Home (did not pop to /list) with calm snackbar.
    expect(find.text('Chili Home'), findsWidgets);
    expect(find.text('Go Home'), findsNothing);
    expect(find.text('The other version is no longer available.'), findsOneWidget);

    await _closeDb(tester, db, router: router, drainSnackbars: true);
  });

  testWidgets('servings scaling resets when untouched, preserves when scaled or planned, and opens non-people yield as written',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'home_u',
        title: 'Curry Home',
        servings: '4 servings',
        ingredients: [('tomatoes', '400', null)],
        steps: ['Cook rice'],
      );
      await _seedRecipe(
        db,
        id: 'chef_u',
        title: 'Curry Chef',
        servings: '2 servings',
        ingredients: [('tomatoes', '200', null)],
        steps: ['Steam rice'],
      );
      await db.recipeDao.pairRecipes('home_u', 'chef_u');

      await _seedRecipe(
        db,
        id: 'home_loaf',
        title: 'Brioche Home',
        servings: '4 servings',
        ingredients: [('eggs', '400', null)],
        steps: ['Knead'],
      );
      await _seedRecipe(
        db,
        id: 'chef_loaf',
        title: 'Brioche Chef',
        servings: '2 loaves',
        ingredients: [('eggs', '1000', null)],
        steps: ['Ferment'],
      );
      await db.recipeDao.pairRecipes('home_loaf', 'chef_loaf');
    });

    final router = GoRouter(
      initialLocation: '/recipe/home_u',
      routes: [
        GoRoute(
          path: '/recipe/:id',
          builder: (context, state) => recipeRouteScreen(state),
        ),
      ],
    );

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

    // 1. Untouched servings: At home (4) -> Chef (2) opens as written (200 g).
    expect(find.textContaining('400', findRichText: true), findsWidgets);
    await tester.tap(find.text('Chef'));
    await _settle(tester);
    expect(find.text('Curry Chef'), findsWidgets);
    expect(find.textContaining('200', findRichText: true), findsWidgets);

    // 2. Scale Chef from 2 -> 4 (tap '+' twice), swap back to At home (4) -> 400 g,
    // then scale At home to 6 (tap '+' twice) -> swap to Chef (2) -> 600 g (3x)!
    final plusIcon = find.byIcon(Icons.add_rounded);
    await tester.tap(plusIcon.first);
    await tester.pump();
    await tester.tap(plusIcon.first);
    await tester.pump();
    await tester.tap(find.text('At home'));
    await _settle(tester);
    expect(find.text('Curry Home'), findsWidgets);
    expect(find.textContaining('400', findRichText: true), findsWidgets);

    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pump();
    // 4 -> 6 servings = 1.5x => 600 g rice on home.
    expect(find.textContaining('600', findRichText: true), findsWidgets);
    await tester.tap(find.text('Chef'));
    await _settle(tester);
    expect(find.text('Curry Chef'), findsWidgets);
    // 6 people on a 2-serving Chef recipe = 3x => 600 g rice!
    expect(find.textContaining('600', findRichText: true), findsWidgets);

    // 3. Opened from planner for 6 people -> non-people yield ("2 loaves") opens as written (1000 g).
    router.go('/recipe/home_loaf?servings=6');
    await _settle(tester);
    expect(find.text('Brioche Home'), findsWidgets);
    expect(find.textContaining('600', findRichText: true), findsWidgets);
    await tester.tap(find.text('Chef'));
    await _settle(tester);
    expect(find.text('Brioche Chef'), findsWidgets);
    expect(find.textContaining('1000', findRichText: true), findsWidgets);

    await _closeDb(tester, db, router: router);
  });

  testWidgets('desktop detail pane updates selected row highlight and Del key target after version swap',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'home', title: 'Ragu Home', steps: ['Quick simmer']);
      await _seedRecipe(db, id: 'chef', title: 'Ragu Chef', steps: ['Slow braise']);
      await db.recipeDao.pairRecipes('home', 'chef');
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb1'),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeListScreen(title: 'Recipes', cookbookId: 'cb1'),
        ),
      ),
    );
    await _settle(tester);

    // Both halves collapse into ONE row keyed by the At home id with a "2 versions" badge.
    expect(find.byKey(const ValueKey('home')), findsOneWidget);
    expect(find.byKey(const ValueKey('chef')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home')),
        matching: find.textContaining('2 versions', findRichText: true),
      ),
      findsOneWidget,
    );

    // Select the collapsed row in the master list -> opens At home by default.
    await tester.tap(find.byKey(const ValueKey('home')));
    await _settle(tester);
    expect(tester.widget<RecipeListRow>(find.byKey(const ValueKey('home'))).active, isTrue);
    expect(find.text('Quick simmer'), findsOneWidget);

    // Switch to Chef via VersionSwitch inside the detail pane: the single
    // collapsed row stays highlighted.
    await tester.tap(
      find.descendant(of: find.byType(VersionSwitch), matching: find.text('Chef')),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await _settle(tester);

    expect(find.text('Slow braise'), findsOneWidget);
    expect(tester.widget<RecipeListRow>(find.byKey(const ValueKey('home'))).active, isTrue);

    // Press Del on keyboard -> trashes Chef (the switched version), leaving Home live
    // and now uncollapsed without the "2 versions" badge.
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester);

    final homeAfter = await tester.runAsync(() => db.recipeDao.getRecipeById('home'));
    final chefAfter = await tester.runAsync(() => db.recipeDao.getRecipeById('chef'));
    expect(homeAfter, isNotNull);
    expect(chefAfter, isNull);
    expect(find.byKey(const ValueKey('home')), findsOneWidget);
    expect(find.textContaining('2 versions', findRichText: true), findsNothing);

    await _closeDb(tester, db, drainSnackbars: true);
  });

  testWidgets('shopping list generator shows version label and adds only active version ingredients',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    late RecipeResolutionResult resolved;
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'home',
        title: 'Tacos',
        ingredients: [('ground beef', '500', 'g')],
        steps: ['Brown beef'],
      );
      await _seedRecipe(
        db,
        id: 'chef',
        title: 'Tacos',
        ingredients: [('beef cheek', '800', 'g')],
        steps: ['Braise cheek'],
      );
      await db.recipeDao.pairRecipes('home', 'chef');
      resolved = await IngredientResolverService.resolveRecipe('chef', db.recipeDao);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ShoppingListGeneratorScreen(resolutionResult: resolved),
        ),
      ),
    );
    await _settle(tester);

    // Version label "Chef" appears in the card subtitle, and only Chef's ingredient is listed.
    expect(find.textContaining('Chef', findRichText: true), findsOneWidget);
    expect(find.textContaining('beef cheek'), findsWidgets);
    expect(find.textContaining('ground beef'), findsNothing);

    await _closeDb(tester, db);
  });

  testWidgets('pair existing, unpair, paired delete notice, and read-only shared cookbook gating',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'r_home', title: 'Lasagna Quick', steps: ['Bake']);
      await _seedRecipe(db, id: 'r_chef', title: 'Lasagna Classic', steps: ['Make pasta']);
      await db.into(db.cookbooks).insertOnConflictUpdate(
            CookbooksCompanion.insert(
              id: 'shared_ro',
              name: 'Chef Friend',
              sharedOwnerId: const drift.Value('owner1'),
            ),
          );
      await _seedRecipe(
        db,
        id: 'r_ro',
        cookbookId: 'shared_ro',
        title: 'Shared Roast',
        notes: 'Owner tip',
        steps: ['Roast'],
      );
    });

    SharedPreferences.setMockInitialValues({
      'collabCookbookPerms': jsonEncode({'shared_ro': 'read'}),
    });
    await tester.runAsync(() => CollabService.instance.load());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeScreen(recipeId: 'r_home'),
        ),
      ),
    );
    await _settle(tester);

    // Unpaired: open overflow menu -> "Add another version" -> pick existing r_chef.
    await tester.tap(find.byTooltip('More'));
    await _settle(tester);
    expect(find.text('Add another version'), findsOneWidget);
    await tester.tap(find.text('Add another version'));
    await _settle(tester);

    expect(find.text('This recipe is'), findsOneWidget);
    await tester.tap(find.text('Pick a recipe you have'));
    await _settle(tester);
    await tester.tap(find.text('Lasagna Classic'));
    await _settle(tester);

    // Now paired: VersionSwitch appears. Dismiss the top-right snackbar before
    // tapping the top-right More button.
    expect(find.byType(VersionSwitch), findsOneWidget);
    await _drainSnackbars(tester);

    // Delete dialog includes the "other version stays" line.
    await tester.tap(find.byTooltip('More'));
    await _settle(tester);
    expect(find.text('Unpair versions'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await _settle(tester);
    expect(
      find.textContaining('This is the At home version. The Chef version stays.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await _settle(tester);

    // Unpair removes the switch.
    await tester.tap(find.byTooltip('More'));
    await _settle(tester);
    await tester.tap(find.text('Unpair versions'));
    await _settle(tester);
    expect(find.byType(VersionSwitch), findsNothing);
    await _drainSnackbars(tester);

    // "Start from a copy" duplicates the recipe and pairs the original + copy.
    await tester.tap(find.byTooltip('More'));
    await _settle(tester);
    await tester.tap(find.text('Add another version'));
    await _settle(tester);
    await tester.tap(find.text('Start from a copy'));
    await _settle(tester);
    expect(find.byType(VersionSwitch), findsOneWidget);
    final homeRow = await tester.runAsync(() => db.recipeDao.getRecipeById('r_home'));
    final copyPair = RecipeExtras.parse(homeRow!.extrasJson).pair;
    expect(copyPair, isNotNull);
    expect(copyPair!.role, PairRole.home);
    final copyRow = await tester.runAsync(() => db.recipeDao.getRecipeById(copyPair.withId));
    expect(copyRow, isNotNull);
    expect(RecipeExtras.parse(copyRow!.extrasJson).pair?.role, PairRole.chef);
    await _drainSnackbars(tester);

    // Read-only shared cookbook hides Add another version / Unpair, but MyNotesCard works.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeScreen(key: ValueKey('ro'), recipeId: 'r_ro'),
        ),
      ),
    );
    await _settle(tester);

    await tester.tap(find.byTooltip('More'));
    await _settle(tester);
    expect(find.text('Add another version'), findsNothing);
    expect(find.text('Unpair versions'), findsNothing);
    // Dismiss menu.
    await tester.tapAt(const Offset(10, 10));
    await _settle(tester);

    // MyNotesCard still allows adding a personal note on the read-only shared recipe.
    await tester.ensureVisible(find.byKey(const Key('my_notes_add_button')));
    await tester.tap(find.byKey(const Key('my_notes_add_button')));
    await _settle(tester);
    await tester.enterText(find.byKey(const Key('my_notes_inline_field')), 'Rest 10 min');
    await tester.tap(find.byKey(const Key('my_notes_save_button')));
    await _settle(tester);
    final savedRo = await tester.runAsync(() => db.recipeDao.getRecipeById('r_ro'));
    expect(RecipeExtras.parse(savedRo!.extrasJson).myNotes, 'Rest 10 min');
    expect(savedRo.notes, 'Owner tip');

    await _closeDb(tester, db, drainSnackbars: true);
  });

  testWidgets('labels on cards/rows render cleanly at 200% text, German locale, and dark mode',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    late Recipe homeRecipe;
    late Recipe chefRecipe;
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'h1', title: 'Sauerteigbrot', servings: '2 servings');
      await _seedRecipe(db, id: 'c1', title: 'Sauerteigbrot', servings: '2 servings');
      await db.recipeDao.pairRecipes('h1', 'c1');
      homeRecipe = (await db.recipeDao.getRecipeById('h1'))!;
      chefRecipe = (await db.recipeDao.getRecipeById('c1'))!;
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb1'),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          theme: AppTheme.darkTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2.0),
            ),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VersionSwitch(role: PairRole.home, onChanged: (_) {}),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 240,
                    child: RecipeGridCard(
                      recipe: homeRecipe,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 240,
                    child: RecipeGridCard(
                      recipe: homeRecipe,
                      isCollapsedPair: true,
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(height: 12),
                  RecipeListRow(
                    recipe: chefRecipe,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  RecipeListRow(
                    recipe: homeRecipe,
                    isCollapsedPair: true,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  const MyNotesCard(
                    recipeId: 'h1',
                    initialNotes: 'Weniger Salz beim naechsten Mal.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);

    expect(tester.takeException(), isNull);
    // German version labels, collapsed 2-versions badge, & My notes title rendered without overflow.
    expect(find.text('Zuhause'), findsWidgets);
    expect(find.textContaining('Profi', findRichText: true), findsWidgets);
    expect(find.textContaining('2 Versionen', findRichText: true), findsWidgets);
    expect(find.text('Meine Notizen'), findsOneWidget);

    // SearchScreen collapses both matching halves into one card showing "2 Versionen".
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('search-scope'),
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb1'),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          theme: AppTheme.darkTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SearchScreen(initialQuery: 'Sauerteig'),
        ),
      ),
    );
    await _settle(tester);
    // Allow searchResultsProvider's 180ms typing debounce to complete.
    await tester.pump(const Duration(milliseconds: 250));
    await _settle(tester);
    expect(find.textContaining('2 Versionen', findRichText: true), findsWidgets);
    expect(find.text('Sauerteigbrot'), findsOneWidget);

    final uncatRouter = GoRouter(
      initialLocation: '/recipes/uncategorized',
      routes: [
        GoRoute(
          path: '/recipes/uncategorized',
          builder: (context, state) => const UncategorizedRecipesScreen(),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('uncat-scope'),
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb1'),
        ],
        child: MaterialApp.router(
          locale: const Locale('de'),
          theme: AppTheme.darkTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: uncatRouter,
        ),
      ),
    );
    await _settle(tester);
    expect(find.textContaining('Zuhause', findRichText: true), findsWidgets);
    expect(find.textContaining('Profi', findRichText: true), findsWidgets);

    await _closeDb(tester, db, router: uncatRouter);
  });

  testWidgets('My notes add, edit, and clear inline on RecipeScreen and in RecipeEditScreen without touching recipe.notes',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'soup',
        title: 'Tomato Soup',
        notes: 'Author note: use San Marzano tomatoes.',
        steps: ['Simmer tomatoes'],
      );
    });

    final router = GoRouter(
      initialLocation: '/recipe/soup',
      routes: [
        GoRoute(
          path: '/recipe/:id',
          builder: (context, state) => recipeRouteScreen(state),
        ),
        GoRoute(
          path: '/recipe/:id/edit',
          builder: (context, state) =>
              RecipeEditScreen(recipeId: state.pathParameters['id']!),
        ),
      ],
    );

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

    // Author note and My notes section are both rendered and separated.
    expect(find.text('Author note: use San Marzano tomatoes.'), findsOneWidget);
    expect(find.text('My notes'), findsOneWidget);

    // Add inline personal note.
    await tester.ensureVisible(find.byKey(const Key('my_notes_add_button')));
    await tester.tap(find.byKey(const Key('my_notes_add_button')));
    await _settle(tester);
    await tester.enterText(
      find.byKey(const Key('my_notes_inline_field')),
      'Add a splash of cream',
    );
    await tester.tap(find.byKey(const Key('my_notes_save_button')));
    await _settle(tester);

    expect(find.text('Add a splash of cream'), findsOneWidget);
    var saved = await tester.runAsync(() => db.recipeDao.getRecipeById('soup'));
    expect(RecipeExtras.parse(saved!.extrasJson).myNotes, 'Add a splash of cream');
    expect(saved.notes, 'Author note: use San Marzano tomatoes.');

    // Edit inline personal note.
    await tester.tap(find.byIcon(Icons.edit_outlined).last);
    await _settle(tester);
    await tester.enterText(
      find.byKey(const Key('my_notes_inline_field')),
      'Extra basil on top',
    );
    await tester.tap(find.byKey(const Key('my_notes_save_button')));
    await _settle(tester);

    expect(find.text('Extra basil on top'), findsOneWidget);
    saved = await tester.runAsync(() => db.recipeDao.getRecipeById('soup'));
    expect(RecipeExtras.parse(saved!.extrasJson).myNotes, 'Extra basil on top');
    expect(saved.notes, 'Author note: use San Marzano tomatoes.');

    // Clear inline personal note.
    await tester.tap(find.byTooltip('Clear note'));
    await _settle(tester);
    saved = await tester.runAsync(() => db.recipeDao.getRecipeById('soup'));
    expect(RecipeExtras.parse(saved!.extrasJson).myNotes, isNull);
    expect(saved.notes, 'Author note: use San Marzano tomatoes.');
    await _drainSnackbars(tester);

    // Edit My notes inside RecipeEditScreen without touching recipe.notes.
    router.push('/recipe/soup/edit');
    await _settle(tester);
    final editMyNotes = find.byKey(const Key('recipeEditMyNotesField'));
    await tester.ensureVisible(editMyNotes);
    await tester.enterText(editMyNotes, 'Double batch for freezing');
    await tester.tap(find.text('Save'));
    await _settle(tester);

    saved = await tester.runAsync(() => db.recipeDao.getRecipeById('soup'));
    expect(RecipeExtras.parse(saved!.extrasJson).myNotes, 'Double batch for freezing');
    expect(saved.notes, 'Author note: use San Marzano tomatoes.');

    // Back on RecipeScreen, the new My notes value is displayed inside MyNotesCard.
    expect(
      find.descendant(
        of: find.byType(MyNotesCard),
        matching: find.text('Double batch for freezing'),
      ),
      findsOneWidget,
    );

    await _closeDb(tester, db, router: router, drainSnackbars: true);
  });

  testWidgets(
      'RecipeEditScreen preserves newer DB myNotes when saving an unrelated field',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'r_sync',
        title: 'Old Soup',
        notes: 'Author note stays',
        extrasJson: const RecipeExtras(myNotes: 'Original note').encode(),
        steps: ['Simmer'],
      );
    });

    final router = GoRouter(
      initialLocation: '/recipe/r_sync/edit',
      routes: [
        GoRoute(
          path: '/recipe/:id/edit',
          builder: (context, state) =>
              RecipeEditScreen(recipeId: state.pathParameters['id']!),
        ),
      ],
    );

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

    // Simulate another device / inline edit updating myNotes in the DB while
    // the recipe editor is already open.
    await tester.runAsync(
      () => MyNotesService(db.recipeDao).save('r_sync', 'Synced from tablet'),
    );

    // Edit only the title and save without touching the My notes field.
    final titleField = find.byKey(const Key('recipeTitleField'));
    await tester.ensureVisible(titleField);
    await tester.enterText(titleField, 'Renamed Soup');
    await tester.tap(find.text('Save'));
    await _settle(tester);

    final saved = await tester.runAsync(() => db.recipeDao.getRecipeById('r_sync'));
    expect(saved, isNotNull);
    expect(saved!.title, 'Renamed Soup');
    expect(saved.notes, 'Author note stays');
    expect(RecipeExtras.parse(saved.extrasJson).myNotes, 'Synced from tablet');

    await _closeDb(tester, db, router: router, drainSnackbars: true);
  });

  testWidgets(
      'Del in RecipeListScreen refuses to trash a read-only shared recipe after switching versions',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await db.into(db.cookbooks).insertOnConflictUpdate(
            CookbooksCompanion.insert(
              id: 'shared_ro',
              name: 'Friend Kitchen',
              sharedOwnerId: const drift.Value('owner1'),
            ),
          );
      await _seedRecipe(
        db,
        id: 'home_own',
        cookbookId: 'cb1',
        title: 'Ragu Home',
        steps: ['Quick simmer'],
      );
      await _seedRecipe(
        db,
        id: 'chef_ro',
        cookbookId: 'shared_ro',
        title: 'Ragu Chef',
        steps: ['Slow braise'],
      );
      await db.recipeDao.pairRecipes('home_own', 'chef_ro');
    });

    SharedPreferences.setMockInitialValues({
      'collabCookbookPerms': jsonEncode({'shared_ro': 'read'}),
    });
    await tester.runAsync(() => CollabService.instance.load());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb1'),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeListScreen(title: 'Recipes', cookbookId: 'cb1'),
        ),
      ),
    );
    await _settle(tester);

    // Open own recipe in detail pane, then switch to read-only shared partner.
    await tester.tap(find.text('Ragu Home').first);
    await _settle(tester);
    expect(find.byType(VersionSwitch), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(VersionSwitch), matching: find.text('Chef')),
    );
    await _settle(tester);
    expect(find.text('Slow braise'), findsOneWidget);

    // Press Del: must refuse to trash the read-only shared recipe.
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester);

    final homeAfter = await tester.runAsync(() => db.recipeDao.getRecipeById('home_own'));
    final chefAfter = await tester.runAsync(() => db.recipeDao.getRecipeById('chef_ro'));
    expect(homeAfter, isNotNull);
    expect(chefAfter, isNotNull);
    expect(find.textContaining('only view this cookbook'), findsOneWidget);

    await _closeDb(tester, db, drainSnackbars: true);
  });

  testWidgets(
      'PairVersionsSheet refuses pairing on read-only downgrade and read-only displaced partner',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await db.into(db.cookbooks).insertOnConflictUpdate(
            CookbooksCompanion.insert(
              id: 'cb_collab',
              name: 'Team Kitchen',
              sharedOwnerId: const drift.Value('owner1'),
            ),
          );
      await db.into(db.cookbooks).insertOnConflictUpdate(
            CookbooksCompanion.insert(
              id: 'shared_ro',
              name: 'View Only',
              sharedOwnerId: const drift.Value('owner2'),
            ),
          );
      await _seedRecipe(db, id: 'own_a', cookbookId: 'cb1', title: 'Chili Home', steps: ['Simmer']);
      await _seedRecipe(db, id: 'shared_b', cookbookId: 'cb_collab', title: 'Chili Chef', steps: ['Roast']);
      await _seedRecipe(db, id: 'own_x', cookbookId: 'cb1', title: 'Curry Home', steps: ['Stew']);
      await _seedRecipe(db, id: 'own_y', cookbookId: 'cb1', title: 'Curry Quick', steps: ['Saute']);
      await _seedRecipe(db, id: 'ro_old', cookbookId: 'shared_ro', title: 'Curry Classic', steps: ['Toast']);
    });

    SharedPreferences.setMockInitialValues({
      'collabCookbookPerms': jsonEncode({
        'cb_collab': 'edit',
        'shared_ro': 'read',
      }),
    });
    await tester.runAsync(() => CollabService.instance.load());

    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('pair-guard-a'),
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeScreen(recipeId: 'own_a'),
        ),
      ),
    );
    await _settle(tester);

    // Case A: candidate is listed while cb_collab has edit permission, then
    // downgraded to read-only before confirm.
    await tester.tap(find.byTooltip('More'));
    await _settle(tester);
    await tester.tap(find.text('Add another version'));
    await _settle(tester);
    await tester.tap(find.text('Pick a recipe you have'));
    await _settle(tester);
    expect(find.text('Chili Chef'), findsOneWidget);

    SharedPreferences.setMockInitialValues({
      'collabCookbookPerms': jsonEncode({
        'cb_collab': 'read',
        'shared_ro': 'read',
      }),
    });
    await tester.runAsync(() => CollabService.instance.load());

    await tester.tap(find.text('Chili Chef'));
    await _settle(tester);

    final ownAAfter = await tester.runAsync(() => db.recipeDao.getRecipeById('own_a'));
    final sharedBAfter = await tester.runAsync(() => db.recipeDao.getRecipeById('shared_b'));
    expect(RecipeExtras.parse(ownAAfter!.extrasJson).pair, isNull);
    expect(RecipeExtras.parse(sharedBAfter!.extrasJson).pair, isNull);
    expect(find.textContaining('only view this cookbook'), findsOneWidget);
    await _drainSnackbars(tester);

    // Case B: own_y is listed while unpaired, then paired with read-only ro_old
    // before the user taps own_y. Pairing must be refused with zero DB writes.
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('pair-guard-b'),
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeScreen(recipeId: 'own_x'),
        ),
      ),
    );
    await _settle(tester);

    await tester.tap(find.byTooltip('More'));
    await _settle(tester);
    await tester.tap(find.text('Add another version'));
    await _settle(tester);
    await tester.tap(find.text('Pick a recipe you have'));
    await _settle(tester);
    expect(find.text('Curry Quick'), findsOneWidget);

    await db.recipeDao.pairRecipes('own_y', 'ro_old');
    await _settle(tester);

    await tester.tap(find.text('Curry Quick'));
    await _settle(tester);

    final ownXAfter = await tester.runAsync(() => db.recipeDao.getRecipeById('own_x'));
    final ownYAfter = await tester.runAsync(() => db.recipeDao.getRecipeById('own_y'));
    final roOldAfter = await tester.runAsync(() => db.recipeDao.getRecipeById('ro_old'));
    expect(RecipeExtras.parse(ownXAfter!.extrasJson).pair, isNull);
    expect(RecipeExtras.parse(ownYAfter!.extrasJson).pair?.withId, 'ro_old');
    expect(RecipeExtras.parse(roOldAfter!.extrasJson).pair?.withId, 'own_y');
    expect(find.textContaining('only view this cookbook'), findsOneWidget);
    await _drainSnackbars(tester);

    // Case C: _startFromCopy refuses with zero duplicate when source cookbook
    // downgrades to read-only while the sheet is open.
    SharedPreferences.setMockInitialValues({
      'collabCookbookPerms': jsonEncode({
        'cb_collab': 'edit',
        'shared_ro': 'read',
      }),
    });
    await tester.runAsync(() => CollabService.instance.load());

    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('pair-guard-c'),
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeScreen(recipeId: 'shared_b'),
        ),
      ),
    );
    await _settle(tester);

    final countBefore = (await tester.runAsync(() => db.recipeDao.getAllRecipes()))!.length;
    await tester.tap(find.byTooltip('More'));
    await _settle(tester);
    await tester.tap(find.text('Add another version'));
    await _settle(tester);

    SharedPreferences.setMockInitialValues({
      'collabCookbookPerms': jsonEncode({
        'cb_collab': 'read',
        'shared_ro': 'read',
      }),
    });
    await tester.runAsync(() => CollabService.instance.load());

    await tester.tap(find.text('Start from a copy'));
    await _settle(tester);

    final countAfter = (await tester.runAsync(() => db.recipeDao.getAllRecipes()))!.length;
    final sharedBCopyAfter = await tester.runAsync(() => db.recipeDao.getRecipeById('shared_b'));
    expect(countAfter, countBefore);
    expect(RecipeExtras.parse(sharedBCopyAfter!.extrasJson).pair, isNull);
    expect(find.textContaining('only view this cookbook'), findsOneWidget);

    await _closeDb(tester, db, drainSnackbars: true);
  });

  testWidgets(
      'add-only collaborator cannot trash a recipe via Del in RecipeListScreen while edit collaborator can',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await db.into(db.cookbooks).insertOnConflictUpdate(
            CookbooksCompanion.insert(
              id: 'cb_add',
              name: 'Add Only Shared',
              sharedOwnerId: const drift.Value('owner1'),
            ),
          );
      await db.into(db.cookbooks).insertOnConflictUpdate(
            CookbooksCompanion.insert(
              id: 'cb_edit',
              name: 'Full Edit Shared',
              sharedOwnerId: const drift.Value('owner2'),
            ),
          );
      await _seedRecipe(
        db,
        id: 'r_add',
        cookbookId: 'cb_add',
        title: 'Shared Soup',
        steps: ['Simmer'],
      );
      await _seedRecipe(
        db,
        id: 'r_edit',
        cookbookId: 'cb_edit',
        title: 'Editable Soup',
        steps: ['Simmer'],
      );
    });

    SharedPreferences.setMockInitialValues({
      'collabCookbookPerms': jsonEncode({
        'cb_add': 'add',
        'cb_edit': 'edit',
      }),
    });
    await tester.runAsync(() => CollabService.instance.load());

    // 1. 'add'-only collaborator presses Del -> refused, recipe stays live.
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('collab-add-list'),
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb_add'),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeListScreen(title: 'Add Only Shared', cookbookId: 'cb_add'),
        ),
      ),
    );
    await _settle(tester);

    await tester.tap(find.byKey(const ValueKey('r_add')));
    await _settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester);

    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('r_add')),
      isNotNull,
    );
    expect(find.textContaining('only view this cookbook'), findsOneWidget);
    await _drainSnackbars(tester);

    // 2. 'edit' collaborator presses Del -> trashed cleanly with Undo.
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('collab-edit-list'),
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb_edit'),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeListScreen(title: 'Full Edit Shared', cookbookId: 'cb_edit'),
        ),
      ),
    );
    await _settle(tester);

    await tester.tap(find.byKey(const ValueKey('r_edit')));
    await _settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await _settle(tester);

    expect(
      await tester.runAsync(() => db.recipeDao.getRecipeById('r_edit')),
      isNull,
    );
    expect(find.text('Undo'), findsOneWidget);

    await _closeDb(tester, db, drainSnackbars: true);
  });

  testWidgets(
      'PairVersionsSheet runs permission validation and writes inside one atomic transaction',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    final recordingDao = _RecordingTxRecipeDao(db);
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'own_src', cookbookId: 'cb1', title: 'Chili Home', steps: ['Simmer']);
      await _seedRecipe(db, id: 'own_a', cookbookId: 'cb1', title: 'Risotto Home', steps: ['Stir']);
      await _seedRecipe(db, id: 'own_b', cookbookId: 'cb1', title: 'Risotto Chef', steps: ['Reduce stock']);
    });

    // Part A: if pairRecipes fails inside _startFromCopy, the outer transaction
    // rolls back duplicateRecipe so zero orphaned copy remains in the DB.
    recordingDao.throwOnPair = true;
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('tx-copy-rollback'),
        overrides: [
          databaseProvider.overrideWithValue(db),
          recipeDaoProvider.overrideWithValue(recordingDao),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeScreen(recipeId: 'own_src'),
        ),
      ),
    );
    await _settle(tester);

    final countBefore = (await tester.runAsync(() => db.recipeDao.getAllRecipes()))!.length;
    await tester.tap(find.byTooltip('More'));
    await _settle(tester);
    await tester.tap(find.text('Add another version'));
    await _settle(tester);
    recordingDao.ops.clear();
    await tester.tap(find.text('Start from a copy'));
    await _settle(tester);

    final countAfterRollback = (await tester.runAsync(() => db.recipeDao.getAllRecipes()))!.length;
    final srcAfterRollback = await tester.runAsync(() => db.recipeDao.getRecipeById('own_src'));
    expect(countAfterRollback, countBefore);
    expect(RecipeExtras.parse(srcAfterRollback!.extrasJson).pair, isNull);
    await _drainSnackbars(tester);

    // Part B: _startFromCopy runs permission check + duplicate + pair in ONE outer tx.
    recordingDao.throwOnPair = false;
    recordingDao.ops.clear();
    await tester.tap(find.text('Start from a copy'));
    await _settle(tester);

    final getOp = recordingDao.ops.firstWhere((e) => e.$1 == 'get:own_src');
    final dupOp = recordingDao.ops.firstWhere((e) => e.$1 == 'duplicate:own_src');
    final pairOp = recordingDao.ops.firstWhere((e) => e.$1.startsWith('pair:own_src:'));
    expect(getOp.$2, isNotNull);
    expect(dupOp.$2, getOp.$2);
    expect(pairOp.$2, getOp.$2);
    final srcPaired = await tester.runAsync(() => db.recipeDao.getRecipeById('own_src'));
    expect(RecipeExtras.parse(srcPaired!.extrasJson).pair, isNotNull);
    await _drainSnackbars(tester);

    // Part C: _pairWithExisting runs permission check + pairRecipes in ONE outer tx.
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('tx-pair-existing'),
        overrides: [
          databaseProvider.overrideWithValue(db),
          recipeDaoProvider.overrideWithValue(recordingDao),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeScreen(recipeId: 'own_a'),
        ),
      ),
    );
    await _settle(tester);

    await tester.tap(find.byTooltip('More'));
    await _settle(tester);
    await tester.tap(find.text('Add another version'));
    await _settle(tester);
    await tester.tap(find.text('Pick a recipe you have'));
    await _settle(tester);

    recordingDao.ops.clear();
    await tester.tap(find.text('Risotto Chef'));
    await _settle(tester);

    final getA = recordingDao.ops.firstWhere((e) => e.$1 == 'get:own_a');
    final getB = recordingDao.ops.firstWhere((e) => e.$1 == 'get:own_b');
    final pairAB = recordingDao.ops.firstWhere((e) => e.$1 == 'pair:own_a:own_b');
    expect(getA.$2, isNotNull);
    expect(getB.$2, getA.$2);
    expect(pairAB.$2, getA.$2);
    final rowA = await tester.runAsync(() => db.recipeDao.getRecipeById('own_a'));
    final rowB = await tester.runAsync(() => db.recipeDao.getRecipeById('own_b'));
    expect(RecipeExtras.parse(rowA!.extrasJson).pair?.withId, 'own_b');
    expect(RecipeExtras.parse(rowB!.extrasJson).pair?.withId, 'own_a');

    await _closeDb(tester, db, drainSnackbars: true);
  });

  testWidgets(
      'paired recipes collapse to one card with 2 versions badge and clean base title across desktop list, wide photo grid, and mobile grid',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'domes_home',
        title: 'Stolen Kiss Coconut and Pineapple Domes (At Home)',
        prepMinutes: 15,
        cookMinutes: 10,
        steps: ['Spoon mousse into chilled glasses'],
      );
      await _seedRecipe(
        db,
        id: 'domes_chef',
        title: 'Stolen Kiss Coconut and Pineapple Domes',
        prepMinutes: 60,
        cookMinutes: 45,
        steps: ['Spray velvet cocoa butter over frozen silicone domes'],
      );
      await db.recipeDao.pairRecipes('domes_home', 'domes_chef');
    });

    // 1. Desktop list (1280px): 1 collapsed row with clean base title and "2 versions".
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('collapse-desktop-list'),
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb1'),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeListScreen(title: 'Recipes', cookbookId: 'cb1'),
        ),
      ),
    );
    await _settle(tester);

    expect(find.byType(RecipeListRow), findsOneWidget);
    expect(find.byKey(const ValueKey('domes_home')), findsOneWidget);
    expect(find.byKey(const ValueKey('domes_chef')), findsNothing);
    // Clean base title without "(At Home)" shown in the list row, plus "2 versions".
    final rowFinder = find.byKey(const ValueKey('domes_home'));
    expect(
      find.descendant(
        of: rowFinder,
        matching: find.text('Stolen Kiss Coconut and Pineapple Domes'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rowFinder, matching: find.textContaining('(At Home)')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: rowFinder,
        matching: find.textContaining('2 versions', findRichText: true),
      ),
      findsOneWidget,
    );
    // Opens At home version by default in the detail pane.
    expect(find.text('Spoon mousse into chilled glasses'), findsOneWidget);

    // 2. Wide desktop (>=1800px) photo tiles: 1 collapsed RecipePhotoTile.
    tester.view.physicalSize = const Size(1920, 1080);
    await _settle(tester);
    expect(find.byType(RecipePhotoTile), findsOneWidget);
    expect(find.byKey(const ValueKey('domes_home')), findsOneWidget);
    expect(find.byKey(const ValueKey('domes_chef')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('domes_home')),
        matching: find.text('Stolen Kiss Coconut and Pineapple Domes'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('domes_home')),
        matching: find.textContaining('2 versions', findRichText: true),
      ),
      findsOneWidget,
    );

    // 3. Mobile grid (390px): 1 collapsed RecipeGridCard with "2 versions" badge and clean title,
    // tapping navigates to the At home version.
    tester.view.physicalSize = const Size(390, 844);
    final openedIds = <String>[];
    final mobileRouter = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const RecipeListScreen(title: 'Recipes', cookbookId: 'cb1'),
        ),
        GoRoute(
          path: '/recipe/:id',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            openedIds.add(id);
            return Scaffold(body: Text('Opened $id'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('collapse-mobile-grid'),
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb1'),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: mobileRouter,
        ),
      ),
    );
    await _settle(tester);

    expect(find.byType(RecipeGridCard), findsOneWidget);
    expect(find.text('Stolen Kiss Coconut and Pineapple Domes'), findsOneWidget);
    expect(find.textContaining('(At Home)'), findsNothing);
    expect(find.text('2 versions'), findsOneWidget);

    await tester.tap(find.byType(RecipeGridCard));
    await _settle(tester);
    expect(openedIds, ['domes_home']);

    await _closeDb(tester, db, router: mobileRouter);
  });

  testWidgets(
      'search or filter matching only one half keeps that recipe uncollapsed with its own version badge',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(
        db,
        id: 'sphere_home',
        title: 'Sugar Sphere (At Home)',
        prepMinutes: 10,
        cookMinutes: 10,
        ingredients: [('granulated sugar', '100', 'g')],
        steps: ['Caramelize sugar in a skillet'],
      );
      await _seedRecipe(
        db,
        id: 'sphere_chef',
        title: 'Sugar Sphere',
        prepMinutes: 45,
        cookMinutes: 30,
        ingredients: [('isomalt', '250', 'g')],
        steps: ['Blow warm isomalt dome with sugar pump'],
      );
      await db.recipeDao.pairRecipes('sphere_home', 'sphere_chef');
    });

    // 1. Search matching only "isomalt" (Chef half) -> shows Chef uncollapsed with "Chef" badge.
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('search-only-chef'),
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb1'),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SearchScreen(initialQuery: 'isomalt'),
        ),
      ),
    );
    await _settle(tester);
    await tester.pump(const Duration(milliseconds: 250));
    await _settle(tester);

    expect(find.byType(RecipeListRow), findsOneWidget);
    expect(find.byKey(const ValueKey('sphere_chef')), findsOneWidget);
    expect(find.textContaining('2 versions', findRichText: true), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('sphere_chef')),
        matching: find.textContaining('Chef', findRichText: true),
      ),
      findsOneWidget,
    );

    // 2. Quick filter "Under 30 min" in RecipeListScreen matches only Home (20 min) ->
    // shows Home uncollapsed with "At home" badge.
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('list-only-home'),
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb1'),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeListScreen(title: 'Recipes', cookbookId: 'cb1'),
        ),
      ),
    );
    await _settle(tester);

    // Before filter: collapsed into 1 row with "2 versions".
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('sphere_home')),
        matching: find.textContaining('2 versions', findRichText: true),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Under 30 min'));
    await _settle(tester);

    expect(find.byType(RecipeListRow), findsOneWidget);
    expect(find.byKey(const ValueKey('sphere_home')), findsOneWidget);
    expect(find.textContaining('2 versions', findRichText: true), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('sphere_home')),
        matching: find.textContaining('At home', findRichText: true),
      ),
      findsOneWidget,
    );

    await _closeDb(tester, db);
  });

  testWidgets(
      'desktop ArrowDown and ArrowUp navigate smoothly across collapsed rows while viewing Chef half',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _makeDb(tester);
    await tester.runAsync(() async {
      await _seedRecipe(db, id: 'a_solo', title: 'Apple Tart', steps: ['Slice apples']);
      await _seedRecipe(db, id: 'b_home', title: 'Brioche (At Home)', steps: ['Quick knead']);
      await _seedRecipe(db, id: 'b_chef', title: 'Brioche', steps: ['Overnight cold ferment']);
      await _seedRecipe(db, id: 'c_solo', title: 'Carrot Cake', steps: ['Grate carrots']);
      await db.recipeDao.pairRecipes('b_home', 'b_chef');
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          selectedCookbookIdProvider.overrideWith((ref) => 'cb1'),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme(AppColorTheme.values.first),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecipeListScreen(title: 'Recipes', cookbookId: 'cb1'),
        ),
      ),
    );
    await _settle(tester);

    // 3 visible rows (Apple Tart, collapsed Brioche, Carrot Cake).
    expect(find.byType(RecipeListRow), findsNWidgets(3));

    // Focus list on Apple Tart, ArrowDown -> Brioche (opens At home).
    await tester.tap(find.byKey(const ValueKey('a_solo')));
    await _settle(tester);
    expect(find.text('Slice apples'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await _settle(tester);
    expect(find.text('Quick knead'), findsOneWidget);
    expect(tester.widget<RecipeListRow>(find.byKey(const ValueKey('b_home'))).active, isTrue);

    // Switch detail pane to Chef version of Brioche, then ArrowDown -> Carrot Cake.
    await tester.tap(
      find.descendant(of: find.byType(VersionSwitch), matching: find.text('Chef')),
    );
    await _settle(tester);
    expect(find.text('Overnight cold ferment'), findsOneWidget);
    expect(tester.widget<RecipeListRow>(find.byKey(const ValueKey('b_home'))).active, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await _settle(tester);
    expect(find.text('Grate carrots'), findsOneWidget);
    expect(tester.widget<RecipeListRow>(find.byKey(const ValueKey('c_solo'))).active, isTrue);

    // ArrowUp -> back to collapsed Brioche (At home).
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await _settle(tester);
    expect(find.text('Quick knead'), findsOneWidget);
    expect(tester.widget<RecipeListRow>(find.byKey(const ValueKey('b_home'))).active, isTrue);

    await _closeDb(tester, db);
  });
}
