// © 2026 Affluent Labs LLC. All rights reserved.

import 'dart:ui' show PointerDeviceKind;

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' hide Step;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/router/router.dart' show recipeRouteScreen;
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/theme/app_colors.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/theme/tokens.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_screen.dart';
import 'package:recipespellbook/ui/screens/settings/nutrition_settings_screen.dart'
    show NutritionWidget;
import 'package:recipespellbook/ui/widgets/my_notes_card.dart';
import 'package:recipespellbook/ui/widgets/nutrition_calculation_sheet.dart';
import 'package:recipespellbook/ui/widgets/version_switch.dart';
import 'package:recipespellbook/utils/step_ingredient_matcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 80));
  }
}

Future<AppDatabase> _seedDesktopDb(WidgetTester tester) async {
  return (await tester.runAsync(() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.select(db.cookbooks).get();
    await db.into(db.cookbooks).insertOnConflictUpdate(
          CookbooksCompanion.insert(id: 'cb_italian', name: 'Italian Classics'),
        );

    Future<void> addRecipe({
      required String id,
      required String title,
      String? description,
      String? notes,
      String? extrasJson,
      int prep = 15,
      int cook = 30,
      List<(String id, String name, String? amount, String? unit, String? notes)>
          ingredients = const [],
      List<(String id, String instruction)> steps = const [],
    }) async {
      await db.into(db.recipes).insertOnConflictUpdate(
            RecipesCompanion.insert(
              id: id,
              cookbookId: 'cb_italian',
              title: title,
              description: drift.Value(description),
              servings: const drift.Value('4 servings'),
              prepTimeMinutes: drift.Value(prep),
              cookTimeMinutes: drift.Value(cook),
              notes: drift.Value(notes),
              extrasJson: drift.Value(extrasJson),
            ),
          );
      for (var i = 0; i < ingredients.length; i++) {
        final (ingId, name, amount, unit, ingNotes) = ingredients[i];
        await db.recipeDao.insertIngredient(
          IngredientsCompanion.insert(
            id: ingId,
            recipeId: id,
            sortOrder: i,
            name: name,
            amount: drift.Value(amount),
            unit: drift.Value(unit),
            notes: drift.Value(ingNotes),
          ),
        );
      }
      for (var i = 0; i < steps.length; i++) {
        final (stepId, instruction) = steps[i];
        await db.recipeDao.insertStep(
          StepsCompanion.insert(
            id: stepId,
            recipeId: id,
            sortOrder: i,
            instruction: instruction,
          ),
        );
      }
    }

    await addRecipe(
      id: 'rec_main',
      title: 'Rigatoni alla Norma',
      description: 'Silky roasted eggplant folded into bright tomato sauce with basil.',
      notes: 'Salt the eggplant early so it browns instead of steaming.',
      extrasJson: const RecipeExtras(myNotes: 'Save extra pasta water.').encode(),
      ingredients: [
        ('ing_eggplant', 'eggplant', '2', 'large', null),
        ('ing_garlic', 'garlic cloves', '4', null, 'thinly sliced'),
        ('ing_tomato', 'plum tomatoes', '800', 'g', null),
        ('ing_basil', 'fresh basil', '1', 'bunch', null),
        for (var i = 0; i < 14; i++)
          ('ing_extra_$i', 'pantry herb $i', '1', 'tsp', null),
      ],
      steps: [
        ('step_1', 'Roast the diced eggplant for 25 minutes until deep golden.'),
        ('step_2', 'Saute the garlic cloves gently, then simmer the plum tomatoes for 15 minutes.'),
        ('step_3', 'Toss with torn basil leaves and serve warm.'),
        for (var i = 4; i <= 16; i++)
          (
            'step_$i',
            'Extra method note step $i with plenty of detail so the method column scrolls independently.',
          ),
      ],
    );

    await addRecipe(
      id: 'rec_chef',
      title: 'Rigatoni alla Norma (Chef)',
      description: 'Salted, fried eggplant ribbons with hand-milled passata.',
      ingredients: [('ing_c_1', 'san marzano tomatoes', '1', 'kg', null)],
      steps: [('step_c_1', 'Fry eggplant ribbons and fold into warm passata.')],
    );
    await db.recipeDao.pairRecipes('rec_main', 'rec_chef');

    await addRecipe(
      id: 'rec_n1',
      title: 'Cacio e Pepe',
      prep: 5,
      cook: 15,
      steps: [('n1_s1', 'Emulsify pecorino and black pepper.')],
    );
    await addRecipe(
      id: 'rec_n2',
      title: 'Pesto Genovese',
      prep: 10,
      cook: 10,
      steps: [('n2_s1', 'Pound basil and pine nuts.')],
    );
    await addRecipe(
      id: 'rec_n3',
      title: 'Amatriciana',
      prep: 10,
      cook: 25,
      steps: [('n3_s1', 'Render guanciale and simmer tomatoes.')],
    );
    return db;
  }))!;
}

Future<void> _tearDownDb(
  WidgetTester tester,
  AppDatabase db, {
  GoRouter? router,
}) async {
  await tester.pumpWidget(const SizedBox());
  await _settle(tester, rounds: 3);
  router?.dispose();
  await tester.runAsync(
    () => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}),
  );
}

Color? _containerBg(WidgetTester tester, Key key) {
  final widget = tester.widget<AnimatedContainer>(find.byKey(key));
  final dec = widget.decoration as BoxDecoration?;
  return dec?.color;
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

  group('step_ingredient_matcher', () {
    Ingredient ing(String id, String name, {String? notes}) => Ingredient(
          id: id,
          recipeId: 'r',
          sortOrder: 0,
          name: name,
          notes: notes,
        );

    Step stp(String id, String instruction, {String? notes}) => Step(
          id: id,
          recipeId: 'r',
          sortOrder: 0,
          instruction: instruction,
          notes: notes,
        );

    test('matches whole words and stems without substring false positives', () {
      final matches = matchStepsAndIngredients(
        ingredients: [
          ing('i_oil', 'olive oil'),
          ing('i_ice', 'ice'),
          ing('i_tom', 'tomatoes'),
          ing('i_scallion', 'scallions'),
        ],
        steps: [
          stp('s1', 'Bring water to a boil and slice the tomato.'),
          stp('s2', 'Drizzle olive oil over the green onion.'),
        ],
      );

      // "boil" must not match "oil"; "slice" must not match "ice".
      expect(matches.ingredientsForStep('s1'), {'i_tom'});
      expect(matches.stepsForIngredient('i_oil'), {'s2'});
      expect(matches.stepsForIngredient('i_ice'), isEmpty);
      // Synonym matching ("scallions" <-> "green onion") works bidirectionally.
      expect(matches.ingredientsForStep('s2'), {'i_oil', 'i_scallion'});
      expect(matches.stepsForIngredient('i_scallion'), {'s2'});
    });

    test('uses section fallback for unnamed items and guards cross-section matches', () {
      final matches = matchStepsAndIngredients(
        ingredients: [
          ing('h1', 'For the sauce', notes: '__header__'),
          ing('i_s_butter', 'butter'),
          ing('i_s_thyme', 'thyme'),
          ing('h2', 'For the crust', notes: '__header__'),
          ing('i_c_butter', 'butter'),
        ],
        steps: [
          stp('s_sauce', 'Make the sauce by melting butter in a pan.'),
          stp('s_crust', 'Make the crust by cutting butter into dough.'),
        ],
      );

      // Sauce step gets sauce butter + unnamed sauce thyme, NOT crust butter.
      expect(matches.ingredientsForStep('s_sauce'), {'i_s_butter', 'i_s_thyme'});
      expect(matches.ingredientsForStep('s_crust'), {'i_c_butter'});
      expect(matches.stepsForIngredient('i_s_thyme'), {'s_sauce'});
    });

    test('explicit step section headers separate duplicate ingredients per section without substring bleed', () {
      final matches = matchStepsAndIngredients(
        ingredients: [
          ing('h_crust', 'For the Crust', notes: '__header__'),
          ing('i_c_butter', 'butter'),
          ing('i_c_flour', 'flour'),
          ing('h_sauce', 'For the Sauce', notes: '__header__'),
          ing('i_s_butter', 'butter'),
          ing('i_s_thyme', 'thyme'),
        ],
        steps: [
          stp('sh_crust', 'For the Crust', notes: '__header__'),
          stp('s_crust', 'Melt butter and stir in flour.'),
          stp('sh_sauce', 'For the Sauce', notes: '__header__'),
          stp('s_sauce', 'Whisk butter until glossy.'),
        ],
      );

      // Neither step mentions "crust" or "sauce" in its text; explicit step
      // headers keep crust butter and sauce butter strictly separated.
      expect(matches.ingredientsForStep('s_crust'), {'i_c_butter', 'i_c_flour'});
      expect(matches.ingredientsForStep('s_sauce'), {'i_s_butter', 'i_s_thyme'});
      expect(matches.stepsForIngredient('i_c_butter'), {'s_crust'});
      expect(matches.stepsForIngredient('i_s_butter'), {'s_sauce'});
      expect(matches.stepsForIngredient('i_s_thyme'), {'s_sauce'});

      // Whole-word section matching: "saucer" must not trigger "For the Sauce".
      final noSub = matchStepsAndIngredients(
        ingredients: [
          ing('h_crust', 'For the Crust', notes: '__header__'),
          ing('i_c_butter', 'butter'),
          ing('h_sauce', 'For the Sauce', notes: '__header__'),
          ing('i_s_butter', 'butter'),
        ],
        steps: [
          stp('s1', 'Make the crust with butter.'),
          stp('s2', 'Rest on a saucer with extra butter.'),
        ],
      );
      expect(noSub.ingredientsForStep('s2'), {'i_c_butter'});
    });

    test('suppresses conflicting partial multi-word matches like olive oil vs sesame oil', () {
      final matches = matchStepsAndIngredients(
        ingredients: [
          ing('i_olive', 'olive oil'),
          ing('i_sesame', 'sesame oil'),
          ing('i_dark_soy', 'dark soy sauce'),
          ing('i_light_soy', 'light soy sauce'),
          ing('i_garlic', 'garlic cloves'),
        ],
        steps: [
          stp('s1', 'Add olive oil and saute the garlic.'),
          stp('s2', 'Finish with sesame oil and dark soy sauce.'),
          stp('s3', 'Drizzle with oil.'),
        ],
      );

      expect(matches.ingredientsForStep('s1'), {'i_olive', 'i_garlic'});
      expect(matches.stepsForIngredient('i_sesame'), {'s2'});
      expect(matches.ingredientsForStep('s2'), {'i_sesame', 'i_dark_soy'});
      expect(matches.stepsForIngredient('i_light_soy'), isEmpty);
      expect(matches.ingredientsForStep('s3'), isEmpty);
    });

    test('suppressed ambiguous ingredients are excluded from Tier 2 section fallback', () {
      final matches = matchStepsAndIngredients(
        ingredients: [
          ing('h_sauce', 'For the Sauce', notes: '__header__'),
          ing('i_olive', 'olive oil'),
          ing('i_sesame', 'sesame oil'),
          ing('i_thyme', 'thyme'),
        ],
        steps: [
          stp('sh_sauce', 'For the Sauce', notes: '__header__'),
          stp('s1', 'Add olive oil to the pan.'),
          stp('s2', 'Finish with the remaining oil.'),
        ],
      );

      // Step 1 gets olive oil + genuinely unnamed thyme via section fallback,
      // NOT sesame oil whose partial match on "oil" was suppressed.
      expect(matches.ingredientsForStep('s1'), {'i_olive', 'i_thyme'});
      expect(matches.stepsForIngredient('i_sesame'), isEmpty);
      expect(matches.ingredientsForStep('s2'), isEmpty);
    });

    test('other-section step does not suppress an ingredient from Tier 2 fallback in its own section', () {
      final matches = matchStepsAndIngredients(
        ingredients: [
          ing('h_sauce', 'For the Sauce', notes: '__header__'),
          ing('i_olive', 'olive oil'),
          ing('h_dressing', 'For the Dressing', notes: '__header__'),
          ing('i_sesame', 'sesame oil'),
        ],
        steps: [
          stp('sh_sauce', 'For the Sauce', notes: '__header__'),
          stp('s1', 'Add olive oil.'),
          stp('sh_dressing', 'For the Dressing', notes: '__header__'),
          stp('s2', 'Whisk everything together.'),
        ],
      );

      expect(matches.ingredientsForStep('s1'), {'i_olive'});
      expect(matches.ingredientsForStep('s2'), {'i_sesame'});
      expect(matches.stepsForIngredient('i_sesame'), {'s2'});
    });

    test('single-token ambiguity is scoped to section-eligible ingredients', () {
      final matches = matchStepsAndIngredients(
        ingredients: [
          ing('h_sauce', 'For the Sauce', notes: '__header__'),
          ing('i_olive', 'olive oil'),
          ing('h_dressing', 'For the Dressing', notes: '__header__'),
          ing('i_sesame', 'sesame oil'),
        ],
        steps: [
          stp('sh_sauce', 'For the Sauce', notes: '__header__'),
          stp('s1', 'Add oil.'),
          stp('sh_dressing', 'For the Dressing', notes: '__header__'),
          stp('s2', 'Whisk everything together.'),
        ],
      );

      // In Sauce, olive oil is the only eligible oil, so "Add oil." matches it.
      expect(matches.ingredientsForStep('s1'), {'i_olive'});
      expect(matches.ingredientsForStep('s2'), {'i_sesame'});
    });
  });

  testWidgets('laptop 1280px renders 2-column Kitchen Table layout with sticky ingredients and breadcrumb',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDesktopDb(tester);
    final router = GoRouter(
      initialLocation: '/recipe/rec_main',
      routes: [
        GoRoute(
          path: '/recipes',
          builder: (_, _) => const Scaffold(body: Text('Recipes Destination')),
        ),
        GoRoute(
          path: '/recipe/:id',
          builder: (_, state) => recipeRouteScreen(state),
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

      // 2 columns present, 3rd aside absent at 1280px.
      expect(find.byKey(const Key('desktop_recipe_breadcrumb')), findsOneWidget);
      expect(find.byKey(const Key('desktop_recipe_ingredients_column')), findsOneWidget);
      expect(find.byKey(const Key('desktop_recipe_method_column')), findsOneWidget);
      expect(find.byKey(const Key('desktop_recipe_aside_column')), findsNothing);

      // Ingredients column width is 352px on 1280px laptop.
      final ingSize = tester.getSize(find.byKey(const Key('desktop_recipe_ingredients_column')));
      expect(ingSize.width, closeTo(352, 0.5));

      // Breadcrumb shows cookbook link and Edit/Print/Share actions.
      expect(
        find.descendant(
          of: find.byKey(const Key('desktop_recipe_breadcrumb')),
          matching: find.text('Italian Classics'),
        ),
        findsOneWidget,
      );
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Print'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);

      // VersionSwitch and MyNotesCard live in the method column on laptop.
      expect(find.byType(VersionSwitch), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('desktop_recipe_method_column')),
          matching: find.byType(MyNotesCard),
        ),
        findsOneWidget,
      );
      expect(
        find.text('Salt the eggplant early so it browns instead of steaming.'),
        findsOneWidget,
      );

      // Scrolling the Method column leaves the Ingredients column pinned at top.
      final ingScrollable = find.descendant(
        of: find.byKey(const Key('desktop_recipe_ingredients_column')),
        matching: find.byType(Scrollable),
      );
      final methodScrollable = find.descendant(
        of: find.byKey(const Key('desktop_recipe_method_column')),
        matching: find.byType(Scrollable),
      );
      final ingState = tester.state<ScrollableState>(ingScrollable.first);
      final methodState = tester.state<ScrollableState>(methodScrollable.first);
      expect(ingState.position.pixels, 0);
      expect(methodState.position.pixels, 0);

      methodState.position.jumpTo(300);
      await tester.pump();
      expect(methodState.position.pixels, greaterThan(200));
      expect(ingState.position.pixels, 0, reason: 'ingredients panel stays sticky');

      // Clicking the cookbook breadcrumb navigates to /recipes.
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('desktop_recipe_breadcrumb')),
          matching: find.text('Italian Classics'),
        ),
      );
      await _settle(tester);
      expect(find.text('Recipes Destination'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db, router: router);
    }
  });

  testWidgets('narrow desktop 1024px uses 300px ingredients panel without overflow', (tester) async {
    tester.view.physicalSize = const Size(1024, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDesktopDb(tester);
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RecipeScreen(recipeId: 'rec_main'),
          ),
        ),
      );
      await _settle(tester);

      final ingSize = tester.getSize(find.byKey(const Key('desktop_recipe_ingredients_column')));
      expect(ingSize.width, closeTo(300, 0.5));
      expect(find.byKey(const Key('desktop_recipe_aside_column')), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('big window 1920px renders 3-column layout with photo, notes, MyNotesCard, and neighbors in aside',
      (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDesktopDb(tester);
    final router = GoRouter(
      initialLocation: '/recipe/rec_main',
      routes: [
        GoRoute(
          path: '/recipe/:id',
          builder: (_, state) => recipeRouteScreen(state),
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

      // All 3 columns present with 440px left & right columns.
      expect(find.byKey(const Key('desktop_recipe_ingredients_column')), findsOneWidget);
      expect(find.byKey(const Key('desktop_recipe_method_column')), findsOneWidget);
      expect(find.byKey(const Key('desktop_recipe_aside_column')), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('desktop_recipe_ingredients_column'))).width,
        closeTo(440, 0.5),
      );
      expect(
        tester.getSize(find.byKey(const Key('desktop_recipe_aside_column'))).width,
        closeTo(440, 0.5),
      );

      // Photo, recipe notes, MyNotesCard, and neighbors live in the right Aside.
      final aside = find.byKey(const Key('desktop_recipe_aside_column'));
      expect(find.byKey(const Key('desktop_recipe_header_photo')), findsNothing);
      expect(find.byKey(const Key('desktop_recipe_aside_photo')), findsOneWidget);
      expect(
        find.descendant(
          of: aside,
          matching: find.text('Salt the eggplant early so it browns instead of steaming.'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: aside, matching: find.byType(MyNotesCard)),
        findsOneWidget,
      );
      expect(find.byKey(const Key('desktop_recipe_aside_neighbors')), findsOneWidget);

      // Clicking a neighbor recipe navigates to it.
      final cacio = find.descendant(
        of: find.byKey(const Key('desktop_recipe_aside_neighbors')),
        matching: find.text('Cacio e Pepe'),
      );
      await tester.ensureVisible(cacio);
      await tester.pump();
      await tester.tap(cacio);
      await _settle(tester);

      expect(find.text('Emulsify pecorino and black pepper.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db, router: router);
    }
  });

  testWidgets('bidirectional step <-> ingredient hover and focus highlighting works', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDesktopDb(tester);
    final theme = AppTheme.lightTheme(AppColorTheme.values.first);

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RecipeScreen(recipeId: 'rec_main'),
          ),
        ),
      );
      await _settle(tester);

      final ctx = tester.element(find.byKey(const Key('desktop_recipe_method_column')));
      final expectedTint = ctx.appColors.selectedFill;

      const step1Key = ValueKey('step_row_step_1');
      const step2Key = ValueKey('step_row_step_2');
      const ingEggplantKey = ValueKey('ingredient_row_ing_eggplant');
      const ingGarlicKey = ValueKey('ingredient_row_ing_garlic');
      const ingTomatoKey = ValueKey('ingredient_row_ing_tomato');

      // Initially nothing highlighted.
      expect(_containerBg(tester, ingEggplantKey), Colors.transparent);
      expect(_containerBg(tester, step1Key), Colors.transparent);

      // Hover step 1 ("Roast the diced eggplant...") -> highlights eggplant, not garlic.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(find.byKey(step1Key)));
      await tester.pumpAndSettle();
      expect(_containerBg(tester, step1Key), expectedTint);
      expect(_containerBg(tester, ingEggplantKey), expectedTint);
      expect(_containerBg(tester, ingGarlicKey), Colors.transparent);

      // Hover garlic ingredient -> highlights step 2 (uses garlic), not step 1.
      await mouse.moveTo(tester.getCenter(find.byKey(ingGarlicKey)));
      await tester.pumpAndSettle();
      expect(_containerBg(tester, ingGarlicKey), expectedTint);
      expect(_containerBg(tester, step2Key), expectedTint);
      expect(_containerBg(tester, step1Key), Colors.transparent);

      // Move pointer away -> clears all highlights.
      await mouse.moveTo(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(_containerBg(tester, ingGarlicKey), Colors.transparent);
      expect(_containerBg(tester, step2Key), Colors.transparent);

      // Keyboard focus on tomato ingredient highlights step 2.
      final tomatoChild = find.descendant(
        of: find.descendant(
          of: find.byKey(ingTomatoKey),
          matching: find.byType(InkWell),
        ),
        matching: find.byType(Row),
      );
      Focus.of(tester.element(tomatoChild.first)).requestFocus();
      await tester.pumpAndSettle();
      expect(_containerBg(tester, ingTomatoKey), expectedTint);
      expect(_containerBg(tester, step2Key), expectedTint);
      expect(_containerBg(tester, step1Key), Colors.transparent);

      // Keyboard focus on step 1 highlights eggplant ingredient.
      final step1Child = find.descendant(
        of: find.descendant(
          of: find.byKey(step1Key),
          matching: find.byType(InkWell),
        ),
        matching: find.byType(SizedBox),
      );
      Focus.of(tester.element(step1Child.first)).requestFocus();
      await tester.pumpAndSettle();
      expect(_containerBg(tester, step1Key), expectedTint);
      expect(_containerBg(tester, ingEggplantKey), expectedTint);
      expect(_containerBg(tester, ingTomatoKey), Colors.transparent);
    } finally {
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('phone (<900px) and detail-pane layouts stay untouched', (tester) async {
    final db = await _seedDesktopDb(tester);
    try {
      // 1. Phone layout (390x844): tabbed view, no desktop breadcrumb/columns.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RecipeScreen(recipeId: 'rec_main'),
          ),
        ),
      );
      await _settle(tester);

      expect(find.byKey(const Key('desktop_recipe_breadcrumb')), findsNothing);
      expect(find.byKey(const Key('desktop_recipe_ingredients_column')), findsNothing);
      expect(find.byType(TabBar), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 2. Detail pane on 1280px desktop: uses existing detail-pane layout, not full-page desktop view.
      tester.view.physicalSize = const Size(1280, 900);
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('detail-pane-scope'),
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RecipeScreen(recipeId: 'rec_main', isDetailPane: true),
          ),
        ),
      );
      await _settle(tester);

      expect(find.byKey(const Key('desktop_recipe_breadcrumb')), findsNothing);
      expect(find.byKey(const Key('desktop_recipe_aside_column')), findsNothing);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('read-only shared recipe disables nutrition calculation and writes nothing', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDesktopDb(tester);
    try {
      await tester.runAsync(
        () => CollabService.instance.markCollabCookbook('cb_italian', 'read'),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RecipeScreen(recipeId: 'rec_main'),
          ),
        ),
      );
      await _settle(tester);

      final nutritionFinder = find.byType(NutritionWidget);
      await tester.ensureVisible(nutritionFinder);
      await tester.pump();

      final nutritionWidget = tester.widget<NutritionWidget>(nutritionFinder);
      expect(nutritionWidget.onEmptyTap, isNull);
      expect(find.byIcon(Icons.calculate_outlined), findsNothing);

      // Tapping the empty nutrition area must not open the sheet or write to DB.
      await tester.tap(nutritionFinder);
      await _settle(tester, rounds: 3);
      expect(find.byType(NutritionCalculationSheet), findsNothing);

      final stored = await tester.runAsync(() => db.recipeDao.getRecipeById('rec_main'));
      expect(stored?.nutritionJson, isNull);
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db);
    }
  });

  testWidgets('unsaved MyNotesCard draft survives resizing across the 1800px breakpoint', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = await _seedDesktopDb(tester);
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.lightTheme(AppColorTheme.values.first),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RecipeScreen(recipeId: 'rec_main'),
          ),
        ),
      );
      await _settle(tester);

      // Start editing MyNotesCard inside the Method column at 1280px.
      final editNoteBtn = find.descendant(
        of: find.byType(MyNotesCard),
        matching: find.byIcon(Icons.edit_outlined),
      );
      await tester.ensureVisible(editNoteBtn);
      await tester.pump();
      await tester.tap(editNoteBtn);
      await tester.pump();

      final fieldFinder = find.byKey(const Key('my_notes_inline_field'));
      expect(fieldFinder, findsOneWidget);
      await tester.enterText(fieldFinder, 'Double the basil next time');
      await tester.pump();

      // Resize across >=1800px breakpoint: MyNotesCard moves to the right Aside.
      tester.view.physicalSize = const Size(1920, 1080);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('desktop_recipe_aside_column')),
          matching: find.byType(MyNotesCard),
        ),
        findsOneWidget,
      );
      expect(fieldFinder, findsOneWidget);
      expect(
        tester.widget<TextField>(fieldFinder).controller?.text,
        'Double the basil next time',
      );

      // Resize back to 1280px: MyNotesCard returns to the Method column with draft intact.
      tester.view.physicalSize = const Size(1280, 900);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('desktop_recipe_method_column')),
          matching: find.byType(MyNotesCard),
        ),
        findsOneWidget,
      );
      expect(fieldFinder, findsOneWidget);
      expect(
        tester.widget<TextField>(fieldFinder).controller?.text,
        'Double the basil next time',
      );
      expect(tester.takeException(), isNull);
    } finally {
      await _tearDownDb(tester, db);
    }
  });
}
