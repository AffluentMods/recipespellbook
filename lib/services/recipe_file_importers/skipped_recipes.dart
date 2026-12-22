import 'dart:async';

/// Counts the recipes of a file that could not be read. An importer leaves a
/// damaged one out so the others still come in; the person who picked the
/// file is told how many are missing.
class SkippedRecipes {
  var _count = 0;

  /// Runs [body] and gives back how many recipes were skipped in it.
  static Future<(T, int)> count<T>(Future<T> Function() body) async {
    final skipped = SkippedRecipes();
    final result = await runZoned(body, zoneValues: {SkippedRecipes: skipped});
    return (result, skipped._count);
  }

  /// One recipe could not be read.
  static void add() => (Zone.current[SkippedRecipes] as SkippedRecipes?)?._count++;

  /// Starts again: the same file is read by another importer.
  static void reset() => (Zone.current[SkippedRecipes] as SkippedRecipes?)?._count = 0;
}
