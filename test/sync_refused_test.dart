// What the server will not take stays here and is remembered; the rest syncs.
// Also: recipe extras, personal documents, a clock that was set back, the
// trash cleanup and opening a recipe.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/models/user_doc_items.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test_server.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late SyncTestServer server;

  setUp(() async {
    db = await freshInstall();
    server = SyncTestServer();
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb', name: 'Mine'));
  });
  tearDown(() async {
    SyncService.instance.reset();
    AuthService.instance.debugSetSession(null, null);
    await db.close();
  });

  Future<void> addRecipe(String id, {String? description, DateTime? updatedAt, String? extras}) =>
      db.into(db.recipes).insertOnConflictUpdate(RecipesCompanion.insert(
          id: id,
          cookbookId: 'cb',
          title: id,
          description: Value(description),
          extrasJson: Value(extras),
          updatedAt: updatedAt == null ? const Value.absent() : Value(updatedAt)));
  Future<Recipe> recipe(String id) => (db.select(db.recipes)..where((r) => r.id.equals(id))).getSingle();
  Map<String, dynamic> fromServer(String id, Map<String, dynamic> more) => {
        'id': id, 'cookbookId': 'cb', 'title': id, 'createdAt': '2026-01-01T00:00:00.000Z',
        'updatedAt': DateTime.now().toUtc().toIso8601String(), ...more,
      };

  test('an older server that turns down the whole request gets it again without the bad row', () async {
    await addRecipe('good');
    await addRecipe('long', description: 'x' * 10001);
    server.other = (request) async {
      if (request.url.path != '/v1/sync/push') return null;
      final recipes = (jsonDecode(request.body)['recipes'] as List).cast<Map<String, dynamic>>();
      final at = recipes.indexWhere((r) => ((r['description'] as String?) ?? '').length > 10000);
      return at < 0
          ? null
          : SyncTestServer.json({
              'error': 'Validation failed',
              'details': [
                {'path': 'recipes.$at.description', 'message': 'Too big: expected string to have <=10000 characters'},
              ],
            }, 400);
    };
    await server.run(syncOk);
    expect(rowsOf(server.pushes.single, 'recipes').keys, contains('good'));
    expect(rowsOf(server.pushes.single, 'recipes').keys, isNot(contains('long')));
    final refused = (await SyncService.instance.refusals()).single;
    expect((refused.id, refused.reason), ('long', 'too_long:description'));
    expect(rowsOf(server.pushes.single, 'cookbooks').keys, contains('cb'));

    // Shortened: it goes, and the list is empty again.
    await (db.update(db.recipes)..where((r) => r.id.equals('long')))
        .write(RecipesCompanion(description: const Value('short'), updatedAt: Value(DateTime.now())));
    await server.run(syncOk);
    expect(rowsOf(server.pushes.last, 'recipes').keys, contains('long'));
    expect(await SyncService.instance.refusals(), isEmpty);
  });

  test('a refused recipe is not replaced by the older copy of the server', () async {
    await addRecipe('long', description: 'mine');
    server.pushAnswer = (_) => {
          'rejected': [
            {'entity': 'recipes', 'id': 'long', 'reason': 'too_long:notes'},
          ],
          'recipes': [fromServer('long', {'description': 'theirs'})],
        };
    await server.run(syncOk);
    expect((await recipe('long')).description, 'mine');
    await server.run(syncOk);
    expect((await recipe('long')).description, 'mine');
    expect(await SyncService.instance.refusals(), hasLength(1));
    await server.run(SyncService.instance.syncNow);
    expect(rowsOf(server.pushes.last, 'recipes').keys, contains('long'), reason: 'tried again when asked');
    await db.recipeDao.permanentlyDeleteRecipe('long');
    expect(await SyncService.instance.refusals(), isEmpty);
  });

  test('a planned meal waits for its recipe and goes once that is accepted', () async {
    await addRecipe('long', description: 'mine');
    await db.into(db.mealPlans).insert(
        MealPlansCompanion.insert(id: 'meal', date: DateTime(2026, 11, 1), recipeId: const Value('long')));
    server.pushAnswer = (_) => {
          'rejected': [
            {'entity': 'recipes', 'id': 'long', 'reason': 'too_long:notes'},
            {'entity': 'mealPlans', 'id': 'meal', 'reason': 'missing_recipe'},
          ],
        };
    await server.run(syncOk);
    // Dated back, so that neither goes by its date.
    await db.customStatement('UPDATE meal_plans SET updated_at = 1767225600');
    expect((await SyncService.instance.refusals()).map((r) => r.id), ['long'], reason: 'the recipe says it all');
    server.pushAnswer = (_) => {};

    await server.run(SyncService.instance.syncNow); // the recipe is through
    await server.run(syncOk);

    expect(rowsOf(server.pushes.last, 'mealPlans').keys, contains('meal'));
    expect(await SyncService.instance.refusals(), isEmpty);
  });

  test('a request that is too large is halved until it fits', () async {
    for (var i = 0; i < 5; i++) {
      await addRecipe('r$i');
    }
    server.other = (request) async {
      if (request.url.path != '/v1/sync/push') return null;
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final ids = rowsOf(body, 'recipes').keys;
      return ids.length > 2 || ids.contains('r3') ? SyncTestServer.json({'error': 'too large'}, 413) : null;
    };
    await server.run(syncOk);
    final sent = {for (final p in server.pushes) ...rowsOf(p, 'recipes').keys};
    expect(sent, containsAll(['r0', 'r1', 'r2', 'r4']));
    expect(sent, isNot(contains('r3')));
    expect((await SyncService.instance.refusals()).single.reason, 'too_large');
    expect(server.pushes.where((p) => p['pull'] == true), hasLength(1));
  });

  test('extras go up without device paths, and an older server does not wipe them', () async {
    final extras = const RecipeExtras(videoUrl: 'https://example.com/v', photos: [
      RecipePhoto(id: 'p', path: '/gone/a.jpg', serverPath: 'user1/a.jpg'),
    ]).encode();
    await addRecipe('soup', extras: extras);
    await server.run(syncOk);
    final sent = rowsOf(server.pushes.last, 'recipes')['soup']!['extrasJson'] as String;
    expect(RecipeExtras.parse(sent).photos.single.path, isNull);
    // Edited on another device through a server that never kept extras.
    server.pushAnswer = (_) => {
          'recipes': [fromServer('soup', {'title': 'Soup 2', 'extrasJson': null})],
        };
    await db.customStatement("UPDATE recipes SET updated_at = 1767225600 WHERE id = 'soup'");
    await server.run(syncOk);
    expect((await recipe('soup')).title, 'Soup 2');
    expect(RecipeExtras.parse((await recipe('soup')).extrasJson).videoUrl, 'https://example.com/v');
  });

  test('cooking logs of two devices are put together, and a deleted entry stays deleted', () async {
    CookEntry entry(String id, int day) => CookEntry(id: id, at: DateTime.utc(2026, 1, day));
    await addRecipe('soup', extras: RecipeExtras(cookLog: [entry('here', 2), entry('gone', 3)]).encode());
    await db.customStatement("UPDATE recipes SET updated_at = 1767225600 WHERE id = 'soup'");
    final theirs = RecipeExtras(cookLog: [entry('there', 1), entry('gone', 3)], removedCooks: const ['gone']).encode();
    server.pushAnswer = (_) => {
          'userDocs': <Object>[],
          'recipes': [fromServer('soup', {'extrasJson': theirs})],
          'stale': {'recipes': ['soup']},
        };
    await server.run(syncOk);
    List<String> log(String? extras) => [for (final e in RecipeExtras.parse(extras).cookLog) e.id];
    expect(log((await recipe('soup')).extrasJson), ['there', 'here']);
    // What only this device had goes up.
    server.pushAnswer = (_) => {};
    await server.run(syncOk);
    final sent = [for (final p in server.pushes) ?rowsOf(p, 'recipes')['soup']].last;
    expect(log(sent['extrasJson'] as String?), ['there', 'here']);
  });

  test('the first sync with a server that keeps extras sends them again, once', () async {
    await addRecipe('soup', extras: const RecipeExtras(videoUrl: 'https://example.com/v').encode());
    await server.run(syncOk); // older server
    await db.customStatement("UPDATE recipes SET updated_at = 1767225600 WHERE id = 'soup'");
    server.pushAnswer = (_) => {'userDocs': <Object>[]};
    await server.run(syncOk);
    expect(rowsOf(server.pushes.last, 'recipes').keys, contains('soup'));
    final pushes = server.pushes.length;
    await db.customStatement("UPDATE recipes SET updated_at = 1767225600 WHERE id = 'soup'");
    await server.run(syncOk);
    expect(server.pushes.length, pushes + 1);
    expect(rowsOf(server.pushes.last, 'recipes').keys, isNot(contains('soup')));
  });

  test('personal documents merge entry by entry', () async {
    await db.userDocsDao.putItem(UserDocKeys.menus, 'here', {'name': 'Monday'});
    server.pushAnswer = (_) => {
          'userDocs': [
            {
              'key': UserDocKeys.menus,
              'json': UserDocItems.encode([
                UserDocItem(id: 'there', updatedAt: DateTime.utc(2026, 1, 1), data: const {'name': 'Party'}),
              ]),
            },
          ],
        };
    await server.run(syncOk);
    expect((server.pushes.first['userDocs'] as List).single['key'], UserDocKeys.menus);
    expect([for (final i in await db.userDocsDao.getItems(UserDocKeys.menus)) i.id], unorderedEquals(['here', 'there']));
  });

  test('edits made after the clock was set back are not passed over', () async {
    await server.run(syncOk);
    final prefs = await SharedPreferences.getInstance();
    // As if this device had been an hour ahead then.
    final ahead = DateTime.now().add(const Duration(hours: 1)).toUtc().toIso8601String();
    await prefs.setString('sync_push_mark_user1', ahead);
    await addRecipe('later');
    await server.run(syncOk);
    expect(rowsOf(server.pushes.last, 'recipes').keys, contains('later'));

    // Set back by ten minutes, and used for longer than that offline.
    await prefs.setInt('sync_clock_offset_user1', -600000);
    await addRecipe('between', updatedAt: DateTime.now().subtract(const Duration(minutes: 5)));
    await server.run(syncOk);
    expect(rowsOf(server.pushes.last, 'recipes').keys, contains('between'));
  });

  test('old things leave the trash after a sync, not before the other devices had their say', () async {
    final old = DateTime.now().subtract(const Duration(days: 40));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
        id: 'restored', cookbookId: 'cb', title: 'r', deletedAt: Value(old), updatedAt: Value(old)));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
        id: 'gone', cookbookId: 'cb', title: 'g', deletedAt: Value(old), updatedAt: Value(old)));
    SharedPreferences.setMockInitialValues({
      'sync_protocol_v2_user1': true,
      'sync_push_mark_user1': DateTime.now().toUtc().toIso8601String(),
    });
    server.pushAnswer = (_) => {'recipes': [fromServer('restored', {'deletedAt': null})]};
    await server.run(syncOk);
    expect((await recipe('restored')).deletedAt, isNull);
    expect(await db.recipeDao.getRecipeById('gone'), isNull);
  });

  test('a cookbook deleted on another device is in the trash here, with its recipes', () async {
    await addRecipe('soup');
    await server.run(syncOk);
    await db.customStatement("UPDATE recipes SET updated_at = 1767225600 WHERE id = 'soup'");
    await db.customStatement("UPDATE cookbooks SET updated_at = 1767225600, created_at = 1767225600 WHERE id = 'cb'");
    server.pushAnswer = (_) => {
          'deletions': [
            {'entity': 'cookbooks', 'id': 'cb'},
          ],
        };
    await server.run(syncOk);
    expect((await db.cookbookDao.watchDeletedCookbooks().first).single.id, 'cb');
    await db.cookbookDao.restoreCookbook('cb');
    expect((await recipe('soup')).deletedAt, isNull);
  });

  test('a cookbook marked as shared by this very account syncs again', () async {
    await db.into(db.cookbooks).insert(
        CookbooksCompanion.insert(id: 'joined', name: 'Joined', sharedOwnerId: const Value('user1')));
    await server.run(syncOk);
    expect(rowsOf(server.pushes.last, 'cookbooks').keys, contains('joined'));
    expect((await db.cookbookDao.getCookbookById('joined'))!.sharedOwnerId, isNull);
  });

  test('opening a recipe starts no sync, editing it does', () async {
    await addRecipe('soup');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final changes = <Set<String>>[];
    final sub = SyncService.instance.localChanges.listen(changes.add);
    addTearDown(sub.cancel);
    await db.recipeDao.updateLastViewed('soup');
    await db.recipeDao.updateLastViewed('missing');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(changes, isEmpty);
    await db.recipeDao.toggleFavorite('soup', true);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(changes, hasLength(1));
  });
}
