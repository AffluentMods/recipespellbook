/// Compares what Open Food Facts says about a product with the allergies of
/// the user.
library;

import '../data/allergen_data.dart';
import '../data/ingredient_translations.dart';
import 'allergen_detector.dart';

class ProductAllergyCheck {
  const ProductAllergyCheck({required this.contains, required this.traces, required this.complete});

  final List<Allergen> contains;

  /// Only what is not in [contains] already.
  final List<Allergen> traces;

  /// False when the record is too thin to say that the rest is not in it.
  final bool complete;
}

/// The allergens Open Food Facts keeps a list of, by their tag.
const _tagged = <String, List<Allergen>>{
  'milk': [Allergen.milk],
  'eggs': [Allergen.eggs],
  'fish': [Allergen.fish],
  'crustaceans': [Allergen.shellfish],
  'molluscs': [Allergen.mollusks, Allergen.shellfish],
  'nuts': [Allergen.treeNuts],
  'peanuts': [Allergen.peanuts],
  // Mostly wheat, and the tag does not say which grain it is.
  'gluten': [Allergen.gluten, Allergen.wheat],
  'soybeans': [Allergen.soy],
  'sesame-seeds': [Allergen.sesame],
  'mustard': [Allergen.mustard],
  'celery': [Allergen.celery],
  'lupin': [Allergen.lupin],
  'sulphur-dioxide-and-sulphites': [Allergen.sulfites],
};

final _listed = {for (final allergens in _tagged.values) ...allergens};

/// Where the ingredient list turns into a "may contain" sentence.
final _mayContain = RegExp(
  r'may (?:also )?contain|traces?\b|\bkann\b|spuren|peut contenir|puede contener|trazas|pode conter|vest[i\u00ed]gios|tra[c\u00e7]os'
  r'|pu[o\u00f2] contenere|tracce|\bkan\b|sporen|mo\u017ce zawiera\u0107|\u015bladow'
  '|\u043c\u043e\u0436\u0435\u0442 \u0441\u043e\u0434\u0435\u0440\u0436\u0430\u0442\u044c|\u0441\u043b\u0435\u0434\u044b'
  '|\u53ef\u80fd\u542b\u6709',
  caseSensitive: false,
);

ProductAllergyCheck checkProductAllergies({
  String? name,
  List<String> ingredients = const [],
  List<String> allergensTags = const [],
  List<String> tracesTags = const [],
  required List<Allergen> among,
  required String appLanguage,
}) {
  final contains = <Allergen>{};
  final traces = <Allergen>{};

  void readTags(List<String> tags, Set<Allergen> into) {
    for (final tag in tags) {
      final colon = tag.indexOf(':');
      final language = colon == 2 ? tag.substring(0, 2) : 'en';
      final word = tag.substring(colon + 1).toLowerCase();
      into.addAll(_tagged[word] ??
          AllergenDetector.allergensIn(word.replaceAll('-', ' '), among: among, language: language));
    }
  }

  readTags(allergensTags, contains);
  readTags(tracesTags, traces);

  // Volunteers leave the allergen list empty more often than the ingredients.
  // They write allergens as "_milk_".
  final lines = [
    for (final line in ingredients)
      if (line.replaceAll('_', '').trim() case final text when text.isNotEmpty) text,
  ];
  final language = ingredientLanguageOf(lines, appLanguage: appLanguage);
  if (name != null) contains.addAll(AllergenDetector.allergensIn(name, among: among, language: language));
  var inTraces = false;
  for (final line in lines) {
    // "Salt. May contain nuts": a new sentence is about the food again.
    for (final (i, sentence) in line.split(RegExp(r'\.(?=\s)|\n')).indexed) {
      if (i > 0) inTraces = false;
      final from = _mayContain.firstMatch(sentence)?.start;
      if (from != null && !inTraces) {
        contains.addAll(
            AllergenDetector.allergensIn(sentence.substring(0, from), among: among, language: language));
        inTraces = true;
        traces.addAll(AllergenDetector.allergensIn(sentence.substring(from), among: among, language: language));
      } else {
        (inTraces ? traces : contains)
            .addAll(AllergenDetector.allergensIn(sentence, among: among, language: language));
      }
    }
  }

  return ProductAllergyCheck(
    contains: [for (final a in among) if (contains.contains(a)) a],
    traces: [for (final a in among) if (traces.contains(a) && !contains.contains(a)) a],
    complete: lines.isNotEmpty
        ? AllergenDetector.canRead(lines.join(', '))
        // A filled in list speaks for the allergens it is about.
        : allergensTags.isNotEmpty && among.every(_listed.contains),
  );
}
