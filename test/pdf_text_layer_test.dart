// Reading the text a PDF carries itself: standard and embedded fonts, pages
// drawn out of reading order (as Chrome on Android saves web pages), two
// columns kept apart, and scans or broken files read as "no text".
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:recipespellbook/models/imported_recipe.dart';
import 'package:recipespellbook/services/pdf_recipe_text.dart';
import 'package:recipespellbook/services/pdf_text_layer.dart';
import 'package:recipespellbook/services/recipe_import_engine.dart';

Future<Uint8List> pdfOf(List<pw.Widget Function()> pages, {pw.ThemeData? theme}) {
  final doc = pw.Document(theme: theme);
  for (final page in pages) {
    doc.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => page()));
  }
  return doc.save();
}

pw.Widget lines(List<String> texts) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [for (final t in texts) pw.Text(t)],
    );

const recipe = [
  'Apple Cake',
  'Ingredients',
  '2 cups flour',
  '1 teaspoon baking soda',
  'Instructions',
  '1. Heat the oven to 180 C.',
  '2. Mix everything and bake for 40 minutes.',
];

void main() {
  test('a PDF with a standard font reads back line by line, page by page', () async {
    final bytes = await pdfOf([() => lines(recipe), () => lines(['Notes', 'Keeps three days.'])]);
    final layer = PdfTextLayer.read(bytes);
    expect(layer.pages, hasLength(2));
    expect(layer.pages.first.split('\n'), recipe);
    expect(layer.pages.last.split('\n'), ['Notes', 'Keeps three days.']);
    expect(layer.usable, isTrue);
    expect(layer.text.split('\n').where((line) => line == pdfPageBreak), hasLength(1));
    // Where the lines stand on the page, as parts of its size.
    expect(layer.boxes.first, isNotEmpty);
    for (final (left, top, right, bottom) in layer.boxes.expand((page) => page)) {
      expect(left, inInclusiveRange(0, 1));
      expect(right, greaterThan(left));
      expect(bottom, greaterThan(top));
      expect(bottom, lessThanOrEqualTo(1));
    }
    // The text is at the top of the page.
    expect(layer.boxes.first.first.$2, lessThan(0.3));
  });

  test('an embedded font with accents and Cyrillic reads back exactly', () async {
    final font = pw.Font.ttf(File('assets/google_fonts/NotoSans-Regular.ttf').readAsBytesSync().buffer.asByteData());
    final texts = ['Crème brûlée à l\'orange', 'Борщ со сметаной', 'Ingredients for 4 people, gently whisked'];
    final bytes = await pdfOf([() => lines([...texts, ...recipe])], theme: pw.ThemeData.withFont(base: font));
    final layer = PdfTextLayer.read(bytes);
    expect(layer.pages.single.split('\n').take(3), texts);
    expect(layer.usable, isTrue);
  });

  test('text drawn out of reading order is put back in page order', () async {
    // Drawn: the heading low on the page first, then the lines above it.
    final bytes = await pdfOf([
      () => pw.Stack(children: [
            pw.Positioned(left: 0, top: 300, child: pw.Text('Notes')),
            pw.Positioned(left: 0, top: 320, child: pw.Text('Keeps three days in a tin.')),
            pw.Positioned(left: 0, top: 100, child: pw.Text('Instructions')),
            pw.Positioned(left: 0, top: 120, child: pw.Text('Bake the cake for forty minutes.')),
            pw.Positioned(left: 0, top: 20, child: pw.Text('Apple Cake with a crumb topping')),
          ]),
    ]);
    expect(PdfTextLayer.read(bytes).pages.single.split('\n'), [
      'Apple Cake with a crumb topping',
      'Instructions',
      'Bake the cake for forty minutes.',
      'Notes',
      'Keeps three days in a tin.',
    ]);
  });

  test('two columns stay apart: the left one, then the right one', () async {
    final bytes = await pdfOf([
      () => pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Expanded(child: lines(['Ingredients', '2 cups flour', '1 egg'])),
            pw.Expanded(child: lines(['Instructions', 'Mix the flour and the egg.', 'Bake until golden.'])),
          ]),
    ]);
    expect(PdfTextLayer.read(bytes).pages.single.split('\n'), [
      'Ingredients', '2 cups flour', '1 egg', 'Instructions', 'Mix the flour and the egg.', 'Bake until golden.',
    ]);
  });

  test('a scan or a file that is not a PDF has no usable text', () async {
    final picture = pw.MemoryImage(base64Png);
    final scan = await pdfOf([() => pw.Image(picture, width: 200)]);
    expect(PdfTextLayer.read(scan).usable, isFalse);
    expect(PdfTextLayer.read(Uint8List.fromList('not a pdf at all'.codeUnits)).usable, isFalse);
    expect(PdfTextLayer.read(Uint8List(0)).pages, isEmpty);
  });

  group('tidying a printed recipe page', () {
    test('labels on one line are split, the byline and the rating go, step numbers get their stop', () {
      final tidy = tidyPdfRecipeText([
        'Lemon Bars',
        '4.8 from 120 reviews',
        'Author: Jo Baker Prep Time: 20 minutes Cook Time: 30 minutes',
        'Total Time: 50 minutes Yield: 16 bars',
        'Ingredients',
        '1 cup flour',
        'Instructions',
        '1 Heat the oven.',
        '2 Press the crust into the pan.',
        'Notes',
        '1 Keeps a week.',
        '2 Freezes well.',
      ].join('\n'));
      expect(tidy.split('\n'), [
        'Lemon Bars',
        'Prep Time: 20 minutes',
        'Cook Time: 30 minutes',
        'Total Time: 50 minutes',
        'Yield: 16 bars',
        'Ingredients',
        '1 cup flour',
        'Instructions',
        '1. Heat the oven.',
        '2. Press the crust into the pan.',
        'Notes',
        '1. Keeps a week.',
        '2. Freezes well.',
      ]);
    });

    test('amounts under the ingredients heading keep their numbers', () {
      expect(tidyPdfRecipeText('Ingredients\n2 Eggs\n3 Lemons'), 'Ingredients\n2 Eggs\n3 Lemons');
    });

    test('a printed recipe card reads as one recipe with its steps, times and servings', () {
      final text = tidyPdfRecipeText([
        'Lemon Bars',
        'Author: Jo Baker Prep Time: 20 minutes Cook Time: 30 minutes',
        'Total Time: 50 minutes Yield: 16 bars',
        'Bright, tangy bars with a buttery shortbread crust.',
        'Ingredients',
        '1 cup (125g) all-purpose flour',
        '1/2 cup (115g) butter, melted',
        '3 large eggs',
        '1 cup (200g) sugar',
        'Instructions',
        '1 Heat the oven to 350F and line a square pan.',
        '2 Press the flour and butter into the pan and bake for 15 minutes.',
        '3 Whisk the eggs and sugar, pour over the crust and bake for 15 minutes more.',
        'Notes',
        '1 Keeps a week in the fridge.',
        'Find it online: https://example.com/lemon-bars/',
      ].join('\n'));
      final recipes = RecipeImportEngine.parseOcrTextMulti(text);
      expect(recipes, hasLength(1));
      final ImportedRecipe r = recipes.single;
      expect(r.title, 'Lemon Bars');
      expect(r.prepTimeMinutes, 20);
      expect(r.cookTimeMinutes, 30);
      expect(r.servings, contains('16'));
      expect(r.ingredients, hasLength(4));
      expect(r.instructions, hasLength(3));
      expect(r.description, startsWith('Bright, tangy bars'));
      expect(recipeLinkIn(text), 'https://example.com/lemon-bars/');
    });
  });

  group('the page a PDF came from', () {
    test('a "Find it online" line names it', () {
      expect(recipeLinkIn('Notes\nFind it online: https://example.com/apple-cake/.'), 'https://example.com/apple-cake/');
    });

    test('the only page link counts; shops, social and short links do not', () {
      expect(
        recipeLinkIn('Pan: https://amzn.to/abc123\nhttps://www.pinterest.com/pin/1\nhttps://example.com/apple-cake/'),
        'https://example.com/apple-cake/',
      );
    });

    test('two different pages, or a home page, name none', () {
      expect(recipeLinkIn('https://example.com/apple-cake/ and https://example.com/pear-cake/'), isNull);
      expect(recipeLinkIn('Visit https://example.com/'), isNull);
    });

    test('a link read from a picture with a space after a dot is joined again', () {
      expect(recipeLinkIn('https://example. com/apple-cake/'), 'https://example.com/apple-cake/');
    });
  });
}

/// A small grey PNG, standing in for a scanned page.
final base64Png = Uint8List.fromList(img.encodePng(img.Image(width: 8, height: 8)..clear(img.ColorRgb8(128, 128, 128))));
