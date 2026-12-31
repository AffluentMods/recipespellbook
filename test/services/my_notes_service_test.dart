import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/models/recipe_pair.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/services/my_notes_service.dart';
import 'package:recipespellbook/services/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../sync_test_server.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late MyNotesService service;
  var changes = 0;
  final oldTime = DateTime(2025, 1, 1);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    CollabService.instance.resetForTesting();
    changes = 0;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    service = MyNotesService(db.recipeDao, onChanged: () => changes++);

    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'own', name: 'Mine'));
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(
          id: 'shared_edit',
          name: 'Shared Edit',
          sharedOwnerId: const Value('owner1'),
        ));
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(
          id: 'shared_read',
          name: 'Shared Read',
          sharedOwnerId: const Value('owner1'),
        ));
  });

  tearDown(() async {
    CollabService.instance.resetForTesting();
    await db.close();
  });

  Future<void> addRecipe(
    String id, {
    String cookbookId = 'own',
    String? notes = 'Recipe author note',
    String? extrasJson,
    DateTime? deletedAt,
  }) =>
      db.into(db.recipes).insert(RecipesCompanion.insert(
            id: id,
            cookbookId: cookbookId,
            title: 'Recipe $id',
            notes: Value(notes),
            extrasJson: Value(extrasJson),
            updatedAt: Value(oldTime),
            deletedAt: Value(deletedAt),
          ));

  Future<Recipe> row(String id) =>
      (db.select(db.recipes)..where((r) => r.id.equals(id))).getSingle();

  test('saves, edits, and clears myNotes without touching recipe.notes', () async {
    await addRecipe('r1', notes: 'Original cookbook note');

    final before = DateTime.now().subtract(const Duration(seconds: 2));
    final saved = await service.save('r1', '  Use salted butter.\nBake 2 min less.  ');
    expect(saved, 'Use salted butter.\nBake 2 min less.');
    expect(changes, 1);

    var r = await row('r1');
    expect(r.notes, 'Original cookbook note');
    expect(r.updatedAt.isAfter(before), isTrue);
    expect(RecipeExtras.parse(r.extrasJson).myNotes, 'Use salted butter.\nBake 2 min less.');

    // Edit existing note.
    final edited = await service.save('r1', 'Double the batch next time');
    expect(edited, 'Double the batch next time');
    expect(changes, 2);
    r = await row('r1');
    expect(r.notes, 'Original cookbook note');
    expect(RecipeExtras.parse(r.extrasJson).myNotes, 'Double the batch next time');

    // Clear with whitespace-only -> null, and extrasJson becomes null when empty.
    expect(await service.save('r1', '   \n\t  '), isNull);
    expect(changes, 3);
    r = await row('r1');
    expect(r.notes, 'Original cookbook note');
    expect(r.extrasJson, isNull);

    // Clear with empty string and explicit null.
    await service.save('r1', 'Again');
    expect(await service.save('r1', ''), isNull);
    expect((await row('r1')).extrasJson, isNull);

    await service.save('r1', 'Once more');
    expect(await service.save('r1', null), isNull);
    expect((await row('r1')).extrasJson, isNull);
  });

  test('preserves cookLog, removedCooks, photos, pair, videoUrl, original, and unknown keys', () async {
    final initialExtras = jsonEncode({
      'videoUrl': 'https://example.com/video',
      'photos': [
        {'id': 'p1', 'path': '/tmp/a.jpg', 'serverPath': 'u1/a.jpg'},
      ],
      'cookLog': [
        {'id': 'c1', 'at': '2026-06-01T12:00:00.000Z', 'note': 'Great'},
      ],
      'removedCooks': ['c0'],
      'original': {'title': 'Soupe'},
      'pair': {'with': 'r_chef', 'as': 'home'},
      'laterKey': {'nested': 42},
    });
    await addRecipe('r1', notes: 'Chef tip', extrasJson: initialExtras);

    await service.save('r1', 'My personal note');

    var r = await row('r1');
    expect(r.notes, 'Chef tip');
    var parsed = RecipeExtras.parse(r.extrasJson);
    expect(parsed.myNotes, 'My personal note');
    expect(parsed.videoUrl, 'https://example.com/video');
    expect(parsed.photos.single.id, 'p1');
    expect(parsed.photos.single.serverPath, 'u1/a.jpg');
    expect(parsed.cookLog.single.id, 'c1');
    expect(parsed.removedCooks, ['c0']);
    expect(parsed.original, {'title': 'Soupe'});
    expect(parsed.pair, const RecipePair(withId: 'r_chef', role: PairRole.home));
    expect(jsonDecode(r.extrasJson!)['laterKey'], {'nested': 42});

    // Clearing myNotes removes only myNotes and leaves everything else intact.
    await service.save('r1', '   ');
    r = await row('r1');
    expect(r.notes, 'Chef tip');
    parsed = RecipeExtras.parse(r.extrasJson);
    expect(parsed.myNotes, isNull);
    expect(parsed.videoUrl, 'https://example.com/video');
    expect(parsed.photos.single.id, 'p1');
    expect(parsed.cookLog.single.id, 'c1');
    expect(parsed.removedCooks, ['c0']);
    expect(parsed.original, {'title': 'Soupe'});
    expect(parsed.pair, const RecipePair(withId: 'r_chef', role: PairRole.home));
    final map = jsonDecode(r.extrasJson!) as Map<String, dynamic>;
    expect(map.containsKey('myNotes'), isFalse);
    expect(map['laterKey'], {'nested': 42});
  });

  test('missing or trashed recipe is a safe no-op', () async {
    await addRecipe('r_trashed', deletedAt: DateTime(2026, 6, 1));

    expect(await service.save('does_not_exist', 'Hello'), isNull);
    expect(await service.save('r_trashed', 'Hello'), isNull);
    expect(changes, 0);
    expect((await row('r_trashed')).extrasJson, isNull);
  });

  test('does NOT mark recipe dirty in CollabService or bump updatedAt on shared cookbooks', () async {
    await CollabService.instance.markCollabCookbook('shared_edit', 'edit');
    await CollabService.instance.markCollabCookbook('shared_read', 'read');

    await addRecipe('r_own', cookbookId: 'own');
    await addRecipe('r_edit', cookbookId: 'shared_edit');
    await addRecipe('r_read', cookbookId: 'shared_read');

    final before = DateTime.now().subtract(const Duration(seconds: 2));
    await service.save('r_own', 'Own note');
    expect(CollabService.instance.dirtyCookbookRecipeIds, isEmpty);
    expect((await row('r_own')).updatedAt.isAfter(before), isTrue);

    await service.save('r_read', 'Read-only note');
    expect(CollabService.instance.dirtyCookbookRecipeIds, isEmpty);
    expect((await row('r_read')).updatedAt, oldTime);
    expect(RecipeExtras.parse((await row('r_read')).extrasJson).myNotes, 'Read-only note');

    await service.save('r_edit', 'Editable shared note');
    expect(CollabService.instance.dirtyCookbookRecipeIds, isEmpty);
    expect((await row('r_edit')).updatedAt, oldTime);
    expect(RecipeExtras.parse((await row('r_edit')).extrasJson).myNotes, 'Editable shared note');
  });

  group('sync behavior for personal myNotes', () {
    late SyncTestServer server;
    late AppDatabase syncDb;

    setUp(() async {
      server = SyncTestServer();
      syncDb = await freshInstall(userId: 'member1');
    });

    tearDown(() async {
      SyncService.instance.reset();
      AuthService.instance.debugSetSession(null, null);
      await syncDb.close();
    });

    test('pulling an owner update on a read-only shared cookbook preserves local myNotes', () async {
      server.shared = {
        'shares': [
          {
            'id': 'share_ro',
            'resourceType': 'cookbook',
            'resourceId': 'family_ro',
            'permission': 'read',
            'owner': {'id': 'owner1', 'name': 'Owner'},
          },
        ],
        'cookbooks': [
          {'id': 'family_ro', 'name': 'Family Read-Only', 'updatedAt': '2026-10-01T10:00:00.000Z'},
        ],
        'recipes': [
          {
            'id': 'pie',
            'cookbookId': 'family_ro',
            'title': 'Apple Pie',
            'createdAt': '2026-10-01T10:00:00.000Z',
            'updatedAt': '2026-11-01T10:00:00.000Z',
            'extrasJson': '{"videoUrl":"https://example.com/v1"}',
            'ingredients': [
              {'id': 'pie_i0', 'recipeId': 'pie', 'sortOrder': 0, 'name': 'Apples'},
            ],
            'steps': <Object>[],
          },
        ],
      };

      await server.run(syncOk);
      final notesSvc = MyNotesService(syncDb.recipeDao);
      await notesSvc.save('pie', 'My read-only personal note');
      expect(CollabService.instance.dirtyCookbookRecipeIds, isEmpty);

      // Owner updates the recipe and extrasJson (even carrying their own myNotes or clearing extras).
      server.shared = {
        ...server.shared,
        'recipes': [
          {
            'id': 'pie',
            'cookbookId': 'family_ro',
            'title': 'Spiced Apple Pie',
            'createdAt': '2026-10-01T10:00:00.000Z',
            'updatedAt': '2026-12-01T10:00:00.000Z',
            'extrasJson': '{"videoUrl":"https://example.com/v2","myNotes":"Owner private note"}',
            'ingredients': [
              {'id': 'pie_i0', 'recipeId': 'pie', 'sortOrder': 0, 'name': 'Apples'},
            ],
            'steps': <Object>[],
          },
        ],
      };
      await server.run(SyncService.instance.pullSharedNow);

      final updated = (await syncDb.recipeDao.getRecipeById('pie'))!;
      expect(updated.title, 'Spiced Apple Pie');
      final extras = RecipeExtras.parse(updated.extrasJson);
      expect(extras.videoUrl, 'https://example.com/v2');
      expect(extras.myNotes, 'My read-only personal note');
    });

    test('pushing a shared cookbook recipe edit strips myNotes from outgoing payload', () async {
      server.shared = {
        'shares': [
          {
            'id': 'share_ed',
            'resourceType': 'cookbook',
            'resourceId': 'family_ed',
            'permission': 'edit',
            'owner': {'id': 'owner1', 'name': 'Owner'},
          },
        ],
        'cookbooks': [
          {'id': 'family_ed', 'name': 'Family Editable', 'updatedAt': '2026-10-01T10:00:00.000Z'},
        ],
        'recipes': [
          {
            'id': 'pie',
            'cookbookId': 'family_ed',
            'title': 'Apple Pie',
            'createdAt': '2026-10-01T10:00:00.000Z',
            'updatedAt': '2026-11-01T10:00:00.000Z',
            'extrasJson': '{"videoUrl":"https://example.com/v1"}',
            'ingredients': [
              {'id': 'pie_i0', 'recipeId': 'pie', 'sortOrder': 0, 'name': 'Apples'},
            ],
            'steps': <Object>[],
          },
        ],
      };

      await server.run(syncOk);
      final notesSvc = MyNotesService(syncDb.recipeDao);
      await notesSvc.save('pie', 'Do not leak this to family');

      // Member edits the recipe title and marks it dirty (as the recipe editor does).
      await syncDb.recipeDao.updateRecipeFields('pie', const RecipesCompanion(title: Value('Tart Apple Pie')));
      await CollabService.instance.markRecipeDirty('pie');

      await server.run(syncOk);

      expect(server.cookbookPushes, isNotEmpty);
      final pushedRecipes = (server.cookbookPushes.last['recipes'] as List).cast<Map<String, dynamic>>();
      final pushedPie = pushedRecipes.singleWhere((r) => r['id'] == 'pie');
      expect(pushedPie['title'], 'Tart Apple Pie');
      final pushedExtras = RecipeExtras.parse(pushedPie['extrasJson'] as String?);
      expect(pushedExtras.videoUrl, 'https://example.com/v1');
      expect(pushedExtras.myNotes, isNull);
      expect(jsonEncode(pushedPie), isNot(contains('Do not leak this to family')));
      // Local myNotes stayed intact on this device.
      expect(RecipeExtras.parse((await syncDb.recipeDao.getRecipeById('pie'))!.extrasJson).myNotes,
          'Do not leak this to family');
    });

    test('own non-shared cookbook still syncs myNotes across devices', () async {
      await syncDb.into(syncDb.cookbooks).insert(CookbooksCompanion.insert(id: 'own_cb', name: 'Private'));
      await syncDb.into(syncDb.recipes).insert(RecipesCompanion.insert(
            id: 'soup',
            cookbookId: 'own_cb',
            title: 'Soup',
            updatedAt: Value(DateTime(2026, 1, 1)),
          ));
      await server.run(syncOk);
      server.pushes.clear();

      // Edit myNotes on own cookbook -> pushed to server.
      await MyNotesService(syncDb.recipeDao).save('soup', 'Use homemade stock');
      await server.run(syncOk);
      final pushedSoup = rowsOf(server.pushes.last, 'recipes')['soup']!;
      expect(RecipeExtras.parse(pushedSoup['extrasJson'] as String?).myNotes, 'Use homemade stock');

      // Age local updatedAt past the 3s push overlap (simulating a later sync
      // where another device of the same user edited myNotes on the tablet).
      await (syncDb.update(syncDb.recipes)..where((r) => r.id.equals('soup')))
          .write(RecipesCompanion(updatedAt: Value(DateTime.now().subtract(const Duration(minutes: 5)))));

      // Pull an update from another device of the same user -> updates myNotes locally.
      server.pushAnswer = (_) => {
            'recipes': [
              {
                'id': 'soup',
                'cookbookId': 'own_cb',
                'title': 'Soup',
                'createdAt': '2026-01-01T00:00:00.000Z',
                'updatedAt': DateTime.now().add(const Duration(minutes: 5)).toUtc().toIso8601String(),
                'extrasJson': '{"myNotes":"Edited on tablet"}',
              },
            ],
          };
      await server.run(syncOk);
      expect(RecipeExtras.parse((await syncDb.recipeDao.getRecipeById('soup'))!.extrasJson).myNotes,
          'Edited on tablet');
    });
  });

  test('myNotesProvider increments myNotesRevisionProvider on save', () async {
    await addRecipe('r1');
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    expect(container.read(myNotesRevisionProvider), 0);
    await container.read(myNotesProvider).save('r1', 'Tasty');
    expect(container.read(myNotesRevisionProvider), 1);
    await container.read(myNotesProvider).save('r1', '');
    expect(container.read(myNotesRevisionProvider), 2);
  });
}
