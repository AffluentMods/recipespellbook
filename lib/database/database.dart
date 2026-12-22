import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'connection.dart';
import 'seeded_defaults.dart';
import 'sync_journal.dart';
import 'daos/category_dao.dart';
import 'daos/cookbook_dao.dart';
import 'daos/custom_taxonomy_dao.dart';
import 'daos/meal_plan_dao.dart';
import 'daos/recipe_dao.dart';
import 'daos/shopping_dao.dart';
import 'daos/tags_dao.dart';
import 'daos/usda_dao.dart';
import 'daos/user_docs_dao.dart';
import 'daos/user_ingredient_mappings_dao.dart';
import 'tables/categories.dart';
import 'tables/cookbooks.dart';
import 'tables/custom_categories.dart';
import 'tables/custom_courses.dart';
import 'tables/ingredients.dart';
import 'tables/meal_plans.dart';
import 'tables/recipe_links.dart';
import 'tables/recipe_tags.dart';
import 'tables/recipes.dart';
import 'tables/shopping_categories.dart';
import 'tables/shopping_list_items.dart';
import 'tables/shopping_lists.dart';
import 'tables/steps.dart';
import 'tables/usda_foods.dart';
import 'tables/user_docs.dart';
import 'tables/user_ingredient_mappings.dart';
import '../utils/app_text.dart';

export 'daos/category_dao.dart';
export 'daos/cookbook_dao.dart';
export 'daos/meal_plan_dao.dart';
export 'daos/recipe_dao.dart';
export 'daos/shopping_dao.dart';
export 'daos/usda_dao.dart';
export 'daos/user_docs_dao.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Cookbooks,
    Recipes,
    Ingredients,
    Steps,
    Categories,
    ShoppingCategories,
    ShoppingLists,
    CustomCourses,
    CustomCategories,
    ShoppingListItems,
    MealPlans,
    Tags,
    RecipeTags,
    RecipeLinks,
    UserIngredientMappings,
    UserDocs,
    // USDA Nutrition Tables
    UsdaFoods,
    IngredientUsdaMappings,
  ],
  daos: [
    CookbookDao,
    RecipeDao,
    CategoryDao,
    ShoppingDao,
    MealPlanDao,
    CustomTaxonomyDao,
    TagsDao,
    UserIngredientMappingsDao,
    UsdaDao,
    UserDocsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For tests: run against any executor (e.g. an in-memory database).
  @visibleForTesting
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => currentSchema;

  static const currentSchema = 15;


  // Accessors for DAOs
  @override
  CookbookDao get cookbookDao => CookbookDao(this);
  @override
  RecipeDao get recipeDao => RecipeDao(this);
  @override
  CategoryDao get categoryDao => CategoryDao(this);
  @override
  ShoppingDao get shoppingDao => ShoppingDao(this);
  @override
  MealPlanDao get mealPlanDao => MealPlanDao(this);
  @override
  CustomTaxonomyDao get customTaxonomyDao => CustomTaxonomyDao(this);
  @override
  UsdaDao get usdaDao => UsdaDao(this);
  @override
  UserDocsDao get userDocsDao => UserDocsDao(this);

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await _createIndexes();
        await _seedDefaultData();
      },
      beforeOpen: (details) async {
        await SyncJournal.ensureTables(this);
      },
      // Every step is safe to run again: the app can be closed halfway and
      // the new version is only recorded at the end.
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // RecipeLinks now includes ingredientId in primary key (per-ingredient linking)
          // Drop old table and recreate — old recipe-level links become per-ingredient
          // Note: createTable uses current Dart schema, which includes the scale column
          await m.deleteTable('recipe_links');
          await m.createTable(recipeLinks);
          // Re-seed default recipe links with ingredient IDs and scales
          await _reseedDefaultLinks();
        } else if (from < 3) {
          // Only ALTER if the table wasn't just recreated above (v1→v3 already has scale)
          // Add scale column to recipe_links (default 1.0)
          await _addColumn('recipe_links', 'scale REAL NOT NULL DEFAULT 1.0');
          // Update default links with proper scale values
          await _updateDefaultLinkScales();
        }
        if (from < 4) {
          // Add deletedAt column to all tables that support soft delete sync
          const tables = [
            'cookbooks', 'categories', 'custom_categories', 'custom_courses',
            'tags', 'shopping_categories', 'shopping_lists', 'shopping_list_items', 'meal_plans',
          ];
          for (final table in tables) {
            await _addColumn(table, 'deleted_at INTEGER');
          }
        }
        if (from < 5) {
          await _createIndexes();
        }
        if (from < 6) {
          // Section headers inside instructions: a step with notes == '__header__'
          // is a divider whose `instruction` holds the section title.
          await _addColumn('steps', 'notes TEXT');
        }
        if (from < 7) {
          // Live cookbook collaboration: cookbooks pulled in via a share carry
          // the owner's user id so they're excluded from the owner-only sync push.
          await _addColumn('cookbooks', 'shared_owner_id TEXT');
        }
        if (from < 8) {
          // Per-meal card colour override on the planner (nullable = meal-type
          // default). Stores a palette key, not a raw colour.
          await _addColumn('meal_plans', 'card_color TEXT');
        }
        if (from < 9) {
          // Local-first images: image_path renders locally; the cloud copy
          // lives in image_server_path (sync-only). Seed the new column from
          // rows whose image_path is server-shaped ("userId/hash.ext" —
          // exactly one slash, not an absolute or Windows path).
          await _addColumn('recipes', 'image_server_path TEXT');
          await customStatement(
            "UPDATE recipes SET image_server_path = image_path "
            "WHERE image_path IS NOT NULL "
            "AND image_path LIKE '%/%' "
            "AND image_path NOT LIKE '/%' "
            "AND image_path NOT LIKE '%/%/%' "
            "AND image_path NOT LIKE '%:\\%'",
          );
        }
        if (from < 11) {
          // Cookbook covers join the local-first split. Seeded the same way
          // as recipes: only a server-shaped image_path is a cloud copy.
          await _addColumn('cookbooks', 'image_server_path TEXT');
          await customStatement(
            "UPDATE cookbooks SET image_server_path = image_path "
            "WHERE image_path IS NOT NULL "
            "AND image_path LIKE '%/%' "
            "AND image_path NOT LIKE '/%' "
            "AND image_path NOT LIKE '%/%/%' "
            "AND image_path NOT LIKE '%:\\%'",
          );
        }
        if (from < 10) {
          // Step images join the local-first split: local file in image_path,
          // cloud copy (sync-only) in image_server_path. No seed needed —
          // step images were never uploaded before, so no server-shaped
          // step paths exist.
          await _addColumn('steps', 'image_server_path TEXT');
        }
        if (from < 12) {
          await _addPlannedServings(m);
        }
        if (from < 13) {
          // Community cookbook updates: where a downloaded cookbook came
          // from, the version it is based on, a newer version waiting, and
          // the per-recipe fingerprints that keep the user's edits safe.
          // All nullable: existing cookbooks simply have no source.
          // Checks each column first, so the step is safe to run twice.
          final have = (await customSelect('PRAGMA table_info(cookbooks)').get())
              .map((r) => r.read<String>('name'))
              .toSet();
          for (final column in const [
            'community_source_id TEXT',
            'community_source_version INTEGER',
            'community_update_version INTEGER',
            'community_manifest TEXT',
          ]) {
            if (!have.contains(column.split(' ').first)) {
              await customStatement('ALTER TABLE cookbooks ADD COLUMN $column');
            }
          }
        }
        if (from < 14) {
          // Backfill indexes that previously only ran on upgrades from <5, plus
          // recipe_id / tag_id lookup indexes for fresh and upgraded installs.
          await _createIndexes();
        }
        if (from < 15) {
          // Extra photos, video link and cooking log on a recipe, and the
          // personal documents (menus, favorite items, saved filters).
          // Safe to run twice.
          final have = (await customSelect('PRAGMA table_info(recipes)').get())
              .map((r) => r.read<String>('name'))
              .toSet();
          if (have.isNotEmpty && !have.contains('extras_json')) {
            await customStatement('ALTER TABLE recipes ADD COLUMN extras_json TEXT');
          }
          await m.createTable(userDocs);
        }
      },
    );
  }

  /// Adds a column unless the table has it already (or does not exist).
  /// [definition] starts with the column's name.
  Future<void> _addColumn(String table, String definition) async {
    final columns = await customSelect("PRAGMA table_info('$table')").get();
    if (columns.isEmpty) return;
    final name = definition.split(' ').first;
    if (columns.any((c) => c.read<String>('name') == name)) return;
    await customStatement('ALTER TABLE $table ADD COLUMN $definition');
  }

  /// Creates all secondary indexes (idempotent; checks table existence so
  /// partial-schema test migrations and older DBs never fail).
  Future<void> _createIndexes() async {
    final tables = (await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    ).get())
        .map((r) => r.read<String>('name'))
        .toSet();

    Future<void> ensureIndex(String table, String sql) async {
      if (tables.contains(table)) await customStatement(sql);
    }

    await ensureIndex(
      'recipes',
      'CREATE INDEX IF NOT EXISTS idx_recipes_cookbook_deleted ON recipes (cookbook_id, deleted_at)',
    );
    await ensureIndex(
      'recipes',
      'CREATE INDEX IF NOT EXISTS idx_recipes_favorite ON recipes (is_favorite) WHERE is_favorite = 1',
    );
    await ensureIndex(
      'recipes',
      'CREATE INDEX IF NOT EXISTS idx_recipes_updated ON recipes (updated_at)',
    );
    await ensureIndex(
      'recipes',
      'CREATE INDEX IF NOT EXISTS idx_recipes_deleted_at ON recipes (deleted_at) WHERE deleted_at IS NOT NULL',
    );
    await ensureIndex(
      'ingredients',
      'CREATE INDEX IF NOT EXISTS idx_ingredients_recipe ON ingredients (recipe_id)',
    );
    await ensureIndex(
      'steps',
      'CREATE INDEX IF NOT EXISTS idx_steps_recipe ON steps (recipe_id)',
    );
    await ensureIndex(
      'recipe_tags',
      'CREATE INDEX IF NOT EXISTS idx_recipe_tags_recipe ON recipe_tags (recipe_id)',
    );
    await ensureIndex(
      'recipe_tags',
      'CREATE INDEX IF NOT EXISTS idx_recipe_tags_tag ON recipe_tags (tag_id)',
    );
    await ensureIndex(
      'recipe_links',
      'CREATE INDEX IF NOT EXISTS idx_recipe_links_source ON recipe_links (source_recipe_id)',
    );
    await ensureIndex(
      'recipe_links',
      'CREATE INDEX IF NOT EXISTS idx_recipe_links_linked ON recipe_links (linked_recipe_id)',
    );
    await ensureIndex(
      'shopping_list_items',
      'CREATE INDEX IF NOT EXISTS idx_shopping_items_list ON shopping_list_items (list_id)',
    );
    await ensureIndex(
      'meal_plans',
      'CREATE INDEX IF NOT EXISTS idx_meal_plans_date ON meal_plans (date)',
    );
    await ensureIndex(
      'meal_plans',
      'CREATE INDEX IF NOT EXISTS idx_meal_plans_recipe ON meal_plans (recipe_id)',
    );
  }

  /// Schema 12: how many people a planned meal is for (nullable: as many as
  /// the recipe serves). Existing meals keep null and so read exactly as
  /// before. Checks the table first, so the step stands on its own whatever
  /// state an older database is in and is safe to run twice.
  Future<void> _addPlannedServings(Migrator m) async {
    final columns = await customSelect("PRAGMA table_info('meal_plans')").get();
    if (columns.isEmpty) {
      // No planner table at all: make the current one, servings included.
      await m.createTable(mealPlans);
      return;
    }
    if (columns.any((c) => c.read<String>('name') == 'servings')) return;
    await customStatement('ALTER TABLE meal_plans ADD COLUMN servings INTEGER');
  }

  /// Re-seed default recipe links after schema migration (v1 → v2)
  Future<void> _reseedDefaultLinks() async {
    try {
      // White Pizza: pizza dough ball → Pizza Dough (half the recipe)
      await into(recipeLinks).insertOnConflictUpdate(RecipeLinksCompanion.insert(
        sourceRecipeId: 'default_white_pizza',
        ingredientId: 'default_white_pizza_ing_0',
        linkedRecipeId: 'default_pizza_dough',
        scale: const Value(0.5),
      ));
      // White Pizza: white pizza sauce → White Pizza Sauce (full recipe)
      await into(recipeLinks).insertOnConflictUpdate(RecipeLinksCompanion.insert(
        sourceRecipeId: 'default_white_pizza',
        ingredientId: 'default_white_pizza_ing_11',
        linkedRecipeId: 'default_white_pizza_sauce',
        scale: const Value(1.0),
      ));
      // Lomo Saltado: béarnaise sauce → Béarnaise Sauce (quarter for serving)
      await into(recipeLinks).insertOnConflictUpdate(RecipeLinksCompanion.insert(
        sourceRecipeId: 'default_lomo_saltado',
        ingredientId: 'default_lomo_saltado_ing_17',
        linkedRecipeId: 'default_bearnaise_sauce',
        scale: const Value(0.25),
      ));
    } catch (_) {
      // Best-effort — recipes may not exist if user deleted them
    }
  }

  /// Update existing default links with proper scale values (v2 → v3)
  Future<void> _updateDefaultLinkScales() async {
    try {
      // Pizza dough: White Pizza uses 1 of 2 dough balls → 0.5
      await customStatement(
        "UPDATE recipe_links SET scale = 0.5 "
            "WHERE source_recipe_id = 'default_white_pizza' "
            "AND ingredient_id = 'default_white_pizza_ing_0' "
            "AND linked_recipe_id = 'default_pizza_dough'",
      );
      // Béarnaise: Lomo uses ~¼ of the sauce → 0.25
      await customStatement(
        "UPDATE recipe_links SET scale = 0.25 "
            "WHERE source_recipe_id = 'default_lomo_saltado' "
            "AND ingredient_id = 'default_lomo_saltado_ing_17' "
            "AND linked_recipe_id = 'default_bearnaise_sauce'",
      );
    } catch (_) {
      // Best-effort — links may not exist
    }
  }

  /// Delete ALL user-created data (for "Delete Account" feature).
  /// Preserves USDA nutrition reference data.
  /// Re-seeds default cookbook, categories, shopping list after clearing.
  Future<void> deleteAllUserData() async {
    await transaction(() async {
      // Delete in dependency order (children first)
      await delete(recipeLinks).go();
      await delete(recipeTags).go();
      await delete(ingredients).go();
      await delete(steps).go();
      await delete(mealPlans).go();
      await delete(shoppingListItems).go();
      await delete(shoppingLists).go();
      await delete(recipes).go();
      await delete(cookbooks).go();
      await delete(categories).go();
      await delete(tags).go();
      await delete(customCourses).go();
      await delete(customCategories).go();
      await delete(shoppingCategories).go();
      await delete(userIngredientMappings).go();
      await delete(userDocs).go();
      // Note: UsdaFoods + IngredientUsdaMappings are reference data — keep them

      // Re-seed defaults so the app isn't empty
      await _seedDefaultData();
    });
  }

  /// Delete local recipe/cookbook data but keep shopping lists intact.
  /// Used by "Delete Local Data" in settings. Runs in a transaction so
  /// it either fully completes or fully rolls back — no half-deleted state.
  Future<void> deleteLocalRecipeData() async {
    await transaction(() async {
      // Delete in dependency order (children first)
      await delete(recipeLinks).go();
      await delete(recipeTags).go();
      await delete(userIngredientMappings).go();
      await delete(ingredients).go();
      await delete(steps).go();
      await delete(mealPlans).go();
      await delete(recipes).go();
      await delete(cookbooks).go();
      await delete(categories).go();
      await delete(tags).go();
      await delete(customCourses).go();
      await delete(customCategories).go();

      // Clear shopping items but keep the default list container
      await delete(shoppingListItems).go();
      await (delete(shoppingLists)
            ..where((t) => t.id.equals('list_default').not()))
          .go();

      // Re-seed defaults so the app has a starter cookbook, categories, etc.
      await _seedDefaultData();
    });
  }

  Future<void> _seedDefaultData() async {
    // NOTE: every insert here uses insertOrIgnore. This seeder runs on
    // first launch AND after the reset flows (deleteAllUserData /
    // deleteLocalRecipeData) — some of which intentionally keep tables
    // like shopping_categories. A plain insert then hits a UNIQUE
    // constraint, which aborts the surrounding reset TRANSACTION and
    // silently rolls the whole wipe back ("delete all data" appearing
    // to do nothing). insertOrIgnore makes reseeding safe over any
    // existing state.

    // Default cookbook
    await into(cookbooks).insert(
      CookbooksCompanion.insert(
        id: SeededDefaults.starterCookbookId,
        name: AppText.current.defaultCookbookName,
      ),
      mode: InsertMode.insertOrIgnore,
    );

    // Default categories, tags and aisles. Dated as untouched: on the first
    // sync of a new install they never take the place of what the user
    // changed (or deleted) on another device.
    await TagsDao(this).seedDefaultTags(install: true);

    for (final (id, name, sortOrder) in SeededDefaults.categories) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          id: id,
          name: name,
          sortOrder: Value(sortOrder),
          isDefault: const Value(true),
          createdAt: Value(SeededDefaults.epoch),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }

    for (final (id, name, sortOrder) in SeededDefaults.shoppingCategories) {
      await into(shoppingCategories).insert(
        ShoppingCategoriesCompanion.insert(
          id: id,
          name: name,
          sortOrder: Value(sortOrder),
          isDefault: const Value(true),
          createdAt: Value(SeededDefaults.epoch),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }

    // Default shopping list
    await into(shoppingLists).insert(
      ShoppingListsCompanion.insert(
        id: SeededDefaults.defaultListId,
        name: 'Shopping List',
        isDefault: const Value(true),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }
}

QueryExecutor _openConnection() => openConnection(AppDatabase.currentSchema);