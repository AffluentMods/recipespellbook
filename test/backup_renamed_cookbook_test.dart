// A cookbook that has another name in the backup than it has here. The backup
// lists the names it used to have, and "Import & update existing" finds it by
// them, renames it and leaves everything else about it in place.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/services/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_restore_support.dart';

const _old = 'Complete Recipe Library';
const _new = '.Library';

Map<String, dynamic> _book(String id, String name, {Object? formerNames, String recipe = 'recipe_soup'}) => {
      'cookbook': {'id': id, 'name': name, 'description': 'Everything', 'formerNames': ?formerNames},
      'recipes': [
        {
          'id': recipe,
          'title': 'Title of $recipe',
          'ingredients': [
            {'id': 'ing_1', 'sortOrder': 0, 'name': 'red lentils'},
          ],
          'steps': <Object>[],
        },
      ],
    };

Map<String, dynamic> _backup(List<Map<String, dynamic>> books, {String madeAt = '2026-12-20T10:00:00.000'}) =>
    {'version': '2.0', 'exportedAt': madeAt, 'cookbooks': books};

final _renamed = _backup([_book('cb_library', _new, formerNames: [_old])]);

void main() {
  final phones = Phones.install();
  late Phone phone;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    phone = phones('phone')..use();
  });

  /// A cookbook here, changed last on 1 November, with an old soup in it.
  Future<void> have(String id, String name,
      {String? sharedBy, DateTime? changed, DateTime? deleted, String? recipe = 'recipe_soup'}) async {
    final db = phone.db;
    final at = Value(changed ?? DateTime(2026, 11, 1));
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(
        id: id, name: name, createdAt: at, updatedAt: at, sharedOwnerId: Value(sharedBy), deletedAt: Value(deleted)));
    if (recipe == null) return;
    await db.into(db.recipes).insert(RecipesCompanion.insert(
        id: recipe, cookbookId: id, title: 'Title of $recipe', createdAt: at, updatedAt: at));
  }

  Future<void> restore(Map<String, dynamic> backup, {bool updateExisting = true}) async {
    final result = await phone.service.importData(throughFile(backup), updateExisting: updateExisting);
    expect(result.success, isTrue, reason: result.message);
  }

  /// The living cookbooks that are not the starter one, id to name.
  Future<Map<String, String>> books() async => {
        for (final c in await phone.db.select(phone.db.cookbooks).get())
          if (c.id != 'starter' && c.deletedAt == null) c.id: c.name,
      };

  Future<List<String>> recipesIn(String cookbookId) async => [
        for (final r in await phone.db.select(phone.db.recipes).get())
          if (r.cookbookId == cookbookId && r.deletedAt == null) r.id,
      ];

  Future<void> expectUpdated(String recipeId) async =>
      expect([for (final i in await phone.ingredientsOf(recipeId)) i.name], ['red lentils']);

  test('made under another id by an older import: updated and renamed, no second one', () async {
    await have('imported_1', _old, recipe: 'recipe_mine');
    final backup = _backup([_book('cb_library', _new, formerNames: [_old])]);
    ((backup['cookbooks'] as List).single as Map)['recipes'][0]['title'] = 'Title of recipe_mine';
    await restore(backup);
    expect(await books(), {'imported_1': _new});
    expect(await recipesIn('imported_1'), ['recipe_mine']);
    await expectUpdated('recipe_mine');
  });

  test('here under the same id: updated and renamed', () async {
    await have('cb_library', _old);
    await restore(_renamed);
    expect(await books(), {'cb_library': _new});
    await expectUpdated('recipe_soup');
  });

  test('any of several former names will do, however it is capitalized', () async {
    await have('imported_1', 'Everything We Cook');
    await restore(_backup([_book('cb_library', _new, formerNames: [_old, ' everything we cook '])]));
    // Found by it, but it is not spelled the way it was given out.
    expect(await books(), {'imported_1': 'Everything We Cook'});
    await restore(_backup([_book('cb_library', _new, formerNames: [_old, 'Everything We Cook'])]));
    expect(await books(), {'imported_1': _new});
  });

  test('a name the user chose stays', () async {
    await have('cb_library', 'Our Recipes');
    await restore(_renamed);
    expect(await books(), {'cb_library': 'Our Recipes'});
    await expectUpdated('recipe_soup');
  });

  test('both names here: the one with the new name is updated, the other left alone', () async {
    await have('imported_old', _old, recipe: 'recipe_other');
    await have('imported_new', _new);
    await restore(_renamed);
    expect(await books(), {'imported_old': _old, 'imported_new': _new});
    await expectUpdated('recipe_soup');
    expect(await recipesIn('imported_old'), ['recipe_other']);
    expect(await phone.ingredientsOf('recipe_other'), isEmpty);
  });

  test('the same id under the old name, another cookbook has the new one: no rename', () async {
    await have('cb_library', _old);
    await have('imported_new', _new, recipe: null);
    await restore(_renamed);
    expect(await books(), {'cb_library': _old, 'imported_new': _new});
    await expectUpdated('recipe_soup');
  });

  test('the backup has a cookbook of the old name too: that one keeps it', () async {
    await have('imported_1', _old, recipe: 'recipe_other');
    for (final order in [0, 1]) {
      final both = [
        _book('cb_library', _new, formerNames: [_old]),
        _book('cb_other', _old, recipe: 'recipe_other'),
      ];
      await restore(_backup(order == 0 ? both : both.reversed.toList()));
      expect(await books(), {'imported_1': _old, 'cb_library': _new});
      expect(await recipesIn('imported_1'), ['recipe_other']);
      expect(await recipesIn('cb_library'), ['recipe_soup']);
    }
  });

  group('shared by someone else', () {
    test('a cookbook of the old name is not touched', () async {
      await have('cb_theirs', _old, sharedBy: 'user2', recipe: 'recipe_theirs');
      await restore(_renamed);
      expect(await books(), {'cb_theirs': _old, 'cb_library': _new});
      expect(await recipesIn('cb_theirs'), ['recipe_theirs']);
    });

    test('nor one of the same id', () async {
      await have('cb_library', _old, sharedBy: 'user2', recipe: 'recipe_theirs');
      await restore(_renamed);
      final here = await books();
      expect(here['cb_library'], _old);
      expect(here.values, unorderedEquals([_old, _new]));
      expect(await recipesIn('cb_library'), ['recipe_theirs']);
    });

    test('one with the new name: mine is updated under the name it has', () async {
      await have('cb_theirs', _new, sharedBy: 'user2', recipe: 'recipe_theirs');
      await have('imported_1', _old);
      await restore(_renamed);
      expect(await books(), {'cb_theirs': _new, 'imported_1': _old});
      await expectUpdated('recipe_soup');
    });
  });

  test('importing twice changes nothing the second time', () async {
    final db = phone.db;
    await have('imported_1', _old);
    await restore(_renamed);
    Future<List<Object>> everything() async => [
          ...await db.select(db.cookbooks).get(),
          ...await db.select(db.recipes).get(),
          ...await db.select(db.ingredients).get(),
        ];
    final once = await everything();
    // Dates are kept to the second.
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    await restore(_renamed);
    expect(await everything(), once);
    expect(await books(), {'imported_1': _new});
  });

  test('from the trash it comes back under the new name', () async {
    await have('cb_library', _old, deleted: DateTime(2026, 12, 1), recipe: null);
    await restore(_renamed);
    expect(await books(), {'cb_library': _new});
  });

  test('without the field, or with nonsense in it, a second cookbook is made as before', () async {
    for (final formerNames in [null, _old, <Object>[], [7, null, ' ']]) {
      phone = phones('phone $formerNames')..use();
      await have('imported_1', _old, recipe: 'recipe_other');
      await restore(_backup([_book('cb_library', _new, formerNames: formerNames)]));
      expect(await books(), {'imported_1': _old, 'cb_library': _new}, reason: '$formerNames');
    }
    phone = phones('same id')..use();
    await have('cb_library', _old);
    await restore(_backup([_book('cb_library', _new)]));
    expect(await books(), {'cb_library': _old});
  });

  test('a restore that does not update existing cookbooks takes no notice', () async {
    await have('imported_1', _old);
    await restore(_renamed, updateExisting: false);
    final here = await books();
    expect(here['imported_1'], _old);
    expect(here.values, unorderedEquals([_old, _new]));
  });

  test('Cloud Sync sends the new name under the same id', () async {
    final pushed = <Map<String, dynamic>>[];
    final client = MockClient((request) async {
      http.Response json(Object body, [int status = 200]) =>
          http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});
      final now = DateTime.now().toUtc().toIso8601String();
      switch (request.url.path) {
        case '/v1/sync/push':
          final sent = jsonDecode(request.body) as Map<String, dynamic>;
          pushed.addAll((sent['cookbooks'] as List? ?? const []).cast<Map<String, dynamic>>());
          return json({'serverTime': now, 'cursor': now});
        case '/v1/family/shared':
          return json({'serverTime': now, 'shares': <Object>[]});
      }
      return json({'error': 'Not found'}, 404);
    });
    AuthService.instance.debugSetSession(AuthUser(id: 'user1', email: 'cook@example.com', tier: 'premium'), 'token');
    addTearDown(() => AuthService.instance.debugSetSession(null, null));
    SyncService.instance.setDatabase(phone.db);
    await CollabService.instance.load();
    CollabService.instance.setDatabase(phone.db);

    Future<List<(Object?, Object?)>> sync() async {
      pushed.clear();
      await http.runWithClient(() async {
        final result = await SyncService.instance.sync();
        expect(result.success, isTrue, reason: result.error);
      }, () => client);
      return [for (final c in pushed) if (c['id'] != 'starter') (c['id'], c['name'])];
    }

    // Changed here after the backup was made: only the name is news.
    await have('imported_1', _old, changed: DateTime(2026, 12, 25));
    expect(await sync(), [('imported_1', _old)]);
    expect(await sync(), isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    await restore(_renamed);
    expect(await sync(), [('imported_1', _new)]);
  });
}
