import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../database/database.dart';
import '../models/recipe_extras.dart';
import '../providers/database_provider.dart';
import '../providers/pantry_cooking_provider.dart' show cookHistoryProvider;
import 'collab_service.dart';
import 'cook_history_service.dart';

final cookingLogProvider = Provider<CookingLog>((ref) => CookingLog(
      ref.watch(recipeDaoProvider),
      onChanged: () {
        ref.invalidate(cookHistoryProvider);
        ref.read(cookingLogRevisionProvider.notifier).state++;
      },
    ));

/// Goes up whenever an entry is added, changed or deleted, so an open recipe
/// reads its log again.
final cookingLogRevisionProvider = StateProvider<int>((ref) => 0);

/// The times a recipe was cooked, kept with the recipe (and synced with it).
/// The history the dinner suggestions read follows along.
class CookingLog {
  CookingLog(this._dao, {this.onChanged});

  final RecipeDao _dao;
  final void Function()? onChanged;

  /// Note that [recipeId] was cooked [at] (now by default).
  Future<CookEntry> add(String recipeId, {DateTime? at, String? note}) async {
    final entry = CookEntry(id: const Uuid().v4(), at: at ?? DateTime.now(), note: _clean(note));
    await _change(recipeId, (log) => [...log, entry], adding: true);
    return entry;
  }

  Future<void> update(String recipeId, CookEntry entry) => _change(
        recipeId,
        (log) => [
          for (final e in log)
            e.id == entry.id ? CookEntry(id: e.id, at: entry.at, note: _clean(entry.note)) : e,
        ],
      );

  Future<void> remove(String recipeId, String entryId) =>
      _change(recipeId, (log) => log.where((e) => e.id != entryId).toList());

  static String? _clean(String? note) {
    final text = note?.trim() ?? '';
    return text.isEmpty ? null : text;
  }

  Future<void> _change(
    String recipeId,
    List<CookEntry> Function(List<CookEntry>) change, {
    bool adding = false,
  }) async {
    Recipe? recipe;
    var log = <CookEntry>[];
    await _dao.transaction(() async {
      recipe = await _dao.getRecipeById(recipeId);
      if (recipe == null) return;
      final extras = RecipeExtras.parse(recipe!.extrasJson);
      log = change(extras.cookLog)..sort((a, b) => a.at.compareTo(b.at));
      final kept = {for (final e in log) e.id};
      final removed = [...extras.removedCooks, for (final e in extras.cookLog) if (!kept.contains(e.id)) e.id];
      await _dao.updateRecipeFields(
        recipeId,
        RecipesCompanion(extrasJson: Value(extras.copyWith(cookLog: log, removedCooks: removed).encode())),
      );
    });
    if (recipe == null) return;
    // In a shared cookbook the next pull would take the entry away again.
    if (CollabService.instance.canEditCookbook(recipe!.cookbookId)) {
      await CollabService.instance.markRecipeDirty(recipeId);
    }
    if (log.isEmpty) {
      await CookHistoryService.forget(recipeId);
    } else {
      // The history may know of a later time than the log does (cooked before
      // there was one): an entry for an earlier day leaves that alone.
      final known = adding ? (await CookHistoryService.lastCooked())[recipeId] : null;
      if (known == null || known.isBefore(log.last.at)) {
        await CookHistoryService.recordCooked(recipeId, at: log.last.at);
      }
    }
    onChanged?.call();
  }
}
