/// Finds allergens in ingredient text, in all twelve languages of the app.
///
/// Words come from lib/data/allergen_words.dart. A word has to match whole
/// ("eggplant" is not "egg"), names such as "coconut milk" are left alone, and
/// "gluten free", "vegan" and the like only take away what they promise, only
/// from the food they stand with.
library;

import '../data/allergen_data.dart';
import '../data/allergen_words.dart';
import '../utils/text_normalize.dart';

class AllergenDetector {
  AllergenDetector._();

  /// Which of [among] the ingredient [name] with its [notes] contains.
  /// [language] is the language of the recipe: some words mean different
  /// things in different languages ("pan", "room", "maki").
  static Set<Allergen> allergensIn(
    String name, {
    String? notes,
    required Iterable<Allergen> among,
    String language = 'en',
  }) {
    final hasNotes = notes != null && notes.trim().isNotEmpty;
    if (name.trim().isEmpty && !hasNotes) return const {};
    final line = _Line.parse(name, hasNotes ? notes : null, language);
    return {
      for (final allergen in among)
        if (_contains(line, allergen)) allergen,
    };
  }

  static bool _contains(_Line line, Allergen target) {
    if (_tableOf(target).matches(line, target)) return true;
    for (final included in allergenIncludes[target] ?? const <Allergen>[]) {
      if (_tableOf(included).matches(line, target)) return true;
    }
    return false;
  }

  /// Whether the app has words for the language [text] is written in. A
  /// recipe in Greek or Swedish must not be reported as free of allergens.
  static bool canRead(String text) {
    final lower = text.toLowerCase();
    if (_unknownLetters.hasMatch(lower)) return false;
    final words = _Line.wordsOf(foldForAllergens(text));
    return !words.any(_foreignFoodWords.contains);
  }

  /// Letters none of the twelve languages use: other scripts, and the Latin
  /// letters of Nordic, Turkish, Czech, Romanian, Hungarian and Vietnamese.
  static final _unknownLetters = RegExp(
    '[\u00e5\u00f8\u00f0\u00fe\u0103\u010d\u010f\u0111\u011b\u011f\u0131\u0148\u0151\u0159'
    '\u015f\u0161\u0163\u0165\u016f\u0171\u017e\u0219\u021b\u01a1\u01b0'
    '\u0370-\u03ff\u0456\u0457\u0454\u0491\u0530-\u10ff\u1200-\u1cff'
    '\u1e00-\u1e9d\u1e9f-\u1eff\u1f00-\u1fff]',
  );

  static const _foreignFoodWords = {
    // Swedish, Danish, Norwegian, Finnish
    'mjolk', 'smor', 'agg', 'vetemjol', 'mjol', 'gradde', 'ost', 'maelk', 'hvedemel', 'aeg', 'flode',
    'hvetemel', 'floete', 'maito', 'maitoa', 'voita', 'muna', 'munaa', 'vehnajauho', 'vehnajauhoja', 'kerma', 'juusto',
    // Turkish, Indonesian and Malay
    'sut', 'tereyagi', 'yumurta', 'peynir', 'susu', 'telur', 'tepung', 'terigu', 'udang', 'kacang', 'keju',
    // Romanian, Hungarian, Czech and Slovak, Croatian
    'lapte', 'unt', 'faina', 'oua', 'smantana', 'tej', 'tojas', 'liszt', 'vaj', 'mouka', 'mouky', 'vejce', 'smetana',
    'mlijeko', 'brasno', 'jaje', 'maslac',
  };

  static final _tables = <Allergen, _WordTable>{};
  static _WordTable _tableOf(Allergen allergen) => _tables[allergen] ??= _WordTable(allergen);
}

/// Lower case without accents, and the same letters however the text spells
/// them: a decomposed "u" with dots, or Japanese and Korean typed on a Mac.
String foldForAllergens(String text) {
  final folded = foldAccents(text);
  final units = folded.codeUnits;
  final out = <int>[];
  var changed = false;
  for (final c in units) {
    if (c < 0x300) {
      out.add(c);
      continue;
    }
    if (c <= 0x36f) {
      changed = true;
      continue;
    }
    if (c == 0x439) {
      out.add(0x438);
      changed = true;
      continue;
    }
    if (c == 0x451) {
      out.add(0x435);
      changed = true;
      continue;
    }
    if ((c == 0x3099 || c == 0x309a) && out.isNotEmpty) {
      final previous = out.removeLast();
      out.add(previous == 0x30a6 ? 0x30f4 : previous + (c == 0x3099 ? 1 : 2));
      changed = true;
      continue;
    }
    if (c >= 0x1161 && c <= 0x1175 && out.isNotEmpty && out.last >= 0x1100 && out.last <= 0x1112) {
      out.add(0xac00 + ((out.removeLast() - 0x1100) * 21 + (c - 0x1161)) * 28);
      changed = true;
      continue;
    }
    if (c >= 0x11a8 &&
        c <= 0x11c2 &&
        out.isNotEmpty &&
        out.last >= 0xac00 &&
        out.last <= 0xd7a3 &&
        (out.last - 0xac00) % 28 == 0) {
      out.add(out.removeLast() + c - 0x11a7);
      changed = true;
      continue;
    }
    out.add(c);
  }
  return changed ? String.fromCharCodes(out) : folded;
}

/// One pattern for one word: `milk`, `weizen*`, `*mehl`, `*senf*`, `wei*eiwit*`.
class _Glob {
  _Glob(String pattern)
      : prefix = pattern.substring(0, pattern.indexOf('*')),
        suffix = pattern.substring(pattern.lastIndexOf('*') + 1),
        middle = [
          for (final part in pattern.split('*').skip(1))
            if (part.isNotEmpty) part,
        ] {
    if (suffix.isNotEmpty) middle.removeLast();
  }

  final String prefix;
  final String suffix;
  final List<String> middle;

  bool matches(String word) {
    if (word.length < prefix.length + suffix.length) return false;
    if (prefix.isNotEmpty && !word.startsWith(prefix)) return false;
    if (suffix.isNotEmpty && !word.endsWith(suffix)) return false;
    var at = prefix.length;
    for (final part in middle) {
      final found = word.indexOf(part, at);
      if (found < 0 || found + part.length > word.length - suffix.length) return false;
      at = found + part.length;
    }
    return true;
  }
}

/// A word or a run of words from the tables.
class _Phrase {
  _Phrase(this.length, {this.language = '', this.safe = false, this.generic = false, this.ambiguous = false, this.wild = false,
      this.wholeOnly = false, this.strong = false, this.loose = const {}});

  final int length;
  final String language;
  final bool safe, generic, ambiguous, wild, wholeOnly, strong;

  /// The words a comma may stand in front of.
  final Set<int> loose;
}

class _Spaceless {
  const _Spaceless(this.word, this.generic, this.wholeOnly);
  final String word;
  final bool generic, wholeOnly;
}

class _WordTable {
  _WordTable(this.allergen) {
    allergenWords[allergen]!.forEach((language, words) {
      for (final entry in _entries(words)) {
        var text = entry;
        var generic = false, ambiguous = false, wholeOnly = false, strong = false;
        while (text.isNotEmpty && '~?=!'.contains(text[0])) {
          generic |= text[0] == '~';
          ambiguous |= text[0] == '?';
          wholeOnly |= text[0] == '=';
          strong |= text[0] == '!';
          text = text.substring(1);
        }
        if (language == 'ja' || language == 'zh') {
          _spaceless.add(_Spaceless(text, generic, wholeOnly));
        } else {
          final wild = text.contains('*');
          _add(
            text,
            (length, loose) => _Phrase(
              length,
              language: language,
              generic: generic,
              ambiguous: ambiguous,
              wild: wild,
              wholeOnly: wholeOnly,
              strong: strong,
              loose: loose,
            ),
          );
        }
      }
    });
    for (final entry in _entries(allergenSafePhrases[allergen] ?? '')) {
      _add(entry, (length, _) => _Phrase(length, safe: true));
    }
    _spacelessSafe = _entries(allergenSafePhrasesCjk[allergen] ?? '').toList()
      ..sort((a, b) => b.length.compareTo(a.length));
  }

  final Allergen allergen;
  final _exact = <String, List<(_Phrase, int)>>{};
  final _globs = <(_Glob, _Phrase, int)>[];
  final _spaceless = <_Spaceless>[];
  late final List<String> _spacelessSafe;

  /// What each word already seen can stand for.
  final _seen = <String, Set<(_Phrase, int)>>{};

  static Iterable<String> _entries(String words) =>
      words.split(',').map((w) => foldForAllergens(w.trim())).where((w) => w.isNotEmpty);

  void _add(String text, _Phrase Function(int length, Set<int> loose) make) {
    final written = text.split(' ').where((w) => w.isNotEmpty).toList();
    final words = [for (final w in written) w.startsWith('+') ? w.substring(1) : w];
    final phrase = make(words.length, {
      for (var i = 0; i < written.length; i++)
        if (written[i].startsWith('+')) i,
    });
    for (var i = 0; i < words.length; i++) {
      for (final option in words[i].split('|')) {
        if (option.contains('*')) {
          _globs.add((_Glob(option), phrase, i));
        } else if (option.isNotEmpty) {
          (_exact[option] ??= []).add((phrase, i));
        }
      }
    }
  }

  Set<(_Phrase, int)> lookUp(String word) {
    final known = _seen[word];
    if (known != null) return known;
    if (_seen.length > 40000) _seen.clear();
    final forms = _singulars(word);
    final result = <(_Phrase, int)>{
      for (final form in forms) ...?_exact[form],
      for (final (glob, phrase, position) in _globs)
        if (forms.any(glob.matches)) (phrase, position),
    };
    return _seen[word] = result;
  }

  static List<String> _singulars(String word) => [
        word,
        if (word.length > 3 && word.endsWith('s')) word.substring(0, word.length - 1),
        if (word.length > 4 && word.endsWith('es')) word.substring(0, word.length - 2),
        if (word.length > 4 && word.endsWith('ies')) '${word.substring(0, word.length - 3)}y',
      ];

  /// Whether [word] on its own names this allergen, for "egg free".
  bool names(String word) => lookUp(word).any((ref) => ref.$2 == 0 && ref.$1.length == 1 && !ref.$1.safe && !ref.$1.generic);

  bool matches(_Line line, Allergen target) => _matchesWords(line, target) || _matchesSpaceless(line, target);

  bool _matchesWords(_Line line, Allergen target) {
    final tokens = line.tokens;
    Set<int>? safe;
    final hits = <(_Phrase, int)>[];
    for (var i = 0; i < tokens.length; i++) {
      for (final (phrase, position) in lookUp(tokens[i].text)) {
        if (position != 0 || !_runsFrom(tokens, i, phrase)) continue;
        if (phrase.safe) {
          (safe ??= {}).addAll([for (var k = 0; k < phrase.length; k++) i + k]);
        } else {
          hits.add((phrase, i));
        }
      }
    }
    for (final (phrase, start) in hits) {
      if (phrase.ambiguous || phrase.wholeOnly) {
        final whole = !phrase.wild && start == 0 && phrase.length == line.firstClauseLength;
        if (!whole && !(phrase.ambiguous && phrase.language == line.language)) continue;
      }
      final range = [for (var k = 0; k < phrase.length; k++) start + k];
      if (!phrase.strong && safe != null && range.any(safe.contains)) continue;
      // "gluten free": the word itself is not an ingredient.
      if (range.any((k) => tokens[k].consumed)) continue;
      if (_freed(line.scopes[tokens[start].scope], target, phrase.generic)) continue;
      return true;
    }
    return false;
  }

  bool _runsFrom(List<_Token> tokens, int start, _Phrase phrase) {
    if (start + phrase.length > tokens.length) return false;
    for (var k = 1; k < phrase.length; k++) {
      final token = tokens[start + k];
      if (token.breakBefore && !phrase.loose.contains(k)) return false;
      if (!lookUp(token.text).contains((phrase, k))) return false;
    }
    return true;
  }

  bool _freed(_Scope scope, Allergen target, bool generic) {
    if (scope.free.isEmpty) return false;
    if (allergen == Allergen.wheat || allergen == Allergen.gluten) {
      if (!generic) return false;
      // Wheat free can still be rye or barley.
      return scope.free.contains(Allergen.gluten) ||
          (target == Allergen.wheat && allergen == Allergen.wheat && scope.free.contains(Allergen.wheat));
    }
    return scope.free.contains(allergen);
  }

  bool _matchesSpaceless(_Line line, Allergen target) {
    for (final part in line.spacelessParts) {
      var text = part.text;
      for (final safe in _spacelessSafe) {
        if (text.contains(safe)) text = text.replaceAll(safe, '\u0001');
      }
      for (final word in _spaceless) {
        if (word.wholeOnly ? text != word.word : !text.contains(word.word)) continue;
        if (_freed(part.scope, target, word.generic)) continue;
        return true;
      }
    }
    return false;
  }
}

class _Token {
  _Token(this.text, {required this.breakBefore, required this.scope});
  final String text;

  /// A comma, a bracket or a slash stands in front of it.
  final bool breakBefore;
  int scope;
  bool consumed = false;
}

/// The words "gluten free" or "vegan" speak about.
class _Scope {
  final free = <Allergen>{};
}

class _SpacelessPart {
  _SpacelessPart(this.text, this.scope);
  final String text;
  final _Scope scope;
}

class _Line {
  _Line(this.language);

  final String language;
  final tokens = <_Token>[];
  final scopes = <_Scope>[];
  final spacelessParts = <_SpacelessPart>[];

  /// How many words come before the first comma or bracket of the name.
  int firstClauseLength = 0;

  static final _piece = RegExp(r'[\p{L}\p{M}\p{N}]+|[&+]|[/,;:.()\[\]{}\n\u3001\u3002\uff0c\uff1b\uff08\uff09\uff0f\u30fb|]',
      unicode: true);
  static final _wordChar = RegExp(r'[\p{L}\p{N}]', unicode: true);
  static final _cjk = RegExp('[\u3040-\u30ff\u3400-\u4dbf\u4e00-\u9fff]');

  static Iterable<String> wordsOf(String folded) =>
      _piece.allMatches(folded).map((m) => m[0]!).where((w) => _wordChar.hasMatch(w));

  static _Line parse(String name, String? notes, String language) {
    final line = _Line(language);
    final text = notes == null ? name : '$name, $notes';
    final folded = foldForAllergens(text);
    final nameEnd = foldForAllergens(name).length;

    var clause = 0;
    var comma = false, slash = false;
    var newScope = true;
    final clauseOfScope = <int>[];
    final scopeJoined = <bool>[]; // the scope follows "or" or a slash
    for (final match in _piece.allMatches(folded)) {
      final piece = match[0]!;
      if (piece == '/' || piece == '\uff0f' || piece == '|') {
        slash = newScope = true;
        continue;
      }
      if (piece != '&' && piece != '+' && !_wordChar.hasMatch(piece)) {
        comma = newScope = true;
        continue;
      }
      if (_cjk.hasMatch(piece)) {
        newScope = true;
        continue;
      }
      final word = piece == '&' || piece == '+' ? 'and' : piece;
      if (comma) clause++;
      final joins = _joinWords.contains(word);
      if (newScope || joins) {
        line.scopes.add(_Scope());
        clauseOfScope.add(clause);
        scopeJoined.add(slash || joins);
      }
      line.tokens.add(_Token(word, breakBefore: comma || slash, scope: line.scopes.length - 1));
      if (clause == 0 && !slash && match.start < nameEnd) line.firstClauseLength++;
      comma = slash = newScope = false;
    }
    _readQualifiers(line, clauseOfScope, scopeJoined);
    if (_cjk.hasMatch(folded)) _readSpaceless(line, folded);
    return line;
  }

  /// Words that end what "gluten free" speaks about.
  static const _joinWords = {
    'and', 'or', 'with', 'plus', 'und', 'oder', 'mit', 'sowie', 'y', 'e', 'o', 'u', 'con', 'mas', 'et', 'ou', 'avec',
    'ed', 'od', 'en', 'of', 'met', 'i', 'lub', 'albo', 'z', 'ze', 'com', 'и', 'или', 'с', 'со', '또는', '및', '와',
  };

  static const _withoutWords = {
    'without', 'ohne', 'sin', 'sans', 'senza', 'zonder', 'bez', 'sem', 'без',
  };
  static const _alsoWithout = {
    'and', 'or', 'und', 'oder', 'noch', 'ni', 'ou', 'et', 'y', 'o', 'e', 'of', 'en', 'i', 'ani', 'и', 'или',
  };
  static const _notWords = {'not', 'non', 'nicht', 'kein', 'keine', 'niet', 'geen', 'nie', 'не', 'pas'};
  static const _freeWords = {'free', 'frei', 'vrij', 'freie', 'freies', 'freier', 'vrije', '프리', '없는'};
  static const _afterFreeMeansLoose = {'range', 'run', 'roaming', 'flowing', 'from', 'of', 'to'};
  static const _fillers = {'certified', 'organic', 'bio', 'de', 'd', 'di', 'la', 'le', 'del', 'any', 'added', 'zertifiziert', 'produits', 'products', 'productos'};
  static final _freeEndings = RegExp(r'^(.{2,}?)(free|frei|freie[srnm]?|vrije?|프리)$');
  static final _bezBeginning = RegExp('^(?:bez|\u0431\u0435\u0437|\u0431\u0435\u0441)(.{4,})\$');
  static final _veganWord = RegExp('^(vegan|wegan|\u0432\u0435\u0433\u0430\u043d|\ube44\uac74)');
  static final _lactoseWord = RegExp('^(lactos|laktos|laktoz|lattosio|\u043b\u0430\u043a\u0442\u043e\u0437|\uc720\ub2f9)');

  static const _veganFrees = {
    Allergen.milk, Allergen.eggs, Allergen.fish, Allergen.shellfish, Allergen.mollusks, Allergen.redMeat, Allergen.gelatin,
  };

  /// "Cream free" does not make a food free of milk; these words do.
  static final _wholeGroup = {
    Allergen.milk: RegExp('^(dairy|milk|milch|lact|leche|lait|latte|latticin|zuivel|melk|mlecz|mleka|nabial|leite|'
        '\u043c\u043e\u043b\u043e\u043a|\u043c\u043e\u043b\u043e\u0447|\uc6b0\uc720|\uc720\uc81c\ud488)'),
    Allergen.eggs: RegExp('^(eggs?|ei|eier|huevos?|oeufs?|uova|uovo|eieren|jaj.*|ovos?|\u044f\u0438\u0446|\u044f\u0438\u0447.*|\uacc4\ub780|\ub2ec\uac40)\$'),
    Allergen.treeNuts: RegExp('^(nuts?|nuss.*|nuez|nueces|frutos|noix|noci|noten|orzech.*|noz|nozes|\u043e\u0440\u0435\u0445.*|\uacac\uacfc.*)\$'),
  };

  static bool _isFoodWord(String word) =>
      Allergen.values.any((allergen) => AllergenDetector._tableOf(allergen).names(word));

  /// What a food is free of when it is free of [word]. Lactose free milk
  /// still is milk.
  static Set<Allergen> _allergensNamed(String word) {
    if (_lactoseWord.hasMatch(word)) return const {};
    return {
      for (final allergen in Allergen.values)
        if (AllergenDetector._tableOf(allergen).names(word) && (_wholeGroup[allergen]?.hasMatch(word) ?? true)) allergen,
    };
  }

  static void _readQualifiers(_Line line, List<int> clauseOfScope, List<bool> scopeJoined) {
    final tokens = line.tokens;
    var any = false;
    void free(int at, Set<Allergen> allergens) {
      line.scopes[tokens[at].scope].free.addAll(allergens);
      tokens[at].consumed = any = true;
    }

    for (var i = 0; i < tokens.length; i++) {
      final word = tokens[i].text;
      if (tokens[i].consumed) continue;
      final previous = i > 0 && !tokens[i].breakBefore ? tokens[i - 1] : null;
      final next = i + 1 < tokens.length && !tokens[i + 1].breakBefore ? tokens[i + 1] : null;
      final negated = previous != null && _notWords.contains(previous.text);

      if (_veganWord.hasMatch(word)) {
        if (!negated) free(i, _veganFrees);
        continue;
      }
      if (word == 'plant' && next?.text == 'based' && !negated) {
        free(i, _veganFrees);
        free(i + 1, const {});
        continue;
      }
      if (next != null && _freeWords.contains(next.text) && !negated) {
        final after = i + 2 < tokens.length && !tokens[i + 2].breakBefore ? tokens[i + 2].text : null;
        if (after == null || !_afterFreeMeansLoose.contains(after)) {
          final named = _allergensNamed(word);
          if (named.isNotEmpty || _isFoodWord(word)) {
            free(i, named);
            free(i + 1, const {});
          }
          continue;
        }
      }
      final afterFree = (word == 'from' || word == 'of') && previous?.text == 'free';
      if (afterFree ||
          _withoutWords.contains(word) ||
          (word == 'no' && !const {'pt', 'es', 'it'}.contains(line.language))) {
        // "ohne Milch und Ei", "sans produits laitiers". The word "of" has
        // already started a scope of its own.
        final about = tokens[afterFree ? i - 1 : i].scope;
        String? wordAt(int k) => k < tokens.length && !tokens[k].breakBefore ? tokens[k].text : null;
        for (var k = i + 1; wordAt(k) != null; k++) {
          final text = tokens[k].text;
          if (_fillers.contains(text)) continue;
          final named = _allergensNamed(text);
          if (named.isEmpty && !_isFoodWord(text)) break;
          line.scopes[about].free.addAll(named);
          tokens[i].consumed = tokens[k].consumed = any = true;
          final another = _alsoWithout.contains(wordAt(k + 1)) && wordAt(k + 2) != null;
          if (!another || word == 'no' || _allergensNamed(tokens[k + 2].text).isEmpty) break;
          k++;
        }
        continue;
      }
      if (negated) continue;
      final compound = _freeEndings.firstMatch(word)?[1] ?? _bezBeginning.firstMatch(word)?[1];
      if (compound != null) {
        if (_isFoodWord(compound)) free(i, _allergensNamed(compound));
      }
    }
    if (!any) return;

    // "flour, gluten free" and "flour (gluten free)": the words stand alone
    // and speak about the food in front of them.
    for (var s = 1; s < line.scopes.length; s++) {
      if (line.scopes[s].free.isEmpty || scopeJoined[s] || clauseOfScope[s] == clauseOfScope[s - 1]) continue;
      // "flour, gluten free or bread" is about the bread as well.
      if (s + 1 < line.scopes.length && scopeJoined[s + 1]) continue;
      if (tokens.where((t) => t.scope == s).every((t) => t.consumed || _fillers.contains(t.text))) {
        line.scopes[s - 1].free.addAll(line.scopes[s].free);
      }
    }
  }

  static final _spacelessBreaks =
      RegExp('[/,;:.()\\[\\]\\n\u3001\u3002\uff0c\uff1b\uff08\uff09\uff0f|]|\u307e\u305f\u306f|\u3082\u3057\u304f\u306f|\u6216\u8005|\u6216|\u548c|\u4e0e');

  static const _spacelessFree = <String, Set<Allergen>>{
    'グルテンフリー': {Allergen.gluten},
    'グルテン不使用': {Allergen.gluten},
    'グルテンなし': {Allergen.gluten},
    '无麸质': {Allergen.gluten},
    '無麩質': {Allergen.gluten},
    '不含麸质': {Allergen.gluten},
    '无谷蛋白': {Allergen.gluten},
    '小麦不使用': {Allergen.wheat},
    '无小麦': {Allergen.wheat},
    'ビーガン': _veganFrees,
    'ヴィーガン': _veganFrees,
    'ウィーガン': _veganFrees,
    '纯素': _veganFrees,
    '純素': _veganFrees,
    '乳製品不使用': {Allergen.milk},
    '乳不使用': {Allergen.milk},
    '乳製品フリー': {Allergen.milk},
    'デイリーフリー': {Allergen.milk},
    '不含乳制品': {Allergen.milk},
    '无乳制品': {Allergen.milk},
    '不含奶': {Allergen.milk},
    '卵不使用': {Allergen.eggs},
    '卵なし': {Allergen.eggs},
    'エッグフリー': {Allergen.eggs},
    '无蛋': {Allergen.eggs},
    '不含蛋': {Allergen.eggs},
    'ナッツ不使用': {Allergen.treeNuts},
    'ナッツフリー': {Allergen.treeNuts},
    '无坚果': {Allergen.treeNuts},
    '大豆不使用': {Allergen.soy},
    'ノンアルコール': {Allergen.alcohol},
    '无酒精': {Allergen.alcohol},
    'カフェインレス': {Allergen.caffeine},
    'ノンカフェイン': {Allergen.caffeine},
    'デカフェ': {Allergen.caffeine},
  };

  static void _readSpaceless(_Line line, String folded) {
    final parts = <_SpacelessPart>[];
    for (var text in folded.split(_spacelessBreaks)) {
      final scope = _Scope();
      _spacelessFree.forEach((words, allergens) {
        final key = foldForAllergens(words);
        if (!text.contains(key)) return;
        scope.free.addAll(allergens);
        text = text.replaceAll(key, ' ');
      });
      text = text.trim();
      if (text.isEmpty) {
        // Only "gluten free": it speaks about the part in front.
        if (scope.free.isNotEmpty && parts.isNotEmpty) parts.last.scope.free.addAll(scope.free);
        continue;
      }
      // "Vegan バター"
      for (final latin in wordsOf(text)) {
        if (_veganWord.hasMatch(latin)) scope.free.addAll(_veganFrees);
      }
      parts.add(_SpacelessPart(text, scope));
    }
    line.spacelessParts.addAll(parts);
  }
}
