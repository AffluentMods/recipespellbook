import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database.dart';
import '../models/recipe_extras.dart';
import '../models/recipe_pair.dart';
import 'database_provider.dart';

/// Goes up a short while after recipes change, so a bulk import counts once.
class _RecipesChanged extends Notifier<int> {
  static const _settle = Duration(milliseconds: 100);

  @override
  int build() {
    final db = ref.watch(databaseProvider);
    Timer? timer;
    final sub = db
        .tableUpdates(TableUpdateQuery.onTable(db.recipes))
        .listen((_) {
      timer?.cancel();
      timer = Timer(_settle, () => state++);
    });
    ref.onDispose(() {
      timer?.cancel();
      sub.cancel();
    });
    return 0;
  }
}

final _recipesChangedProvider = NotifierProvider<_RecipesChanged, int>(_RecipesChanged.new);

/// Loads all non-deleted recipes whose `extras_json` contains `"pair"`,
/// parses their claims, and resolves only valid mutual pairs.
Future<Map<String, ResolvedRecipePair>> loadRecipePairs(AppDatabase db) async {
  final query = db.selectOnly(db.recipes)
    ..addColumns([db.recipes.id, db.recipes.extrasJson])
    ..where(
      db.recipes.deletedAt.isNull() & db.recipes.extrasJson.like('%"pair"%'),
    );
  final rows = await query.get();
  final claims = <String, RecipePair>{};
  for (final row in rows) {
    final id = row.read(db.recipes.id);
    final raw = row.read(db.recipes.extrasJson);
    if (id == null || raw == null) continue;
    final pair = RecipeExtras.parse(raw).pair;
    if (pair != null) claims[id] = pair;
  }
  return resolveRecipePairs(claims);
}

/// Library-wide map of every valid "At home | Chef" recipe pair. Shared by
/// screens and cards; re-queries only recipes whose `extras_json` carries a
/// `"pair"` key whenever the recipes table changes.
final recipePairsProvider = FutureProvider<Map<String, ResolvedRecipePair>>((ref) {
  ref.watch(_recipesChangedProvider);
  return loadRecipePairs(ref.watch(databaseProvider));
});
