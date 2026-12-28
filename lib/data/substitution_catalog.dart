import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/text_normalize.dart';
import 'ingredient_substitutions.dart';
import 'ingredient_translations.dart';

/// The substitutions in one app language. The English texts are in
/// [allSubstitutions]; assets/substitutions has a file per language with its
/// texts ("text", by the English one) and the other names people write for an
/// ingredient ("match"). Read only when the substitutions are opened.
class SubstitutionCatalog {
  SubstitutionCatalog._(this.languageCode, this._text, this.entries, this._own, this._english);

  final String languageCode;
  final Map<String, String> _text;

  /// The entries of [allSubstitutions], in the same order, in this language.
  /// [IngredientSubEntry.category] stays the English one: see [categoryName].
  final List<IngredientSubEntry> entries;

  /// English ingredient name for [entry] (for English-keyed emoji lookups).
  String englishIngredientFor(IngredientSubEntry entry) {
    final idx = entries.indexOf(entry);
    if (idx >= 0 && idx < allSubstitutions.length) {
      return allSubstitutions[idx].ingredient;
    }
    return entry.ingredient;
  }

  final _Terms _own;
  final _Terms _english;

  static final _loaded = <String, SubstitutionCatalog>{};

  /// The catalog of [languageCode] when it was read before.
  static SubstitutionCatalog? cached(String languageCode) => _loaded[languageCode];

  static Future<SubstitutionCatalog> load(String languageCode, {AssetBundle? bundle}) async {
    final known = _loaded[languageCode];
    if (known != null) return known;
    final from = bundle ?? rootBundle;
    final english = await _read(from, 'en');
    final own = languageCode == 'en' ? english : await _read(from, languageCode);
    final catalog = SubstitutionCatalog.of(languageCode, own ?? const {}, english ?? const {});
    // A file that could not be read is tried again the next time.
    if (own != null && english != null) _loaded[languageCode] = catalog;
    return catalog;
  }

  static Future<Map<String, dynamic>?> _read(AssetBundle bundle, String languageCode) async {
    try {
      return jsonDecode(await bundle.loadString('assets/substitutions/$languageCode.json')) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Substitutions: could not read the $languageCode texts, showing the English ones: $e');
      return null;
    }
  }

  factory SubstitutionCatalog.of(String languageCode, Map<String, dynamic> own, Map<String, dynamic> english) {
    final text = (own['text'] as Map?)?.cast<String, String>() ?? const <String, String>{};
    String t(String s) => text[s] ?? s;
    final entries = [
      for (final e in allSubstitutions)
        IngredientSubEntry(
          ingredient: t(e.ingredient),
          category: e.category,
          substitutes: [
            for (final s in e.substitutes)
              IngredientSub(name: t(s.name), ratio: t(s.ratio), notes: s.notes.isEmpty ? '' : t(s.notes)),
          ],
        ),
    ];
    final englishTerms = _Terms('en', allSubstitutions, _aliases(english));
    return SubstitutionCatalog._(
      languageCode,
      text,
      entries,
      languageCode == 'en' ? englishTerms : _Terms(languageCode, entries, _aliases(own)),
      englishTerms,
    );
  }

  static List<List<String>> _aliases(Map<String, dynamic> file) {
    final match = file['match'] as Map? ?? const {};
    return [for (final e in allSubstitutions) (match[e.ingredient] as List? ?? const []).cast<String>()];
  }

  String categoryName(String category) => _text[category] ?? category;

  /// Entries whose ingredient, or one of whose substitutes, has [query] in
  /// its name, in this language or in English.
  List<IngredientSubEntry> search(String query) {
    final q = foldAccents(query).trim();
    if (q.isEmpty) return entries;
    final found = [
      for (var i = 0; i < entries.length; i++)
        if (_own.names[i].any((n) => n.contains(q)) || _english.names[i].any((n) => n.contains(q))) entries[i],
    ];
    if (found.isNotEmpty) return found;
    final one = find(query);
    return [?one];
  }

  /// The entry for the ingredient of a recipe line, such as "2 cloves garlic,
  /// minced" or "gehackte Zwiebeln". A recipe can be in English or in the app
  /// language. Null when nothing here is that ingredient: swaps for another
  /// food are worse than none.
  IngredientSubEntry? find(String ingredientName) {
    final entry = _match(ingredientName)?.$1 ?? -1;
    return entry < 0 ? null : entries[entry];
  }

  (int, String)? _match(String line) {
    final own = _own.find(line);
    if (languageCode == 'en') return own;
    // "Peanut butter" in a German app is not the Butter of German.
    final english = _english.find(line);
    if (own != null) return english != null && english.$2.length > own.$2.length ? english : own;
    // The table of the nutrition lookup finds a name anywhere in a text
    // without spaces, so the corn of "\u7389\u7c73" would be rice.
    if (english != null || _Terms._joined.contains(languageCode)) return english;
    final translated = translateIngredientToEnglish(line, languageCode);
    return translated == line ? null : _english.find(translated);
  }
}

/// The names of the entries in one language, and how a line is held against them.
class _Terms {
  _Terms(this.language, List<IngredientSubEntry> entries, List<List<String>> aliases) {
    for (var i = 0; i < entries.length; i++) {
      _full.putIfAbsent(foldAccents(entries[i].ingredient), () => i);
      final own = {_plain(entries[i].ingredient), for (final a in aliases[i]) _plain(a)};
      names.add([...own, for (final s in entries[i].substitutes) foldAccents(s.name)]);
      for (final name in own) {
        _add(name, i);
      }
    }
    // Coconut milk is no milk and almond butter no butter: a substitute's name
    // is a food of its own, so its last (or first) word does not count.
    for (var i = 0; i < entries.length; i++) {
      for (var s = 0; s < entries[i].substitutes.length; s++) {
        if (_sameFood.contains(allSubstitutions[i].substitutes[s].name)) continue;
        final name = entries[i].substitutes[s].name;
        if (!name.contains(RegExp('[+/\uFF0B]'))) _add(_plain(name), -1);
      }
    }
  }

  final String language;

  /// Per entry, all that [SubstitutionCatalog.search] looks through.
  final names = <List<String>>[];

  /// By the whole name shown, as "Wine (red, for cooking)".
  final _full = <String, int>{};
  final _entryOf = <String, int>{};
  final _words = <String, List<String>>{};

  void _add(String name, int entry) {
    if (name.isEmpty || _entryOf.containsKey(name)) return;
    _entryOf[name] = entry;
    _words[name] = _split(name);
  }

  /// Substitutes that can be swapped out like the ingredient they are a kind of.
  static const _sameFood = {
    'Greek yogurt', 'Fresh tomatoes', 'Whole wheat flour', 'Melted butter', 'Canola oil', //
    'Apple cider vinegar', 'Rice vinegar', 'Yellow mustard', 'Whole grain mustard',
  };

  static final _brackets = RegExp('[(\uFF08][^)\uFF09]*[)\uFF09]?');
  static final _notLetter = RegExp(r'[^\p{L}\p{M}]+', unicode: true);
  static final _comma = RegExp('[,;\uFF0C\u3001]');

  static String _plain(String s) => foldAccents(s.replaceAll(_brackets, ' ')).trim();
  static List<String> _split(String s) => [for (final w in s.split(_notLetter)) if (w.isNotEmpty) w];

  /// Written without spaces, or with nouns joined.
  static const _joined = {'ja', 'ko', 'zh'};

  /// The food is the last word of its name ("rice vinegar"), not the first.
  static const _foodLast = {'en', 'de', 'nl'};

  /// What follows is not the food any more.
  static const _cuts = {
    'en': {'or', 'for', 'to', 'at', 'plus', 'with', 'in', 'and'},
    'de': {'oder', 'zum', 'zur', 'fur', 'mit', 'in', 'nach', 'und'},
    'nl': {'of', 'voor', 'om', 'met', 'naar', 'in', 'en'},
  };

  /// Said after the food in English without naming another one. Words such as
  /// "chopped" are told by their ending.
  static const _after = {
    'clove', 'cloves', 'leaf', 'leaves', 'fillet', 'fillets', 'stick', 'sticks', 'sprig', 'sprigs', //
    'bulb', 'bulbs', 'root', 'cubes', 'slices', 'strips', 'rashers', 'cold', 'warm', 'soft', 'fresh',
    'finely', 'roughly', 'thinly', 'freshly', 'optional',
  };

  /// After a Korean noun and a space these make another food of it.
  static final _otherFood = RegExp('^\\s+(가루|분말|파우더|소스|즙|주스|페이스트|식초|오일|기름|밀크|잼|칩)');

  static const _endings = {
    'en': {'s', 'es'},
    'es': {'s', 'es'},
    'pt': {'s', 'es'},
    'fr': {'s', 'x'},
    'de': {'n', 'en', 'e', 's'},
    'nl': {'s', 'en', 'n'},
  };

  /// The entry of [line] and the name it was found by. The entry is -1 for a
  /// food that is known not to be in the list; null when no name is in it.
  (int, String)? find(String line) {
    final all = foldAccents(line).trim();
    final whole = _full[all];
    if (whole != null) return (whole, all);
    var text = _plain(line);
    final comma = text.indexOf(_comma);
    if (comma > 0) text = text.substring(0, comma).trim();
    if (text.isEmpty) return null;
    final name = _entryOf.containsKey(text)
        ? text
        : _joined.contains(language)
            ? _findJoined(text)
            : _findWords(_split(text));
    return name == null ? null : (_entryOf[name]!, name);
  }

  String? _findJoined(String text) {
    String? best;
    var bestEnd = 0;
    for (final name in _entryOf.keys) {
      final at = text.lastIndexOf(name);
      if (at < 0) continue;
      final end = at + name.length;
      // A name of one character is also part of words for other foods.
      if (name.length == 1 && at > 0 && text[at - 1] != ' ') continue;
      final rest = text.substring(end);
      if (rest.isNotEmpty && (!rest.startsWith(RegExp(r'\s')) || _otherFood.hasMatch(rest))) continue;
      if (end > bestEnd || (end == bestEnd && name.length > best!.length)) {
        best = name;
        bestEnd = end;
      }
    }
    return best;
  }

  String? _findWords(List<String> all) {
    final cuts = _cuts[language];
    final cut = cuts == null ? -1 : all.indexWhere(cuts.contains, 1);
    final words = cut > 0 ? all.sublist(0, cut) : all;
    final last = _foodLast.contains(language);
    String? best;
    var bestAt = 0;
    for (final MapEntry(key: name, value: term) in _words.entries) {
      if (term.isEmpty) continue;
      for (var i = 0; i + term.length <= words.length; i++) {
        if (!_isAt(words, i, term)) continue;
        final end = i + term.length;
        if (language == 'en' && !words.skip(end).every((w) => _after.contains(w) || w.endsWith('ed'))) continue;
        final at = last ? end : -i - 1;
        if (best == null || at > bestAt || (at == bestAt && name.length > best.length)) {
          best = name;
          bestAt = at;
        }
      }
    }
    return best;
  }

  bool _isAt(List<String> words, int from, List<String> term) {
    for (var i = 0; i < term.length; i++) {
      if (!_sameWord(words[from + i], term[i], first: i == 0)) return false;
    }
    return true;
  }

  bool _sameWord(String word, String name, {required bool first}) {
    if (word == name) return true;
    final endings = _endings[language] ?? const <String>{};
    bool ends(String w) => w == name || (name.length > 2 && w.startsWith(name) && endings.contains(w.substring(name.length)));
    if (ends(word)) return true;
    // "Weizenmehl" is Mehl: the food is the end of the word.
    if (!first || name.length < 4 || (language != 'de' && language != 'nl')) return false;
    final at = word.lastIndexOf(name);
    return at > 0 && ends(word.substring(at));
  }
}
