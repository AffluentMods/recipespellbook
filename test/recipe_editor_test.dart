// The recipe editor: opening and saving a recipe nobody touched changes
// nothing, typing goes from line to line, a pasted list becomes lines, a step
// can always be added, and a missing title says so.
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' hide Step;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_edit_screen.dart';
import 'package:recipespellbook/ui/widgets/recipe_edit_instructions.dart';
import 'package:recipespellbook/ui/widgets/recipe_extra_photos_editor.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _extras = '{"videoUrl":"https://youtu.be/abc","photos":[{"id":"p1","serverPath":"u/one.jpg"},'
    '{"id":"p2","serverPath":"u/two.jpg"}],"cookLog":[{"id":"c1","at":"2026-05-03T10:00:00.000Z"}],"later":1}';
const _nutrition = '{"calories": 120, "somethingNew": 5}';

Future<void> _settle(WidgetTester tester, {int rounds = 6}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<AppDatabase> _db(WidgetTester tester) async => (await tester.runAsync(() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'c', name: 'C'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r',
            cookbookId: 'c',
            title: 'Rolls',
            nutritionJson: const drift.Value(_nutrition),
            extrasJson: const drift.Value(_extras),
            updatedAt: drift.Value(DateTime(2026, 1, 2)),
          ));
      // Split by an import in ways one line of text cannot say.
      const ings = [
        ('Dough', null, null, '__header__'),
        ('Mehl', '1,5', 'kg', null),
        ('2% milk', '1', 'cup', 'warm'),
        ('large eggs', '2', null, null),
      ];
      for (final (i, (name, amount, unit, notes)) in ings.indexed) {
        await db.into(db.ingredients).insert(IngredientsCompanion.insert(
              id: 'i$i',
              recipeId: 'r',
              sortOrder: i,
              name: name,
              amount: drift.Value(amount),
              unit: drift.Value(unit),
              notes: drift.Value(notes),
            ));
      }
      await db.into(db.steps).insert(StepsCompanion.insert(
          id: 's0', recipeId: 'r', sortOrder: 0, instruction: 'Knead.', durationMinutes: const drift.Value(12)));
      await db.into(db.steps).insert(StepsCompanion.insert(id: 's1', recipeId: 'r', sortOrder: 1, instruction: 'Bake.'));
      return db;
    }))!;

Future<void> _open(WidgetTester tester, AppDatabase db, {String? recipeId = 'r'}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(routes: [
    GoRoute(
      path: '/',
      builder: (context, _) => Scaffold(
        body: Center(child: TextButton(onPressed: () => context.push('/edit'), child: const Text('Open'))),
      ),
    ),
    GoRoute(path: '/edit', builder: (_, _) => RecipeEditScreen(recipeId: recipeId, cookbookId: 'c')),
    GoRoute(path: '/recipe/:id', builder: (_, _) => const SizedBox()),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  ));
  await _settle(tester, rounds: 2);
  await tester.tap(find.text('Open'));
  await _settle(tester, rounds: 10);
  expect(find.byKey(const Key('recipeTitleField')), findsOneWidget);
}

Future<void> _tab(WidgetTester tester, String name) async {
  await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text(name)));
  await _settle(tester);
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text('Save'));
  await _settle(tester, rounds: 12);
}

/// Lets the message at the top run out and slide away.
Future<void> _messageGone(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await _settle(tester);
}

Future<void> _close(WidgetTester tester, AppDatabase db) async {
  await _messageGone(tester);
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(() => db.close().timeout(const Duration(seconds: 2), onTimeout: () {}));
}

Future<(Recipe, List<Ingredient>, List<Step>)> _read(WidgetTester tester, AppDatabase db, [String id = 'r']) async =>
    (await tester.runAsync(() async => (
          (await db.recipeDao.getRecipeById(id))!,
          await db.recipeDao.getIngredientsForRecipe(id),
          await db.recipeDao.getStepsForRecipe(id),
        )))!;

/// The ingredient fields on screen, top to bottom.
List<TextField> _lines(WidgetTester tester) => [
      for (final f in tester.widgetList<TextField>(find.descendant(
        of: find.byType(SliverReorderableList),
        matching: find.byType(TextField),
      )))
        f,
    ];

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUp(() => SharedPreferences.setMockInitialValues({}));
  const timeout = Timeout(Duration(seconds: 120));

  testWidgets('saving a recipe nobody touched changes nothing at all', (tester) async {
    final db = await _db(tester);
    final before = await _read(tester, db);
    await _open(tester, db);
    await _tab(tester, 'Ingredients');
    await _tab(tester, 'Instructions');
    await _save(tester);
    expect(find.byType(RecipeEditScreen), findsNothing);
    final after = await _read(tester, db);
    expect(after.$1, before.$1);
    expect(after.$2, before.$2);
    expect(after.$3, before.$3);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('changing the title leaves what the page does not show', (tester) async {
    final db = await _db(tester);
    final before = await _read(tester, db);
    await _open(tester, db);
    await tester.enterText(find.byKey(const Key('recipeTitleField')), 'Better rolls');
    await _save(tester);
    final (recipe, ingredients, steps) = await _read(tester, db);
    expect(recipe.title, 'Better rolls');
    expect(recipe.rating, isNull);
    expect(recipe.nutritionJson, _nutrition);
    expect(recipe.extrasJson, contains('"later":1'));
    final extras = RecipeExtras.parse(recipe.extrasJson);
    expect(extras.videoUrl, 'https://youtu.be/abc');
    expect([for (final p in extras.photos) p.serverPath], ['u/one.jpg', 'u/two.jpg']);
    expect(extras.cookLog, hasLength(1));
    expect(ingredients, before.$2);
    expect(steps.first.durationMinutes, 12);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('the cursor goes to the new line, and Enter goes on', (tester) async {
    final db = await _db(tester);
    await _open(tester, db);
    await _tab(tester, 'Ingredients');
    // Another line has the cursor, which used to keep it.
    await tester.tap(find.widgetWithText(TextField, '1,5 kg Mehl'));
    await _settle(tester, rounds: 2);
    await tester.tap(find.text('Ingredient'));
    await _settle(tester, rounds: 4);
    expect(_lines(tester), hasLength(5));
    expect(_lines(tester).last.focusNode!.hasFocus, isTrue);

    await tester.enterText(find.byWidget(_lines(tester).last), '1,5 dl cream');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await _settle(tester, rounds: 3);
    expect(_lines(tester), hasLength(6));
    expect(_lines(tester).last.focusNode!.hasFocus, isTrue);
    expect(_lines(tester).last.controller!.text, '');
    // Enter on an empty line ends it.
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await _settle(tester, rounds: 3);
    expect(_lines(tester), hasLength(6));
    expect(_lines(tester).last.focusNode!.hasFocus, isFalse);

    // Enter in the middle puts the new line there.
    await tester.tap(find.widgetWithText(TextField, '1,5 kg Mehl'));
    await _settle(tester, rounds: 2);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await _settle(tester, rounds: 3);
    expect(_lines(tester)[2].controller!.text, '');
    expect(_lines(tester)[2].focusNode!.hasFocus, isTrue);

    await _save(tester);
    final (_, ingredients, _) = await _read(tester, db);
    expect([for (final i in ingredients) i.name], ['Dough', 'Mehl', '2% milk', 'large eggs', 'cream']);
    // Written the way an import writes it, not cut apart at the comma.
    expect(ingredients.last.amount, '1 ½');
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('a pasted list becomes a line each', (tester) async {
    final db = await _db(tester);
    await _open(tester, db);
    await _tab(tester, 'Ingredients');
    await tester.tap(find.text('Ingredient'));
    await _settle(tester, rounds: 4);
    await tester.enterText(find.byWidget(_lines(tester).last), '- 2 EL Öl\n\n- 1-2 tsp salt\n- pepper (to taste)\n');
    await _settle(tester, rounds: 3);
    expect([for (final l in _lines(tester).skip(4)) l.controller!.text], ['2 EL Öl', '1-2 tsp salt', 'pepper (to taste)']);
    await _save(tester);
    final (_, ingredients, _) = await _read(tester, db);
    expect([for (final i in ingredients.skip(4)) (i.amount, i.unit, i.name, i.notes)], [
      ('2', 'EL', 'Öl', null),
      ('1-2', 'tsp', 'salt', null),
      (null, null, 'pepper', 'to taste'),
    ]);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('a step can be added at any time', (tester) async {
    final db = await _db(tester);
    await _open(tester, db);
    await _tab(tester, 'Instructions');
    final editor = tester.state<InstructionsEditorState>(find.byType(InstructionsEditor));
    expect(find.text('Step'), findsOneWidget);
    // While steps are selected the button used to do nothing or go away.
    await tester.longPress(find.text('Knead.'));
    await _settle(tester, rounds: 3);
    expect(find.text('Step'), findsOneWidget);
    await tester.tap(find.text('Step'));
    await _settle(tester, rounds: 3);
    expect(editor.mounted, isTrue);
    expect(tester.takeException(), isNull);

    // And after leaving the tab.
    await _tab(tester, 'Details');
    await _tab(tester, 'Instructions');
    expect(find.text('Step'), findsOneWidget);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('saving without a title says so and goes there', (tester) async {
    final db = await _db(tester);
    await _open(tester, db, recipeId: null);
    await _tab(tester, 'Ingredients');
    await _save(tester);
    expect(find.text('Give the recipe a title first'), findsWidgets);
    final title = find.byKey(const Key('recipeTitleField'));
    expect(title, findsOneWidget);
    expect(tester.widget<TextField>(find.descendant(of: title, matching: find.byType(TextField))).focusNode!.hasFocus,
        isTrue);
    await tester.enterText(title, 'Soup');
    await _messageGone(tester);
    expect(find.text('Give the recipe a title first'), findsNothing);
    await _close(tester, db);
  }, timeout: timeout);

  testWidgets('photos are removed and the video link is checked', (tester) async {
    final db = await _db(tester);
    await _open(tester, db);
    expect(find.text('2 of 10'), findsOneWidget);
    final remove = find.descendant(of: find.byType(RecipeExtraPhotosEditor), matching: find.byTooltip('Remove photo'));
    await tester.ensureVisible(remove.first);
    await _settle(tester, rounds: 2);
    await tester.tap(remove.first);
    await _settle(tester, rounds: 2);
    expect(find.text('1 of 10'), findsOneWidget);

    final video = find.byKey(const Key('recipeVideoField'));
    await tester.ensureVisible(video);
    await tester.enterText(video, 'javascript:alert(1)');
    await _save(tester);
    expect(find.byType(RecipeEditScreen), findsOneWidget);
    expect(find.text('This is not a web link'), findsWidgets);
    await _messageGone(tester);
    await tester.enterText(video, 'vimeo.com/123');
    await _save(tester);

    final extras = RecipeExtras.parse((await _read(tester, db)).$1.extrasJson);
    expect(extras.videoUrl, 'https://vimeo.com/123');
    expect([for (final p in extras.photos) p.id], ['p2']);
    expect(extras.cookLog, hasLength(1));
    await _close(tester, db);
  }, timeout: timeout);
}
