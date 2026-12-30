// Going back to a safety copy with Cloud Sync on. The server below keeps
// the newest version of each row, as the real one does, so what it holds
// after the next sync is what the other devices get.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/safety_copies.dart';
import 'package:recipespellbook/models/user_doc_items.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/library_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/services/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_restore_support.dart';
import 'sync_test_server.dart';

/// Last write wins by row, deletions included.
class _Cloud {
  _Cloud(SyncTestServer server) {
    server.pushAnswer = _answer;
  }
  final rows = <(String, String), Map<String, dynamic>>{};
  final deleted = <(String, String), DateTime>{};

  static DateTime _at(Object? date) => DateTime.parse('$date');
  bool _newer(DateTime a, DateTime b) => a.difference(b) >= const Duration(seconds: 2);

  Map<String, dynamic> _answer(Map<String, dynamic> push) {
    final stale = <String, List<String>>{};
    for (final MapEntry(key: entity, value: sent) in push.entries) {
      if (sent is! List || entity == 'deletions' || entity == 'userDocs') continue;
      for (final row in sent.cast<Map<String, dynamic>>()) {
        final key = (entity, row['id'] as String);
        final at = _at(row['updatedAt'] ?? row['createdAt']);
        final gone = deleted[key], here = rows[key];
        if (gone != null && !_newer(at, gone)) continue;
        if (here != null && !_newer(at, _at(here['updatedAt'] ?? here['createdAt']))) {
          if (_newer(_at(here['updatedAt'] ?? here['createdAt']), at)) (stale[entity] ??= []).add(row['id'] as String);
          continue;
        }
        deleted.remove(key);
        rows[key] = row;
      }
    }
    for (final d in (push['deletions'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      delete(d['entity'] as String, d['id'] as String, _at(d['deletedAt']));
    }
    return {
      for (final entity in {for (final key in rows.keys) key.$1})
        entity: [for (final e in rows.entries) if (e.key.$1 == entity) e.value],
      'deletions': [
        for (final e in deleted.entries)
          {'entity': e.key.$1, 'id': e.key.$2, 'deletedAt': e.value.toUtc().toIso8601String()},
      ],
      'stale': stale,
    };
  }

  void delete(String entity, String id, DateTime at) {
    final here = rows[(entity, id)];
    if (here != null && _newer(_at(here['updatedAt'] ?? here['createdAt']), at)) return;
    rows.remove((entity, id));
    deleted[(entity, id)] = at;
  }

  Map<String, dynamic>? recipe(String id) => rows[('recipes', id)];

  /// Another device changes a recipe.
  void edit(String id, String title, DateTime at) =>
      rows[('recipes', id)] = {...recipe(id)!, 'title': title, 'updatedAt': at.toUtc().toIso8601String()};
}

void main() {
  final phones = Phones.install();
  late ProviderContainer container;
  late SyncTestServer server;
  late _Cloud cloud;

  AppDatabase db() => container.read(databaseProvider);

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    phones('phone').use();
    SharedPreferences.setMockInitialValues({});
    server = SyncTestServer();
    cloud = _Cloud(server);
    container = ProviderContainer();
    AuthService.instance.debugSetSession(const AuthUser(id: 'user1', email: 'cook@example.com', tier: 'premium'), 'token');
    SyncService.instance.setDatabase(db());
    CollabService.instance.resetForTesting();
    await CollabService.instance.load();
    CollabService.instance.setDatabase(db());
  });
  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await SyncService.instance.idle();
    SyncService.instance.reset();
    AuthService.instance.debugSetSession(null, null);
    await db().close();
    container.dispose();
  });

  final monday = DateTime.now().subtract(const Duration(days: 5));
  Future<void> add(String id, {DateTime? at}) => db().into(db().recipes).insert(RecipesCompanion.insert(
      id: id, cookbookId: 'starter', title: '$id then', createdAt: Value(at ?? monday), updatedAt: Value(at ?? monday)));
  Future<void> change(String id, {DateTime? at}) => (db().update(db().recipes)..where((r) => r.id.equals(id)))
      .write(RecipesCompanion(title: Value('$id later'), updatedAt: Value(at ?? DateTime.now())));
  Future<String?> title(String id) async => (await db().recipeDao.getRecipeById(id))?.title;
  Future<void> sync() => server.run(syncOk);
  Future<void> goBack() async {
    final copy = (await SafetyCopies.list()).lastWhere((c) => c.reason == SafetyReason.restore);
    expect(await container.read(libraryProvider).goBackTo(copy), WentBack.yes);
  }

  /// A synced library, a copy of it, then changes that are synced too.
  Future<void> live() async {
    for (final id in ['changed', 'deleted', 'steps', 'same']) {
      await add(id);
    }
    await db().into(db().steps).insert(StepsCompanion.insert(id: 's1', recipeId: 'steps', sortOrder: 0, instruction: 'Stir'));
    await db().into(db().mealPlans).insert(
        MealPlansCompanion.insert(id: 'mp', date: DateTime(2026, 12, 24), createdAt: Value(monday), updatedAt: Value(monday)));
    await db().tagsDao.insertTag(TagsCompanion.insert(id: 'tag_1', name: 'Then'));
    await db().userDocsDao.putItem(UserDocKeys.menus, 'menu', {'name': 'Then'});
    await sync();
    expect(await SafetyCopies.make(db(), SafetyReason.restore), isTrue);
    await change('changed');
    await db().recipeDao.permanentlyDeleteRecipe('deleted');
    await (db().update(db().steps)..where((s) => s.id.equals('s1'))).write(const StepsCompanion(instruction: Value('Burn')));
    await (db().update(db().recipes)..where((r) => r.id.equals('steps'))).write(RecipesCompanion(updatedAt: Value(DateTime.now())));
    await db().mealPlanDao.deleteMealPlan('mp');
    final tag = (await db().tagsDao.getAllTags()).firstWhere((t) => t.id == 'tag_1');
    await db().tagsDao.updateTag(tag.copyWith(name: 'Later'));
    await db().userDocsDao.removeItem(UserDocKeys.menus, 'menu');
    await add('added', at: DateTime.now());
  }

  test('what was changed or deleted since stays as it was, also after a sync', () async {
    await live();
    await sync();
    expect(cloud.recipe('changed')!['title'], 'changed later');
    expect(cloud.recipe('deleted'), isNull);
    await goBack();
    expect(await title('changed'), 'changed then');
    await sync();
    await sync();

    expect(await title('changed'), 'changed then');
    expect(await title('deleted'), 'deleted then');
    expect((await db().select(db().steps).get()).map((s) => s.instruction), contains('Stir'));
    expect(await db().select(db().mealPlans).get(), hasLength(1));
    expect((await db().tagsDao.getAllTags()).map((t) => t.name), contains('Then'));
    expect(await db().userDocsDao.getItems(UserDocKeys.menus), hasLength(1));
    expect(await title('added'), 'added then', reason: 'nothing is deleted from the cloud');
    // The other devices get it too.
    expect(cloud.recipe('changed')!['title'], 'changed then');
    expect(cloud.recipe('deleted'), isNotNull);
    expect(cloud.rows[('mealPlans', 'mp')], isNotNull);
    expect(cloud.rows[('tags', 'tag_1')]!['name'], 'Then');
    expect((((cloud.recipe('steps')!['steps'] as List).single as Map))['instruction'], 'Stir');
    expect(cloud.recipe('same')!['updatedAt'], startsWith(monday.toUtc().toIso8601String().substring(0, 19)));
  });

  test('changes that were never sent hold as well', () async {
    await live();
    await goBack();
    await sync();
    expect(await title('changed'), 'changed then');
    expect(await title('deleted'), 'deleted then');
    expect(cloud.recipe('deleted'), isNotNull);
    expect((await db().tagsDao.getAllTags()).map((t) => t.name), contains('Then'));
  });

  test('what another device changed, and this one did not have yet, is not lost', () async {
    await add('soup');
    await add('stew');
    await add('pie');
    await sync();
    await SafetyCopies.make(db(), SafetyReason.restore);
    await change('soup', at: DateTime.now().subtract(const Duration(hours: 2)));
    await change('stew', at: DateTime.now().subtract(const Duration(hours: 2)));
    await db().recipeDao.permanentlyDeleteRecipe('pie');
    await sync();
    final meanwhile = DateTime.now().add(const Duration(minutes: 1));
    cloud.edit('soup', 'soup from the tablet', meanwhile);
    await goBack();
    await sync();
    expect(await title('soup'), 'soup from the tablet');
    expect(cloud.recipe('soup')!['title'], 'soup from the tablet');
    expect(await title('stew'), 'stew then');
    expect(await title('pie'), 'pie then');
  });

  test('a deletion from before the copy is still sent, and the cookbook of another person is left alone', () async {
    await add('gone');
    await db().into(db().cookbooks).insert(
        CookbooksCompanion.insert(id: 'theirs', name: 'Theirs', sharedOwnerId: const Value('anna')));
    await db().into(db().recipes).insert(RecipesCompanion.insert(
        id: 'hers', cookbookId: 'theirs', title: 'Then', createdAt: Value(monday), updatedAt: Value(monday)));
    await sync();
    await db().recipeDao.permanentlyDeleteRecipe('gone');
    await SafetyCopies.make(db(), SafetyReason.restore);
    await (db().update(db().recipes)..where((r) => r.id.equals('hers')))
        .write(RecipesCompanion(title: const Value('Later'), updatedAt: Value(DateTime.now())));
    await goBack();
    final hers = await db().recipeDao.getRecipeById('hers');
    expect(hers!.updatedAt.difference(monday).inSeconds.abs(), lessThan(2));
    await sync();
    expect(cloud.recipe('gone'), isNull);
    expect(await title('gone'), isNull);
  });

  test('a sync that is running does not leave a mark behind', () async {
    await live();
    await sync();
    server.other = (request) async {
      if (request.url.path == '/v1/sync/push') await Future<void>.delayed(const Duration(seconds: 2));
      return null;
    };
    final running = server.run(() => SyncService.instance.sync());
    await goBack();
    await running;
    expect(await SyncService.instance.getLastSyncAt(), isNull);
  });

  test('a photo that went up since does not go up again', () async {
    await add('soup');
    await (db().update(db().recipes)..where((r) => r.id.equals('soup')))
        .write(const RecipesCompanion(imagePath: Value('/photos/soup.jpg')));
    await SafetyCopies.make(db(), SafetyReason.restore);
    await (db().update(db().recipes)..where((r) => r.id.equals('soup')))
        .write(const RecipesCompanion(imageServerPath: Value('recipes/soup.jpg')));
    await goBack();
    final soup = await db().recipeDao.getRecipeById('soup');
    expect(soup!.imageServerPath, 'recipes/soup.jpg');
    expect(soup.updatedAt.difference(monday).inSeconds.abs(), lessThan(2), reason: 'nothing the user changed');
  });
}
