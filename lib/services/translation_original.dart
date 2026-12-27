import 'package:drift/drift.dart';

import '../database/database.dart';
import '../models/recipe_extras.dart';
import 'collab_service.dart';

/// The text a recipe had before a translation was saved over it, which is
/// kept in [RecipeExtras.original], and the way back to it.
abstract final class TranslationOriginal {
  static bool isKept(Recipe recipe) => RecipeExtras.parse(recipe.extrasJson).original != null;

  /// Original ingredient names keyed by ingredient id when a translation was
  /// saved over [recipe], so ingredient emojis stay tied to the original food.
  static Map<String, String> ingredientNames(Recipe recipe) {
    final original = RecipeExtras.parse(recipe.extrasJson).original;
    if (original == null) return const {};
    final out = <String, String>{};
    for (final row in _rows(original['ingredients'], 'name')) {
      final id = row['id'];
      final name = row['name'];
      if (id is String && id.isNotEmpty && name is String && name.isNotEmpty) {
        out[id] = name;
      }
    }
    return out;
  }

  /// What `extras_json` of [recipe] holds once its text is kept. A recipe
  /// that was translated before keeps the text it had first.
  static String? keep(Recipe recipe, List<Ingredient> ingredients, List<Step> steps) {
    final extras = RecipeExtras.parse(recipe.extrasJson);
    if (extras.original != null) return recipe.extrasJson;
    return extras
        .copyWith(
          original: () => {
            'title': recipe.title,
            if (recipe.description != null) 'description': recipe.description,
            if (recipe.notes != null) 'notes': recipe.notes,
            'ingredients': [
              for (final row in ingredients)
                {
                  'id': row.id,
                  if (row.amount != null) 'amount': row.amount,
                  if (row.unit != null) 'unit': row.unit,
                  'name': row.name,
                  if (row.notes != null) 'notes': row.notes,
                },
            ],
            'steps': [
              for (final row in steps)
                {
                  'id': row.id,
                  'instruction': row.instruction,
                  if (row.durationMinutes != null) 'durationMinutes': row.durationMinutes,
                  if (row.notes != null) 'notes': row.notes,
                },
            ],
          },
        )
        .encode();
  }

  /// Gives the recipe with [recipeId] its text back. False when none is kept.
  ///
  /// Amounts, times and photos stay as they are now. Only when the rows are
  /// not the ones that were translated (rows were added or removed and the
  /// recipe saved again), the ingredients and steps are put back as they were.
  static Future<bool> restore(AppDatabase db, String recipeId) async {
    final recipe = await db.recipeDao.getRecipeById(recipeId);
    if (recipe == null) return false;
    final extras = RecipeExtras.parse(recipe.extrasJson);
    final original = extras.original;
    final title = original?['title'];
    if (original == null || title is! String || title.isEmpty) return false;

    await db.transaction(() async {
      await (db.update(db.recipes)..where((r) => r.id.equals(recipeId))).write(RecipesCompanion(
        title: Value(title),
        description: Value(_text(original['description'])),
        notes: Value(_text(original['notes'])),
        extrasJson: Value(extras.copyWith(original: () => null).encode()),
        updatedAt: Value(DateTime.now()),
      ));

      final ingredients = await db.recipeDao.getIngredientsForRecipe(recipeId);
      final ingredientRows = _rows(original['ingredients'], 'name');
      final sameIngredients = _pairs(ingredientRows, [for (final row in ingredients) row.id]);
      if (sameIngredients != null) {
        for (final (row, id) in sameIngredients) {
          await (db.update(db.ingredients)..where((i) => i.id.equals(id))).write(IngredientsCompanion(
            name: Value(row['name'] as String),
            unit: Value(_text(row['unit'])),
            notes: Value(_text(row['notes'])),
          ));
        }
      } else {
        await db.recipeDao.deleteIngredientsForRecipe(recipeId);
        for (final (index, row) in ingredientRows.indexed) {
          await db.recipeDao.insertIngredient(IngredientsCompanion.insert(
            id: _rowId(row, recipeId, index),
            recipeId: recipeId,
            sortOrder: index,
            name: row['name'] as String,
            amount: Value(_text(row['amount'])),
            unit: Value(_text(row['unit'])),
            notes: Value(_text(row['notes'])),
          ));
        }
      }

      final steps = await db.recipeDao.getStepsForRecipe(recipeId);
      final stepRows = _rows(original['steps'], 'instruction');
      final sameSteps = _pairs(stepRows, [for (final row in steps) row.id]);
      if (sameSteps != null) {
        for (final (row, id) in sameSteps) {
          await (db.update(db.steps)..where((s) => s.id.equals(id))).write(
              StepsCompanion(instruction: Value(row['instruction'] as String), notes: Value(_text(row['notes']))));
        }
      } else {
        await db.recipeDao.deleteStepsForRecipe(recipeId);
        for (final (index, row) in stepRows.indexed) {
          final minutes = row['durationMinutes'];
          final photo = index < steps.length ? steps[index] : null;
          await db.recipeDao.insertStep(StepsCompanion.insert(
            id: _rowId(row, recipeId, index),
            recipeId: recipeId,
            sortOrder: index,
            instruction: row['instruction'] as String,
            durationMinutes: Value(minutes is int ? minutes : null),
            notes: Value(_text(row['notes'])),
            imagePath: Value(photo?.imagePath),
            imageServerPath: Value(photo?.imageServerPath),
          ));
        }
      }
    });

    if (CollabService.instance.canEditCookbook(recipe.cookbookId)) {
      await CollabService.instance.markRecipeDirty(recipeId);
    }
    return true;
  }

  /// Each kept row with the id of the row it belongs to now: the same id, or
  /// the same place where saving the recipe gave all rows new ones. Null when
  /// the rows are not the same any more.
  static List<(Map, String)>? _pairs(List<Map> kept, List<String> ids) {
    if (kept.length != ids.length) return null;
    final known = ids.toSet();
    final byId = kept.every((row) => known.contains(row['id']));
    return [for (final (i, row) in kept.indexed) (row, byId ? row['id'] as String : ids[i])];
  }

  static List<Map> _rows(Object? rows, String text) => rows is! List
      ? const []
      : [
          for (final row in rows)
            if (row is Map && row[text] is String) row,
        ];

  static String _rowId(Map row, String recipeId, int index) {
    final id = row['id'];
    return id is String && id.isNotEmpty ? id : '${recipeId}_original_$index';
  }

  static String? _text(Object? value) => value is String ? value : null;
}
