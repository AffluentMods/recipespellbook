// A backup in which two cookbooks hold a recipe with the same id. A library
// has each id once, so the second one comes in under an id of its own.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/services/cook_history_service.dart';
import 'package:recipespellbook/services/export_import_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_restore_support.dart';

const _shared = 'recipe_shared';

Map<String, dynamic> _soup({String title = 'Lentil Soup', String needs = 'lentils', String? updatedAt}) => {
      'id': _shared,
      'title': title,
      'updatedAt': ?updatedAt,
      'ingredients': [
        {'id': 'ing_1', 'sortOrder': 0, 'name': needs},
      ],
      'steps': [
        {'id': 'step_1', 'sortOrder': 0, 'instruction': 'Cook the $needs'},
      ],
    };

Map<String, dynamic> _backup(Map<String, dynamic> weekday, Map<String, dynamic>? party, {List<Object>? trash}) => {
      'version': '2.0',
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_weekday', 'name': 'Weekday'},
          'recipes': [weekday],
        },
        if (party != null)
          {
            'cookbook': {'id': 'cb_party', 'name': 'Party'},
            'recipes': [party],
          },
      ],
      'trash': ?trash,
    };

final _trash = [
  {
    'id': 'cb_weekday',
    'name': 'Weekday',
    'recipes': [
      {..._soup(title: 'Thrown Out Soup', needs: 'turnips'), 'deletedAt': '2026-12-01T10:00:00.000'},
    ],
  },
];

void main() {
  final phones = Phones.install();
  late Phone phone;
  late List<String> log;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    phone = phones('phone')..use();
    // A failed restore only says so in the log.
    log = [];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => log.add('$message');
    addTearDown(() => debugPrint = print);
  });

  Future<ImportResult> restore(Map<String, dynamic> backup) async {
    final result = await phone.service.importData(throughFile(backup), updateExisting: true);
    expect(result.success, isTrue, reason: '${result.message}\n${log.join('\n')}');
    return result;
  }

  Future<List<Recipe>> recipesIn(String cookbookId) =>
      (phone.db.select(phone.db.recipes)..where((r) => r.cookbookId.equals(cookbookId))).get();

  /// The one recipe of [cookbookId], with what it is made of.
  Future<(String id, String title, String ingredient, String step)> only(String cookbookId) async {
    final recipe = (await recipesIn(cookbookId)).single;
    return (
      recipe.id,
      recipe.title,
      (await phone.ingredientsOf(recipe.id)).single.name,
      (await phone.stepsOf(recipe.id)).single.instruction,
    );
  }

  Future<void> expectBoth({required String party, String partyTitle = 'Lentil Soup', String weekday = 'lentils'}) async {
    expect(await only('cb_weekday'), (_shared, 'Lentil Soup', weekday, 'Cook the $weekday'));
    final (id, title, ingredient, step) = await only('cb_party');
    expect(id, isNot(_shared));
    expect((title, ingredient, step), (partyTitle, party, 'Cook the $party'));
  }

  test('the same recipe in two cookbooks arrives in both', () async {
    final result = await restore(_backup(_soup(), _soup()));
    expect(result.recipesImported, 2);
    await expectBoth(party: 'lentils');
  });

  test('each cookbook keeps its own version', () async {
    await restore(_backup(_soup(), _soup(title: 'Party Soup', needs: 'chestnuts')));
    await expectBoth(partyTitle: 'Party Soup', party: 'chestnuts');
  });

  test('restoring the same file twice adds no more copies', () async {
    for (final (party, needs) in [('Lentil Soup', 'lentils'), ('Party Soup', 'chestnuts')]) {
      phone = phones(party)..use();
      final backup = _backup(_soup(), _soup(title: party, needs: needs));
      await restore(backup);
      final id = (await recipesIn('cb_party')).single.id;
      await restore(backup);
      await expectBoth(partyTitle: party, party: needs);
      expect((await recipesIn('cb_party')).single.id, id);
    }
  });

  test('a newer backup changes each copy that is here, not the first one twice', () async {
    final db = phone.db;
    final before = DateTime(2026, 11, 1);
    for (final (cookbook, name, recipe) in [('cb_weekday', 'Weekday', _shared), ('cb_party', 'Party', 'recipe_party')]) {
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: cookbook, name: name));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: recipe, cookbookId: cookbook, title: 'Lentil Soup', createdAt: Value(before), updatedAt: Value(before)));
    }
    await restore(_backup(
      _soup(needs: 'red lentils', updatedAt: '2026-12-01T10:00:00.000'),
      _soup(needs: 'chestnuts', updatedAt: '2026-12-02T10:00:00.000'),
    ));
    await expectBoth(weekday: 'red lentils', party: 'chestnuts');
  });

  group('with the same id in the trash of the backup too', () {
    test('one cookbook: the living recipe is the one that stays', () async {
      await restore(_backup(_soup(), null, trash: _trash));
      expect(await only('cb_weekday'), (_shared, 'Lentil Soup', 'lentils', 'Cook the lentils'));
      expect((await recipesIn('cb_weekday')).single.deletedAt, isNull);
    });

    test('two cookbooks: both living recipes stay', () async {
      await restore(_backup(_soup(), _soup(needs: 'chestnuts'), trash: _trash));
      await expectBoth(party: 'chestnuts');
      expect([for (final c in ['cb_weekday', 'cb_party']) (await recipesIn(c)).single.deletedAt], [null, null]);
    });
  });

  /// Two cookbooks with the soup and a stew served with it. [stews] names
  /// the cookbooks that hold a stew of their own.
  Map<String, dynamic> withStews({Set<String> stews = const {'Weekday', 'Party'}}) {
    Map<String, dynamic> stew(double scale) => {
          'id': 'recipe_stew',
          'title': 'Stew',
          'ingredients': [
            {'id': 'ing_stew', 'sortOrder': 0, 'name': 'soup base'},
          ],
          'steps': <Object>[],
          'recipeLinks': [
            {'ingredientId': 'ing_stew', 'linkedRecipeId': _shared, 'scale': scale},
          ],
        };
    final backup = _backup(_soup(), _soup(title: 'Party Soup', needs: 'chestnuts'));
    final cookbooks = (backup['cookbooks'] as List).cast<Map<String, dynamic>>();
    for (final (i, name) in ['Weekday', 'Party'].indexed) {
      if (stews.contains(name)) cookbooks[i]['recipes'] = [stew(i + 1.0), ...cookbooks[i]['recipes'] as List];
    }
    return backup;
  }

  Future<Recipe> titled(String cookbookId, String title) async =>
      (await recipesIn(cookbookId)).singleWhere((r) => r.title == title);

  /// Where the links of [recipe] go, how much of it, and from which ingredient.
  Future<List<(String, double, String)>> linksFrom(Recipe recipe) async => [
        for (final l in await phone.linksOf(recipe.id)) (l.linkedRecipeId, l.scale, l.ingredientId),
      ];

  test('meals, shopping items and cooking dates stay with the copy that kept the id', () async {
    final backup = {
      ..._backup(_soup(), _soup(title: 'Party Soup', needs: 'chestnuts')),
      'mealPlans': [
        {'id': 'mp_1', 'date': '2026-12-31T00:00:00.000', 'mealType': 'Dinner', 'recipeId': _shared},
      ],
      'shoppingLists': [
        {
          'id': 'list_1',
          'name': 'Groceries for soup',
          'items': [
            {'id': 'item_1', 'name': 'lentils', 'recipeId': _shared},
          ],
        },
      ],
      'library': {
        'cookHistory': {_shared: DateTime(2026, 12, 24).millisecondsSinceEpoch},
      },
    };
    // The second time everything is found again rather than added.
    for (var time = 0; time < 2; time++) {
      await restore(backup);
      await expectBoth(partyTitle: 'Party Soup', party: 'chestnuts');
      expect([for (final m in await phone.db.select(phone.db.mealPlans).get()) m.recipeId], [_shared]);
      expect([for (final i in await phone.db.select(phone.db.shoppingListItems).get()) i.recipeId], [_shared]);
      expect((await CookHistoryService.lastCooked()).keys, [_shared]);
    }
  });

  test('a recipe matched by its title: what named the shared id follows the first cookbook', () async {
    final db = phone.db;
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb_weekday', name: 'Weekday'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'mine', cookbookId: 'cb_weekday', title: 'Lentil Soup'));
    final backup = {
      ..._backup(_soup(), _soup(title: 'Party Soup', needs: 'chestnuts')),
      'mealPlans': [
        {'id': 'mp_1', 'date': '2026-12-31T00:00:00.000', 'mealType': 'Dinner', 'recipeId': _shared},
      ],
    };
    for (var time = 0; time < 2; time++) {
      await restore(backup);
      expect(await only('cb_weekday'), ('mine', 'Lentil Soup', 'lentils', 'Cook the lentils'));
      expect((await only('cb_party')).$3, 'chestnuts');
      expect([for (final m in await db.select(db.mealPlans).get()) m.recipeId], ['mine']);
    }
  });

  test('the cookbooks listed the other way round: each copy that is here is still its own', () async {
    final backup = _backup(_soup(), _soup(title: 'Party Soup', needs: 'chestnuts'));
    await restore(backup);
    final id = (await recipesIn('cb_party')).single.id;
    await restore({...backup, 'cookbooks': (backup['cookbooks'] as List).reversed.toList()});
    await expectBoth(partyTitle: 'Party Soup', party: 'chestnuts');
    expect((await recipesIn('cb_party')).single.id, id);
  });

  test('another recipe of the same title is not taken for the copy', () async {
    final backup = _backup(_soup(), _soup(needs: 'chestnuts'));
    ((backup['cookbooks'] as List).last as Map)['recipes'] = [
      _soup(needs: 'chestnuts'),
      {..._soup(needs: 'peas'), 'id': 'recipe_other'},
    ];
    Future<Map<String, String>> party() async => {
          for (final r in await recipesIn('cb_party')) r.id: (await phone.ingredientsOf(r.id)).single.name,
        };
    await restore(backup);
    final first = await party();
    expect(first.values, unorderedEquals(['chestnuts', 'peas']));
    expect(first['recipe_other'], 'peas');
    await restore(backup);
    expect(await party(), first);
  });

  group('recipe links', () {
    test('each copy keeps its own, to the recipe in its own cookbook', () async {
      for (var time = 0; time < 2; time++) {
        await restore(withStews());
        for (final (cookbook, soup, scale) in [('cb_weekday', 'Lentil Soup', 1.0), ('cb_party', 'Party Soup', 2.0)]) {
          final stew = await titled(cookbook, 'Stew');
          final ingredient = (await phone.ingredientsOf(stew.id)).single.id;
          expect(await linksFrom(stew), [((await titled(cookbook, soup)).id, scale, ingredient)], reason: cookbook);
        }
        expect(await phone.db.select(phone.db.recipeLinks).get(), hasLength(2));
      }
    });

    test('from a cookbook without the recipe they go to the first copy', () async {
      final backup = _backup(_soup(), _soup(title: 'Party Soup', needs: 'chestnuts'));
      final stew = ((withStews(stews: {'Weekday'})['cookbooks'] as List).first as Map)['recipes'][0];
      (backup['cookbooks'] as List).add({
        'cookbook': {'id': 'cb_stews', 'name': 'Stews'},
        'recipes': [stew],
      });
      await restore(backup);
      expect([for (final l in await linksFrom(await titled('cb_stews', 'Stew'))) l.$1], [_shared]);
    });
  });

  /// The library a big file with every cookbook leaves behind: the soup and
  /// its stew under their own ids in one cookbook, and under ids of their own
  /// in the Party cookbook.
  Future<void> bigLibrary() async {
    final db = phone.db;
    final before = DateTime(2026, 11, 1);
    for (final (cookbook, name, prefix) in [('cb_weekday', 'Weekday', ''), ('cb_party', 'Party', 'b7-')]) {
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: cookbook, name: name));
      for (final (id, title) in [(_shared, 'Lentil Soup'), ('recipe_stew', 'Stew')]) {
        await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: '$prefix$id', cookbookId: cookbook, title: title, createdAt: Value(before), updatedAt: Value(before)));
        await db.into(db.ingredients).insert(IngredientsCompanion.insert(
            id: '$prefix${id}_ing_0', recipeId: '$prefix$id', sortOrder: 0, name: 'old'));
      }
    }
  }

  /// The Party cookbook on its own, with the recipes under their own ids.
  Map<String, dynamic> partyAlone() => {
        'version': '2.0',
        'exportedAt': '2026-12-20T10:00:00.000',
        'cookbooks': [
          {
            'cookbook': {'id': 'cb_party', 'name': 'Party'},
            'recipes': [
              (((withStews()['cookbooks'] as List).last as Map)['recipes'] as List).first,
              _soup(needs: 'chestnuts'),
            ],
          },
        ],
      };

  /// Every recipe by id: its cookbook, its first ingredient, and whether it
  /// is in the trash.
  Future<Map<String, (String, String, bool)>> everything() async => {
        for (final r in await phone.db.select(phone.db.recipes).get())
          r.id: (r.cookbookId, (await phone.ingredientsOf(r.id)).first.name, r.deletedAt != null),
      };

  Future<void> trash(String id) => (phone.db.update(phone.db.recipes)..where((r) => r.id.equals(id)))
      .write(RecipesCompanion(deletedAt: Value(DateTime(2026, 12, 24))));

  group('one cookbook over a library that has its recipes twice', () {
    test('the update goes to the recipes in that cookbook', () async {
      await bigLibrary();
      for (var time = 0; time < 2; time++) {
        await restore(partyAlone());
        expect(await everything(), {
          _shared: ('cb_weekday', 'old', false),
          'recipe_stew': ('cb_weekday', 'old', false),
          'b7-$_shared': ('cb_party', 'chestnuts', false),
          'b7-recipe_stew': ('cb_party', 'soup base', false),
        });
        final stew = await titled('cb_party', 'Stew');
        expect(await linksFrom(stew), [('b7-$_shared', 2.0, (await phone.ingredientsOf(stew.id)).single.id)]);
      }
    });

    test('the one in that cookbook is in the trash: it comes back', () async {
      await bigLibrary();
      await trash('b7-$_shared');
      await restore(partyAlone());
      final all = await everything();
      expect(all, hasLength(4));
      expect(all['b7-$_shared'], ('cb_party', 'chestnuts', false));
      expect(all[_shared], ('cb_weekday', 'old', false));
    });

    test('a recipe moved to another cookbook is still found by its id', () async {
      await bigLibrary();
      await (phone.db.delete(phone.db.recipes)..where((r) => r.id.equals('b7-$_shared'))).go();
      await restore(partyAlone());
      final all = await everything();
      expect(all, hasLength(3));
      expect(all[_shared], ('cb_weekday', 'chestnuts', false));
    });

    test('the id in that cookbook goes before the title', () async {
      await bigLibrary();
      await (phone.db.update(phone.db.recipes)..where((r) => r.id.equals(_shared)))
          .write(const RecipesCompanion(cookbookId: Value('cb_party')));
      await restore(partyAlone());
      final all = await everything();
      expect(all[_shared], ('cb_party', 'chestnuts', false));
      expect(all['b7-$_shared'], ('cb_party', 'old', false));
    });

    test('another recipe of the file with the same title is not taken for it', () async {
      await bigLibrary();
      await (phone.db.delete(phone.db.recipes)..where((r) => r.id.equals('b7-$_shared'))).go();
      await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
          id: 'recipe_other', cookbookId: 'cb_party', title: 'Lentil Soup', updatedAt: Value(DateTime(2026, 11, 1))));
      final file = partyAlone();
      (((file['cookbooks'] as List).single as Map)['recipes'] as List).add({..._soup(needs: 'peas'), 'id': 'recipe_other'});
      await restore(file);
      final all = await everything();
      expect(all['recipe_other'], ('cb_party', 'peas', false));
      expect(all[_shared], ('cb_weekday', 'chestnuts', false));
    });
  });

  // A big file has every recipe in the Weekday library and again, under an id
  // with a prefix, in its own cookbook. The file with one of those cookbooks
  // alone has the ids of the library.
  group('files with one cookbook and the file with all of them', () {
    const single = {
      'cb_drinks': ('Drinks', 'b4-', ['Negroni', 'Mojito', 'Spritz']),
      'cb_cakes': ('Cakes', 'b9-', ['Sachertorte', 'Madeleines']),
      'cb_zero': ('Zero Proof', 'b12-', ['Lemonade']),
    };
    const onlyInLibrary = ['Omelette'];

    // Every file is a day newer than the one before it, and than what a
    // restore here has just written.
    var day = DateTime(2099);
    setUp(() => day = DateTime(2099));

    Map<String, dynamic> recipe(String prefix, String title, String needs) => {
          'id': '${prefix}r_$title',
          'title': title,
          'updatedAt': day.toIso8601String(),
          'ingredients': [
            {'id': '${prefix}i_$title', 'sortOrder': 0, 'name': needs},
          ],
          'steps': <Object>[],
        };

    Map<String, dynamic> cookbook(String id, String name, String prefix, List<String> titles, String needs) => {
          'cookbook': {'id': id, 'name': name},
          'recipes': [for (final title in titles) recipe(prefix, title, needs)],
        };

    Map<String, dynamic> alone(String id) {
      day = day.add(const Duration(days: 1));
      return {
        'version': '2.0',
        'exportedAt': day.toIso8601String(),
        'cookbooks': [cookbook(id, single[id]!.$1, '', single[id]!.$3, 'alone')],
      };
    }

    Map<String, dynamic> all({bool libraryLast = false}) {
      day = day.add(const Duration(days: 1));
      final library =
          cookbook('cb_library', 'Library', '', [for (final c in single.values) ...c.$3, ...onlyInLibrary], 'all');
      final others = [
        for (final MapEntry(key: id, value: (name, prefix, titles)) in single.entries)
          cookbook(id, name, prefix, titles, 'all'),
      ];
      return {
        'version': '2.0',
        'exportedAt': day.toIso8601String(),
        'cookbooks': libraryLast ? [...others, library] : [library, ...others],
      };
    }

    /// The titles in each cookbook, sorted, with what each recipe needs.
    Future<Map<String, List<(String, String)>>> shelves() async {
      final shelves = <String, List<(String, String)>>{};
      final recipes = await (phone.db.select(phone.db.recipes)..orderBy([(r) => OrderingTerm(expression: r.title)])).get();
      for (final r in recipes) {
        expect(r.deletedAt, isNull);
        (shelves[r.cookbookId] ??= []).add((r.title, (await phone.ingredientsOf(r.id)).single.name));
      }
      return shelves;
    }

    List<(String, String)> sorted(List<String> titles, String needs) => [for (final t in [...titles]..sort()) (t, needs)];

    Map<String, List<(String, String)>> complete({Set<String> alone = const {}}) => {
          'cb_library': sorted([for (final c in single.values) ...c.$3, ...onlyInLibrary], 'all'),
          for (final MapEntry(key: id, value: (_, _, titles)) in single.entries)
            id: sorted(titles, alone.contains(id) ? 'alone' : 'all'),
        };

    for (final libraryLast in [false, true]) {
      final order = libraryLast ? 'library last' : 'library first';

      for (final id in single.keys) {
        test('$id, then all of them, $order', () async {
          await restore(alone(id));
          await restore(alone(id));
          expect(await shelves(), {id: sorted(single[id]!.$3, 'alone')});
          await restore(all(libraryLast: libraryLast));
          expect(await shelves(), complete());
          final before = await everything();
          await restore(all(libraryLast: libraryLast));
          expect(await everything(), before);
        });

        test('all of them, then $id, $order', () async {
          await restore(all(libraryLast: libraryLast));
          await restore(all(libraryLast: libraryLast));
          expect(await shelves(), complete());
          final before = (await everything()).keys;
          for (var time = 0; time < 2; time++) {
            await restore(alone(id));
            expect(await shelves(), complete(alone: {id}));
            expect((await everything()).keys, unorderedEquals(before));
          }
          await restore(all(libraryLast: libraryLast));
          expect(await shelves(), complete());
          expect((await everything()).keys, unorderedEquals(before));
        });
      }

      test('each of them, then all, then each again, $order', () async {
        for (final id in single.keys) {
          await restore(alone(id));
        }
        await restore(all(libraryLast: libraryLast));
        expect(await shelves(), complete());
        final before = (await everything()).keys;
        for (final id in single.keys) {
          await restore(alone(id));
        }
        expect(await shelves(), complete(alone: single.keys.toSet()));
        await restore(all(libraryLast: libraryLast));
        expect(await shelves(), complete());
        expect((await everything()).keys, unorderedEquals(before));
      });
    }

    test('one thrown out of its cookbook comes back there, once', () async {
      await restore(alone('cb_drinks'));
      await trash('r_Negroni');
      for (var time = 0; time < 2; time++) {
        await restore(all());
        expect(await shelves(), complete());
        expect((await everything())['r_Negroni'], ('cb_drinks', 'all', false));
      }
    });

    test('a cookbook that is already doubled stays as it is, and nothing is deleted', () async {
      // What 2.7.0 made of the file with the drinks and then the big one.
      await restore(all());
      for (final title in single['cb_drinks']!.$3) {
        await (phone.db.update(phone.db.recipes)..where((r) => r.id.equals('r_$title')))
            .write(const RecipesCompanion(cookbookId: Value('cb_drinks')));
      }
      Future<Map<String, String>> places() async =>
          {for (final MapEntry(:key, :value) in (await everything()).entries) key: value.$1};
      final before = await places();
      expect(before.values.where((c) => c == 'cb_drinks'), hasLength(6));
      for (final file in [all(), all(), alone('cb_drinks'), all()]) {
        await restore(file);
        expect(await places(), before);
        expect((await everything()).values.any((r) => r.$3), isFalse);
      }
    });
  });

  // Recipe x was moved from Weekday to Party here. The file still has it in
  // Weekday, and in Party another recipe of the same title.
  group('a moved recipe and a different one of the same title where it is now', () {
    Map<String, dynamic> recipe(String id, String needs, {String amount = '1', bool bare = false}) => {
          'id': id,
          'title': 'Lentil Soup',
          'updatedAt': '2020-12-01T10:00:00.000',
          'description': 'With $needs',
          'ingredients': [
            if (!bare) {'id': '${id}_i', 'sortOrder': 0, 'name': needs, 'amount': amount, 'unit': 'kg'},
          ],
          'steps': [
            if (!bare) {'id': '${id}_s', 'sortOrder': 0, 'instruction': 'Cook the $needs'},
          ],
        };

    Map<String, dynamic> file(List<Object> weekday, List<Object> party, {bool partyFirst = false, List<Object>? trash}) {
      final cookbooks = [
        {
          'cookbook': {'id': 'cb_weekday', 'name': 'Weekday'},
          'recipes': weekday,
        },
        {
          'cookbook': {'id': 'cb_party', 'name': 'Party'},
          'recipes': party,
        },
      ];
      return {
        'version': '2.0',
        'cookbooks': partyFirst ? cookbooks.reversed.toList() : cookbooks,
        'trash': ?trash,
      };
    }

    /// x in Party, rated, cooked and planned.
    Future<void> movedHere({bool trashed = false}) async {
      final db = phone.db;
      final then = DateTime(2020, 11, 1);
      for (final (id, name) in [('cb_weekday', 'Weekday'), ('cb_party', 'Party')]) {
        await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: id, name: name, updatedAt: Value(then)));
      }
      await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: 'x', cookbookId: 'cb_party', title: 'Lentil Soup', rating: const Value(5),
          createdAt: Value(then), updatedAt: Value(then), deletedAt: Value(trashed ? DateTime(2020, 11, 2) : null)));
      await db.into(db.ingredients).insert(IngredientsCompanion.insert(id: 'x_i', recipeId: 'x', sortOrder: 0, name: 'old'));
      await db.into(db.mealPlans).insert(MealPlansCompanion.insert(
          id: 'dinner', date: DateTime(2026, 12, 31), recipeId: const Value('x')));
      SharedPreferences.setMockInitialValues(
          {'cook_history_v1': jsonEncode({'x': DateTime(2020, 11, 1).millisecondsSinceEpoch})});
    }

    /// By id: the cookbook, the text, the rating, and whether it is in the trash.
    Future<Map<String, (String, String?, String?, int?, bool)>> library() async => {
          for (final r in await phone.db.select(phone.db.recipes).get())
            r.id: (
              r.cookbookId,
              r.description,
              [
                for (final i in await phone.ingredientsOf(r.id)) '${i.amount} ${i.name}',
                for (final s in await phone.stepsOf(r.id)) s.instruction,
              ].join(', '),
              r.rating,
              r.deletedAt != null,
            ),
        };

    Future<void> expectPersonalOnX() async {
      expect([for (final m in await phone.db.select(phone.db.mealPlans).get()) m.recipeId], ['x']);
      expect((await CookHistoryService.lastCooked()).keys, ['x']);
    }

    for (final trashed in [false, true]) {
      for (final partyFirst in [false, true]) {
        test('${trashed ? 'in the trash' : 'living'}, ${partyFirst ? 'Party' : 'Weekday'} first: '
            'each keeps its own text, and the first what is personal', () async {
          await movedHere(trashed: trashed);
          final backup = file([recipe('x', 'lentils')], [recipe('y', 'chestnuts')], partyFirst: partyFirst);
          await restore(backup);
          final after = await library();
          expect(after, {
            'x': ('cb_party', 'With lentils', '1 lentils, Cook the lentils', 5, false),
            'y': ('cb_party', 'With chestnuts', '1 chestnuts, Cook the chestnuts', null, false),
          });
          await expectPersonalOnX();

          final rows = await phone.db.select(phone.db.recipes).get();
          final lines = await phone.db.select(phone.db.ingredients).get();
          await restore(backup);
          expect(await library(), after);
          expect(await phone.db.select(phone.db.recipes).get(), rows, reason: 'not even a date');
          expect(await phone.db.select(phone.db.ingredients).get(), lines);
          await expectPersonalOnX();
        });
      }
    }

    test('one amount is enough to be another recipe', () async {
      await movedHere();
      await restore(file([recipe('x', 'lentils')], [recipe('y', 'lentils', amount: '2')]));
      expect({for (final MapEntry(:key, :value) in (await library()).entries) key: value.$3},
          {'x': '1 lentils, Cook the lentils', 'y': '2 lentils, Cook the lentils'});
    });

    final timed = recipe('y', 'lentils');
    timed['steps'] = [{...(timed['steps'] as List).first as Map<String, dynamic>, 'durationMinutes': 60}];
    for (final (what, other) in [
      ('notes', {...recipe('y', 'lentils'), 'notes': 'For the feast'}),
      ('a timer', timed),
      ('a rating', {...recipe('y', 'lentils'), 'rating': 1}),
    ]) {
      test('$what of its own is enough to be another recipe', () async {
        await movedHere();
        final backup = file([{...recipe('x', 'lentils'), 'rating': 5}], [other]);
        for (var time = 0; time < 2; time++) {
          await restore(backup);
          final rows = {for (final r in await phone.db.select(phone.db.recipes).get()) r.id: r};
          expect(rows.keys, unorderedEquals(['x', 'y']));
          expect((rows['x']!.notes, rows['x']!.rating), (null, 5));
          expect([for (final s in await phone.stepsOf('x')) s.durationMinutes], [null]);
          expect((rows['y']!.notes, rows['y']!.rating), (other['notes'], other['rating']));
          await expectPersonalOnX();
        }
      });
    }

    test('a copy with another rating does not take the place of the one rated here', () async {
      await movedHere();
      final backup = file([recipe('x', 'lentils')], [{...recipe('y', 'lentils'), 'rating': 4}]);
      for (var time = 0; time < 2; time++) {
        await restore(backup);
        expect({for (final MapEntry(:key, :value) in (await library()).entries) key: (value.$1, value.$4)},
            {'x': ('cb_party', 5), 'y': ('cb_party', 4)});
        await expectPersonalOnX();
      }
    });

    for (final (what, here) in [('no rating', null), ('a rating of 0', 0), ('the same rating', 4)]) {
      test('$what here: a copy with a rating is still the copy', () async {
        await movedHere();
        await (phone.db.update(phone.db.recipes)..where((r) => r.id.equals('x'))).write(RecipesCompanion(rating: Value(here)));
        final backup = file([recipe('x', 'lentils')], [{...recipe('y', 'lentils'), 'rating': 4}]);
        Map<String, (String, String?, String?, int?, bool)>? first;
        for (var time = 0; time < 2; time++) {
          await restore(backup);
          final all = await library();
          expect(all, hasLength(2));
          expect((all['x']!.$1, all['x']!.$4), ('cb_party', 4));
          expect([for (final MapEntry(:key, :value) in all.entries) if (key != 'x') (value.$1, value.$4)], [('cb_weekday', null)]);
          expect(all, first ??= all);
          await expectPersonalOnX();
        }
      });
    }

    test('a recipe the file does not name still gets a newer rating from the one of its title', () async {
      await movedHere();
      final backup = file([], [{...recipe('y', 'lentils'), 'rating': 4}]);
      for (var time = 0; time < 2; time++) {
        await restore(backup);
        expect({for (final MapEntry(:key, :value) in (await library()).entries) key: value.$4}, {'x': 4});
      }
    });

    test('without ingredients and steps nothing says that they are copies', () async {
      await movedHere();
      await restore(file([recipe('x', 'lentils', bare: true)], [recipe('y', 'chestnuts', bare: true)]));
      expect({for (final MapEntry(:key, :value) in (await library()).entries) key: value.$2},
          {'x': 'With lentils', 'y': 'With chestnuts'});
    });

    test('the file has the moved one in its trash: it stays as it is here', () async {
      await movedHere();
      final backup = file([], [recipe('y', 'chestnuts')], trash: [
        {
          'id': 'cb_party',
          'name': 'Party',
          'recipes': [{...recipe('x', 'lentils'), 'deletedAt': '2020-12-01T10:00:00.000'}],
        },
      ]);
      for (var time = 0; time < 2; time++) {
        await restore(backup);
        final all = await library();
        expect(all.keys, unorderedEquals(['x', 'y']));
        expect(all['x'], ('cb_party', null, 'null old', 5, false));
        expect(all['y']!.$2, 'With chestnuts');
        await expectPersonalOnX();
      }
    });
  });

  group('the second copy is in the trash', () {
    final backup = _backup(_soup(), _soup(needs: 'chestnuts'));

    test('it comes back instead of a third one', () async {
      await restore(backup);
      final id = (await recipesIn('cb_party')).single.id;
      await trash(id);
      for (var time = 0; time < 2; time++) {
        await restore(backup);
        await expectBoth(party: 'chestnuts');
        final back = (await recipesIn('cb_party')).single;
        expect((back.id, back.deletedAt), (id, null));
      }
    });

    test('together with its cookbook: both come back', () async {
      await restore(backup);
      final id = (await recipesIn('cb_party')).single.id;
      await trash(id);
      await (phone.db.update(phone.db.cookbooks)..where((c) => c.id.equals('cb_party')))
          .write(CookbooksCompanion(deletedAt: Value(DateTime(2026, 12, 24))));
      await restore(backup);
      final back = (await recipesIn('cb_party')).single;
      expect((back.id, back.deletedAt), (id, null));
      expect((await phone.cookbookNamed('Party')).deletedAt, isNull);
    });

    test('a living one goes before one in the trash', () async {
      await restore(backup);
      final id = (await recipesIn('cb_party')).single.id;
      await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
          id: 'thrown_out', cookbookId: 'cb_party', title: 'Lentil Soup', deletedAt: Value(DateTime(2026, 12, 24))));
      await restore(backup);
      final party = {for (final r in await recipesIn('cb_party')) r.id: r.deletedAt == null};
      expect(party, {id: true, 'thrown_out': false});
    });

    test('two of that title in the trash: neither is picked', () async {
      await restore(backup);
      final id = (await recipesIn('cb_party')).single.id;
      await trash(id);
      await phone.db.into(phone.db.recipes).insert(RecipesCompanion.insert(
          id: 'thrown_out', cookbookId: 'cb_party', title: 'Lentil Soup', deletedAt: Value(DateTime(2026, 12, 24))));
      await restore(backup);
      final party = await recipesIn('cb_party');
      expect(party, hasLength(3));
      expect({for (final r in party) if (r.deletedAt != null) r.id}, {id, 'thrown_out'});
    });

    test('a recipe of the same title that was never a copy stays there', () async {
      final db = phone.db;
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb_weekday', name: 'Weekday'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
          id: 'mine', cookbookId: 'cb_weekday', title: 'Lentil Soup', deletedAt: Value(DateTime(2026, 12, 24))));
      await restore(_backup(_soup(), null));
      final weekday = {for (final r in await recipesIn('cb_weekday')) r.id: r.deletedAt == null};
      expect(weekday, {'mine': false, _shared: true});
    });
  });
}
