import 'package:drift/drift.dart';
import '../database.dart';
import '../sync_journal.dart';
import '../tables/cookbooks.dart';
import '../tables/recipes.dart';

part 'cookbook_dao.g.dart';

@DriftAccessor(tables: [Cookbooks, Recipes])
class CookbookDao extends DatabaseAccessor<AppDatabase> with _$CookbookDaoMixin {
  CookbookDao(super.db);

  /// Watch all cookbooks
  Stream<List<Cookbook>> watchAllCookbooks() {
    return (select(cookbooks)
      ..where((c) => c.deletedAt.isNull())
      ..orderBy([(c) => OrderingTerm(expression: c.name)]))
        .watch();
  }

  /// Get all cookbooks
  Future<List<Cookbook>> getAllCookbooks() {
    return (select(cookbooks)
      ..where((c) => c.deletedAt.isNull())
      ..orderBy([(c) => OrderingTerm(expression: c.name)]))
        .get();
  }

  /// Get cookbook by ID
  Future<Cookbook?> getCookbookById(String id) {
    return (select(cookbooks)..where((c) => c.id.equals(id) & c.deletedAt.isNull())).getSingleOrNull();
  }

  /// Watch a single cookbook
  Stream<Cookbook?> watchCookbook(String id) {
    return (select(cookbooks)..where((c) => c.id.equals(id) & c.deletedAt.isNull())).watchSingleOrNull();
  }

  /// Insert a cookbook
  Future<int> insertCookbook(CookbooksCompanion cookbook) async {
    final again = await SyncJournal.putBack(attachedDatabase, SyncJournal.cookbooks, cookbook.id.value);
    if (again != null) cookbook = cookbook.copyWith(updatedAt: Value(again));
    // updatedAt drives the sync push; a null one meant new cookbooks never
    // reached the server while their recipes did.
    final stamped = cookbook.updatedAt.present && cookbook.updatedAt.value != null
        ? cookbook
        : cookbook.copyWith(updatedAt: Value(DateTime.now()));
    return into(cookbooks).insert(stamped);
  }

  /// Update cookbook name only
  Future<int> updateCookbookName(String id, String name) {
    return (update(cookbooks)..where((c) => c.id.equals(id)))
        .write(CookbooksCompanion(
      name: Value(name),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Update cookbook with all fields
  Future<int> updateCookbook(String id, String name, String? description, String? imagePath) async {
    final current = await (select(cookbooks)..where((c) => c.id.equals(id))).getSingleOrNull();
    return (update(cookbooks)..where((c) => c.id.equals(id)))
        .write(CookbooksCompanion(
      name: Value(name),
      description: Value(description),
      imagePath: Value(imagePath),
      // A new cover has no cloud copy yet; the next sync sends it up.
      imageServerPath: current?.imagePath == imagePath ? const Value.absent() : const Value(null),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Delete one of the user's own cookbooks: it goes to the trash with its
  /// recipes, its own categories and its courses, and [restoreCookbook]
  /// brings all of it back. A cookbook someone else shares with this account
  /// is only taken off this device (see [removeSharedCookbookLocally]);
  /// leaving it is CollabService.leaveSharedCookbook.
  Future<void> deleteCookbook(String id) async {
    final cookbook = await getCookbookById(id);
    if (cookbook?.sharedOwnerId != null) return removeSharedCookbookLocally(id);
    await trashCookbook(id, at: DateTime.now());
  }

  /// Puts a cookbook and the recipes in it that are not in the trash yet
  /// there. They share one deletedAt, which is how a restore knows which
  /// recipes went with it. [edited] is false for a deletion that came from
  /// another device.
  Future<void> trashCookbook(String id, {required DateTime at, bool edited = true}) => transaction(() async {
        final updatedAt = edited ? Value(at) : const Value<DateTime>.absent();
        await (update(recipes)..where((r) => r.cookbookId.equals(id) & r.deletedAt.isNull()))
            .write(RecipesCompanion(deletedAt: Value(at), updatedAt: updatedAt));
        await (update(cookbooks)..where((c) => c.id.equals(id)))
            .write(CookbooksCompanion(deletedAt: Value(at), updatedAt: updatedAt));
      });

  /// Cookbooks in the trash, the last one deleted first.
  Stream<List<Cookbook>> watchDeletedCookbooks() => (select(cookbooks)
        ..where((c) => c.deletedAt.isNotNull())
        ..orderBy([(c) => OrderingTerm.desc(c.deletedAt)]))
      .watch();

  /// The recipes that went to the trash together with [cookbook]. A few
  /// seconds of room: a sync moves the two dates to another clock one by one.
  Expression<bool> _trashedWith($RecipesTable r, Cookbook cookbook) {
    final at = cookbook.deletedAt!;
    return r.cookbookId.equals(cookbook.id) &
        r.deletedAt.isBetweenValues(at.subtract(const Duration(seconds: 5)), at.add(const Duration(seconds: 5)));
  }

  /// How many recipes [restoreCookbook] would bring back.
  Future<int> countTrashedWith(Cookbook cookbook) async =>
      (await (select(recipes)..where((r) => _trashedWith(r, cookbook))).get()).length;

  /// Brings a cookbook back from the trash with the recipes that went there
  /// with it. Recipes deleted one by one before that stay in the trash.
  Future<void> restoreCookbook(String id) => transaction(() async {
        final cookbook = await (select(cookbooks)..where((c) => c.id.equals(id))).getSingleOrNull();
        if (cookbook?.deletedAt == null) return;
        final now = Value(DateTime.now());
        await (update(recipes)..where((r) => _trashedWith(r, cookbook!)))
            .write(RecipesCompanion(deletedAt: const Value(null), updatedAt: now));
        await (update(cookbooks)..where((c) => c.id.equals(id)))
            .write(CookbooksCompanion(deletedAt: const Value(null), updatedAt: now));
      });

  /// Deletes a cookbook in the trash for good, with everything in it: also a
  /// recipe that is not in the trash (see [emptyCookbookTrash]).
  Future<void> permanentlyDeleteCookbook(String id) => transaction(() async {
        final db = attachedDatabase;
        final recipeIds =
            await (select(recipes)..where((r) => r.cookbookId.equals(id))).map((r) => r.id).get();
        for (final recipeId in recipeIds) {
          await db.recipeDao.permanentlyDeleteRecipe(recipeId);
        }
        final categoryIds =
            await (select(db.customCategories)..where((c) => c.cookbookId.equals(id))).map((c) => c.id).get();
        final courseIds =
            await (select(db.customCourses)..where((c) => c.cookbookId.equals(id))).map((c) => c.id).get();
        await (delete(db.customCategories)..where((c) => c.cookbookId.equals(id))).go();
        await (delete(db.customCourses)..where((c) => c.cookbookId.equals(id))).go();
        await (delete(cookbooks)..where((c) => c.id.equals(id))).go();
        await SyncJournal.recordDeletions(db, SyncJournal.customCategories, categoryIds);
        await SyncJournal.recordDeletions(db, SyncJournal.customCourses, courseIds);
        await SyncJournal.recordDeletion(db, SyncJournal.cookbooks, id);
      });

  /// Deletes the cookbooks in the trash for good; with [before], only those
  /// put there earlier than that, and with [only] what the user has seen
  /// there: a cookbook with a recipe in the trash that is not among those
  /// stays, whole, for that recipe.
  ///
  /// One of them can hold a recipe that is not in the trash, which another
  /// device edited after the cookbook was thrown away. Nobody threw that one
  /// away, so its cookbook comes out of the trash with it instead. The other
  /// recipes in it stay in the trash, to be emptied like any.
  Future<void> emptyCookbookTrash({DateTime? before, ({Set<String> cookbooks, Set<String> recipes})? only}) => transaction(() async {
        final ids = await (select(cookbooks)
              ..where((c) => before == null ? c.deletedAt.isNotNull() : c.deletedAt.isSmallerThanValue(before)))
            .map((c) => c.id)
            .get();
        for (final id in ids) {
          if (only != null && !only.cookbooks.contains(id)) continue;
          final live = await (select(recipes)
                ..where((r) => r.cookbookId.equals(id) & r.deletedAt.isNull())
                ..limit(1))
              .get();
          if (live.isEmpty) {
            if (only != null) {
              final inside = await (select(recipes)..where((r) => r.cookbookId.equals(id))).map((r) => r.id).get();
              if (!only.recipes.containsAll(inside)) continue;
            }
            await permanentlyDeleteCookbook(id);
          } else {
            await (update(cookbooks)..where((c) => c.id.equals(id)))
                .write(CookbooksCompanion(deletedAt: const Value(null), updatedAt: Value(DateTime.now())));
          }
        }
      });

  /// Take a cookbook someone else owns off this device, with everything in
  /// it. Nothing goes to the trash and nothing is recorded for the sync:
  /// the recipes are the owner's, and a trashed copy here would go back to
  /// the server as this account's own.
  Future<void> removeSharedCookbookLocally(String id) async {
    final db = attachedDatabase;
    await SyncJournal.applyingRemote(() => transaction(() async {
          final recipeIds = (select(recipes)..where((r) => r.cookbookId.equals(id))).map((r) => r.id);
          final ids = await recipeIds.get();
          for (var i = 0; i < ids.length; i += 500) {
            final chunk = ids.sublist(i, (i + 500).clamp(0, ids.length));
            await (delete(db.ingredients)..where((t) => t.recipeId.isIn(chunk))).go();
            await (delete(db.steps)..where((t) => t.recipeId.isIn(chunk))).go();
            await (delete(db.recipeTags)..where((t) => t.recipeId.isIn(chunk))).go();
            await (delete(db.recipeLinks)
              ..where((t) => t.sourceRecipeId.isIn(chunk) | t.linkedRecipeId.isIn(chunk)))
                .go();
          }
          await (delete(recipes)..where((r) => r.cookbookId.equals(id))).go();
          await (delete(db.customCategories)..where((c) => c.cookbookId.equals(id))).go();
          await (delete(db.customCourses)..where((c) => c.cookbookId.equals(id))).go();
          await (delete(cookbooks)..where((c) => c.id.equals(id))).go();
        }));
  }

  /// Get the default/first cookbook
  Future<Cookbook?> getDefaultCookbook() {
    return (select(cookbooks)
      ..where((c) => c.deletedAt.isNull())
      ..limit(1))
        .getSingleOrNull();
  }
}