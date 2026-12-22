import '../database/database.dart';
import '../utils/text_normalize.dart';

final _apostrophes = RegExp("['\u2019\u02BC`]");
final _notWord = RegExp(r'[^\p{L}\p{N}\p{M}]+', unicode: true);

/// [text] as search compares it: lower case, no accents, single spaces for
/// everything that is not a letter or a number.
String foldForSearch(String? text) {
  if (text == null || text.isEmpty) return '';
  return foldAccents(text.replaceAll(_apostrophes, '')).replaceAll(_notWord, ' ').trim();
}

/// A recipe with the text it can be found by, folded once.
class RecipeSearchDoc {
  final Recipe recipe;

  /// As written, in the recipe's order, section headings left out.
  final List<String> ingredientNames;

  /// The tags here the recipe carries.
  final Set<String> tagIds;

  final String title;
  final String description;
  final String notes;
  final String tags;

  /// One entry per ingredient.
  final List<String> ingredients;

  RecipeSearchDoc({
    required this.recipe,
    this.ingredientNames = const [],
    this.tagIds = const {},
    Iterable<String> tagNames = const [],
  })  : title = foldForSearch(recipe.title),
        description = foldForSearch(recipe.description),
        notes = foldForSearch(recipe.notes),
        tags = tagNames.map(foldForSearch).join('\n'),
        ingredients = [for (final name in ingredientNames) foldForSearch(name)];

  RecipeSearchDoc._(this.recipe, RecipeSearchDoc from)
      : ingredientNames = from.ingredientNames,
        tagIds = from.tagIds,
        title = from.title,
        description = from.description,
        notes = from.notes,
        tags = from.tags,
        ingredients = from.ingredients;

  /// The same text with other fields of the recipe changed (favorite, last
  /// viewed), without folding it again.
  RecipeSearchDoc withRecipe(Recipe recipe) => RecipeSearchDoc._(recipe, this);
}

/// What was typed into a recipe search. The one matcher behind the Search
/// page, All recipes and the planner's picker: a recipe is found when every
/// word is somewhere in its title, description, ingredients, tags or notes,
/// in any order.
class RecipeQuery {
  /// The words, folded.
  final List<String> words;

  /// The whole query, folded.
  final String phrase;

  const RecipeQuery._(this.words, this.phrase);

  factory RecipeQuery(String text) {
    var phrase = foldForSearch(text);
    // Only signs or an emoji: look for just that.
    if (phrase.isEmpty) phrase = foldAccents(text.trim());
    return RecipeQuery._(phrase.split(' ').where((w) => w.isNotEmpty).toSet().toList(), phrase);
  }

  bool get isEmpty => words.isEmpty;

  /// How well the title alone matches, or null when a word is missing.
  static int? _titleTier(String title, RecipeQuery q) {
    if (title == q.phrase) return 4000000;
    if (title.startsWith(q.phrase)) return 3000000;
    if (title.contains(q.phrase)) return 2000000;
    return q.words.every(title.contains) ? 1000000 : null;
  }

  /// Higher is a better match, null is none. Titles come first: the exact
  /// title, one that starts with the query, one that holds it, then one with
  /// all of its words; after those, the more words a title has the better.
  int? score(RecipeSearchDoc doc) {
    if (isEmpty) return 0;
    var total = 0;
    for (final word in words) {
      final int points;
      if (doc.title.contains(word)) {
        points = ' ${doc.title}'.contains(' $word') ? 1200 : 1000;
      } else if (doc.tags.contains(word)) {
        points = 40;
      } else if (doc.description.contains(word)) {
        points = 30;
      } else if (doc.ingredients.any((line) => line.contains(word))) {
        points = 20;
      } else if (doc.notes.contains(word)) {
        points = 10;
      } else {
        // An emoji or a sign is folded away in the document: ask the title.
        if (foldForSearch(word).isNotEmpty || !doc.recipe.title.contains(word)) return null;
        points = 1000;
      }
      total += points;
    }
    return total + (_titleTier(doc.title, this) ?? 0);
  }

  /// [score] of a title on its own.
  int? scoreTitle(String title) {
    if (isEmpty) return 0;
    final folded = foldForSearch(title);
    final tier = _titleTier(folded, this);
    if (tier == null) return null;
    return tier + words.where((w) => ' $folded'.contains(' $w')).length;
  }

  /// The [docs] that match, best first. Equally good ones are put in order
  /// by [tieBreak], else they stay in the order given.
  List<RecipeSearchDoc> rank(
    Iterable<RecipeSearchDoc> docs, {
    int Function(RecipeSearchDoc a, RecipeSearchDoc b)? tieBreak,
  }) {
    final found = <(RecipeSearchDoc, int, int)>[];
    var index = 0;
    for (final doc in docs) {
      if (score(doc) case final s?) found.add((doc, s, index++));
    }
    found.sort((a, b) {
      if (a.$2 != b.$2) return b.$2.compareTo(a.$2);
      final tie = tieBreak?.call(a.$1, b.$1) ?? 0;
      return tie != 0 ? tie : a.$3.compareTo(b.$3);
    });
    return [for (final f in found) f.$1];
  }
}
