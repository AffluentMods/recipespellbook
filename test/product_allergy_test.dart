// A scanned product against the allergies of the user: what Open Food Facts
// tags, what its ingredient list says, and when neither says enough.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/allergen_data.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/services/barcode_scanner_service.dart';
import 'package:recipespellbook/services/product_allergy_check.dart';
import 'package:recipespellbook/ui/widgets/barcode_allergy_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProductAllergyCheck _check(Map<String, dynamic> record, List<Allergen> among, {String language = 'en'}) {
  final p = ProductInfo.fromOpenFoodFacts({'code': '1', ...record});
  return checkProductAllergies(
    name: p.name,
    ingredients: p.ingredients ?? const [],
    allergensTags: p.allergensTags,
    tracesTags: p.tracesTags,
    among: among,
    appLanguage: language,
  );
}

void main() {
  test('tags of the record, contained and traces', () {
    final c = _check({
      'allergens_tags': ['en:milk', 'en:gluten'],
      'traces_tags': ['en:nuts', 'en:milk'],
      'ingredients_text': 'Sugar, salt',
    }, [Allergen.milk, Allergen.wheat, Allergen.treeNuts, Allergen.peanuts]);
    expect(c.contains, [Allergen.milk, Allergen.wheat]);
    expect(c.traces, [Allergen.treeNuts]);
    expect(c.complete, isTrue);
  });

  test('every tag the database uses is known', () {
    const tags = {
      'en:eggs': Allergen.eggs, 'en:fish': Allergen.fish, 'en:crustaceans': Allergen.shellfish,
      'en:molluscs': Allergen.mollusks, 'en:peanuts': Allergen.peanuts, 'en:soybeans': Allergen.soy,
      'en:sesame-seeds': Allergen.sesame, 'en:mustard': Allergen.mustard, 'en:celery': Allergen.celery,
      'en:lupin': Allergen.lupin, 'en:sulphur-dioxide-and-sulphites': Allergen.sulfites,
      'en:gluten': Allergen.gluten, 'en:kiwi': Allergen.kiwi, 'fr:lait': Allergen.milk,
    };
    for (final MapEntry(key: tag, value: allergen) in tags.entries) {
      expect(_check({'allergens_tags': [tag]}, [allergen]).contains, [allergen], reason: tag);
    }
  });

  test('an ingredient list nobody tagged still warns', () {
    final c = _check({'ingredients_text': 'Sugar, _whey_ powder, palm oil. May contain peanuts, soy'},
        [Allergen.milk, Allergen.peanuts, Allergen.soy, Allergen.eggs]);
    expect(c.contains, [Allergen.milk]);
    expect(c.traces, [Allergen.peanuts, Allergen.soy]);
    final de = _check({'ingredients_text': 'Zucker, Vollmilchpulver, Weizenmehl, Salz. Kann Spuren von Erdn\u00fcssen enthalten'},
        [Allergen.milk, Allergen.wheat, Allergen.peanuts], language: 'de');
    expect(de.contains, [Allergen.milk, Allergen.wheat]);
    expect(de.traces, [Allergen.peanuts]);
  });

  test('a sentence after the traces is about the food again', () {
    final c = _check({'ingredients_text': 'Sugar. May contain nuts. Contains: milk'}, [Allergen.milk, Allergen.treeNuts]);
    expect(c.contains, [Allergen.milk]);
    expect(c.traces, [Allergen.treeNuts]);
  });

  test('silence is not a clean bill', () {
    expect(_check({'product_name': 'Crackers'}, [Allergen.milk]).complete, isFalse);
    // The tags say nothing about garlic.
    expect(_check({'allergens_tags': ['en:milk']}, [Allergen.garlic]).complete, isFalse);
    expect(_check({'allergens_tags': ['en:milk']}, [Allergen.eggs]).complete, isTrue);
    expect(_check({'ingredients_text': '\u03b6\u03ac\u03c7\u03b1\u03c1\u03b7, \u03b1\u03bb\u03ac\u03c4\u03b9'}, [Allergen.milk]).complete, isFalse);
    // The name alone can still warn.
    expect(_check({'product_name': 'Peanut butter'}, [Allergen.peanuts]).contains, [Allergen.peanuts]);
  });

  for (final width in [320.0, 1000.0]) {
    testWidgets('the panel fits and says what it found at $width', (tester) async {
      SharedPreferences.setMockInitialValues({'allergens': ['milk', 'tree_nuts']});
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> show(Widget panel) async {
        await tester.pumpWidget(ProviderScope(
          key: UniqueKey(),
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: panel),
          ),
        ));
        await tester.pumpAndSettle();
      }

      await show(const BarcodeAllergyPanel(allergensTags: ['en:milk'], tracesTags: ['en:nuts'], ingredients: ['milk']));
      expect(find.textContaining('Contains'), findsOneWidget);
      expect(find.textContaining('May contain traces of'), findsOneWidget);
      await show(const BarcodeAllergyPanel(ingredients: ['sugar']));
      expect(find.text('None of your allergens are listed. Check the label to be sure.'), findsOneWidget);
      await show(const BarcodeAllergyPanel(name: 'Snack'));
      expect(find.text('No allergen information for this product. Check the label.'), findsOneWidget);
    });
  }
}
