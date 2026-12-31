// © 2026 Affluent Labs LLC. All rights reserved.

import '../data/food_synonyms.dart';
import '../database/database.dart';

/// Bidirectional mapping between recipe steps and the ingredients used in them.
class StepIngredientMatches {
  final Map<String, Set<String>> stepToIngredients;
  final Map<String, Set<String>> ingredientToSteps;

  const StepIngredientMatches({
    required this.stepToIngredients,
    required this.ingredientToSteps,
  });

  static const empty = StepIngredientMatches(
    stepToIngredients: {},
    ingredientToSteps: {},
  );

  /// Ingredient ids matched to [stepId].
  Set<String> ingredientsForStep(String stepId) =>
      stepToIngredients[stepId] ?? const <String>{};

  /// Step ids matched to [ingredientId].
  Set<String> stepsForIngredient(String ingredientId) =>
      ingredientToSteps[ingredientId] ?? const <String>{};
}

/// Computes which ingredients belong to each step using a two-tier matching
/// strategy:
///   1. Direct whole-word / multi-word phrase match (non-exclusive) with a
///      cross-section guard for multi-component recipes and precision
///      suppression for conflicting partial multi-word matches.
///   2. Section-header fallback (exclusive) for ingredients never named in any
///      step, attaching them to the earliest step in their section.
StepIngredientMatches matchStepsAndIngredients({
  required List<Ingredient> ingredients,
  required List<Step> steps,
}) {
  // Keep explicit step section headers attached to the real steps below them
  // instead of discarding `__header__` rows up front.
  final realSteps = <Step>[];
  final explicitStepHeader = <String>[];
  var activeStepHeader = '';
  for (final s in steps) {
    if (s.notes == '__header__') {
      activeStepHeader = s.instruction.trim();
    } else {
      realSteps.add(s);
      explicitStepHeader.add(activeStepHeader);
    }
  }
  final nonHeaders = ingredients.where((i) => i.notes != '__header__').toList();
  if (nonHeaders.isEmpty || realSteps.isEmpty) {
    return StepIngredientMatches.empty;
  }

  // ingredientId -> section header name ('' if none).
  final sectionOf = <String, String>{};
  final sections = <String, List<Ingredient>>{};
  var currentSection = '';
  for (final ing in ingredients) {
    if (ing.notes == '__header__') {
      currentSection = ing.name;
      sections.putIfAbsent(currentSection, () => []);
    } else {
      sectionOf[ing.id] = currentSection;
      if (currentSection.isNotEmpty) {
        sections[currentSection]!.add(ing);
      }
    }
  }

  // Section header name -> stemmed whole-word keyword set.
  final sectionKeywords = <String, Set<String>>{};
  for (final name in sections.keys) {
    final kws = _sectionKeywordsOf(name);
    if (kws.isNotEmpty) sectionKeywords[name] = kws;
  }

  String? matchHeaderToSection(String stepHeader) {
    final trimmed = stepHeader.trim();
    if (trimmed.isEmpty) return null;
    final lower = trimmed.toLowerCase();
    for (final secName in sections.keys) {
      if (secName.trim().toLowerCase() == lower) return secName;
    }
    final headerKws = _sectionKeywordsOf(trimmed);
    if (headerKws.isEmpty) return null;
    String? bestSec;
    var bestOverlap = 0;
    for (final entry in sectionKeywords.entries) {
      final overlap = entry.value.where(headerKws.contains).length;
      if (overlap > bestOverlap) {
        bestOverlap = overlap;
        bestSec = entry.key;
      }
    }
    return bestSec;
  }

  // Precompute tokenized step texts (whole-word tokens for section headers,
  // and canonicalized text/tokens for food-synonym ingredient matching).
  final rawStepTokens = realSteps.map((s) {
    final instr = s.instruction.toLowerCase();
    return instr
        .split(_tokenSplit)
        .where((t) => t.length > 2)
        .map(_stem)
        .toSet();
  }).toList();

  final canonStepData = realSteps.map((s) {
    final instr = canonicalizeFoodText(s.instruction);
    final toks = instr
        .split(_tokenSplit)
        .where((t) => t.length > 2)
        .map(_stem)
        .toSet();
    return (instr, toks);
  }).toList();

  bool stepNamesSection(int si, Set<String> kws) {
    final toks = rawStepTokens[si];
    return kws.any(toks.contains);
  }

  // Resolve each step's explicit header (if any) to an ingredient section.
  final explicitSection = [
    for (final h in explicitStepHeader) matchHeaderToSection(h) ?? '',
  ];

  // Earliest step for each section (Tier 2 anchor): prefer explicit step
  // header match, falling back to whole-word text mention.
  final sectionStep = <String, int>{};
  for (final secName in sections.keys) {
    final explicitIdx = explicitSection.indexOf(secName);
    if (explicitIdx >= 0) {
      sectionStep[secName] = explicitIdx;
      continue;
    }
    final kws = sectionKeywords[secName];
    if (kws == null) continue;
    for (var si = 0; si < realSteps.length; si++) {
      if (stepNamesSection(si, kws)) {
        sectionStep[secName] = si;
        break;
      }
    }
  }

  // Active component section per step: explicit step header wins; fall back
  // to text-inferred section only when no explicit step header applies.
  final stepSection = List<String>.filled(realSteps.length, '');
  var inferredCurrent = '';
  var prevRawHeader = '';
  for (var si = 0; si < realSteps.length; si++) {
    final rawHeader = explicitStepHeader[si];
    if (explicitSection[si].isNotEmpty) {
      stepSection[si] = explicitSection[si];
      inferredCurrent = explicitSection[si];
    } else {
      if (rawHeader != prevRawHeader) {
        // Entered an explicit header with no matching ingredient section
        // (e.g. "Assembly"): do not carry over the previous section lock.
        inferredCurrent = '';
      }
      for (final entry in sectionKeywords.entries) {
        if (stepNamesSection(si, entry.value)) {
          inferredCurrent = entry.key;
          break;
        }
      }
      stepSection[si] = inferredCurrent;
    }
    prevRawHeader = rawHeader;
  }

  // Precompute significant tokens and canonical signatures per ingredient.
  final parsedIngredients = <String, _ParsedIngredient>{};
  for (final ing in nonHeaders) {
    final canonicalName = canonicalizeFoodText(ing.name).trim();
    final tokens = _significantTokens(canonicalName);
    final sorted = [...tokens]..sort();
    parsedIngredients[ing.id] = _ParsedIngredient(
      canonicalName: canonicalName,
      tokens: tokens,
      signature: sorted.join(' '),
    );
  }

  // Precompute direct-match matrix (ingredients x steps) with precision
  // filtering against conflicting partial multi-word matches.
  final directMatch = <String, Set<int>>{
    for (final ing in nonHeaders) ing.id: <int>{},
  };
  final suppressedAmbiguous = <String>{};
  for (var si = 0; si < realSteps.length; si++) {
    final (instr, toks) = canonStepData[si];
    final curSec = stepSection[si];
    final stepCandidates = <_StepMatch>[];
    final eligibleTokenOwners = <String, Set<String>>{};
    for (final ing in nonHeaders) {
      final ingSec = sectionOf[ing.id] ?? '';
      if (curSec.isNotEmpty && ingSec.isNotEmpty && ingSec != curSec) {
        continue;
      }
      final parsed = parsedIngredients[ing.id]!;
      if (parsed.signature.isNotEmpty) {
        for (final tok in parsed.tokens) {
          (eligibleTokenOwners[tok] ??= <String>{}).add(parsed.signature);
        }
      }
      final match = _matchIngredientForStep(ing.id, parsed, instr, toks);
      if (match != null) stepCandidates.add(match);
    }

    for (final m in stepCandidates) {
      if (!m.isFullMatch) {
        // Suppress partial single-token matches when another distinct
        // section-eligible ingredient shares that token (e.g. "sesame oil"
        // sharing "oil" with "olive oil" in the same section).
        if (m.matchedTokens.length == 1 &&
            (eligibleTokenOwners[m.matchedTokens.single]?.length ?? 0) > 1) {
          suppressedAmbiguous.add(m.ingredientId);
          continue;
        }
        // Suppress partial matches whose matched tokens are already covered
        // by a more specific match on the same step.
        final coveredByMoreSpecific = stepCandidates.any(
          (other) =>
              other.ingredientId != m.ingredientId &&
              other.matchedTokens.containsAll(m.matchedTokens) &&
              (other.isFullMatch ||
                  other.matchedTokens.length > m.matchedTokens.length),
        );
        if (coveredByMoreSpecific) {
          suppressedAmbiguous.add(m.ingredientId);
          continue;
        }
      }
      directMatch[m.ingredientId]!.add(si);
    }
  }

  final stepToIngredients = <String, Set<String>>{};
  final ingredientToSteps = <String, Set<String>>{};

  void link(String stepId, String ingId) {
    (stepToIngredients[stepId] ??= <String>{}).add(ingId);
    (ingredientToSteps[ingId] ??= <String>{}).add(stepId);
  }

  for (var si = 0; si < realSteps.length; si++) {
    final stepId = realSteps[si].id;
    final curSec = stepSection[si];

    for (final ing in nonHeaders) {
      final directSteps = directMatch[ing.id]!;
      if (directSteps.contains(si)) {
        final ingSec = sectionOf[ing.id] ?? '';
        if (curSec.isNotEmpty && ingSec.isNotEmpty && ingSec != curSec) {
          continue;
        }
        link(stepId, ing.id);
        continue;
      }

      // Tier 2 (exclusive): ingredients never named in any step attach to
      // their section's single earliest anchor step, unless a partial match
      // was suppressed as ambiguous.
      if (directSteps.isNotEmpty || suppressedAmbiguous.contains(ing.id)) {
        continue;
      }
      final sec = sectionOf[ing.id] ?? '';
      if (sec.isEmpty || sectionStep[sec] != si) continue;
      link(stepId, ing.id);
    }
  }

  return StepIngredientMatches(
    stepToIngredients: stepToIngredients,
    ingredientToSteps: ingredientToSteps,
  );
}

final _tokenSplit = RegExp(r'[\s,.\-\u2013\u2014;:!?()/]+');

class _ParsedIngredient {
  final String canonicalName;
  final List<String> tokens;
  final String signature;

  const _ParsedIngredient({
    required this.canonicalName,
    required this.tokens,
    required this.signature,
  });
}

class _StepMatch {
  final String ingredientId;
  final Set<String> matchedTokens;
  final bool isFullMatch;

  const _StepMatch({
    required this.ingredientId,
    required this.matchedTokens,
    required this.isFullMatch,
  });
}

Set<String> _sectionKeywordsOf(String name) => name
    .toLowerCase()
    .replaceAll(
      RegExp(
        r'^(for\s+the\s+|para\s+(el|la|los|las)\s+|f\u00fcr\s+(den|die|das)\s+)',
        caseSensitive: false,
      ),
      '',
    )
    .split(_tokenSplit)
    .where((w) => w.length > 2 && !_commonWords.contains(w))
    .map(_stem)
    .where((w) => w.length > 2)
    .toSet();

List<String> _significantTokens(String canonicalName) => canonicalName
    .split(RegExp(r'[\s,/()]+'))
    .where((t) => t.length > 2 && !_commonWords.contains(t))
    .map(_stem)
    .where((t) => t.length > 2)
    .toSet()
    .toList();

bool _containsWholePhrase(String text, String phrase) => RegExp(
      '(?<![a-z0-9])${RegExp.escape(phrase)}(?![a-z0-9])',
    ).hasMatch(text);

/// Matches an ingredient against a canonicalized step (null = no match).
/// Matching is whole-word (via tokenized step text) to avoid substring false
/// positives like "oil" in "boil" or "ice" in "slice".
_StepMatch? _matchIngredientForStep(
  String ingredientId,
  _ParsedIngredient parsed,
  String canonicalInstruction,
  Set<String> instructionTokens,
) {
  final name = parsed.canonicalName;
  if (name.isEmpty) return null;

  final nameTokens = parsed.tokens;
  final matchedTokens = {
    for (final t in nameTokens)
      if (instructionTokens.contains(t)) t,
  };

  if (name.contains(' ') && _containsWholePhrase(canonicalInstruction, name)) {
    return _StepMatch(
      ingredientId: ingredientId,
      matchedTokens: matchedTokens.isNotEmpty ? matchedTokens : nameTokens.toSet(),
      isFullMatch: true,
    );
  }

  if (nameTokens.isEmpty || matchedTokens.isEmpty) return null;

  final isFull = matchedTokens.length == nameTokens.length;
  if (isFull || nameTokens.length <= 2) {
    return _StepMatch(
      ingredientId: ingredientId,
      matchedTokens: matchedTokens,
      isFullMatch: isFull,
    );
  }
  if ((matchedTokens.length / nameTokens.length) >= 0.5) {
    return _StepMatch(
      ingredientId: ingredientId,
      matchedTokens: matchedTokens,
      isFullMatch: false,
    );
  }
  return null;
}

String _stem(String word) {
  var w = word.toLowerCase().trim();
  if (w.length <= 3) return w;

  const irregulars = {
    'potatoes': 'potato',
    'tomatoes': 'tomato',
    'mangoes': 'mango',
    'halves': 'half',
    'leaves': 'leaf',
    'loaves': 'loaf',
    'knives': 'knife',
    'selves': 'self',
    'calves': 'calf',
  };
  if (irregulars.containsKey(w)) return irregulars[w]!;

  if (w.endsWith('ies') && w.length > 4) {
    return '${w.substring(0, w.length - 3)}y';
  }
  if (w.endsWith('ves') && w.length > 4) {
    return '${w.substring(0, w.length - 3)}f';
  }
  if (w.endsWith('es') && w.length > 4) {
    if (!w.endsWith('ss') && !w.endsWith('us')) {
      final without = w.substring(0, w.length - 2);
      if (without.endsWith('o') ||
          without.endsWith('c') ||
          without.endsWith('sh') ||
          without.endsWith('ch') ||
          without.endsWith('x') ||
          without.endsWith('z')) {
        return without;
      }
      return w.substring(0, w.length - 1);
    }
  }
  if (w.endsWith('s') && !w.endsWith('ss') && w.length > 3) {
    return w.substring(0, w.length - 1);
  }

  return w;
}

const _commonWords = {
  // English - articles/prepositions
  'the', 'and', 'for', 'with', 'cut', 'all', 'into', 'from', 'some',
  // English - sizes/amounts
  'large', 'small', 'medium', 'whole', 'half', 'cup', 'cups',
  'tablespoon', 'tablespoons', 'teaspoon', 'teaspoons',
  'pound', 'pounds', 'ounce', 'ounces', 'piece', 'pieces',
  // English - prep descriptors
  'fresh', 'dried', 'frozen', 'canned', 'raw', 'cooked',
  'sliced', 'diced', 'chopped', 'minced', 'grated', 'shredded',
  'crushed', 'ground', 'peeled', 'seeded', 'deveined', 'trimmed',
  'boneless', 'skinless', 'optional', 'taste', 'needed',
  'purpose', 'divided', 'packed', 'lightly', 'finely', 'roughly',
  'thinly', 'thickly', 'softened', 'melted', 'room', 'temperature',
  // German
  'und', 'mit', 'für', 'alle', 'frisch', 'getrocknet',
  'groß', 'große', 'klein', 'kleine', 'mittel', 'ganz', 'halb',
  'tasse', 'tassen', 'stück', 'stücke', 'geschnitten', 'gewürfelt',
  'gehackt', 'fein', 'nach', 'geschmack', 'bedarf',
  // Spanish
  'con', 'para', 'todo', 'toda', 'fresco', 'fresca', 'seco', 'seca',
  'grande', 'pequeño', 'pequeña', 'mediano', 'mediana', 'entero', 'entera',
  'medio', 'media', 'taza', 'tazas', 'trozo', 'trozos', 'cortado', 'cortada',
  'picado', 'picada', 'opcional', 'gusto', 'necesario',
};
