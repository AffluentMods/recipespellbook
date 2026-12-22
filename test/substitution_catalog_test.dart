import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/ingredient_substitutions.dart';
import 'package:recipespellbook/data/substitution_catalog.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/ui/screens/settings/ingredient_substitutions_screen.dart';

Map<String, dynamic> _file(String language) =>
    jsonDecode(File('assets/substitutions/$language.json').readAsStringSync()) as Map<String, dynamic>;

SubstitutionCatalog _catalog(String language) => SubstitutionCatalog.of(language, _file(language), _file('en'));

/// The amounts in a text, "1,5" and "1.5" being the same one.
List<String> _numbers(String s) => [
      for (final m in RegExp(r'\d+(?:[.,/:]\d+)*').allMatches(s)) m[0]!.replaceAll(',', '.'),
    ]..sort();

void main() {
  final languages = [for (final l in AppLocalizations.supportedLocales) l.languageCode];
  final texts = {
    ...subsCategories,
    for (final e in allSubstitutions) ...[
      e.ingredient,
      for (final s in e.substitutes) ...[s.name, s.ratio, if (s.notes.isNotEmpty) s.notes],
    ],
  };

  test('there are 12 languages', () => expect(languages, hasLength(12)));

  test('every category is one of the list', () {
    for (final e in allSubstitutions) {
      expect(subsCategories, contains(e.category));
    }
  });

  for (final language in languages) {
    group(language, () {
      final file = _file(language);

      test('every ingredient is in the list of other names', () {
        final match = file['match'] as Map<String, dynamic>;
        expect(match.keys.toSet(), {for (final e in allSubstitutions) e.ingredient});
        for (final names in match.values) {
          expect((names as List).every((n) => (n as String).trim().isNotEmpty), isTrue);
        }
      });

      if (language == 'en') return;

      test('every text is there, with the same amounts', () {
        final text = (file['text'] as Map).cast<String, String>();
        expect(text.keys.toSet(), texts);
        for (final MapEntry(key: english, value: own) in text.entries) {
          expect(own.trim(), isNotEmpty, reason: english);
          expect(_numbers(own), _numbers(english), reason: '$english => $own');
          expect(own, isNot(matches(RegExp('[\u2013\u2014]'))), reason: own);
        }
      });

      test('finds each entry by its own name and by the English one', () {
        final catalog = _catalog(language);
        for (var i = 0; i < allSubstitutions.length; i++) {
          final wanted = catalog.entries[i].ingredient;
          expect(catalog.find(wanted)?.ingredient, wanted);
          expect(catalog.find(allSubstitutions[i].ingredient)?.ingredient, wanted,
              reason: allSubstitutions[i].ingredient);
          expect(catalog.search(wanted).map((e) => e.ingredient), contains(wanted));
          expect(catalog.search(allSubstitutions[i].ingredient).map((e) => e.ingredient), contains(wanted));
        }
      });
    });
  }

  group('a recipe line', () {
    // The line, and the English name of the entry it is (null: none).
    const lines = <String, Map<String, String?>>{
      'en': {
        'Garlic, minced': 'Garlic',
        'cloves of garlic': 'Garlic',
        'garlic cloves crushed': 'Garlic',
        'Unsalted butter (softened)': 'Butter',
        'large eggs': 'Eggs',
        'Peanut butter, smooth': 'Peanut butter',
        'red onions finely chopped': 'Onion',
        'butter or margarine': 'Butter',
        'white rice vinegar': 'Vinegar (white wine)',
        'coconut milk': null,
        'almond butter': null,
        'almond flour': null,
        'butter beans': null,
        'garlic powder': null,
        'eggplant': null,
        'milk chocolate': null,
        'chicken broth': 'Chicken broth',
        'salt': null,
      },
      'de': {
        'Zwiebeln, gehackt': 'Onion',
        'gehackte Zwiebeln': 'Onion',
        'Knoblauchzehen': 'Garlic',
        'Weizenmehl': 'All-purpose flour',
        'Buttermilch': 'Buttermilk',
        'Eier (Größe M)': 'Eggs',
        'Kokosmilch': null,
        'garlic cloves': 'Garlic',
        'Reis': 'Rice',
      },
      'es': {
        'dientes de ajo, picados': 'Garlic',
        'leche entera': 'Milk',
        'leche de coco': null,
        'huevos': 'Eggs',
        'caldo de pollo': 'Chicken broth',
        'cebollas': 'Onion',
      },
      'fr': {
        "gousses d'ail": 'Garlic',
        'oignons émincés': 'Onion',
        'lait de coco': null,
        'œufs': 'Eggs',
        'beurre doux': 'Butter',
      },
      'it': {
        "spicchi d'aglio": 'Garlic',
        'burro morbido': 'Butter',
        'latte di cocco': null,
        'uova': 'Eggs',
        'cipolla tritata': 'Onion',
      },
      'nl': {
        'teentjes knoflook': 'Garlic',
        'uien, gesnipperd': 'Onion',
        'kokosmelk': null,
        'eieren': 'Eggs',
        'roomboter': 'Butter',
      },
      'pt': {
        'dentes de alho': 'Garlic',
        'cebola picada': 'Onion',
        'leite de coco': null,
        'ovos': 'Eggs',
        'manteiga sem sal': 'Butter',
      },
      'pl': {
        'ząbki czosnku': 'Garlic',
        'masła': 'Butter',
        'mleczko kokosowe': null,
        'cebula, posiekana': 'Onion',
        'jajka': 'Eggs',
        'masło orzechowe': 'Peanut butter',
      },
      'ru': {
        'зубчика чеснока': 'Garlic',
        'сахара': 'White sugar',
        'кокосовое молоко': null,
        'лук репчатый, нарезанный': 'Onion',
        'яйца куриные': 'Eggs',
        'сливочного масла': 'Butter',
      },
      'ja': {
        '玉ねぎ（みじん切り）': 'Onion',
        'にんにく': 'Garlic',
        '無塩バター': 'Butter',
        'ココナッツミルク': null,
        '卵': 'Eggs',
        '醤油': 'Soy sauce',
      },
      'ko': {
        '다진 마늘': 'Garlic',
        '양파 가루': null,
        '양파': 'Onion',
        '코코넛 밀크': null,
        '달걀': 'Eggs',
        '진간장': 'Soy sauce',
      },
      'zh': {
        '大蒜，切碎': 'Garlic',
        '鸡蛋': 'Eggs',
        '椰奶': null,
        '蚝油': null,
        '玉米': null,
        '白葡萄酒': 'Wine (white, for cooking)',
        '生抽': 'Soy sauce',
        '无盐黄油': 'Butter',
      },
    };
    for (final MapEntry(key: language, value: cases) in lines.entries) {
      test('in $language', () {
        final catalog = _catalog(language);
        final wrong = <String>[];
        for (final MapEntry(key: line, value: wanted) in cases.entries) {
          final found = catalog.find(line);
          final got = found == null ? null : allSubstitutions[catalog.entries.indexOf(found)].ingredient;
          if (got != wanted) wrong.add('$line: $got, not $wanted');
        }
        expect(wrong, isEmpty);
      });
    }
  });

  test('a text without a translation is shown in English', () {
    final catalog = SubstitutionCatalog.of('de', const {}, _file('en'));
    expect(catalog.entries.first.ingredient, 'Butter');
    expect(catalog.find('butter')?.ingredient, 'Butter');
  });

  Future<void> pump(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('de'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ));
    await tester.runAsync(() => SubstitutionCatalog.load('de'));
    await tester.pumpAndSettle();
  }

  testWidgets('the screen is in the app language and finds an English word too', (tester) async {
    final de = _catalog('de');
    await pump(tester, const IngredientSubstitutionsScreen());
    expect(find.text(de.categoryName('Dairy & Eggs')), findsOneWidget);
    expect(find.text('Dairy & Eggs'), findsNothing);

    await tester.enterText(find.byType(TextField), 'garlic');
    await tester.pumpAndSettle();
    expect(find.text('Knoblauch'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Zwiebel');
    await tester.pumpAndSettle();
    expect(find.text('Zwiebel'), findsWidgets);
  });

  testWidgets('the sheet of a recipe line shows the swaps in the app language', (tester) async {
    await pump(tester, Builder(
      builder: (context) => Scaffold(
        body: TextButton(onPressed: () => showIngredientSubsSheet(context, '2 Knoblauchzehen'), child: const Text('go')),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    final garlic = _catalog('de').find('Knoblauch')!;
    expect(find.text(garlic.substitutes.first.name), findsOneWidget);
    expect(find.text(garlic.substitutes.first.notes), findsOneWidget);
  });
}
