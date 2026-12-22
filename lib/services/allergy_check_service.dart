/// Checks whole recipes against the allergies of the user.
library;

import 'package:drift/drift.dart' show QueryRow, Variable;
import 'package:flutter/foundation.dart';

import '../data/allergen_data.dart';
import '../data/ingredient_translations.dart';
import '../database/database.dart';
import 'allergen_detector.dart';
import 'pantry_cooking_service.dart' show ingredientHeaderMarker;

typedef AllergyLine = ({String name, String? notes});

enum AllergyStatus {
  found,

  /// Every line was read and none names an allergen. Labels still decide.
  nothingFound,

  /// There is nothing to go by, so nothing may be promised.
  notChecked,
}

class AllergyCheck {
  const AllergyCheck({required this.found, required this.complete});

  /// Each allergen with the ingredients it is in, in recipe order.
  final Map<Allergen, List<String>> found;

  /// False when a line or a linked recipe could not be read.
  final bool complete;

  AllergyStatus get status => found.isNotEmpty
      ? AllergyStatus.found
      : complete
          ? AllergyStatus.nothingFound
          : AllergyStatus.notChecked;
}

/// Checks the lines of one recipe, and of the recipes [linked] in it. A linked
/// recipe without lines could not be read. Each may be in its own language.
AllergyCheck checkAllergies(
  Iterable<AllergyLine> lines, {
  required Iterable<Allergen> among,
  required String appLanguage,
  List<List<AllergyLine>> linked = const [],
}) {
  final found = <Allergen, List<String>>{};
  var complete = true;
  for (final recipe in [lines, ...linked]) {
    if (!_checkRecipe(recipe, found, among: among, appLanguage: appLanguage)) complete = false;
  }
  // In the order of the user's own list, so it reads the same everywhere.
  return AllergyCheck(
    found: {
      for (final allergen in among)
        if (found[allergen] case final names?) allergen: names,
    },
    complete: complete,
  );
}

/// Adds what is in [lines] to [found]. False when not all could be read.
bool _checkRecipe(
  Iterable<AllergyLine> lines,
  Map<Allergen, List<String>> found, {
  required Iterable<Allergen> among,
  required String appLanguage,
}) {
  final real = [
    for (final line in lines)
      if (line.notes != ingredientHeaderMarker && line.name.trim().isNotEmpty) line,
  ];
  final language = ingredientLanguageOf([for (final line in real) line.name], appLanguage: appLanguage);
  var complete = real.isNotEmpty;
  for (final line in real) {
    for (final allergen in AllergenDetector.allergensIn(line.name, notes: line.notes, among: among, language: language)) {
      final names = found[allergen] ??= [];
      if (!names.contains(line.name.trim())) names.add(line.name.trim());
    }
    if (complete && !AllergenDetector.canRead('${line.name} ${line.notes ?? ''}')) complete = false;
  }
  return complete;
}

/// The lines of every recipe linked in [recipeId], and in those recipes.
/// The recipe's own lines are left out: the screen has them in hand.
Future<List<List<AllergyLine>>> linkedAllergyLines(AppDatabase db, String recipeId) async {
  final seen = {recipeId};
  var level = {recipeId};
  final recipes = <List<AllergyLine>>[];
  while (level.isNotEmpty) {
    final next = <String>{};
    for (final id in level) {
      final links = await (db.select(db.recipeLinks)..where((l) => l.sourceRecipeId.equals(id))).get();
      next.addAll([
        for (final link in links)
          if (seen.add(link.linkedRecipeId)) link.linkedRecipeId,
      ]);
    }
    for (final id in next) {
      final rows = await (db.select(db.ingredients)..where((i) => i.recipeId.equals(id))).get();
      recipes.add([for (final r in rows) (name: r.name, notes: r.notes)]);
    }
    level = next;
  }
  return recipes;
}

/// What is known about every recipe in the library: the allergens [found] in
/// it, and the recipes that were read to the last line and are [clear] of all.
/// A recipe in neither could not be checked.
typedef LibraryAllergies = ({Map<String, List<Allergen>> found, Set<String> clear});

typedef _Checked = ({List<Allergen> found, bool complete});

/// The allergens of every recipe in the library. Recipes that did not change
/// are never looked at again, so an edit costs one recipe and not all.
class RecipeAllergyIndex {
  RecipeAllergyIndex({required this.allergies, required this.appLanguage});

  final List<Allergen> allergies;
  final String appLanguage;

  static const _lineBreak = '\u001e';
  static const _notesBreak = '\u001f';

  /// Above this many changed recipes the work leaves the interface thread.
  static const _batch = 150;

  final _own = <String, (String content, _Checked result)>{};

  /// How many recipes the last [load] had to read.
  @visibleForTesting
  int lastChecked = 0;

  Future<LibraryAllergies> load(AppDatabase db) async {
    if (allergies.isEmpty) return (found: const <String, List<Allergen>>{}, clear: const <String>{});
    // One row per recipe instead of one per ingredient.
    final rows = await db.customSelect(
      "SELECT recipe_id, group_concat(name || char(31) || ifnull(notes, ''), char(30)) AS lines "
      "FROM ingredients WHERE notes IS NULL OR notes <> ? GROUP BY recipe_id",
      variables: [const Variable<String>(ingredientHeaderMarker)],
    ).get();
    final links = await db.customSelect('SELECT DISTINCT source_recipe_id AS source, linked_recipe_id AS linked FROM recipe_links').get();

    final contents = {for (final QueryRow row in rows) row.read<String>('recipe_id'): row.read<String>('lines')};
    _own.removeWhere((id, _) => !contents.containsKey(id));
    final changed = {
      for (final MapEntry(key: id, value: content) in contents.entries)
        if (_own[id]?.$1 != content) id: content,
    };
    lastChecked = changed.length;
    final checked = await _check(changed);
    for (final MapEntry(key: id, value: content) in changed.entries) {
      _own[id] = (content, checked[id] ?? _unread);
    }

    final linked = <String, List<String>>{};
    for (final row in links) {
      (linked[row.read<String>('source')] ??= []).add(row.read<String>('linked'));
    }
    final found = <String, List<Allergen>>{};
    final clear = <String>{};
    for (final id in {...contents.keys, ...linked.keys}) {
      final all = linked.containsKey(id) ? _withLinked(id, linked) : _own[id]!.$2;
      if (all.found.isNotEmpty) {
        found[id] = all.found;
      } else if (all.complete) {
        clear.add(id);
      }
    }
    return (found: found, clear: clear);
  }

  static const _Checked _unread = (found: [], complete: false);

  _Checked _withLinked(String id, Map<String, List<String>> linked) {
    final seen = {id};
    final queue = [id];
    final found = <Allergen>{};
    var complete = true;
    while (queue.isNotEmpty) {
      final current = queue.removeLast();
      final own = _own[current]?.$2 ?? _unread;
      found.addAll(own.found);
      if (!own.complete) complete = false;
      queue.addAll((linked[current] ?? const []).where(seen.add));
    }
    return (
      found: [
        for (final allergen in allergies)
          if (found.contains(allergen)) allergen,
      ],
      complete: complete,
    );
  }

  Future<Map<String, _Checked>> _check(Map<String, String> changed) async {
    if (changed.isEmpty) return const {};
    final job = (contents: changed, allergies: allergies, language: appLanguage);
    if (changed.length < _batch) return _checkRecipes(job);
    if (!kIsWeb) return compute(_checkRecipes, job);
    // No other thread there: small pieces with room for a frame in between.
    final found = <String, _Checked>{};
    final entries = changed.entries.toList();
    for (var i = 0; i < entries.length; i += 25) {
      final piece = Map.fromEntries(entries.skip(i).take(25));
      found.addAll(_checkRecipes((contents: piece, allergies: allergies, language: appLanguage)));
      await Future<void>.delayed(Duration.zero);
    }
    return found;
  }
}

Map<String, _Checked> _checkRecipes(
  ({Map<String, String> contents, List<Allergen> allergies, String language}) job,
) {
  _Checked shortly(AllergyCheck check) => (found: check.found.keys.toList(), complete: check.complete);
  return {
    for (final MapEntry(key: id, value: content) in job.contents.entries)
      id: shortly(checkAllergies(
        [
          for (final line in content.split(RecipeAllergyIndex._lineBreak))
            switch (line.split(RecipeAllergyIndex._notesBreak)) {
              [final name, final notes, ...] => (name: name, notes: notes),
              final parts => (name: parts.first, notes: null),
            },
        ],
        among: job.allergies,
        appLanguage: job.language,
      )),
  };
}
