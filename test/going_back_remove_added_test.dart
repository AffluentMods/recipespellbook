// Going back to a safety copy when cookbooks were added since, with Cloud
// Sync on. Nothing is deleted from the cloud, so the next sync brings them
// back, unless the user has them put in the trash (removeAdded). The server
// and the setup are those of going_back_test.dart.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/going_back.dart' show Added, GoingBack;
import 'package:recipespellbook/database/safety_copies.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/library_provider.dart';
import 'package:recipespellbook/providers/recipe_taxonomy_provider.dart';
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

  /// Ids another account has already.
  final taken = <(String, String)>{};

  static DateTime _at(Object? date) => DateTime.parse('$date');
  bool _newer(DateTime a, DateTime b) => a.difference(b) >= const Duration(seconds: 2);

  Map<String, dynamic> _answer(Map<String, dynamic> push) {
    final stale = <String, List<String>>{}, conflicts = <String, List<String>>{};
    for (final MapEntry(key: entity, value: sent) in push.entries) {
      if (sent is! List || entity == 'deletions' || entity == 'userDocs') continue;
      for (final row in sent.cast<Map<String, dynamic>>()) {
        final key = (entity, row['id'] as String);
        if (taken.contains(key)) {
          (conflicts[entity] ??= []).add(key.$2);
          continue;
        }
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
      'conflicts': conflicts,
    };
  }

  void delete(String entity, String id, DateTime at) {
    final here = rows[(entity, id)];
    if (here != null && _newer(_at(here['updatedAt'] ?? here['createdAt']), at)) return;
    rows.remove((entity, id));
    deleted[(entity, id)] = at;
  }

  Map<String, dynamic>? recipe(String id) => rows[('recipes', id)];
  Map<String, dynamic>? cookbook(String id) => rows[('cookbooks', id)];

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

  // Long enough ago for what the test does next to be later.
  final monday = DateTime.now().subtract(const Duration(days: 5));
  final tuesday = monday.add(const Duration(days: 1));

  Future<void> addRecipe(String id, String cookbookId, {DateTime? at, DateTime? deletedAt}) =>
      db().into(db().recipes).insert(RecipesCompanion.insert(
          id: id, cookbookId: cookbookId, title: 'Soup of $cookbookId',
          createdAt: Value(at ?? tuesday), updatedAt: Value(at ?? tuesday), deletedAt: Value(deletedAt)));

  Future<void> addCookbook(String id, {DateTime? at, String? owner}) async {
    await db().into(db().cookbooks).insert(CookbooksCompanion.insert(
        id: id, name: 'Book $id', createdAt: Value(at ?? tuesday), updatedAt: Value(at ?? tuesday), sharedOwnerId: Value(owner)));
    await addRecipe('recipe_$id', id, at: at);
  }

  Future<Set<String>> cookbooks() async => {for (final c in await db().cookbookDao.getAllCookbooks()) c.id};
  Future<void> sync() => server.run(syncOk);

  /// Rows made here with a date in the past are not news to an ordinary sync.
  Future<void> syncAll() async {
    await SyncService.instance.pushEverythingNextSync();
    await sync();
  }
  Future<SafetyCopy> copyOf(SafetyReason reason) async =>
      (await SafetyCopies.list()).lastWhere((c) => c.reason == reason);
  /// What the question before going back shows.
  Future<Added?> shown() async => container.read(libraryProvider).addedSince(await copyOf(SafetyReason.restore));
  Future<WentBack> goBackWith(Added? shown, {bool removeAdded = false}) async => container
      .read(libraryProvider)
      .goBackTo(await copyOf(SafetyReason.restore), shown: shown, removeAdded: removeAdded);
  Future<void> goBack({bool removeAdded = false}) async =>
      expect(await goBackWith(await shown(), removeAdded: removeAdded), WentBack.yes);
  Future<({int cookbooks, int recipes})?> count() async => switch (await shown()) {
        null => null,
        final added => (cookbooks: added.cookbooks.length, recipes: added.recipes.length),
      };

  Future<void> addTaxonomy(String cookbookId) async {
    await db().customTaxonomyDao.insertCustomCategory(CustomCategoriesCompanion.insert(
        id: 'cat_$cookbookId', cookbookId: cookbookId, name: 'Breads', emoji: const Value('B'), sortOrder: const Value(3)));
    await db().customTaxonomyDao.insertCustomCourse(
        CustomCoursesCompanion.insert(id: 'course_$cookbookId', cookbookId: cookbookId, name: 'Morning'));
  }

  /// The own categories and courses here, by id.
  Future<Set<String>> taxonomy() async => {
        for (final c in await db().select(db().customCategories).get()) c.id,
        for (final c in await db().select(db().customCourses).get()) c.id,
      };

  /// Those the lists that cross cookbooks offer.
  Future<Set<String>> offered() async {
    final sub = container.listen(allCustomTaxonomyProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final (courses, categories) = await container.read(allCustomTaxonomyProvider.future);
    sub.close();
    return {for (final c in courses) c.id, for (final c in categories) c.id};
  }

  // Trash included.
  Future<Cookbook?> cookbook(String id) =>
      (db().select(db().cookbooks)..where((c) => c.id.equals(id))).getSingleOrNull();
  Future<Recipe?> recipe(String id) => (db().select(db().recipes)..where((r) => r.id.equals(id))).getSingleOrNull();
  Future<Set<String>> trash() async => {
        for (final c in await db().select(db().cookbooks).get()) if (c.deletedAt != null) c.id,
        for (final r in await db().select(db().recipes).get()) if (r.deletedAt != null) r.id,
      };

  /// A synced library, a copy of it, then two cookbooks and a recipe in a
  /// cookbook of before, which are synced too.
  Future<void> imported({bool synced = true}) async {
    await addCookbook('kept', at: monday);
    if (synced) await sync();
    expect(await SafetyCopies.make(db(), SafetyReason.restore), isTrue);
    await addCookbook('added1');
    await addCookbook('added2');
    await addRecipe('loose', 'kept');
    if (synced) await syncAll();
  }

  const unwanted = {'added1', 'added2', 'recipe_added1', 'recipe_added2', 'loose'};

  test('cookbooks added since the copy are gone at first, and back after a sync', () async {
    await addCookbook('kept');
    await sync();
    final then = await cookbooks();
    expect(await SafetyCopies.make(db(), SafetyReason.restore), isTrue);
    await addCookbook('added1');
    await addCookbook('added2');
    await syncAll();
    expect(cloud.rows, contains(('cookbooks', 'added1')));
    expect(cloud.rows, contains(('cookbooks', 'added2')));

    await goBack();
    expect(await cookbooks(), then);
    expect(await db().recipeDao.getRecipeById('recipe_added1'), isNull);

    await sync();
    expect(await cookbooks(), {...then, 'added1', 'added2'});
    for (final id in ['added1', 'added2']) {
      expect((await db().recipeDao.getRecipeById('recipe_$id'))?.title, 'Soup of $id');
      expect(cloud.rows, contains(('cookbooks', id)));
      expect(cloud.recipe('recipe_$id'), isNotNull);
    }
    expect(cloud.deleted, isEmpty);
  });

  test('removeAdded: they go to the trash, and stay there on every device', () async {
    await imported();
    final kept = cloud.recipe('recipe_kept')!['updatedAt'];
    await goBack(removeAdded: true);
    expect(await trash(), unwanted);
    await sync();
    await sync();

    expect(await trash(), unwanted);
    expect(await cookbooks(), isNot(anyElement(startsWith('added'))));
    for (final id in ['added1', 'added2']) {
      expect(cloud.cookbook(id)!['deletedAt'], isNotNull);
      expect(cloud.recipe('recipe_$id')!['deletedAt'], cloud.cookbook(id)!['deletedAt'], reason: 'one moment');
    }
    expect(cloud.recipe('loose')!['deletedAt'], isNotNull);
    expect(cloud.deleted, isEmpty, reason: 'nothing for good');
    // From now on, whenever they were added.
    expect(DateTime.now().difference((await cookbook('added1'))!.deletedAt!).inMinutes, 0);
    // What was there before is not touched.
    expect((await recipe('recipe_kept'))!.deletedAt, isNull);
    expect(cloud.recipe('recipe_kept')!['updatedAt'], kept);
  });

  test('removeAdded: a cookbook restored from the trash is whole, also after a sync', () async {
    await addCookbook('kept', at: monday);
    await db().tagsDao.insertTag(TagsCompanion.insert(id: 'quick', name: 'Quick'));
    await sync();
    await SafetyCopies.make(db(), SafetyReason.restore);
    await addCookbook('added1');
    await addCookbook('added2');
    await addRecipe('thrown_away', 'added1', deletedAt: tuesday);
    await db().into(db().ingredients).insert(IngredientsCompanion.insert(
        id: 'i1', recipeId: 'recipe_added1', sortOrder: 0, name: 'Stock', amount: const Value('2'), unit: const Value('l')));
    await db().into(db().steps).insert(StepsCompanion.insert(id: 's1', recipeId: 'recipe_added1', sortOrder: 0, instruction: 'Stir'));
    await db().into(db().recipeTags).insert(RecipeTagsCompanion.insert(recipeId: 'recipe_added1', tagId: 'quick'));
    await db().into(db().recipeLinks).insert(RecipeLinksCompanion.insert(
        sourceRecipeId: 'recipe_added1', ingredientId: 'i1', linkedRecipeId: 'recipe_kept', scale: const Value(0.5)));
    await syncAll();
    await goBack(removeAdded: true);
    expect((await recipe('thrown_away'))!.deletedAt!.difference(tuesday).inSeconds.abs(), lessThan(2),
        reason: 'it was in the trash already');
    await sync();

    await db().cookbookDao.restoreCookbook('added1');
    await sync();
    await sync();
    expect(await cookbooks(), contains('added1'));
    expect(await trash(), {'added2', 'recipe_added2', 'thrown_away'});
    expect(cloud.cookbook('added1')!['deletedAt'], isNull);
    final there = cloud.recipe('recipe_added1')!;
    expect(there['deletedAt'], isNull);
    expect(((there['ingredients'] as List).single as Map)['name'], 'Stock');
    expect(((there['steps'] as List).single as Map)['instruction'], 'Stir');
    expect(there['tags'], ['quick']);
    expect(((there['recipeLinks'] as List).single as Map)['scale'], 0.5);
    final i = await (db().select(db().ingredients)..where((i) => i.recipeId.equals('recipe_added1'))).getSingle();
    expect((i.amount, i.unit, i.name), ('2', 'l', 'Stock'));
    expect(await (db().select(db().steps)..where((s) => s.recipeId.equals('recipe_added1'))).get(), hasLength(1));
    expect(await (db().select(db().recipeTags)..where((t) => t.recipeId.equals('recipe_added1'))).get(), hasLength(1));
    expect(await (db().select(db().recipeLinks)..where((l) => l.sourceRecipeId.equals('recipe_added1'))).get(), hasLength(1));
  });

  test('removeAdded brings the own categories and courses of the added cookbooks along, without an account', () async {
    final session = AuthService.instance.currentUser!;
    AuthService.instance.debugSetSession(null, null);
    await addCookbook('kept', at: monday);
    await SafetyCopies.make(db(), SafetyReason.restore);
    await addCookbook('added1');
    await addCookbook('added2');
    await addCookbook('annas', owner: 'anna');
    for (final id in ['kept', 'added1', 'added2', 'annas']) {
      await addTaxonomy(id);
    }
    await (db().update(db().recipes)..where((r) => r.id.equals('recipe_added1')))
        .write(const RecipesCompanion(categoryId: Value('dessert,cat_added1'), courseId: Value('course_added1')));
    final category = await db().customTaxonomyDao.getCustomCategoryById('cat_added1');
    final course = await db().customTaxonomyDao.getCustomCourseById('course_added1');

    await goBack(removeAdded: true);
    expect(await taxonomy(), {'cat_added1', 'course_added1', 'cat_added2', 'course_added2'},
        reason: 'not those added to a cookbook of before, nor those of somebody else');
    expect(await trash(), {'added1', 'added2', 'recipe_added1', 'recipe_added2'});
    expect(await offered(), isEmpty, reason: 'their cookbooks are in the trash');

    await db().cookbookDao.restoreCookbook('added1');
    expect(await db().customTaxonomyDao.getCustomCategories('added1'), [category]);
    expect(await db().customTaxonomyDao.getCustomCourses('added1'), [course]);
    expect(await offered(), {'cat_added1', 'course_added1'});
    final back = (await recipe('recipe_added1'))!;
    expect((back.categoryId, back.courseId), ('dessert,cat_added1', 'course_added1'));

    // Emptying the trash takes those of the other one along.
    await db().recipeDao.emptyTrash();
    expect(await taxonomy(), {'cat_added1', 'course_added1'});

    AuthService.instance.debugSetSession(session, 'token');
    await sync();
    await sync();
    expect(await taxonomy(), {'cat_added1', 'course_added1'});
    expect({for (final e in cloud.rows.keys) if (e.$1.startsWith('custom')) e.$2}, {'cat_added1', 'course_added1'});
  });

  test('removeAdded preserves custom categories, courses and global categories for an added recipe in an existing cookbook without Cloud Sync',
      () async {
    final session = AuthService.instance.currentUser!;
    AuthService.instance.debugSetSession(null, null);
    await addCookbook('kept', at: monday);
    await db().customTaxonomyDao.insertCustomCategory(CustomCategoriesCompanion.insert(
        id: 'cat_before', cookbookId: 'kept', name: 'Original Name', emoji: const Value('O'), sortOrder: const Value(1)));
    await SafetyCopies.make(db(), SafetyReason.restore);

    // Edit an existing custom category after the copy: going back must keep the safety copy's name.
    await (db().update(db().customCategories)..where((c) => c.id.equals('cat_before')))
        .write(const CustomCategoriesCompanion(name: Value('Renamed After Copy')));

    // Create new custom category, custom course, and global category after the copy, plus unused ones.
    await addTaxonomy('kept');
    await db().customTaxonomyDao.insertCustomCategory(CustomCategoriesCompanion.insert(
        id: 'cat_unused', cookbookId: 'kept', name: 'Unused Cat'));
    await db().customTaxonomyDao.insertCustomCourse(
        CustomCoursesCompanion.insert(id: 'course_unused', cookbookId: 'kept', name: 'Unused Course'));
    await db().into(db().categories).insert(CategoriesCompanion.insert(id: 'cat_global_new', name: 'Holiday Baking'));
    await addCookbook('annas', owner: 'anna');
    await addTaxonomy('annas');

    // Add a recipe to the existing cookbook referencing the new taxonomy rows.
    await addRecipe('loose', 'kept');
    await (db().update(db().recipes)..where((r) => r.id.equals('loose'))).write(
      const RecipesCompanion(
        categoryId: Value('dessert,cat_before,cat_kept,cat_global_new'),
        courseId: Value('course_kept'),
      ),
    );
    final catKept = await db().customTaxonomyDao.getCustomCategoryById('cat_kept');
    final courseKept = await db().customTaxonomyDao.getCustomCourseById('course_kept');

    await goBack(removeAdded: true);

    expect(await trash(), {'loose'});
    // Referenced post-copy categories/courses came along; unused and shared ones did not.
    expect(await taxonomy(), {'cat_before', 'cat_kept', 'course_kept'});
    expect((await db().customTaxonomyDao.getCustomCategoryById('cat_before'))!.name, 'Original Name',
        reason: 'safety copy row must not be clobbered');
    expect(await db().customTaxonomyDao.getCustomCategoryById('cat_kept'), catKept);
    expect(await db().customTaxonomyDao.getCustomCourseById('course_kept'), courseKept);
    final globalCat = await (db().select(db().categories)..where((c) => c.id.equals('cat_global_new'))).getSingleOrNull();
    expect(globalCat?.name, 'Holiday Baking');

    // Restoring the added recipe from trash keeps every category/course reference valid.
    await db().recipeDao.restoreRecipe('loose');
    final restored = (await recipe('loose'))!;
    expect((restored.deletedAt, restored.categoryId, restored.courseId),
        (null, 'dessert,cat_before,cat_kept,cat_global_new', 'course_kept'));
    expect(await offered(), {'cat_before', 'cat_kept', 'course_kept'});

    // Undoing via the goBack safety copy also keeps everything intact without Cloud Sync.
    expect(await container.read(libraryProvider).goBackTo(await copyOf(SafetyReason.goBack)), WentBack.yes);
    expect(await db().customTaxonomyDao.getCustomCategoryById('cat_kept'), catKept);
    expect(await db().customTaxonomyDao.getCustomCourseById('course_kept'), courseKept);

    // Signing in later syncs the preserved taxonomy cleanly.
    AuthService.instance.debugSetSession(session, 'token');
    await sync();
    await sync();
    expect(cloud.rows, contains(('customCategories', 'cat_kept')));
    expect(cloud.rows, contains(('customCourses', 'course_kept')));
    expect(cloud.rows, contains(('categories', 'cat_global_new')));
  });

  test('removeAdded remaps custom categories and courses of an added recipe in a rekeyed cookbook without Cloud Sync',
      () async {
    cloud.taken.add(('cookbooks', 'starter'));
    await addRecipe('mine', 'starter', at: monday);
    await SafetyCopies.make(db(), SafetyReason.restore);
    await sync();
    final starter = (await cookbooks()).singleWhere((id) => id.startsWith('starter~'));

    // Sign out before adding recipe + taxonomy and going back offline.
    AuthService.instance.debugSetSession(null, null);
    await addTaxonomy(starter);
    await addRecipe('loose', starter);
    await (db().update(db().recipes)..where((r) => r.id.equals('loose'))).write(
      RecipesCompanion(
        categoryId: Value('cat_$starter'),
        courseId: Value('course_$starter'),
      ),
    );

    await goBack(removeAdded: true);

    expect(await cookbooks(), {'starter'});
    final trashed = (await recipe('loose'))!;
    expect((trashed.cookbookId, trashed.deletedAt == null), ('starter', false));
    final remappedCat = await db().customTaxonomyDao.getCustomCategoryById('cat_$starter');
    final remappedCourse = await db().customTaxonomyDao.getCustomCourseById('course_$starter');
    expect(remappedCat?.cookbookId, 'starter');
    expect(remappedCourse?.cookbookId, 'starter');

    await db().recipeDao.restoreRecipe('loose');
    expect(await db().customTaxonomyDao.getCustomCategories('starter'), contains(remappedCat));
    expect(await db().customTaxonomyDao.getCustomCourses('starter'), contains(remappedCourse));
  });

  test('removeAdded keeps those categories and courses with Cloud Sync too, and no others are deleted', () async {
    await addCookbook('kept', at: monday);
    await sync();
    await SafetyCopies.make(db(), SafetyReason.restore);
    await addCookbook('added1');
    await addTaxonomy('kept');
    await addTaxonomy('added1');
    await syncAll();
    await goBack(removeAdded: true);
    expect(await taxonomy(), {'cat_added1', 'course_added1'});
    await sync();
    await sync();
    // Those of "kept" have no trash: they come back, as without removeAdded.
    expect(await taxonomy(), {'cat_added1', 'course_added1', 'cat_kept', 'course_kept'});
    expect(await offered(), {'cat_kept', 'course_kept'});
    expect(cloud.deleted, isEmpty);
    expect(cloud.rows[('customCategories', 'cat_added1')]!['deletedAt'], isNull);
  });

  for (final removeAdded in [true, false]) {
    test('a settle that fails is undone whole, and going back holds, removeAdded $removeAdded', () async {
      await addCookbook('kept', at: monday);
      await sync();
      // Dating the rows comes last, when the added ones are in the trash
      // already. In the copy, so in the library that is back, it fails.
      await db().customStatement('CREATE TRIGGER broken BEFORE UPDATE OF updated_at ON recipes '
          "BEGIN SELECT RAISE(ABORT, 'the disk is full'); END");
      expect(await SafetyCopies.make(db(), SafetyReason.restore), isTrue);
      await db().customStatement('DROP TRIGGER broken');
      final then = await cookbooks();
      await addCookbook('added1');
      await addRecipe('loose', 'kept');
      await (db().update(db().recipes)..where((r) => r.id.equals('recipe_kept')))
          .write(RecipesCompanion(title: const Value('Changed since'), updatedAt: Value(tuesday)));
      await syncAll();

      final said = <String>[];
      final print = debugPrint;
      debugPrint = (message, {wrapWidth}) => said.add('$message');
      final WentBack went;
      try {
        went = await goBackWith(await shown(), removeAdded: removeAdded);
      } finally {
        debugPrint = print;
      }
      expect(said.join('\n'), contains('the disk is full'));
      expect(went, removeAdded ? WentBack.addedNotTrashed : WentBack.yes);

      // The library of the copy, with nothing of what was added.
      expect(await cookbooks(), then);
      expect((await recipe('recipe_kept'))!.title, 'Soup of kept');
      expect(await trash(), isEmpty);
      for (final id in ['recipe_added1', 'loose']) {
        expect(await recipe(id), isNull);
      }
      expect(await cookbook('added1'), isNull);
      // Nothing is lost: the copy of how it was has them.
      expect(await container.read(libraryProvider).goBackTo(await copyOf(SafetyReason.goBack)), WentBack.yes);
      expect(await cookbooks(), {...then, 'added1'});
      expect((await recipe('loose'))!.deletedAt, isNull);
    });
  }

  test('removeAdded can be undone with the copy that going back makes', () async {
    await imported();
    final now = await cookbooks();
    await goBack(removeAdded: true);
    await sync();
    expect(await container.read(libraryProvider).goBackTo(await copyOf(SafetyReason.goBack)), WentBack.yes);
    expect(await trash(), isEmpty);
    await sync();
    await sync();

    expect(await cookbooks(), now);
    expect(await trash(), isEmpty);
    for (final id in ['added1', 'added2']) {
      expect(cloud.cookbook(id)!['deletedAt'], isNull);
      expect(cloud.recipe('recipe_$id')!['deletedAt'], isNull);
    }
    expect(cloud.recipe('loose')!['deletedAt'], isNull);
  });

  test('removeAdded: what another device changed or added meanwhile is not lost', () async {
    await imported();
    final meanwhile = DateTime.now().subtract(const Duration(minutes: 1));
    cloud.edit('recipe_added1', 'Soup from the tablet', meanwhile);
    // Not here yet when the user goes back.
    cloud.rows[('cookbooks', 'tablet')] = {...cloud.cookbook('added2')!, 'id': 'tablet', 'name': 'From the tablet'};
    cloud.rows[('recipes', 'tablet_recipe')] = {...cloud.recipe('recipe_added2')!, 'id': 'tablet_recipe', 'cookbookId': 'tablet'};
    await goBack(removeAdded: true);
    await sync();
    await sync();

    final changed = await recipe('recipe_added1');
    expect((changed!.title, changed.deletedAt), ('Soup from the tablet', null));
    expect(cloud.recipe('recipe_added1')!['title'], 'Soup from the tablet');
    expect(cloud.recipe('recipe_added1')!['deletedAt'], isNull);
    expect(await cookbooks(), contains('tablet'));
    expect((await recipe('tablet_recipe'))!.deletedAt, isNull);
    expect(cloud.cookbook('tablet')!['deletedAt'], isNull);
    expect(await trash(), {...unwanted}..remove('recipe_added1'));

    // Emptying the trash does not take it along: its cookbook comes back.
    await db().recipeDao.emptyTrash();
    await sync();
    await sync();
    expect(await cookbooks(), containsAll(['added1', 'tablet']));
    expect((await recipe('recipe_added1'))!.title, 'Soup from the tablet');
    expect(cloud.cookbook('added1')!['deletedAt'], isNull);
    expect(cloud.recipe('recipe_added1')!['deletedAt'], isNull);
    expect(cloud.cookbook('added2'), isNull);
    expect(await trash(), isEmpty);
  });

  test('removeAdded works without an account, and holds when one signs in later', () async {
    final session = AuthService.instance.currentUser!;
    AuthService.instance.debugSetSession(null, null);
    await imported(synced: false);
    expect(await count(), (cookbooks: 2, recipes: 3));
    await goBack(removeAdded: true);
    expect(await trash(), unwanted);
    expect(server.requests, isEmpty);
    await db().cookbookDao.restoreCookbook('added1');
    expect(await db().recipeDao.getRecipeById('recipe_added1'), isNotNull);

    AuthService.instance.debugSetSession(session, 'token');
    await sync();
    await sync();
    expect(await trash(), {'added2', 'recipe_added2', 'loose'});
    expect(cloud.cookbook('added1')!['deletedAt'], isNull);
    expect(cloud.cookbook('added2')!['deletedAt'], isNotNull);
  });

  test('removeAdded leaves what other people share alone, and what has no trash as it was', () async {
    await addCookbook('kept', at: monday);
    await sync();
    await SafetyCopies.make(db(), SafetyReason.restore);
    await addCookbook('annas', owner: 'anna');
    await addCookbook('added1');
    await db().into(db().mealPlans).insert(MealPlansCompanion.insert(
        id: 'dinner', date: DateTime(2026, 12, 24), createdAt: Value(tuesday), updatedAt: Value(tuesday)));
    await db().into(db().shoppingLists).insert(ShoppingListsCompanion.insert(
        id: 'party', name: 'Party', createdAt: Value(tuesday), updatedAt: Value(tuesday)));
    await db().tagsDao.insertTag(TagsCompanion.insert(id: 'quick', name: 'Quick'));
    await syncAll();
    expect(await count(), (cookbooks: 1, recipes: 1));
    await goBack(removeAdded: true);
    expect(await trash(), {'added1', 'recipe_added1'});
    expect(await cookbook('annas'), isNull, reason: 'her cookbook comes with the next sync, as without removeAdded');
    await sync();

    expect(cloud.cookbook('annas'), isNull);
    expect(cloud.recipe('recipe_annas'), isNull);
    expect(await db().select(db().mealPlans).get(), hasLength(1));
    expect((await db().select(db().shoppingLists).get()).map((l) => l.id), contains('party'));
    expect((await db().tagsDao.getAllTags()).map((t) => t.id), contains('quick'));
    expect(cloud.deleted, isEmpty);
  });

  test('removeAdded: a recipe moved into an added cookbook is back in its own', () async {
    await imported();
    await (db().update(db().recipes)..where((r) => r.id.equals('recipe_kept')))
        .write(RecipesCompanion(cookbookId: const Value('added1'), updatedAt: Value(DateTime.now().subtract(const Duration(hours: 1)))));
    await syncAll();
    expect(cloud.recipe('recipe_kept')!['cookbookId'], 'added1');
    await goBack(removeAdded: true);
    await sync();
    await sync();
    final kept = await recipe('recipe_kept');
    expect((kept!.cookbookId, kept.deletedAt), ('kept', null));
    expect(cloud.recipe('recipe_kept')!['cookbookId'], 'kept');
    expect(cloud.recipe('recipe_kept')!['deletedAt'], isNull);
  });

  test('removeAdded: a tag made since comes along with the recipes that have it', () async {
    final session = AuthService.instance.currentUser!;
    AuthService.instance.debugSetSession(null, null);
    await addCookbook('kept', at: monday);
    await SafetyCopies.make(db(), SafetyReason.restore);
    await addCookbook('added1');
    await addRecipe('loose', 'kept');
    for (final id in ['holiday', 'unused', 'on_kept']) {
      await db().tagsDao.insertTag(TagsCompanion.insert(id: id, name: 'Tag $id', color: const Value('#FF5722')));
    }
    for (final (recipe, tag) in [('recipe_added1', 'holiday'), ('loose', 'holiday'), ('recipe_kept', 'on_kept')]) {
      await db().into(db().recipeTags).insert(RecipeTagsCompanion.insert(recipeId: recipe, tagId: tag));
    }
    final holiday = (await db().tagsDao.getAllTags()).singleWhere((t) => t.id == 'holiday');
    await goBack(removeAdded: true);

    final tags = {for (final t in await db().tagsDao.getAllTags()) t.id: t};
    expect(tags['holiday'], holiday);
    expect(tags.keys, isNot(anyOf(contains('unused'), contains('on_kept'))), reason: 'as before the copy');
    await db().cookbookDao.restoreCookbook('added1');
    expect({for (final t in await db().tagsDao.getTagsForRecipe('recipe_added1')) t.id}, {'holiday'});

    AuthService.instance.debugSetSession(session, 'token');
    await sync();
    await sync();
    expect(cloud.rows, contains(('tags', 'holiday')));
    expect({for (final t in await db().tagsDao.getTagsForRecipe('recipe_added1')) t.id}, {'holiday'});
  });

  group('when more is added while the question is open', () {
    /// What changes, and whether it changes what was shown.
    final meanwhile = <(String, Future<void> Function())>[
      ('a cookbook', () => addCookbook('added3')),
      ('a recipe', () => addRecipe('late', 'kept')),
      // As many as before, but not the same.
      ('one for another', () async {
        await addRecipe('late', 'kept');
        await db().recipeDao.permanentlyDeleteRecipe('loose');
      }),
      ('one less', () => db().recipeDao.softDeleteRecipe('loose')),
    ];
    for (final (what, change) in meanwhile) {
      for (final removeAdded in [true, false]) {
        test('$what: nothing changes, and it is asked again, removeAdded $removeAdded', () async {
          await imported(synced: false);
          final asked = await shown();
          await change();
          final all = await db().select(db().recipes).get(), books = await db().select(db().cookbooks).get();
          final copies = [for (final c in await SafetyCopies.list()) c.path];

          expect(await goBackWith(asked, removeAdded: removeAdded), WentBack.addedChanged);
          expect(await db().select(db().recipes).get(), all);
          expect(await db().select(db().cookbooks).get(), books);
          expect([for (final c in await SafetyCopies.list()) c.path], copies, reason: 'no copy made, none pushed out');
          expect(server.requests, isEmpty);

          // Shown the new count, the user goes on.
          expect(await goBackWith(await shown(), removeAdded: removeAdded), WentBack.yes);
          expect((await recipe('loose')) == null || (await recipe('loose'))!.deletedAt != null, isTrue);
        });
      }
    }

    test('a sync that still runs when the button is pressed counts too', () async {
      await imported();
      final asked = await shown(), copy = await copyOf(SafetyReason.restore);
      cloud.rows[('cookbooks', 'tablet')] = {...cloud.cookbook('added2')!, 'id': 'tablet', 'name': 'From the tablet'};
      cloud.rows[('recipes', 'tablet_recipe')] = {...cloud.recipe('recipe_added2')!, 'id': 'tablet_recipe', 'cookbookId': 'tablet'};
      final went = await server.run(() async {
        final running = syncOk();
        final went = await container.read(libraryProvider).goBackTo(copy, shown: asked, removeAdded: true);
        await running;
        return went;
      });
      expect(went, WentBack.addedChanged);
      expect((await cookbook('tablet'))!.deletedAt, isNull);
      expect(await trash(), isEmpty);
      expect((await shown())!.cookbooks, {'added1', 'added2', 'tablet'});
    });

    test('a copy that cannot be read any more: nothing changes', () async {
      await imported(synced: false);
      final asked = await shown(), copy = await copyOf(SafetyReason.restore);
      File(copy.path).writeAsStringSync('not a database' * 20);
      expect(await container.read(libraryProvider).goBackTo(copy, shown: asked, removeAdded: true), WentBack.no);
      expect(await cookbooks(), containsAll(['kept', 'added1', 'added2']));
      expect(await trash(), isEmpty);
    });

    test('what comes in after that last look does not go to the trash', () async {
      await imported(synced: false);
      final asked = await shown();
      await addCookbook('late');
      await addRecipe('late_in_added1', 'added1');
      // Going back, and putting the added ones in the trash as a step of its own.
      await goBack();
      expect(await trash(), isEmpty);
      await GoingBack.settle(db(), (await copyOf(SafetyReason.goBack)).path, toTrash: asked);
      expect(await trash(), unwanted);
      expect(await cookbook('late'), isNull);
      expect(await recipe('recipe_late'), isNull);
      expect(await recipe('late_in_added1'), isNull);
    });
  });

  test('removeAdded: a recipe added to a cookbook the sync gave another id is in the one that is there', () async {
    cloud.taken.add(('cookbooks', 'starter'));
    await addRecipe('mine', 'starter', at: monday);
    await SafetyCopies.make(db(), SafetyReason.restore);
    await sync();
    final starter = (await cookbooks()).singleWhere((id) => id.startsWith('starter~'));
    await addRecipe('loose', starter);
    await addRecipe('linking', starter);
    await db().into(db().recipeLinks).insert(
        RecipeLinksCompanion.insert(sourceRecipeId: 'linking', ingredientId: 'i1', linkedRecipeId: 'loose'));
    await syncAll();

    // The other device of this account.
    final tablet = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(tablet.close);
    Map<String, Object> elsewhere = {};
    Future<void> onTablet(Future<void> Function() body) async {
      Future<Map<String, Object>> swap(AppDatabase library, Map<String, Object> next) async {
        await SyncService.instance.idle();
        final p = await SharedPreferences.getInstance();
        final was = {for (final k in p.getKeys()) k: p.get(k)!};
        SharedPreferences.setMockInitialValues(next);
        SyncService.instance.reset();
        SyncService.instance.setDatabase(library);
        CollabService.instance.resetForTesting();
        await CollabService.instance.load();
        CollabService.instance.setDatabase(library);
        return was;
      }

      final phone = await swap(tablet, elsewhere);
      await body();
      elsewhere = await swap(db(), phone);
    }

    /// So that what comes next is later than the new ids, given just now.
    Future<void> hourLater() async {
      for (final library in [db(), tablet]) {
        for (final table in ['cookbooks', 'recipes']) {
          await library.customStatement('UPDATE $table SET created_at = created_at - 3600, updated_at = updated_at - 3600');
        }
      }
      for (final row in cloud.rows.values) {
        for (final field in ['createdAt', 'updatedAt']) {
          if (row[field] case final String at) {
            row[field] = DateTime.parse(at).subtract(const Duration(hours: 1)).toIso8601String();
          }
        }
      }
    }

    await onTablet(sync);
    await sync();
    expect((await tablet.recipeDao.getRecipeById('loose'))!.cookbookId, starter);
    await hourLater();

    await goBack(removeAdded: true);
    expect(await cookbooks(), {'starter'});
    for (final id in ['loose', 'linking']) {
      final added = (await recipe(id))!;
      expect((added.cookbookId, added.deletedAt == null), ('starter', false), reason: id);
    }

    for (var round = 0; round < 3; round++) {
      await sync();
      await onTablet(sync);
      for (final library in [db(), tablet]) {
        expect([for (final c in await library.select(library.cookbooks).get()) c.id], [starter], reason: 'round $round');
        final all = {for (final r in await library.select(library.recipes).get()) r.id: r};
        expect(all.keys, unorderedEquals(['mine', 'loose', 'linking']));
        expect({for (final r in all.values) r.cookbookId}, {starter});
        expect({for (final r in all.values) if (r.deletedAt != null) r.id}, {'loose', 'linking'});
      }
    }
    expect([for (final key in cloud.rows.keys) if (key.$1 == 'cookbooks') key.$2], [starter]);

    // Restored on one, it is there on both, in that cookbook.
    await hourLater();
    await db().recipeDao.restoreRecipe('loose');
    await sync();
    await onTablet(sync);
    for (final library in [db(), tablet]) {
      final back = (await library.recipeDao.getRecipeById('loose'))!;
      expect((back.cookbookId, back.deletedAt), (starter, null));
    }
  });

  test('removeAdded: a link of an added recipe to one the sync gave another id holds after the next sync', () async {
    cloud.taken.add(('recipes', 'mine'));
    await addCookbook('kept', at: monday);
    await addRecipe('mine', 'kept', at: monday);
    await SafetyCopies.make(db(), SafetyReason.restore);
    await sync();
    final mine = [for (final r in await db().select(db().recipes).get()) r.id].singleWhere((id) => id.startsWith('mine~'));
    await addRecipe('loose', 'kept');
    await db().into(db().recipeLinks).insert(
        RecipeLinksCompanion.insert(sourceRecipeId: 'loose', ingredientId: 'i1', linkedRecipeId: mine));
    await syncAll();
    await goBack(removeAdded: true);
    await sync();
    await sync();
    expect((await db().select(db().recipeLinks).getSingle()).linkedRecipeId, mine);
    expect((await recipe(mine))!.deletedAt, isNull);
    expect(await recipe('mine'), isNull);
  });

  test('a cookbook the sync gave another id is not one that was added', () async {
    // Every install starts with "starter", and another account had it first.
    cloud.taken.add(('cookbooks', 'starter'));
    await addRecipe('mine', 'starter', at: monday);
    await SafetyCopies.make(db(), SafetyReason.restore);
    await sync();
    final starter = (await cookbooks()).singleWhere((id) => id.startsWith('starter~'));
    await addCookbook('added1');
    await syncAll();
    expect(await count(), (cookbooks: 1, recipes: 1));
    await goBack(removeAdded: true);
    expect(await trash(), {'added1', 'recipe_added1'});
    await sync();
    await sync();
    expect(await trash(), {'added1', 'recipe_added1'});
    expect(await cookbooks(), {starter});
    expect((await recipe('mine'))!.cookbookId, starter);
  });

  group('the count', () {
    test('is what removeAdded puts in the trash, and changes nothing', () async {
      await imported();
      await addRecipe('thrown_away', 'added1', deletedAt: tuesday);
      await addCookbook('gone');
      await db().cookbookDao.deleteCookbook('gone');
      await addCookbook('annas', owner: 'anna');
      // In the copy, and changed since: not added.
      await db().cookbookDao.updateCookbookName('kept', 'Another name');
      final copy = await copyOf(SafetyReason.restore);
      final bytes = File(copy.path).readAsBytesSync();
      final trashed = await trash(), here = await cookbooks();

      expect(await count(), (cookbooks: 2, recipes: 3));
      expect(File(copy.path).readAsBytesSync(), bytes);
      expect(await trash(), trashed);
      expect(await cookbooks(), here);
      expect(await SafetyCopies.list(), hasLength(1));

      await goBack(removeAdded: true);
      expect((await trash()).difference(trashed), unwanted);
    });

    test('is nothing right after the copy', () async {
      await addCookbook('kept');
      await SafetyCopies.make(db(), SafetyReason.restore);
      expect(await count(), (cookbooks: 0, recipes: 0));
    });

    test('works with a copy of an older version of the app, and so does going back to it', () async {
      await imported();
      final copy = await copyOf(SafetyReason.restore);
      // As schema 6 had it: no owners, no cover in the cloud, no documents.
      final old = NativeDatabase(File(copy.path));
      await old.ensureOpen(_AsItIs());
      for (final change in [
        for (final column in const ['shared_owner_id', 'image_server_path', 'community_source_id',
            'community_source_version', 'community_update_version', 'community_manifest'])
          'ALTER TABLE cookbooks DROP COLUMN $column',
        for (final column in const ['extras_json', 'image_server_path']) 'ALTER TABLE recipes DROP COLUMN $column',
        'ALTER TABLE steps DROP COLUMN image_server_path',
        'ALTER TABLE meal_plans DROP COLUMN card_color',
        'ALTER TABLE meal_plans DROP COLUMN servings',
        'DROP TABLE user_docs',
        'DROP TABLE sync_tombstones',
        'DROP TABLE sync_touched',
        'PRAGMA user_version = 6',
      ]) {
        await old.runCustom(change);
      }
      await old.close();

      expect(await count(), (cookbooks: 2, recipes: 3));
      await goBack(removeAdded: true);
      expect(await trash(), unwanted);
      await sync();
      expect(await trash(), unwanted);
      expect((await recipe('recipe_kept'))!.deletedAt, isNull);
      expect(cloud.cookbook('added1')!['deletedAt'], isNotNull);
    });

    test('is not there for a copy that cannot be read', () async {
      await imported();
      final copy = await copyOf(SafetyReason.restore);
      final bytes = File(copy.path).readAsBytesSync();
      // Not a database, one that ends early, one without recipes, none at all.
      File(copy.path).writeAsStringSync('not a database' * 20);
      expect(await count(), isNull);
      File(copy.path).writeAsBytesSync(bytes.sublist(0, 5000));
      expect(await count(), isNull);
      File(copy.path).writeAsBytesSync(bytes);
      final other = NativeDatabase(File(copy.path));
      await other.ensureOpen(_AsItIs());
      await other.runCustom('DROP TABLE recipes');
      await other.close();
      expect(await count(), isNull);
      File(copy.path).deleteSync();
      expect(await container.read(libraryProvider).addedSince(copy), isNull);
      expect(await cookbooks(), containsAll(['kept', 'added1', 'added2']));
    });
  });
}

/// Opens a file without upgrading it.
class _AsItIs extends QueryExecutorUser {
  @override
  int get schemaVersion => 6;
  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}
