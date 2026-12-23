// Allergy results for whole recipes: the banner's three answers, linked
// recipes, dismissing, the marks on cards, and a library of 5,000 recipes.
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/allergen_data.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/allergy_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/services/allergy_check_service.dart';
import 'package:recipespellbook/services/pantry_cooking_service.dart' show ingredientHeaderMarker;
import 'package:recipespellbook/ui/widgets/allergy_banner.dart';
import 'package:recipespellbook/ui/widgets/recipe_cards.dart';
import 'package:shared_preferences/shared_preferences.dart';

AllergyLine line(String name, [String? notes]) => (name: name, notes: notes);

AllergyCheck check(List<AllergyLine> lines, {List<List<AllergyLine>> linked = const [], Set<Allergen> among = const {Allergen.milk, Allergen.peanuts}}) =>
    checkAllergies(lines, among: among, appLanguage: 'en', linked: linked);

Future<void> addRecipe(AppDatabase db, String id, List<AllergyLine> lines) async {
  await db.into(db.recipes).insert(RecipesCompanion.insert(id: id, cookbookId: 'book', title: id));
  for (var i = 0; i < lines.length; i++) {
    await db.into(db.ingredients).insert(IngredientsCompanion.insert(
          id: '${id}_$i',
          recipeId: id,
          sortOrder: i,
          name: lines[i].name,
          notes: drift.Value(lines[i].notes),
        ));
  }
}

Future<void> link(AppDatabase db, String from, String to) =>
    db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
          sourceRecipeId: from,
          ingredientId: '${from}_0',
          linkedRecipeId: to,
        ));

Future<AppDatabase> openDb() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'book', name: 'Book'));
  return db;
}

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('one recipe', () {
    test('found names the ingredients', () {
      final result = check([line('butter'), line('salt'), line('whole milk')]);
      expect(result.status, AllergyStatus.found);
      expect(result.found, {
        Allergen.milk: ['butter', 'whole milk'],
      });
      expect(result.complete, isTrue);
    });

    test('notes are read too', () {
      expect(check([line('topping', 'crushed peanuts')]).found.keys, [Allergen.peanuts]);
    });

    test('nothing found is its own answer', () {
      expect(check([line('rice'), line('salt')]).status, AllergyStatus.nothingFound);
    });

    test('nothing to read is not the same as nothing found', () {
      expect(check([]).status, AllergyStatus.notChecked);
      expect(check([line('Sauce', ingredientHeaderMarker)]).status, AllergyStatus.notChecked);
      expect(check([line('200 g γάλα')]).status, AllergyStatus.notChecked);
      expect(check([line('rice')], linked: [[]]).status, AllergyStatus.notChecked);
    });

    test('an unreadable line does not hide what was found', () {
      final result = check([line('butter'), line('γάλα')]);
      expect(result.status, AllergyStatus.found);
      expect(result.complete, isFalse);
    });

    test('linked recipes count, each in its own language', () {
      final result = check([line('rice')], linked: [
        [line('Weizenmehl'), line('Erdnussbutter'), line('Zucker')],
      ]);
      expect(result.found.keys, [Allergen.peanuts]);
    });
  });

  group('library', () {
    test('linked recipes add their allergens, also in a circle', () async {
      final db = await openDb();
      addTearDown(db.close);
      await addRecipe(db, 'a', [line('rice')]);
      await addRecipe(db, 'b', [line('sauce')]);
      await addRecipe(db, 'c', [line('peanut butter')]);
      await link(db, 'a', 'b');
      await link(db, 'b', 'c');
      await link(db, 'c', 'a');
      final index = RecipeAllergyIndex(allergies: [Allergen.peanuts], appLanguage: 'en');
      expect((await index.load(db)).found.keys, unorderedEquals(['a', 'b', 'c']));
      final linked = await linkedAllergyLines(db, 'a');
      expect(linked.expand((l) => l).map((l) => l.name), ['sauce', 'peanut butter']);
    });

    test('only a recipe read to the last line counts as clear, linked ones too', () async {
      final db = await openDb();
      addTearDown(db.close);
      await addRecipe(db, 'rice', [line('rice'), line('salt')]);
      await addRecipe(db, 'satay', [line('peanut butter')]);
      await addRecipe(db, 'empty', []);
      await addRecipe(db, 'greek', [line('\u03b3\u03ac\u03bb\u03b1')]);
      await addRecipe(db, 'withRice', [line('salt')]);
      await addRecipe(db, 'withEmpty', [line('salt')]);
      await addRecipe(db, 'withSatay', [line('salt')]);
      await link(db, 'withRice', 'rice');
      await link(db, 'withEmpty', 'empty');
      await link(db, 'withSatay', 'satay');
      final all = await RecipeAllergyIndex(allergies: [Allergen.milk, Allergen.peanuts], appLanguage: 'en').load(db);
      expect(all.clear, {'rice', 'withRice'});
      expect(all.found.keys, unorderedEquals(['satay', 'withSatay']));
    });

    test('5,000 recipes are quick, and an edit reads one recipe', () async {
      final db = await openDb();
      addTearDown(db.close);
      const foods = ['flour', 'butter', 'olive oil', 'chicken thighs', 'garlic', 'soy sauce', 'rice', 'eggs', 'salt', 'basil'];
      await db.batch((b) {
        for (var r = 0; r < 5000; r++) {
          b.insert(db.recipes, RecipesCompanion.insert(id: 'r$r', cookbookId: 'book', title: 'r$r'));
          for (var i = 0; i < 10; i++) {
            b.insert(
                db.ingredients,
                IngredientsCompanion.insert(
                    id: 'r${r}_$i', recipeId: 'r$r', sortOrder: i, name: '${foods[(r + i * (r % 3)) % 10]} no $r'));
          }
        }
      });
      final index = RecipeAllergyIndex(
          allergies: [Allergen.milk, Allergen.gluten, Allergen.peanuts, Allergen.eggs], appLanguage: 'en');
      final first = Stopwatch()..start();
      final found = await index.load(db);
      first.stop();
      expect(index.lastChecked, 5000);
      expect(found.found, isNotEmpty);

      await (db.update(db.ingredients)..where((i) => i.id.equals('r0_0')))
          .write(const IngredientsCompanion(name: drift.Value('peanuts')));
      final again = Stopwatch()..start();
      final after = await index.load(db);
      again.stop();
      expect(index.lastChecked, 1);
      expect(after.found['r0'], contains(Allergen.peanuts));
      // ignore: avoid_print
      print('first ${first.elapsedMilliseconds} ms, again ${again.elapsedMilliseconds} ms');
      expect(first.elapsed, lessThan(const Duration(seconds: 15)));
      expect(again.elapsed, lessThan(const Duration(seconds: 1)));
    });
  });

  group('on screen', () {
    late AppDatabase db;

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    Future<void> show(WidgetTester tester, Widget child, {List<String> allergies = const ['milk', 'peanuts']}) async {
      SharedPreferences.setMockInitialValues({'allergens': allergies});
      await tester.pumpWidget(ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SizedBox(width: 340, child: SingleChildScrollView(child: child))),
        ),
      ));
      await settle(tester);
    }

    Future<void> done(WidgetTester tester) async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(seconds: 1)); // the snackbar slides away
      }
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
      // A query of the test zone may still hold the connection.
      await tester.runAsync(() => db.close().timeout(const Duration(seconds: 1), onTimeout: () {}));
    }

    testWidgets('closing the warning for good hides only what it named', (tester) async {
      db = (await tester.runAsync(openDb))!;
      final l10n = lookupAppLocalizations(const Locale('en'));
      await show(tester, AllergyBanner(recipeId: 'r', lines: [line('butter')]));
      expect(find.textContaining('butter'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      await tester.tap(find.text(l10n.yes));
      await settle(tester);
      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);

      final scope = ProviderScope.containerOf(tester.element(find.byType(AllergyBanner)));
      expect(scope.read(dismissedAllergyWarningsProvider), {
        'r': {Allergen.milk},
      });

      // A peanut line is added later: that one has to show.
      await tester.pumpWidget(UncontrolledProviderScope(
        container: scope,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AllergyBanner(key: UniqueKey(), recipeId: 'r', lines: [line('butter'), line('peanuts')]),
          ),
        ),
      ));
      await tester.pump();
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(find.textContaining('butter'), findsNothing);
      await done(tester);
    });

    testWidgets('a recipe that is not in the library: closing only hides the warning', (tester) async {
      db = (await tester.runAsync(openDb))!;
      final l10n = lookupAppLocalizations(const Locale('en'));
      await show(tester, AllergyBanner(recipeId: 'shared', lines: [line('butter')], canTurnOff: false));
      expect(find.text(l10n.allergyWarningTitle), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await settle(tester);
      expect(find.text(l10n.allergyWarningTitle), findsNothing);
      expect(find.text(l10n.allergyDisablePrompt), findsNothing);
      final scope = ProviderScope.containerOf(tester.element(find.byType(AllergyBanner)));
      expect(scope.read(dismissedAllergyWarningsProvider), isEmpty);
      await done(tester);
    });

    testWidgets('a recipe that is not in the library brings its linked recipes', (tester) async {
      db = (await tester.runAsync(openDb))!;
      final l10n = lookupAppLocalizations(const Locale('en'));
      Widget banner(AsyncValue<List<List<AllergyLine>>> linked) => AllergyBanner(
          key: UniqueKey(), recipeId: 'shared', lines: [line('noodles')], linked: linked, canTurnOff: false);
      // Still loading: no word that nothing was found.
      await show(tester, banner(const AsyncLoading()));
      expect(find.byType(Text), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await show(tester, banner(const AsyncError('offline', StackTrace.empty)));
      expect(find.text(l10n.allergyNotChecked), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await show(tester, banner(AsyncData([[line('peanut butter')]])));
      expect(find.text(l10n.allergyWarningTitle), findsOneWidget);
      expect(find.textContaining('peanut butter'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await show(tester, banner(AsyncData([[line('rice')]])));
      expect(find.text(l10n.allergyNothingFound), findsOneWidget);
      await done(tester);
    });

    testWidgets('says nothing found, not checked, or nothing without allergies', (tester) async {
      db = (await tester.runAsync(openDb))!;
      final l10n = lookupAppLocalizations(const Locale('en'));
      await show(tester, AllergyBanner(key: UniqueKey(), recipeId: 'r', lines: [line('rice')]));
      expect(find.text(l10n.allergyNothingFound), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await show(tester, AllergyBanner(key: UniqueKey(), recipeId: 'r', lines: const []));
      expect(find.text(l10n.allergyNotChecked), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await show(tester, AllergyBanner(key: UniqueKey(), recipeId: 'r', lines: [line('butter')]), allergies: const []);
      expect(find.byType(Text), findsNothing);
      await done(tester);
    });

    testWidgets('a linked recipe shows in the banner and marks the card', (tester) async {
      late List<Recipe> recipes;
      await tester.runAsync(() async {
        db = await openDb();
        await addRecipe(db, 'noodles', [line('noodles')]);
        await addRecipe(db, 'sauce', [line('peanut butter')]);
        await addRecipe(db, 'plain', [line('rice')]);
        await link(db, 'noodles', 'sauce');
        recipes = await db.select(db.recipes).get();
      });
      Recipe recipe(String id) => recipes.firstWhere((r) => r.id == id);
      await show(
        tester,
        Column(children: [
          AllergyBanner(recipeId: 'noodles', lines: [line('noodles')]),
          RecipeListRow(recipe: recipe('noodles'), onTap: () {}),
          RecipeListRow(recipe: recipe('plain'), onTap: () {}),
          RecipeGridCard(recipe: recipe('sauce'), onTap: () {}),
        ]),
      );
      expect(find.textContaining('peanut butter'), findsOneWidget);
      // The banner, the noodles row and the sauce card, not the plain row.
      expect(find.byIcon(Icons.warning_amber_rounded), findsNWidgets(3));
      await done(tester);
    });
  });
}
