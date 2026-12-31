import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../models/recipe_extras.dart';
import '../../models/recipe_pair.dart';
import '../database.dart';
import '../sync_journal.dart';
import '../tables/ingredients.dart';
import '../tables/recipe_links.dart';
import '../tables/recipe_tags.dart';
import '../tables/recipes.dart';
import '../tables/steps.dart';
import '../../utils/app_text.dart';

part 'recipe_dao.g.dart';

/// Holds a linked recipe along with the scale from the recipe_links table
class RecipeLinkInfo {
  final Recipe recipe;
  final double scale;
  const RecipeLinkInfo({required this.recipe, this.scale = 1.0});
}

@DriftAccessor(tables: [Recipes, Ingredients, Steps, RecipeLinks, RecipeTags])
class RecipeDao extends DatabaseAccessor<AppDatabase> with _$RecipeDaoMixin {
  RecipeDao(super.db);

  // ============ RECIPE QUERIES ============

  /// Watch all recipes for a cookbook (excludes deleted)
  Stream<List<Recipe>> watchRecipesForCookbook(String cookbookId) {
    return (select(recipes)
      ..where((t) => t.cookbookId.equals(cookbookId))
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.title)]))
        .watch();
  }

  /// Watch recipes by category (excludes deleted, case-insensitive match)
  Stream<List<Recipe>> watchRecipesByCategory(String cookbookId, String? categoryId) {
    final query = select(recipes)
      ..where((t) => t.cookbookId.equals(cookbookId))
      ..where((t) => t.deletedAt.isNull());
    if (categoryId != null) {
      final cat = categoryId.toLowerCase();
      query.where((t) =>
      t.categoryId.lower().equals(cat) |
      t.categoryId.lower().like('$cat,%') |
      t.categoryId.lower().like('%,$cat,%') |
      t.categoryId.lower().like('%,$cat')
      );
    }
    query.orderBy([(t) => OrderingTerm(expression: t.title)]);
    return query.watch();
  }

  /// Watch recipes by course (excludes deleted, case-insensitive match)
  Stream<List<Recipe>> watchRecipesByCourse(String cookbookId, String? courseId) {
    final query = select(recipes)
      ..where((t) => t.cookbookId.equals(cookbookId))
      ..where((t) => t.deletedAt.isNull());
    if (courseId != null) {
      query.where((t) => t.courseId.lower().equals(courseId.toLowerCase()));
    }
    query.orderBy([(t) => OrderingTerm(expression: t.title)]);
    return query.watch();
  }

  /// Watch recipes filtered by both course and category (excludes deleted, case-insensitive match)
  Stream<List<Recipe>> watchRecipesFiltered(String cookbookId, {String? courseId, String? categoryId}) {
    final query = select(recipes)
      ..where((t) => t.cookbookId.equals(cookbookId))
      ..where((t) => t.deletedAt.isNull());
    if (courseId != null) {
      query.where((t) => t.courseId.lower().equals(courseId.toLowerCase()));
    }
    if (categoryId != null) {
      final cat = categoryId.toLowerCase();
      query.where((t) =>
      t.categoryId.lower().equals(cat) |
      t.categoryId.lower().like('$cat,%') |
      t.categoryId.lower().like('%,$cat,%') |
      t.categoryId.lower().like('%,$cat')
      );
    }
    query.orderBy([(t) => OrderingTerm(expression: t.title)]);
    return query.watch();
  }

  /// Watch recently viewed recipes (excludes deleted)
  Stream<List<Recipe>> watchRecentlyViewed(String cookbookId, {int limit = 10}) {
    return (select(recipes)
      ..where((t) => t.cookbookId.equals(cookbookId))
      ..where((t) => t.lastViewedAt.isNotNull())
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.lastViewedAt)])
      ..limit(limit))
        .watch();
  }

  /// Get recipe by ID (excludes soft-deleted recipes)
  Future<Recipe?> getRecipeById(String id) {
    return (select(recipes)..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// Get recipe by ID including soft-deleted (for restore/trash operations)
  Future<Recipe?> getRecipeByIdIncludingDeleted(String id) {
    return (select(recipes)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Insert a recipe
  Future<int> insertRecipe(RecipesCompanion recipe) async {
    final at = await SyncJournal.putBack(attachedDatabase, SyncJournal.recipes, recipe.id.value);
    return into(recipes).insert(at == null ? recipe : recipe.copyWith(updatedAt: Value(at)));
  }

  /// Update a recipe (full replace) — auto-stamps updatedAt
  Future<bool> updateRecipe(Recipe recipe) {
    final withTimestamp = recipe.copyWith(updatedAt: DateTime.now());
    return update(recipes).replace(withTimestamp);
  }

  /// Update specific fields of a recipe — auto-stamps updatedAt
  Future<int> updateRecipeFields(String recipeId, RecipesCompanion data) {
    final stamped = data.copyWith(updatedAt: drift.Value(DateTime.now()));
    return (update(recipes)..where((t) => t.id.equals(recipeId))).write(stamped);
  }

  /// Update last viewed timestamp. Not an edit: it starts no sync.
  Future<int> updateLastViewed(String recipeId) async {
    SyncJournal.viewWrites++;
    final rows = await (update(recipes)..where((t) => t.id.equals(recipeId)))
        .write(RecipesCompanion(lastViewedAt: Value(DateTime.now())));
    // Nothing written, nothing announced.
    if (rows == 0 && SyncJournal.viewWrites > 0) SyncJournal.viewWrites--;
    return rows;
  }

  /// Toggle favorite status
  Future<int> toggleFavorite(String recipeId, bool isFavorite) {
    return (update(recipes)..where((t) => t.id.equals(recipeId)))
        .write(RecipesCompanion(
      isFavorite: Value(isFavorite),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Update rating
  Future<int> updateRating(String recipeId, int? rating) {
    return (update(recipes)..where((t) => t.id.equals(recipeId)))
        .write(RecipesCompanion(
      rating: Value(rating),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Get recipe count by course (case-insensitive)
  Future<int> getRecipeCountByCourse(String cookbookId, String courseId) async {
    final count = recipes.id.count();
    final query = selectOnly(recipes)
      ..addColumns([count])
      ..where(recipes.cookbookId.equals(cookbookId) &
          recipes.courseId.lower().equals(courseId.toLowerCase()) &
          recipes.deletedAt.isNull());
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// Get recipe count by category (case-insensitive, handles comma-separated multi-category)
  Future<int> getRecipeCountByCategory(String cookbookId, String categoryId) async {
    final cat = categoryId.toLowerCase();
    final count = recipes.id.count();
    final query = selectOnly(recipes)
      ..addColumns([count])
      ..where(recipes.cookbookId.equals(cookbookId) &
          (recipes.categoryId.lower().equals(cat) |
              recipes.categoryId.lower().like('$cat,%') |
              recipes.categoryId.lower().like('%,$cat,%') |
              recipes.categoryId.lower().like('%,$cat')) &
          recipes.deletedAt.isNull());
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  Future<void> updateRecipeNutrition(String recipeId, String? nutritionJson) {
    return (update(recipes)..where((r) => r.id.equals(recipeId))).write(
      RecipesCompanion(
        nutritionJson: drift.Value(nutritionJson),
        updatedAt: drift.Value(DateTime.now()),
      ),
    );
  }

  // ============ SEARCH ============

  /// Search recipes by title, description, ingredients, or notes
  Future<List<Recipe>> searchRecipes(String query, {String? cookbookId}) {
    final searchTerm = '%${query.toLowerCase()}%';
    final q = select(recipes)
      ..where((r) => r.deletedAt.isNull())
      ..where((r) =>
      r.title.lower().like(searchTerm) |
      r.description.lower().like(searchTerm) |
      r.notes.lower().like(searchTerm)
      );

    if (cookbookId != null) {
      q.where((r) => r.cookbookId.equals(cookbookId));
    }

    q.orderBy([(r) => OrderingTerm(expression: r.title)]);
    return q.get();
  }

  /// Get all recipes (excludes deleted)
  Future<List<Recipe>> getAllRecipes({String? cookbookId}) {
    final query = select(recipes)..where((r) => r.deletedAt.isNull());

    if (cookbookId != null) {
      query.where((r) => r.cookbookId.equals(cookbookId));
    }

    query.orderBy([(r) => OrderingTerm(expression: r.title)]);
    return query.get();
  }

  // ============ INGREDIENT QUERIES ============

  /// Watch ingredients for a recipe
  Stream<List<Ingredient>> watchIngredientsForRecipe(String recipeId) {
    return (select(ingredients)
      ..where((t) => t.recipeId.equals(recipeId))
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .watch();
  }

  /// Get ingredients for a recipe
  Future<List<Ingredient>> getIngredientsForRecipe(String recipeId) {
    return (select(ingredients)
      ..where((t) => t.recipeId.equals(recipeId))
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
  }

  /// Insert an ingredient
  Future<int> insertIngredient(IngredientsCompanion ingredient) {
    return into(ingredients).insert(ingredient);
  }

  /// Delete ingredients for a recipe
  Future<int> deleteIngredientsForRecipe(String recipeId) {
    return (delete(ingredients)..where((t) => t.recipeId.equals(recipeId))).go();
  }

  // ============ STEP QUERIES ============

  /// Watch uncategorized recipes (excludes deleted)
  Stream<List<Recipe>> watchUncategorizedRecipes(String cookbookId) {
    return (select(recipes)
      ..where((t) => t.cookbookId.equals(cookbookId))
      ..where((t) => t.courseId.isNull())
      ..where((t) => t.categoryId.isNull())
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.title)]))
        .watch();
  }

  /// Watch a single recipe
  Stream<Recipe?> watchRecipe(String id) {
    return (select(recipes)..where((t) => t.id.equals(id)))
        .watchSingleOrNull();
  }

  /// Get all recipes for a cookbook
  Future<List<Recipe>> getRecipesForCookbook(String cookbookId) {
    return (select(recipes)
      ..where((t) => t.cookbookId.equals(cookbookId))
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.title)]))
        .get();
  }

  /// Watch steps for a recipe
  Stream<List<Step>> watchStepsForRecipe(String recipeId) {
    return (select(steps)
      ..where((t) => t.recipeId.equals(recipeId))
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .watch();
  }

  /// Get steps for a recipe
  Future<List<Step>> getStepsForRecipe(String recipeId) {
    return (select(steps)
      ..where((t) => t.recipeId.equals(recipeId))
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
  }

  /// Insert a step
  Future<int> insertStep(StepsCompanion step) {
    return into(steps).insert(step);
  }

  /// Delete steps for a recipe
  Future<int> deleteStepsForRecipe(String recipeId) {
    return (delete(steps)..where((t) => t.recipeId.equals(recipeId))).go();
  }

  // ============ SOFT DELETE / TRASH ============

  /// Soft delete a recipe (move to trash)
  Future<int> softDeleteRecipe(String recipeId) {
    return (update(recipes)..where((r) => r.id.equals(recipeId)))
        .write(RecipesCompanion(
      deletedAt: Value(DateTime.now()),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Restore a recipe from trash. Deleting a cookbook sends its recipes to
  /// the trash with it; a recipe restored on its own into such a cookbook
  /// would show in no cookbook. Such a
  /// recipe goes into another cookbook of the user's (see [homeCookbookFor]).
  Future<int> restoreRecipe(String recipeId) => transaction(() async {
        final recipe = await (select(recipes)..where((r) => r.id.equals(recipeId))).getSingleOrNull();
        if (recipe == null) return 0;
        final home = await homeCookbookFor(recipe.cookbookId);
        return (update(recipes)..where((r) => r.id.equals(recipeId))).write(RecipesCompanion(
          cookbookId: home == recipe.cookbookId ? const Value.absent() : Value(home),
          deletedAt: const Value(null),
          updatedAt: Value(DateTime.now()),
        ));
      });

  /// [cookbookId] while that cookbook is still here; otherwise the user's
  /// own cookbook made first (the one every install starts with, unless it
  /// was deleted), or a new "My Recipes" when none is left.
  Future<String> homeCookbookFor(String cookbookId) async {
    final cookbooks = attachedDatabase.cookbooks;
    final here = await (attachedDatabase.select(cookbooks)
          ..where((c) => c.id.equals(cookbookId) & c.deletedAt.isNull()))
        .getSingleOrNull();
    if (here != null) return here.id;
    final own = await (attachedDatabase.select(cookbooks)
          ..where((c) => c.deletedAt.isNull() & c.sharedOwnerId.isNull())
          ..orderBy([(c) => OrderingTerm.asc(c.createdAt), (c) => OrderingTerm.asc(c.rowId)])
          ..limit(1))
        .getSingleOrNull();
    if (own != null) return own.id;
    final now = DateTime.now();
    final id = 'cookbook_${now.millisecondsSinceEpoch}';
    await attachedDatabase.into(cookbooks).insert(
          CookbooksCompanion.insert(id: id, name: AppText.current.defaultCookbookName, createdAt: Value(now), updatedAt: Value(now)),
        );
    return id;
  }

  /// Permanently delete a recipe and ALL related data (in a transaction).
  Future<void> permanentlyDeleteRecipe(String recipeId) async {
    await transaction(() async {
      await (delete(recipeTags)..where((rt) => rt.recipeId.equals(recipeId))).go();
      await (delete(recipeLinks)..where((rl) => rl.sourceRecipeId.equals(recipeId))).go();
      // Also remove links where this recipe is the TARGET of another recipe's link
      await (delete(recipeLinks)..where((rl) => rl.linkedRecipeId.equals(recipeId))).go();
      await (delete(ingredients)..where((i) => i.recipeId.equals(recipeId))).go();
      await (delete(steps)..where((s) => s.recipeId.equals(recipeId))).go();
      await (delete(recipes)..where((r) => r.id.equals(recipeId))).go();
      await SyncJournal.recordDeletion(attachedDatabase, SyncJournal.recipes, recipeId);
    });
  }

  /// Delete recipe (soft delete - moves to trash)
  Future<void> deleteRecipe(String recipeId) async {
    await softDeleteRecipe(recipeId);
  }

  /// Watch deleted recipes (for trash screen)
  Stream<List<Recipe>> watchDeletedRecipes() {
    final query = select(recipes)
      ..where((r) => r.deletedAt.isNotNull())
      ..orderBy([(r) => OrderingTerm.desc(r.deletedAt)]);
    return query.watch();
  }

  /// Empty trash (permanently delete all soft-deleted recipes and cookbooks).
  /// Never a recipe that is not in the trash: see CookbookDao.emptyCookbookTrash.
  /// With [only], nothing but what the user has seen there. Returns whether it
  /// is empty now.
  Future<bool> emptyTrash({({Set<String> cookbooks, Set<String> recipes})? only}) => transaction(() async {
        final db = attachedDatabase;
        await db.cookbookDao.emptyCookbookTrash(only: only);
        final deleted = await (select(recipes)..where((r) => r.deletedAt.isNotNull())).map((r) => r.id).get();
        var left = 0;
        for (final id in deleted) {
          if (only != null && !only.recipes.contains(id)) {
            left++;
          } else {
            await permanentlyDeleteRecipe(id);
          }
        }
        return left == 0 && (await (db.select(db.cookbooks)..where((c) => c.deletedAt.isNotNull())).get()).isEmpty;
      });

  /// Auto-cleanup: Delete recipes and cookbooks older than 30 days in trash.
  /// With a synced library only after a sync, so that what another device
  /// restored is back first.
  Future<void> cleanupOldDeletedRecipes() async {
    await transaction(() async {
      final cutoffDate = DateTime.now().subtract(const Duration(days: 30));
      await attachedDatabase.cookbookDao.emptyCookbookTrash(before: cutoffDate);

      final oldDeletedRecipes = await (select(recipes)
        ..where((r) => r.deletedAt.isNotNull())
        ..where((r) => r.deletedAt.isSmallerThanValue(cutoffDate))).get();

      for (final recipe in oldDeletedRecipes) {
        await permanentlyDeleteRecipe(recipe.id);
      }
    });
  }

  // ============ UPDATED METHODS WITH SOFT DELETE FILTER ============

  /// Watch all recipes (excludes deleted)
  Stream<List<Recipe>> watchAllRecipes(String cookbookId) {
    final query = select(recipes)
      ..where((r) => r.cookbookId.equals(cookbookId))
      ..where((r) => r.deletedAt.isNull())
      ..orderBy([(r) => OrderingTerm.desc(r.updatedAt)]);
    return query.watch();
  }

  /// Watch all recipes without cookbook filter (excludes deleted)
  Stream<List<Recipe>> watchAllRecipesGlobal() {
    final query = select(recipes)
      ..where((r) => r.deletedAt.isNull())
      ..orderBy([(r) => OrderingTerm.desc(r.updatedAt)]);
    return query.watch();
  }

  /// Watch favorite recipes (excludes deleted)
  Stream<List<Recipe>> watchFavoriteRecipes() {
    final query = select(recipes)
      ..where((r) => r.isFavorite.equals(true))
      ..where((r) => r.deletedAt.isNull())
      ..orderBy([(r) => OrderingTerm.desc(r.updatedAt)]);
    return query.watch();
  }

  /// Watch pinned recipes in every cookbook (excludes deleted), A to Z.
  Stream<List<Recipe>> watchPinnedRecipes() {
    return (select(recipes)
          ..where((r) => r.isPinned.equals(true))
          ..where((r) => r.deletedAt.isNull())
          ..orderBy([(r) => OrderingTerm(expression: r.title)]))
        .watch();
  }

  /// Watch recently viewed recipes without cookbook filter (excludes deleted)
  Stream<List<Recipe>> watchRecentlyViewedRecipes({int limit = 10}) {
    final query = select(recipes)
      ..where((r) => r.lastViewedAt.isNotNull())
      ..where((r) => r.deletedAt.isNull())
      ..orderBy([(r) => OrderingTerm.desc(r.lastViewedAt)])
      ..limit(limit);
    return query.watch();
  }

  /// Get recipe count for cookbook (excludes deleted)
  Future<int> getRecipeCountForCookbook(String cookbookId) async {
    final count = recipes.id.count();
    final query = selectOnly(recipes)
      ..addColumns([count])
      ..where(recipes.cookbookId.equals(cookbookId))
      ..where(recipes.deletedAt.isNull());

    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  // ============ PIN FUNCTIONALITY ============

  /// Pin a recipe
  Future<int> pinRecipe(String recipeId) {
    return (update(recipes)..where((r) => r.id.equals(recipeId)))
        .write(RecipesCompanion(
      isPinned: const Value(true),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Unpin a recipe
  Future<int> unpinRecipe(String recipeId) {
    return (update(recipes)..where((r) => r.id.equals(recipeId)))
        .write(RecipesCompanion(
      isPinned: const Value(false),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Get pinned recipes for a cookbook (requires cookbookId parameter)
  Future<List<Recipe>> getPinnedRecipes(String cookbookId) async {
    return (select(recipes)
      ..where((r) => r.cookbookId.equals(cookbookId))
      ..where((r) => r.isPinned.equals(true))
      ..where((r) => r.deletedAt.isNull()))
        .get();
  }

  /// Strips cook history, pair claim, and local importId when duplicating a recipe.
  static String? _stripDuplicateExtras(String? extrasJson) {
    final encoded = RecipeExtras.parse(extrasJson)
        .copyWith(cookLog: const [], removedCooks: const [], pair: () => null)
        .encode();
    if (encoded == null) return null;
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is Map<String, dynamic> && decoded.containsKey('importId')) {
        decoded.remove('importId');
        return decoded.isEmpty ? null : jsonEncode(decoded);
      }
    } catch (_) {}
    return encoded;
  }

  Future<void> duplicateRecipe(String recipeId, {String? newId, String? targetCookbookId}) async {
    final id = newId ?? 'recipe_${const Uuid().v4()}';
    await transaction(() async {
      // Get the original recipe
      final recipe = await getRecipeById(recipeId);
      if (recipe == null) throw Exception('Recipe not found');

      final isCopy = targetCookbookId == null || targetCookbookId == recipe.cookbookId;

      // Insert the duplicated recipe
      await insertRecipe(RecipesCompanion.insert(
        id: id,
        cookbookId: targetCookbookId ?? recipe.cookbookId,
        title: isCopy ? AppText.current.nameCopy(recipe.title) : recipe.title,
        description: Value(recipe.description),
        servings: Value(recipe.servings),
        prepTimeMinutes: Value(recipe.prepTimeMinutes),
        cookTimeMinutes: Value(recipe.cookTimeMinutes),
        sourceUrl: Value(recipe.sourceUrl),
        imagePath: Value(recipe.imagePath),
        courseId: Value(recipe.courseId),
        categoryId: Value(recipe.categoryId),
        rating: Value(recipe.rating),
        notes: Value(recipe.notes),
        nutritionJson: Value(recipe.nutritionJson),
        imageServerPath: Value(recipe.imageServerPath),
        // The photos, video and personal notes come along; the copy was never
        // cooked and must not inherit the original's pair claim or importId.
        extrasJson: Value(_stripDuplicateExtras(recipe.extrasJson)),
        isFavorite: const Value(false),
        isPinned: const Value(false),
      ));

      // Copy ingredients
      final ings = await getIngredientsForRecipe(recipeId);
      for (var i = 0; i < ings.length; i++) {
        final ing = ings[i];
        await insertIngredient(IngredientsCompanion.insert(
          id: '${id}_ing_$i',
          recipeId: id,
          sortOrder: ing.sortOrder,
          name: ing.name,
          amount: Value(ing.amount),
          unit: Value(ing.unit),
          notes: Value(ing.notes),
        ));
      }

      // Copy steps (preserving section header notes)
      final stps = await getStepsForRecipe(recipeId);
      for (var i = 0; i < stps.length; i++) {
        final stp = stps[i];
        await insertStep(StepsCompanion.insert(
          id: '${id}_step_$i',
          recipeId: id,
          sortOrder: stp.sortOrder,
          instruction: stp.instruction,
          durationMinutes: Value(stp.durationMinutes),
          imagePath: Value(stp.imagePath),
          imageServerPath: Value(stp.imageServerPath),
          notes: Value(stp.notes),
        ));
      }

      // Copy recipe tags
      final origTags = await (select(recipeTags)
        ..where((rt) => rt.recipeId.equals(recipeId)))
        .get();
      for (final rt in origTags) {
        await into(recipeTags).insert(
          RecipeTagsCompanion.insert(recipeId: id, tagId: rt.tagId),
          mode: InsertMode.insertOrIgnore,
        );
      }

      // Copy recipe links (ingredient→sub-recipe references)
      final origLinks = await (select(recipeLinks)
        ..where((l) => l.sourceRecipeId.equals(recipeId)))
        .get();

      if (origLinks.isNotEmpty) {
        // Build a map from old ingredient IDs to new ingredient IDs (by index/sortOrder)
        final ingIdMap = <String, String>{};
        for (var i = 0; i < ings.length; i++) {
          ingIdMap[ings[i].id] = '${id}_ing_$i';
        }

        for (final link in origLinks) {
          final newIngId = ingIdMap[link.ingredientId];
          if (newIngId == null) continue;

          await into(recipeLinks).insertOnConflictUpdate(RecipeLinksCompanion.insert(
            sourceRecipeId: id,
            ingredientId: newIngId,
            linkedRecipeId: link.linkedRecipeId,
            scale: Value(link.scale),
            sortOrder: Value(link.sortOrder),
          ));
        }
      }
    });
  }

  /// Toggle pin status (takes recipeId and new pin state)
  Future<void> togglePin(String recipeId, bool pinned) async {
    await (update(recipes)..where((r) => r.id.equals(recipeId)))
        .write(RecipesCompanion(
      isPinned: Value(pinned),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> moveToTrash(String recipeId) async {
    await softDeleteRecipe(recipeId);
  }

  // ============ RECIPE PAIRS (At home | Chef) ============

  /// Pairs [homeId] as the At home version and [chefId] as the Chef version
  /// in one transaction. Refuses pairing a recipe with itself or a missing /
  /// trashed recipe. Clears any previous partner's stale claim on both old
  /// partners inside the same transaction, and writes every affected row via
  /// [updateRecipeFields] so `updatedAt` stamps for sync.
  Future<void> pairRecipes(String homeId, String chefId) async {
    if (homeId.trim().isEmpty || chefId.trim().isEmpty) {
      throw ArgumentError('Recipe ids must not be empty');
    }
    if (homeId == chefId) {
      throw ArgumentError('Cannot pair a recipe with itself: $homeId');
    }
    await transaction(() async {
      final home = await getRecipeById(homeId);
      if (home == null) {
        throw StateError('Cannot pair missing or deleted recipe: $homeId');
      }
      final chef = await getRecipeById(chefId);
      if (chef == null) {
        throw StateError('Cannot pair missing or deleted recipe: $chefId');
      }

      final homeExtras = RecipeExtras.parse(home.extrasJson);
      final chefExtras = RecipeExtras.parse(chef.extrasJson);

      Future<void> clearOldPartner(String? oldPartnerId, String expectedWithId) async {
        if (oldPartnerId == null || oldPartnerId == homeId || oldPartnerId == chefId) {
          return;
        }
        final oldPartner = await getRecipeByIdIncludingDeleted(oldPartnerId);
        if (oldPartner == null) return;
        final oldExtras = RecipeExtras.parse(oldPartner.extrasJson);
        if (oldExtras.pair?.withId != expectedWithId) return;
        await updateRecipeFields(
          oldPartner.id,
          RecipesCompanion(extrasJson: Value(oldExtras.copyWith(pair: () => null).encode())),
        );
      }

      await clearOldPartner(homeExtras.pair?.withId, homeId);
      await clearOldPartner(chefExtras.pair?.withId, chefId);

      await updateRecipeFields(
        homeId,
        RecipesCompanion(
          extrasJson: Value(
            homeExtras
                .copyWith(pair: () => RecipePair(withId: chefId, role: PairRole.home))
                .encode(),
          ),
        ),
      );
      await updateRecipeFields(
        chefId,
        RecipesCompanion(
          extrasJson: Value(
            chefExtras
                .copyWith(pair: () => RecipePair(withId: homeId, role: PairRole.chef))
                .encode(),
          ),
        ),
      );
    });
  }

  /// Clears the pair claim on [recipeId] and on its named partner (if present
  /// and pointing back to [recipeId]) in one transaction, stamping `updatedAt`
  /// via [updateRecipeFields] so sync picks up both rows.
  Future<void> unpairRecipe(String recipeId) async {
    await transaction(() async {
      final recipe = await getRecipeByIdIncludingDeleted(recipeId);
      if (recipe == null) return;
      final extras = RecipeExtras.parse(recipe.extrasJson);
      final partnerId = extras.pair?.withId;
      if (extras.pair != null) {
        await updateRecipeFields(
          recipe.id,
          RecipesCompanion(extrasJson: Value(extras.copyWith(pair: () => null).encode())),
        );
      }
      if (partnerId != null && partnerId != recipe.id) {
        final partner = await getRecipeByIdIncludingDeleted(partnerId);
        if (partner == null) return;
        final partnerExtras = RecipeExtras.parse(partner.extrasJson);
        if (partnerExtras.pair?.withId == recipe.id) {
          await updateRecipeFields(
            partner.id,
            RecipesCompanion(extrasJson: Value(partnerExtras.copyWith(pair: () => null).encode())),
          );
        }
      }
    });
  }

  // ============ RECIPE LINKS (per-ingredient) ============

  /// Add a link from a specific ingredient to a recipe.
  /// Wrapped in a transaction to prevent race conditions when multiple
  /// links are added concurrently (e.g. editing 4 ingredients at once).
  Future<void> addIngredientRecipeLink(String sourceId, String ingredientId, String linkedId, {double scale = 1.0}) async {
    await transaction(() async {
      final existing = await (select(recipeLinks)
        ..where((l) => l.sourceRecipeId.equals(sourceId))
        ..where((l) => l.ingredientId.equals(ingredientId))
        ..orderBy([(l) => OrderingTerm.desc(l.sortOrder)])
        ..limit(1))
          .get();
      final nextOrder = existing.isEmpty ? 0 : existing.first.sortOrder + 1;

      await into(recipeLinks).insertOnConflictUpdate(RecipeLinksCompanion.insert(
        sourceRecipeId: sourceId,
        ingredientId: ingredientId,
        linkedRecipeId: linkedId,
        scale: drift.Value(scale),
        sortOrder: drift.Value(nextOrder),
      ));

      await (update(recipes)..where((r) => r.id.equals(sourceId)))
          .write(RecipesCompanion(updatedAt: drift.Value(DateTime.now())));
    });
  }

  /// Remove a link from a specific ingredient to a specific recipe
  Future<void> removeIngredientRecipeLink(String sourceId, String ingredientId, String linkedId) async {
    await transaction(() async {
      await (delete(recipeLinks)
        ..where((l) => l.sourceRecipeId.equals(sourceId))
        ..where((l) => l.ingredientId.equals(ingredientId))
        ..where((l) => l.linkedRecipeId.equals(linkedId)))
          .go();
      await _touch(sourceId);
    });
  }

  /// Links travel with their source recipe in sync, so it must look changed.
  Future<void> _touch(String recipeId) =>
      (update(recipes)..where((r) => r.id.equals(recipeId)))
          .write(RecipesCompanion(updatedAt: Value(DateTime.now())));

  /// Update the scale of an ingredient→recipe link
  Future<void> updateIngredientRecipeLinkScale(
      String sourceId,
      String ingredientId,
      String linkedId,
      double newScale,
      ) async {
    await transaction(() async {
      await (update(recipeLinks)
        ..where((l) => l.sourceRecipeId.equals(sourceId))
        ..where((l) => l.ingredientId.equals(ingredientId))
        ..where((l) => l.linkedRecipeId.equals(linkedId)))
          .write(RecipeLinksCompanion(scale: drift.Value(newScale)));
      await _touch(sourceId);
    });
  }

  /// Get linked recipes for a specific ingredient (with scale info)
  Future<List<RecipeLinkInfo>> getLinkedRecipesForIngredient(String sourceId, String ingredientId) async {
    final query = select(recipeLinks).join([
      innerJoin(recipes, recipes.id.equalsExp(recipeLinks.linkedRecipeId)),
    ])
      ..where(recipeLinks.sourceRecipeId.equals(sourceId))
      ..where(recipeLinks.ingredientId.equals(ingredientId))
      ..where(recipes.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(recipeLinks.sortOrder)]);

    final rows = await query.get();
    return rows.map((row) => RecipeLinkInfo(
      recipe: row.readTable(recipes),
      scale: row.readTable(recipeLinks).scale,
    )).toList();
  }

  /// Get all ingredient→recipe links for a source recipe as a map
  /// Returns Map<ingredientId, List<RecipeLinkInfo>> with scale info
  Future<Map<String, List<RecipeLinkInfo>>> getIngredientLinksMap(String sourceId) async {
    final query = select(recipeLinks).join([
      innerJoin(recipes, recipes.id.equalsExp(recipeLinks.linkedRecipeId)),
    ])
      ..where(recipeLinks.sourceRecipeId.equals(sourceId))
      ..where(recipes.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(recipeLinks.sortOrder)]);

    final rows = await query.get();
    final map = <String, List<RecipeLinkInfo>>{};
    for (final row in rows) {
      final link = row.readTable(recipeLinks);
      final recipe = row.readTable(recipes);
      map.putIfAbsent(link.ingredientId, () => []).add(
        RecipeLinkInfo(recipe: recipe, scale: link.scale),
      );
    }
    return map;
  }

  /// Get all linked recipes for a source recipe (flat deduplicated list)
  Future<List<Recipe>> getLinkedRecipes(String sourceId) async {
    final query = select(recipeLinks).join([
      innerJoin(recipes, recipes.id.equalsExp(recipeLinks.linkedRecipeId)),
    ])
      ..where(recipeLinks.sourceRecipeId.equals(sourceId))
      ..where(recipes.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(recipeLinks.sortOrder)]);

    final rows = await query.get();
    final seen = <String>{};
    final result = <Recipe>[];
    for (final row in rows) {
      final recipe = row.readTable(recipes);
      if (seen.add(recipe.id)) result.add(recipe);
    }
    return result;
  }

  /// Get ingredient IDs that have active links (for UI sorting)
  Future<Set<String>> getLinkedIngredientIds(String sourceId) async {
    final query = select(recipeLinks).join([
      innerJoin(recipes, recipes.id.equalsExp(recipeLinks.linkedRecipeId)),
    ])
      ..where(recipeLinks.sourceRecipeId.equals(sourceId))
      ..where(recipes.deletedAt.isNull());
    final rows = await query.get();
    return rows.map((row) => row.readTable(recipeLinks).ingredientId).toSet();
  }

  /// Count how many *other* recipes link to the given recipeId.
  /// Excludes the recipes in [excludeIds] (e.g. the recipe being deleted itself
  /// and its other sub-recipes that are also being deleted in the same batch).
  Future<int> countRecipesLinkingTo(String linkedRecipeId, {Set<String> excludeIds = const {}}) async {
    final links = await (select(recipeLinks)
      ..where((l) => l.linkedRecipeId.equals(linkedRecipeId)))
        .get();
    final sources = links.map((l) => l.sourceRecipeId).toSet();
    sources.removeAll(excludeIds);
    // Filter out soft-deleted source recipes
    if (sources.isEmpty) return 0;
    final stillAlive = await (select(recipes)
      ..where((r) => r.id.isIn(sources) & r.deletedAt.isNull()))
        .get();
    return stillAlive.length;
  }

  /// Get the IDs of all recipes that link to [linkedRecipeId] (excluding deleted ones).
  Future<List<String>> getRecipesLinkingTo(String linkedRecipeId) async {
    final links = await (select(recipeLinks)
      ..where((l) => l.linkedRecipeId.equals(linkedRecipeId)))
        .get();
    final sources = links.map((l) => l.sourceRecipeId).toSet();
    if (sources.isEmpty) return [];
    final stillAlive = await (select(recipes)
      ..where((r) => r.id.isIn(sources) & r.deletedAt.isNull()))
        .get();
    return stillAlive.map((r) => r.id).toList();
  }
}