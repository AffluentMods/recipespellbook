// Adding to the shopping list: amounts add up only when they can, typed
// amounts and notes stay, and what people paste or tap is kept as written.
import 'dart:ui' show Locale;

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/services/ingredient_resolver_service.dart';
import 'package:recipespellbook/services/shopping_favorites.dart';
import 'package:recipespellbook/utils/ingredient_utils.dart';
import 'package:recipespellbook/utils/shopping_aisles.dart';
import 'package:recipespellbook/utils/shopping_amounts.dart';

String sum(List<(String, String)> amounts) => addAmounts([for (final (a, u) in amounts) (amount: a, unit: u)]);

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('amounts', () {
    final cases = <(List<(String, String)>, String)>[
      ([('1/4', 'cup')], '1/4 cup'),
      ([('1/4', 'cup'), ('1/4', 'cup')], '\u00bd cup'),
      ([('2', 'cups'), ('1', 'cup')], '3 cups'),
      ([('100', 'g'), ('2', 'tbsp')], '100 g + 2 tbsp'),
      ([('100', 'g'), ('2', 'tbsp'), ('50', 'g')], '150 g + 2 tbsp'),
      ([('1-2', ''), ('1', '')], '2-3'),
      ([('1-2', 'tbsp'), ('2-3', 'tbsp')], '3-5 tbsp'),
      ([('500', 'g'), ('1', 'kg')], '1 \u00bd kg'),
      ([('200', 'ml'), ('300', 'ml')], '500 ml'),
      ([('4', 'oz'), ('1', 'cup')], '4 oz + 1 cup'),
      ([('8', 'oz'), ('1', 'lb')], '1 \u00bd lb'),
      ([('4', 'fl oz'), ('1', 'cup')], '1 \u00bd cups'),
      ([('4', 'tbsp')], '4 tbsp'),
      ([('1,250', 'g'), ('250', 'g')], '1 \u00bd kg'),
      ([('2', ''), ('1', 'cup')], '2 + 1 cup'),
      ([('1', 'can'), ('2', 'cans')], '3 cans'),
      ([('some', ''), ('1', 'cup')], '1 cup + some'),
      ([('', ''), ('', '')], ''),
      ([('1', 'tbsp'), ('1', 'tsp')], '1 \u2153 tbsp'),
    ];
    for (final (amounts, expected) in cases) {
      test('$amounts is $expected', () => expect(sum(amounts), expected));
    }

    test('a mix with metric in it stays metric', () {
      expect(sum([('100', 'g'), ('4', 'oz')]), endsWith(' g'));
      expect(sum([('250', 'ml'), ('1', 'cup')]), endsWith(' ml'));
    });

    test('a label with two amounts reads back', () {
      final label = parseShoppingLabel('100 g + 2 tbsp butter');
      expect(label.name, 'butter');
      expect(label.amounts, [(amount: '100', unit: 'g'), (amount: '2', unit: 'tbsp')]);
      expect(parseShoppingLabel('mac + cheese').name, 'mac + cheese');
    });
  });

  group('the same thing to buy', () {
    test('ground, dried, frozen and canned are other things', () {
      final keys = {
        for (final name in ['beef', 'ground beef', 'dried thyme', 'thyme', 'fresh peas', 'frozen peas', 'canned tomatoes', 'tomatoes'])
          name: shoppingMergeKey(name),
      };
      expect(keys.values.toSet(), hasLength(8), reason: '$keys');
    });

    test('plurals and small words are not', () {
      expect(shoppingMergeKey('Tomatoes'), shoppingMergeKey('tomato'));
      expect(shoppingMergeKey('large eggs'), shoppingMergeKey('egg'));
      expect(shoppingMergeKey('Onions, chopped'), shoppingMergeKey('onion'));
      expect(shoppingMergeKey('ground black pepper'), shoppingMergeKey('black pepper'));
      expect(shoppingMergeKey('tomatoes', unit: 'can'), shoppingMergeKey('canned tomatoes'));
    });
  });

  group('text', () {
    test('a suggestion keeps the amount as typed', () {
      expect(withSuggestion('1/2 cup flo', 'Flour'), '1/2 cup Flour');
      expect(withSuggestion('2 lem', 'Lemons'), '2 Lemons');
      expect(withSuggestion('1-2 tbsp oli', 'Olive oil'), '1-2 tbsp Olive oil');
      expect(withSuggestion('2 cups of mil', 'Milk'), '2 cups of Milk');
      expect(withSuggestion('mil', 'Milk'), 'Milk');
      expect(foodInTyped('2 lem'), 'lem');
    });

    test('pasted lines lose bullets and numbers, not amounts', () {
      expect(
        shoppingLinesFrom('1. Milk\n2) Eggs\n1.5 cups sugar\n- butter\n-salt\n\u2610 rice\n[x] tea\n\n\u2022 1/4 cup oil\n10.5 oz tofu'),
        ['Milk', 'Eggs', '1.5 cups sugar', 'butter', 'salt', 'rice', 'tea', '1/4 cup oil', '10.5 oz tofu'],
      );
    });
  });

  group('on the list', () {
    late AppDatabase db;
    const list = 'list_default';

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      if (await db.shoppingDao.getListById(list) == null) {
        await db.shoppingDao.insertList(ShoppingListsCompanion.insert(id: list, name: 'List'));
      }
    });
    tearDown(() => db.close());

    Future<ShoppingAdded> type(List<String> lines) =>
        db.shoppingDao.addLines(listId: list, lines: [for (final l in lines) ShoppingLine.typed(l)]);
    Future<void> recipe(String id, List<(String, String, String)> lines) => db.shoppingDao.addLines(
          listId: list,
          recipeId: id,
          recipeName: 'Recipe $id',
          lines: [for (final (a, u, n) in lines) ShoppingLine(name: n, amounts: [(amount: a, unit: u)])],
        );
    Future<List<ShoppingListItem>> items() => db.shoppingDao.getItemsForList(list);
    Future<List<String>> names() async => [for (final i in await items()) i.name];

    test('typed text stays as typed', () async {
      await type(['1/4 cup flour', 'Eggs']);
      expect(await names(), unorderedEquals(['1/4 cup flour', 'Eggs']));
    });

    test('pasted lines add up only when they can', () async {
      await type(['1/4 cup oil', '100 g butter', '2 tbsp butter', '1 cup rice', '1 cup rice']);
      expect(await names(), unorderedEquals(['1/4 cup oil', '100 g + 2 tbsp butter', '2 cups rice']));
    });

    test('a recipe adds to what was typed, and again counts once', () async {
      await type(['2 cups flour']);
      await db.shoppingDao.setUserNote((await items()).single.id, 'the cheap one');
      await recipe('a', [('1', 'cup', 'flour')]);
      await recipe('a', [('3', 'cups', 'flour')]);
      final item = (await items()).single;
      expect(item.name, '5 cups flour');
      expect(ShoppingSourceTracker.userNote(item.note), 'the cheap one');
      expect(ShoppingSourceTracker.getSourceBreakdown(item.note).map((s) => (s.recipeId, s.detail)),
          [('', '2 cups'), ('a', '3 cups')]);

      await db.shoppingDao.removeRecipeContributions(list, 'a');
      final left = (await items()).single;
      expect(left.name, '2 cups flour');
      expect(left.note, 'the cheap one');
      expect(left.recipeId, isNull);
    });

    test('two unlike amounts in one recipe are both kept', () async {
      await recipe('a', [('100', 'g', 'butter'), ('2', 'tbsp', 'butter')]);
      await recipe('b', [('50', 'g', 'butter')]);
      expect(await names(), ['150 g + 2 tbsp butter']);
      await recipe('a', [('200', 'g', 'butter')]);
      expect(await names(), ['250 g butter']);
    });

    test('an aisle the user chose stays', () async {
      await type(['flour']);
      await db.shoppingDao.updateItem((await items()).single.id, shoppingCategoryId: 'bakery');
      await recipe('a', [('1', 'cup', 'flour')]);
      expect((await items()).single.shoppingCategoryId, 'bakery');
    });

    test('a learned aisle is used whatever the amount', () async {
      await db.shoppingDao.setUserIngredientMapping(aisleMemoryKey('2 cups flour'), 'household');
      await recipe('a', [('1', 'cup', 'flour')]);
      await type(['3 kg rye flour', '5 eggs']);
      expect((await items()).firstWhere((i) => i.name == '1 cup flour').shoppingCategoryId, 'household');
    });

    test('rewriting an item wins over what the recipes wanted', () async {
      await recipe('a', [('1', 'cup', 'flour')]);
      final id = (await items()).single.id;
      await db.shoppingDao.renameItem(id, '5 cups flour');
      await recipe('b', [('1', 'cup', 'flour')]);
      final item = (await items()).single;
      expect(item.name, '6 cups flour');
      expect(ShoppingSourceTracker.getRecipeIds(item.note), ['a', 'b']);
    });

    test('taking back an add leaves what was there', () async {
      await type(['2 cups flour']);
      final change = (await type(['1 cup flour'])).changes.single;
      expect(await names(), ['3 cups flour']);
      await db.shoppingDao.undoAdd(change);
      expect(await names(), ['2 cups flour']);
    });

    test('notes and items of older versions still read', () async {
      const old = '[{"recipeId":"x","recipeName":"Pie","amount":"2","unit":"cups","ingredientName":"flour"}]';
      await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(
          id: 'old', listId: list, name: '2 cups flour', note: const drift.Value(old), recipeId: const drift.Value('x')));
      await db.shoppingDao.insertItem(
          ShoppingListItemsCompanion.insert(id: 'plain', listId: list, name: '1 cup sugar', recipeId: const drift.Value('x')));
      await recipe('b', [('1', 'cup', 'flour'), ('1', 'cup', 'sugar')]);
      expect(await names(), unorderedEquals(['3 cups flour', '2 cups sugar']));
      expect(ShoppingSourceTracker.getRecipeIds((await items()).firstWhere((i) => i.id == 'plain').note), ['x', 'b']);
    });

    test('checked items are left alone', () async {
      await type(['milk']);
      await db.shoppingDao.toggleItemChecked((await items()).single.id, true);
      await type(['milk']);
      expect(await items(), hasLength(2));
    });

    group('favorites', () {
      test('one that repeats comes back when due, once', () async {
        final favorites = ShoppingFavorites(db);
        await type(['2 l milk']);
        await favorites.add((await items()).single);
        final milk = (await favorites.all()).single;
        await favorites.setRepeat(milk, 7);
        final now = DateTime.now();
        DateTime later(int days) => DateTime(now.year, now.month, now.day + days, 0, 5);

        expect(await favorites.addDue(now: later(6)), 0);
        // Still on the list: not bought yet, so not added again.
        expect(await favorites.addDue(now: later(7)), 0);
        expect(await names(), ['2 l milk']);
        await db.shoppingDao.toggleItemChecked((await items()).single.id, true);
        expect(await favorites.addDue(now: later(7)), 1);
        expect((await items()).where((i) => !i.isChecked).map((i) => i.name), ['2 l milk']);
        expect((await favorites.all()).single.repeatDays, 7);
      });

      test('without repeat nothing is added, and removing works', () async {
        final favorites = ShoppingFavorites(db);
        await type(['bread']);
        await favorites.add((await items()).single);
        await db.shoppingDao.deleteAllItemsInList(list);
        expect(await favorites.addDue(now: DateTime.now().add(const Duration(days: 400))), 0);
        await favorites.addToList((await favorites.all()).single, list);
        expect(await names(), ['bread']);
        await favorites.remove((await favorites.all()).single.id);
        expect(await favorites.all(), isEmpty);
      });
    });

    test('a sauce used in two recipes is bought for both', () async {
      Future<void> make(String id, String amount) async {
        await db.into(db.recipes).insert(RecipesCompanion.insert(id: id, cookbookId: 'book', title: id));
        await db.into(db.ingredients).insert(IngredientsCompanion.insert(
            id: '${id}_0', recipeId: id, sortOrder: 0, name: '$id thing', amount: drift.Value(amount), unit: const drift.Value('g')));
      }

      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'book', name: 'Book'));
      for (final id in ['pasta', 'pizza', 'sauce']) {
        await make(id, '100');
      }
      for (final (from, scale) in [('pasta', 1.0), ('pizza', 2.0)]) {
        await db.into(db.recipeLinks).insert(RecipeLinksCompanion.insert(
            sourceRecipeId: from, ingredientId: '${from}_0', linkedRecipeId: 'sauce', scale: drift.Value(scale)));
      }
      final result = await IngredientResolverService.resolveMultipleRecipes(['pasta', 'pizza'], db.recipeDao);
      final sauce = result.recipes.where((r) => r.recipeId == 'sauce').toList();
      expect(sauce, hasLength(1));
      expect(sauce.single.directIngredients.single.scaledAmount, '300');
    });

    test('aisles follow the saved order, unknown ones before Other', () async {
      final saved = await db.shoppingDao.getAllShoppingCategories();
      expect(saved, isNotEmpty);
      final aisles = ShoppingAisles(saved);
      expect((['other', 'spices', 'mine', 'canned', 'bakery', 'produce'].map(aisles.idOf).toList()..sort(aisles.compare)),
          ['produce', 'bakery', 'cannedGoods', 'spices', 'mine', 'other']);
      await db.shoppingDao.updateShoppingCategorySortOrder(aisles.idOf('spices'), -1);
      final moved = ShoppingAisles(await db.shoppingDao.getAllShoppingCategories());
      expect((['produce', 'spices']..sort(moved.compare)).first, 'spices');
    });

    test('built-in aisles are named in the app language, a renamed one keeps its name', () async {
      final en = lookupAppLocalizations(const Locale('en'));
      final de = lookupAppLocalizations(const Locale('de'));
      var aisles = ShoppingAisles(await db.shoppingDao.getAllShoppingCategories());
      expect(aisles.nameOf('produce', en), 'Produce');
      expect(aisles.nameOf('cannedGoods', en), 'Canned Goods');
      expect(aisles.nameOf('produce', de), de.shoppingProduce);
      expect(aisles.nameOf('dairy', de), de.shoppingDairy);
      await db.shoppingDao.updateShoppingCategoryName('produce', 'Greens');
      aisles = ShoppingAisles(await db.shoppingDao.getAllShoppingCategories());
      expect(aisles.nameOf('produce', de), 'Greens');
      expect(ShoppingAisles(const []).nameOf('produce', de), de.shoppingProduce, reason: 'before the aisles are read');
    });
  });

  test('ground spices are not meat, ground meat is', () {
    for (final spice in ['ground cumin', '2 tsp ground cinnamon', 'ground coriander', 'smoked paprika, ground']) {
      expect(shoppingAisleFor(spice), 'spices', reason: spice);
    }
    for (final meat in ['ground beef', 'ground bison', 'ground meat', 'ground round', 'pork roast', 'round steak']) {
      expect(shoppingAisleFor(meat), 'meat', reason: meat);
    }
    expect(shoppingAisleFor('ground coffee'), 'beverages');
    expect(shoppingAisleFor('roasted peanuts'), 'snacks');
  });

  test('pepper by the spoon is a spice', () {
    expect(shoppingAisleFor('1 tsp pepper'), 'spices');
    expect(getShoppingCategory('bell pepper'), 'produce');
  });
}
