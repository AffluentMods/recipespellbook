// A cookbook in the trash can hold a recipe that is not in it: another device
// edited it meanwhile. Emptying the trash, by hand or after 30 days, used to
// delete that recipe with the cookbook. Now the cookbook comes out of the
// trash with it instead, on every device.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show MaterialApp, SizedBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/sync_journal.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/l10n/app_localizations_en.dart';
import 'package:recipespellbook/providers/auth_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/recipe_taxonomy_provider.dart';
import 'package:recipespellbook/providers/subscription_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/services/revenuecat_service.dart';
import 'package:recipespellbook/services/sync_service.dart';
import 'package:recipespellbook/ui/screens/settings/trash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sync_test_server.dart';

/// Decides like the backend's routes/sync.ts: the later edit wins, deletions
/// included; a cookbook deleted for good stays while something in it was
/// edited later; and a device only gets what changed since its last sync,
/// without what it has just sent itself.
class _Cloud {
  _Cloud(SyncTestServer server) {
    server.pushAnswer = _answer;
  }
  final rows = <(String, String), ({Map<String, dynamic> row, DateTime changed})>{};
  final deleted = <(String, String), ({DateTime at, DateTime recorded})>{};
  var _last = DateTime(2000);

  static DateTime _at(Object? date) => DateTime.parse('$date');
  static DateTime _edited(Map<String, dynamic> row) => _at(row['updatedAt'] ?? row['createdAt']);

  /// No two pushes at the same moment.
  DateTime _now() {
    final now = DateTime.now();
    return _last = now.isAfter(_last) ? now : _last.add(const Duration(milliseconds: 1));
  }

  Map<String, dynamic> _answer(Map<String, dynamic> push) {
    final now = _now();
    final since = push['lastSyncAt'] == null ? DateTime(2000) : _at(push['lastSyncAt']);
    final accepted = <(String, String)>{};
    final stale = <String, Set<String>>{};
    final elsewhere = <Map<String, dynamic>>[];
    final deletions = (push['deletions'] as List? ?? const []).cast<Map<String, dynamic>>();

    void delete(Map<String, dynamic> d) {
      final key = (d['entity'] as String, d['id'] as String);
      final at = _at(d['deletedAt']);
      final here = rows[key]?.row;
      if (here != null && _edited(here).isAfter(at)) {
        (stale[key.$1] ??= {}).add(key.$2);
        return;
      }
      if (key.$1 == 'cookbooks') {
        final inside = [
          for (final e in rows.entries)
            if (e.key.$1 == 'recipes' && e.value.row['cookbookId'] == key.$2) e.value.row,
        ];
        if (inside.any((r) => r['deletedAt'] == null && _edited(r).isAfter(at))) {
          (stale['cookbooks'] ??= {}).add(key.$2);
          (stale['recipes'] ??= {}).addAll([for (final r in inside) r['id'] as String]);
          return;
        }
        for (final r in inside) {
          rows.remove(('recipes', r['id'] as String));
        }
      }
      rows.remove(key);
      deleted[key] = (at: at, recorded: now);
    }

    deletions.where((d) => d['entity'] != 'cookbooks').forEach(delete);
    for (final MapEntry(key: entity, value: sent) in push.entries) {
      if (sent is! List || entity == 'deletions' || entity == 'userDocs') continue;
      for (final row in sent.cast<Map<String, dynamic>>()) {
        final key = (entity, row['id'] as String);
        final at = _edited(row), gone = deleted[key], here = rows[key]?.row;
        if (gone != null && !at.isAfter(gone.at)) {
          elsewhere.add({'entity': key.$1, 'id': key.$2});
        } else if (here != null && _edited(here).isAfter(at)) {
          (stale[entity] ??= {}).add(key.$2);
        } else {
          deleted.remove(key);
          rows[key] = (row: row, changed: now);
          accepted.add(key);
        }
      }
    }
    deletions.where((d) => d['entity'] == 'cookbooks').forEach(delete);

    final answer = <String, List<Map<String, dynamic>>>{};
    for (final MapEntry(:key, :value) in rows.entries) {
      final news = value.changed.isAfter(since) && !accepted.contains(key);
      if (news || (stale[key.$1]?.contains(key.$2) ?? false)) (answer[key.$1] ??= []).add(value.row);
    }
    return {
      'serverTime': now.toUtc().toIso8601String(),
      'cursor': now.toUtc().toIso8601String(),
      ...answer,
      'deletions': [
        for (final MapEntry(:key, :value) in deleted.entries)
          if (value.recorded.isAfter(since))
            {'entity': key.$1, 'id': key.$2, 'deletedAt': value.at.toUtc().toIso8601String()},
      ],
      'stale': {for (final e in stale.entries) e.key: e.value.toList()},
      'deletedElsewhere': elsewhere,
    };
  }

  Map<String, dynamic>? recipe(String id) => rows[('recipes', id)]?.row;
  Map<String, dynamic>? cookbook(String id) => rows[('cookbooks', id)]?.row;
}

/// One device of the account: its own database and preferences.
class _Device {
  _Device(this.name);
  final String name;
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  Map<String, Object> prefs = {};
}

/// What the trash of a library looks like: 'live', 'trash' or 'gone'.
Future<String> _stateOf(AppDatabase db, String table, String id) async {
  final rows = await db.customSelect('SELECT deleted_at FROM $table WHERE id = ?', variables: [Variable(id)]).get();
  if (rows.isEmpty) return 'gone';
  return rows.single.readNullable<int>('deleted_at') == null ? 'live' : 'trash';
}

DateTime _daysAgo(int days) => DateTime.now().subtract(Duration(days: days));

Future<void> _addCookbook(AppDatabase db, String id, {required DateTime at}) async {
  await db.into(db.cookbooks).insert(
      CookbooksCompanion.insert(id: id, name: 'Book $id', createdAt: Value(at), updatedAt: Value(at)));
  await db.into(db.customCategories).insert(
      CustomCategoriesCompanion.insert(id: 'cat_$id', cookbookId: id, name: 'Breads', createdAt: Value(at)));
  await db.into(db.customCourses).insert(
      CustomCoursesCompanion.insert(id: 'course_$id', cookbookId: id, name: 'Morning', createdAt: Value(at)));
}

Future<void> _addRecipe(AppDatabase db, String id, String cookbookId, {required DateTime at, DateTime? deletedAt}) async {
  await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: id, cookbookId: cookbookId, title: 'Recipe $id',
      createdAt: Value(at), updatedAt: Value(deletedAt ?? at), deletedAt: Value(deletedAt)));
  await db.into(db.ingredients).insert(
      IngredientsCompanion.insert(id: '${id}_i', recipeId: id, sortOrder: 0, name: 'Salt'));
}

const _user = AuthUser(id: 'user1', email: 'cook@example.com', tier: 'premium');

class _SignedIn extends AuthNotifier {
  _SignedIn(super.ref) {
    state = const AuthState(user: _user, jwt: 'token');
  }
}

class _Premium extends SubscriptionNotifier {
  _Premium() {
    state = const SubscriptionStatus(tier: SubscriptionTier.premium);
  }
}

/// The two ways the trash is emptied.
final _emptying = <String, Future<void> Function(AppDatabase db)>{
  'after 30 days': (db) => db.recipeDao.cleanupOldDeletedRecipes(),
  'by hand': (db) => db.recipeDao.emptyTrash(),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('emptying the trash', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
    tearDown(() => db.close());

    /// "baking" went to the trash 35 days ago with bread in it, and holds pie,
    /// which another device edited. "old" went with all it had.
    Future<void> trashed({int days = 35}) async {
      for (final id in ['baking', 'old']) {
        await _addCookbook(db, id, at: _daysAgo(60));
      }
      await _addRecipe(db, 'bread', 'baking', at: _daysAgo(60));
      await _addRecipe(db, 'stew', 'old', at: _daysAgo(60));
      await db.cookbookDao.trashCookbook('baking', at: _daysAgo(days));
      await db.cookbookDao.trashCookbook('old', at: _daysAgo(days));
      await _addRecipe(db, 'pie', 'baking', at: _daysAgo(days - 1));
    }

    for (final MapEntry(key: how, value: empty) in _emptying.entries) {
      test('$how keeps a recipe that is not in it, and its cookbook comes out of the trash', () async {
        await trashed();
        final before = (await db.recipeDao.getRecipeById('pie'))!;
        final started = DateTime.now().subtract(const Duration(seconds: 1));

        await empty(db);

        expect(await db.recipeDao.getRecipeById('pie'), before, reason: 'as it was');
        expect(await db.select(db.ingredients).get(), hasLength(1));
        final baking = (await db.cookbookDao.getCookbookById('baking'))!;
        expect(baking.updatedAt!.isAfter(started), isTrue, reason: 'the other devices must hear of it');
        expect(await db.cookbookDao.watchDeletedCookbooks().first, isEmpty);
        // With its own categories and courses, and nothing but the live recipe.
        expect(await db.customTaxonomyDao.getCustomCategories('baking'), hasLength(1));
        expect(await db.customTaxonomyDao.getCustomCourses('baking'), hasLength(1));
        expect(await _stateOf(db, 'recipes', 'bread'), 'gone');
        // The one without a live recipe is gone with all it had, as before.
        expect(await _stateOf(db, 'cookbooks', 'old'), 'gone');
        expect(await db.customTaxonomyDao.getCustomCategories('old'), isEmpty);
        expect({for (final d in await SyncJournal.pendingDeletions(db)) '${d.entity}/${d.id}'},
            {'recipes/bread', 'recipes/stew', 'cookbooks/old', 'customCategories/cat_old', 'customCourses/course_old'});

        await empty(db);
        expect(await db.cookbookDao.getCookbookById('baking'), baking, reason: 'nothing left to do');
      });
    }

    group('only what the user has seen there', () {
      /// "baking" and "old" as above, each with a recipe that arrived since,
      /// and a cookbook and a recipe elsewhere that did.
      const seen = (cookbooks: {'baking', 'old'}, recipes: {'bread', 'stew'});
      Future<void> arrived() async {
        await trashed();
        await _addRecipe(db, 'cake', 'baking', at: _daysAgo(60), deletedAt: _daysAgo(1));
        await _addRecipe(db, 'soup', 'old', at: _daysAgo(60), deletedAt: _daysAgo(1));
        await _addCookbook(db, 'new', at: _daysAgo(60));
        await _addRecipe(db, 'tart', 'new', at: _daysAgo(60));
        await db.cookbookDao.trashCookbook('new', at: _daysAgo(1));
        await _addCookbook(db, 'open', at: _daysAgo(60));
        await _addRecipe(db, 'jam', 'open', at: _daysAgo(60), deletedAt: _daysAgo(1));
      }

      test('is deleted; what arrived since stays in the trash', () async {
        await arrived();
        expect(await db.recipeDao.emptyTrash(only: seen), isFalse, reason: 'something is left');
        expect(await _stateOf(db, 'cookbooks', 'new'), 'trash');
        for (final id in ['tart', 'jam']) {
          expect(await _stateOf(db, 'recipes', id), 'trash', reason: id);
        }
        // A cookbook that was seen stays for the soup, which was not.
        expect(await _stateOf(db, 'cookbooks', 'old'), 'trash');
        expect(await db.customTaxonomyDao.getCustomCategories('old'), hasLength(1));
        expect(await _stateOf(db, 'recipes', 'soup'), 'trash');
        expect(await _stateOf(db, 'recipes', 'stew'), 'gone');
        // Saved by the pie, with what arrived in it still in the trash.
        expect(await _stateOf(db, 'cookbooks', 'baking'), 'live');
        expect(await _stateOf(db, 'recipes', 'pie'), 'live');
        expect(await _stateOf(db, 'recipes', 'bread'), 'gone');
        expect(await _stateOf(db, 'recipes', 'cake'), 'trash');
        expect({for (final d in await SyncJournal.pendingDeletions(db)) if (d.entity == 'recipes' || d.entity == 'cookbooks') d.id},
            {'stew', 'bread'});

        // Seen now, all of it goes.
        expect(await db.recipeDao.emptyTrash(
            only: (cookbooks: {'old', 'new'}, recipes: {'soup', 'tart', 'jam', 'cake'})), isTrue);
        expect(await _stateOf(db, 'cookbooks', 'old'), 'gone');
        expect(await _stateOf(db, 'recipes', 'soup'), 'gone');
      });

      test('a cookbook that stays for a recipe nobody saw brings it back when it is restored', () async {
        await trashed();
        // Thrown away with the cookbook, and one before that.
        await _addRecipe(db, 'soup', 'old', at: _daysAgo(60),
            deletedAt: (await db.cookbookDao.watchDeletedCookbooks().first).singleWhere((c) => c.id == 'old').deletedAt);
        await _addRecipe(db, 'broth', 'old', at: _daysAgo(60), deletedAt: _daysAgo(50));
        expect(await db.recipeDao.emptyTrash(only: seen), isFalse);
        final old = (await db.cookbookDao.watchDeletedCookbooks().first).single;
        expect(old.id, 'old');
        expect(await db.cookbookDao.countTrashedWith(old), 1);

        await db.cookbookDao.restoreCookbook('old');
        expect(await _stateOf(db, 'cookbooks', 'old'), 'live');
        expect(await _stateOf(db, 'recipes', 'soup'), 'live');
        expect(await _stateOf(db, 'recipes', 'broth'), 'trash');
        expect(await _stateOf(db, 'recipes', 'stew'), 'gone');
        expect(await db.customTaxonomyDao.getCustomCategories('old'), hasLength(1));
      });

      test('a recipe that was seen goes, also when its cookbook arrived since; a restored one stays', () async {
        await arrived();
        await db.recipeDao.restoreRecipe('jam');
        expect(await db.recipeDao.emptyTrash(only: (cookbooks: {}, recipes: {'tart', 'jam'})), isFalse);
        expect(await _stateOf(db, 'recipes', 'tart'), 'gone');
        expect(await _stateOf(db, 'recipes', 'jam'), 'live');
        expect(await _stateOf(db, 'cookbooks', 'new'), 'trash');
        expect(await _stateOf(db, 'recipes', 'stew'), 'trash');
      });

      test('says so when nothing is left', () async {
        await trashed();
        expect(await db.recipeDao.emptyTrash(only: seen), isTrue);
        expect(await db.recipeDao.emptyTrash(), isTrue);
      });
    });

    test('after 30 days leaves what was thrown away later in the trash, also from such a cookbook', () async {
      await trashed();
      await _addRecipe(db, 'cake', 'baking', at: _daysAgo(60), deletedAt: _daysAgo(10));
      await db.recipeDao.cleanupOldDeletedRecipes();
      expect(await _stateOf(db, 'cookbooks', 'baking'), 'live');
      expect(await _stateOf(db, 'recipes', 'cake'), 'trash');
      expect(await _stateOf(db, 'recipes', 'bread'), 'gone');
    });

    test('before the 30 days are over nothing comes out of the trash', () async {
      await trashed(days: 20);
      await db.recipeDao.cleanupOldDeletedRecipes();
      for (final id in ['baking', 'old']) {
        expect(await _stateOf(db, 'cookbooks', id), 'trash');
      }
      expect(await _stateOf(db, 'recipes', 'bread'), 'trash');
      expect(await _stateOf(db, 'recipes', 'pie'), 'live');
    });

    test('deleting that one cookbook for good takes everything in it, as the dialog says', () async {
      await trashed();
      await db.cookbookDao.permanentlyDeleteCookbook('baking');
      expect(await _stateOf(db, 'cookbooks', 'baking'), 'gone');
      expect(await _stateOf(db, 'recipes', 'bread'), 'gone');
      expect(await _stateOf(db, 'recipes', 'pie'), 'gone');
      expect(await db.customTaxonomyDao.getCustomCategories('baking'), isEmpty);
      expect(await _stateOf(db, 'cookbooks', 'old'), 'trash');
    });
  });

  test('lists over all cookbooks offer the categories and courses of a cookbook in the trash '
      'only while a recipe in it is not there', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
    addTearDown(container.dispose);
    addTearDown(container.listen(allCustomTaxonomyProvider, (_, _) {}).close);
    // It has to notice by itself.
    Future<Set<String>> offered() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final (courses, categories) = container.read(allCustomTaxonomyProvider).requireValue;
      return {for (final c in courses) c.id, for (final c in categories) c.id};
    }

    for (final id in ['baking', 'other']) {
      await _addCookbook(db, id, at: _daysAgo(60));
    }
    await _addRecipe(db, 'pie', 'baking', at: _daysAgo(60));
    const baking = {'cat_baking', 'course_baking'}, other = {'cat_other', 'course_other'};
    expect(await offered(), {...baking, ...other});

    await db.cookbookDao.deleteCookbook('baking');
    expect(await offered(), other, reason: 'in the trash with all it has');
    await db.customStatement("UPDATE recipes SET deleted_at = NULL WHERE id = 'pie'");
    db.markTablesUpdated([db.recipes]);
    expect(await offered(), {...baking, ...other}, reason: 'the pie still shows');
    await db.recipeDao.softDeleteRecipe('pie');
    expect(await offered(), other);
    await db.cookbookDao.restoreCookbook('baking');
    expect(await offered(), {...baking, ...other}, reason: 'restored');
    await db.cookbookDao.deleteCookbook('other');
    expect(await offered(), baking, reason: 'one without any recipe');
  });

  group('with two devices', () {
    late SyncTestServer server;
    late _Cloud cloud;
    late _Device phone, tablet;
    _Device? current;

    Future<void> use(_Device d) async {
      if (current != null) {
        await SyncService.instance.idle();
        final p = await SharedPreferences.getInstance();
        current!.prefs = {for (final k in p.getKeys()) k: p.get(k)!};
      }
      SharedPreferences.setMockInitialValues(d.prefs);
      SyncService.instance.reset();
      SyncService.instance.setDatabase(d.db);
      CollabService.instance.resetForTesting();
      await CollabService.instance.load();
      CollabService.instance.setDatabase(d.db);
      current = d;
    }

    /// [all]: rows with a date in the past are not news to an ordinary sync.
    Future<void> sync(_Device d, {bool all = false}) async {
      await use(d);
      if (all) await SyncService.instance.pushEverythingNextSync();
      await server.run(syncOk);
    }

    setUp(() async {
      server = SyncTestServer();
      cloud = _Cloud(server);
      current = null;
      phone = _Device('phone');
      tablet = _Device('tablet');
      SharedPreferences.setMockInitialValues({});
      AuthService.instance.debugSetSession(_user, 'token');
      // Both have the library before anything is thrown away.
      await _addCookbook(phone.db, 'baking', at: _daysAgo(60));
      await _addRecipe(phone.db, 'bread', 'baking', at: _daysAgo(60));
      await _addRecipe(phone.db, 'pie', 'baking', at: _daysAgo(60));
      await sync(phone);
      await sync(tablet);
      expect(await _stateOf(tablet.db, 'recipes', 'pie'), 'live');
    });
    tearDown(() async {
      await SyncService.instance.idle();
      SyncService.instance.reset();
      AuthService.instance.debugSetSession(null, null);
      await phone.db.close();
      await tablet.db.close();
    });

    Future<void> edit(_Device d, String recipe, String title, DateTime at) =>
        (d.db.update(d.db.recipes)..where((r) => r.id.equals(recipe)))
            .write(RecipesCompanion(title: Value(title), updatedAt: Value(at)));

    /// Time goes by on every device and in the cloud.
    Future<void> pass({required int days}) async {
      for (final d in [phone, tablet]) {
        for (final table in ['cookbooks', 'recipes']) {
          for (final column in ['created_at', 'updated_at', 'deleted_at']) {
            await d.db.customStatement('UPDATE $table SET $column = $column - ?', [days * 24 * 3600]);
          }
        }
      }
      for (final MapEntry(:key, :value) in cloud.rows.entries.toList()) {
        if (key.$1 != 'cookbooks' && key.$1 != 'recipes') continue;
        cloud.rows[key] = (
          changed: value.changed,
          row: {
            ...value.row,
            for (final field in ['createdAt', 'updatedAt', 'deletedAt'])
              if (value.row[field] case final String at)
                field: DateTime.parse(at).subtract(Duration(days: days)).toIso8601String(),
          },
        );
      }
    }

    /// What each device and the cloud have of it.
    Future<Map<String, String>> everywhere(String table, String id) async {
      final there = cloud.rows[(table, id)]?.row;
      return {
        for (final d in [phone, tablet]) d.name: await _stateOf(d.db, table, id),
        'cloud': there == null ? 'gone' : there['deletedAt'] == null ? 'live' : 'trash',
      };
    }

    Map<String, String> all(String state) => {'phone': state, 'tablet': state, 'cloud': state};

    /// The phone throws the cookbook away; the tablet, which has not heard of
    /// it, edits a recipe in it the day after.
    Future<void> editedMeanwhile() async {
      await phone.db.cookbookDao.trashCookbook('baking', at: _daysAgo(20));
      await sync(phone, all: true);
      await edit(tablet, 'pie', 'Pie of the tablet', _daysAgo(19));
      await sync(tablet, all: true);
      await sync(phone);
    }

    test('the edited recipe is out of the trash on both, also the one that edited it', () async {
      await editedMeanwhile();
      expect(await everywhere('cookbooks', 'baking'), all('trash'));
      expect(await everywhere('recipes', 'bread'), all('trash'));
      expect(await everywhere('recipes', 'pie'), all('live'));
    });

    test('with nothing edited elsewhere it arrives with all its recipes in the trash, and is restored whole', () async {
      await phone.db.cookbookDao.trashCookbook('baking', at: _daysAgo(1));
      await sync(phone, all: true);
      await sync(tablet);
      final trashed = (await tablet.db.cookbookDao.watchDeletedCookbooks().first).single;
      expect(trashed.id, 'baking');
      expect(await tablet.db.cookbookDao.countTrashedWith(trashed), 2);
      for (final id in ['bread', 'pie']) {
        expect(await everywhere('recipes', id), all('trash'));
      }

      await use(tablet);
      await tablet.db.cookbookDao.restoreCookbook('baking');
      await sync(tablet);
      await sync(phone);
      expect(await everywhere('cookbooks', 'baking'), all('live'));
      for (final id in ['bread', 'pie']) {
        expect(await everywhere('recipes', id), all('live'));
      }
      expect(await tablet.db.customTaxonomyDao.getCustomCategories('baking'), hasLength(1));
    });

    for (final MapEntry(key: how, value: empty) in _emptying.entries) {
      for (final first in const ['phone', 'tablet']) {
        test('emptied $how, on the $first first: the recipe stays, and so does it', () async {
          await editedMeanwhile();
          if (how == 'after 30 days') await pass(days: 15);
          final (one, other) = first == 'phone' ? (phone, tablet) : (tablet, phone);

          await use(one);
          await empty(one.db);
          await sync(one);
          await sync(other);
          await use(other);
          await empty(other.db);

          // However often they sync after that.
          for (var round = 0; round < 3; round++) {
            for (final d in [other, one]) {
              await sync(d, all: round == 1);
              await empty(d.db);
            }
            final reason = 'round $round';
            expect(await everywhere('cookbooks', 'baking'), all('live'), reason: reason);
            expect(await everywhere('recipes', 'pie'), all('live'), reason: reason);
            expect(await everywhere('recipes', 'bread'), all('gone'), reason: reason);
          }
          for (final d in [phone, tablet]) {
            expect((await d.db.recipeDao.getRecipeById('pie'))!.title, 'Pie of the tablet');
            expect(await d.db.select(d.db.ingredients).get(), hasLength(1));
            expect(await d.db.customTaxonomyDao.getCustomCategories('baking'), hasLength(1));
          }
          // They agree: nothing changes in the cloud any more.
          final sent = server.pushes.length;
          final changed = {for (final e in cloud.rows.entries) e.key: e.value.row['updatedAt']};
          await sync(one, all: true);
          await sync(other, all: true);
          expect({for (final e in cloud.rows.entries) e.key: e.value.row['updatedAt']}, changed);
          expect([for (final push in server.pushes.skip(sent)) ...push['deletions'] as List], isEmpty);
        });
      }

      test('emptied $how on both before either syncs: the recipe stays', () async {
        await editedMeanwhile();
        if (how == 'after 30 days') await pass(days: 15);
        for (final d in [phone, tablet]) {
          await use(d);
          await empty(d.db);
        }
        for (var round = 0; round < 3; round++) {
          await sync(phone);
          await sync(tablet);
        }
        expect(await everywhere('cookbooks', 'baking'), all('live'));
        expect(await everywhere('recipes', 'pie'), all('live'));
        expect(await everywhere('recipes', 'bread'), all('gone'));
      });
    }

    testWidgets('emptied on the page before this phone heard of the edit: the recipe stays', (tester) async {
      final en = AppLocalizationsEn();
      // The database answers in real time, the page moves in the test's own.
      Future<void> until(bool Function() done) async {
        for (var i = 0; i < 300 && !done(); i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
          await tester.pump(const Duration(milliseconds: 20));
        }
        expect(done(), isTrue, reason: 'timed out');
      }

      bool shows(String text) => find.text(text).evaluate().isNotEmpty;

      // What the page has used goes on in the test's time, not in real time.
      Future<void> through(Future<void> Function() body) async {
        var done = false;
        final ended = body().whenComplete(() => done = true);
        await until(() => done);
        await ended;
      }

      await tester.runAsync(() async {
        await phone.db.cookbookDao.trashCookbook('baking', at: _daysAgo(20));
        await sync(phone, all: true);
        await edit(tablet, 'pie', 'Pie of the tablet', _daysAgo(19));
        await sync(tablet, all: true);
        expect(await everywhere('recipes', 'pie'), {'phone': 'trash', 'tablet': 'live', 'cloud': 'live'});
        await use(phone);
      });

      await server.run(() async {
        await tester.pumpWidget(ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(phone.db),
            authProvider.overrideWith(_SignedIn.new),
            subscriptionProvider.overrideWith((ref) => _Premium()),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: TrashScreen(),
          ),
        ));
        await until(() => shows('Recipe pie') && shows(en.trashEmptyTrash));
        await tester.tap(find.text(en.trashEmptyTrash));
        await until(() => shows(en.trashEmptyConfirm));
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.text(en.trashEmptyTrash).last);
        await until(() => shows(en.trashEmptied));
        expect(shows(en.trashSyncFailed), isFalse);
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
        // Emptying it is an edit, which the app syncs by itself.
        await until(() => !SyncService.instance.isSyncing);
      });

      // Not with sync(): its expect may not run while the test pumps.
      final synced = <bool>[];
      await through(() async {
        for (final d in [phone, tablet, phone]) {
          await use(d);
          synced.add((await server.run(SyncService.instance.sync)).success);
        }
      });
      expect(synced, [true, true, true]);
      final pie = <String, String>{}, bread = <String, String>{}, baking = <String, String>{};
      String? title;
      await through(() async {
        pie.addAll(await everywhere('recipes', 'pie'));
        bread.addAll(await everywhere('recipes', 'bread'));
        baking.addAll(await everywhere('cookbooks', 'baking'));
        title = (await phone.db.recipeDao.getRecipeById('pie'))?.title;
        await SyncService.instance.idle();
        await phone.db.close();
        await tablet.db.close();
      });
      // Closed in the test's time too; these are for tearDown to close.
      phone = _Device('phone');
      tablet = _Device('tablet');
      expect(pie, all('live'));
      expect(baking, all('live'));
      expect(bread, all('gone'));
      expect(title, 'Pie of the tablet');
    });

    test('the sync itself, which empties the trash after 30 days, keeps it too', () async {
      await editedMeanwhile();
      await pass(days: 15);
      // Once per start of the app, which use() is to the service.
      for (final d in [phone, tablet, phone, tablet]) {
        await sync(d);
      }
      expect(await everywhere('cookbooks', 'baking'), all('live'));
      expect(await everywhere('recipes', 'pie'), all('live'));
      expect(await everywhere('recipes', 'bread'), all('gone'));
    });

    test('a recipe one device added before it heard of the trash stays as well', () async {
      await _addRecipe(tablet.db, 'cake', 'baking', at: _daysAgo(21));
      await sync(tablet, all: true);
      await phone.db.cookbookDao.trashCookbook('baking', at: _daysAgo(20));
      await sync(phone, all: true);
      await sync(tablet);
      await sync(phone);
      expect(await everywhere('recipes', 'cake'), all('live'));

      await pass(days: 15);
      for (final d in [tablet, phone, tablet, phone]) {
        await sync(d);
      }
      expect(await everywhere('recipes', 'cake'), all('live'));
      expect(await everywhere('cookbooks', 'baking'), all('live'));
      expect(await everywhere('recipes', 'pie'), all('gone'));
    });

    test('a cookbook that going back put in the trash, dated before the edit of the other device', () async {
      // GoingBack trashes it now, and dates the rows right after the version
      // they had, so that an edit from between wins.
      final version = _daysAgo(60).add(const Duration(seconds: 10));
      for (final table in ['cookbooks', 'recipes']) {
        await phone.db.customStatement("UPDATE $table SET deleted_at = ?, updated_at = ? WHERE id <> 'starter'",
            [_daysAgo(20).millisecondsSinceEpoch ~/ 1000, version.millisecondsSinceEpoch ~/ 1000]);
      }
      await sync(phone, all: true);
      await edit(tablet, 'pie', 'Pie of the tablet', _daysAgo(40));
      await sync(tablet, all: true);
      await sync(phone);
      expect(await everywhere('recipes', 'pie'), all('live'));
      expect(await everywhere('recipes', 'bread'), all('trash'));

      await pass(days: 15);
      for (final d in [tablet, phone, tablet, phone]) {
        await sync(d);
      }
      expect(await everywhere('recipes', 'pie'), all('live'));
      expect(await everywhere('cookbooks', 'baking'), all('live'));
      expect(await everywhere('recipes', 'bread'), all('gone'));
    });

    test('deleted for good on its own, it is gone everywhere with the live recipe, and stays gone', () async {
      await editedMeanwhile();
      await use(phone);
      await phone.db.cookbookDao.permanentlyDeleteCookbook('baking');
      for (var round = 0; round < 3; round++) {
        await sync(phone);
        await sync(tablet, all: round == 1);
        for (final (table, id) in const [('cookbooks', 'baking'), ('recipes', 'pie'), ('recipes', 'bread')]) {
          expect(await everywhere(table, id), all('gone'), reason: '$id, round $round');
        }
      }
    });

    test('restored from the trash, it is whole on both', () async {
      await editedMeanwhile();
      await use(tablet);
      await tablet.db.cookbookDao.restoreCookbook('baking');
      await sync(tablet);
      await sync(phone);
      await sync(tablet);
      for (final (table, id) in const [('cookbooks', 'baking'), ('recipes', 'pie'), ('recipes', 'bread')]) {
        expect(await everywhere(table, id), all('live'), reason: id);
      }
      expect(cloud.recipe('pie')!['title'], 'Pie of the tablet');
      expect(cloud.cookbook('baking')!['deletedAt'], isNull);
    });
  });
}
