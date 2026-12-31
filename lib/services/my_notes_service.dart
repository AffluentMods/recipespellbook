import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database.dart';
import '../models/recipe_extras.dart';
import '../providers/database_provider.dart';
import 'collab_service.dart';

final myNotesProvider = Provider<MyNotesService>((ref) => MyNotesService(
      ref.watch(recipeDaoProvider),
      onChanged: () {
        ref.read(myNotesRevisionProvider.notifier).state++;
      },
    ));

/// Goes up whenever personal notes are saved or cleared, so an open recipe
/// screen reads them again immediately.
final myNotesRevisionProvider = StateProvider<int>((ref) => 0);

/// Personal per-recipe notes kept inside `recipes.extras_json` (`myNotes`),
/// separate from `recipes.notes` so cookbook updates never overwrite what the
/// user typed.
class MyNotesService {
  MyNotesService(this._dao, {this.onChanged});

  final RecipeDao _dao;
  final void Function()? onChanged;

  /// Updates only `extras.myNotes` for [recipeId] inside a transaction.
  /// Empty or whitespace-only [text] clears `myNotes` to null.
  /// Returns the normalized text saved, or null when cleared or missing.
  ///
  /// For the user's own cookbooks, updates via `updateRecipeFields` (stamping
  /// `updatedAt`) so `myNotes` syncs across the user's own devices. For shared
  /// cookbooks (`sharedOwnerId != null` or collab membership), `myNotes` is
  /// strictly personal and is never pushed to shared cookbooks: it writes only
  /// `extrasJson` without marking the recipe dirty or bumping `updatedAt`, so
  /// shared pushes never leak it and owner updates keep it intact.
  Future<String?> save(String recipeId, String? text) async {
    final cleaned = _clean(text);
    Recipe? recipe;
    await _dao.transaction(() async {
      recipe = await _dao.getRecipeById(recipeId);
      if (recipe == null) return;
      final extras = RecipeExtras.parse(recipe!.extrasJson);
      final encoded = extras.copyWith(myNotes: () => cleaned).encode();
      final cookbook = await (_dao.select(_dao.cookbooks)
            ..where((c) => c.id.equals(recipe!.cookbookId)))
          .getSingleOrNull();
      final isShared = cookbook?.sharedOwnerId != null ||
          CollabService.instance.isCollabCookbook(recipe!.cookbookId);
      if (isShared) {
        await (_dao.update(_dao.recipes)..where((r) => r.id.equals(recipeId)))
            .write(RecipesCompanion(extrasJson: Value(encoded)));
      } else {
        await _dao.updateRecipeFields(
          recipeId,
          RecipesCompanion(extrasJson: Value(encoded)),
        );
      }
    });
    if (recipe == null) return null;
    onChanged?.call();
    return cleaned;
  }

  static String? _clean(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
