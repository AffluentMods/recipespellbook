// What a recipe file holds that used to get lost on the way in: photos kept in
// memory, long ingredients, the wrapped lines of Meal-Master, lines that fit
// nowhere, and the text of Word and rich text documents.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/models/imported_recipe.dart';
import 'package:recipespellbook/services/imported_recipe_saver.dart';
import 'package:recipespellbook/services/recipe_file_importers/file_import_dispatcher.dart';
import 'package:recipespellbook/services/recipe_file_importers/import_photos.dart';
import 'package:recipespellbook/services/recipe_import_engine.dart';

Uint8List zipOf(Map<String, List<int>> files) {
  final archive = Archive();
  files.forEach((name, bytes) => archive.addFile(ArchiveFile(name, bytes.length, bytes)));
  return Uint8List.fromList(ZipEncoder().encode(archive)!);
}

Uint8List photo(int seed) =>
    Uint8List.fromList([0xFF, 0xD8, 0xFF, ...List.generate(4000, (i) => (i * 7 + seed * 13) % 256)]);

Future<List<ImportedRecipe>> import(String name, String text) =>
    FileImportDispatcher.importFromBytes(Uint8List.fromList(utf8.encode(text)), name);

void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('import_file_details'));
  tearDown(() => folder.deleteSync(recursive: true));

  test('the photos of an export go to files one by one', () async {
    List<int> recipe(int i) => GZipEncoder().encode(utf8.encode(jsonEncode({
          'name': 'Recipe $i',
          'ingredients': '1 cup flour',
          'directions': 'Bake.',
          'photo_data': base64Encode(photo(i)),
        })))!;
    final photos = '${folder.path}/photos';
    final recipes = await FileImportDispatcher.importFile(
      'mine.paprikarecipes',
      bytes: zipOf({for (var i = 0; i < 3; i++) 'r$i.paprikarecipe': recipe(i)}),
      photoFolder: photos,
    );
    expect(recipes.map((r) => r.imageData), everyElement(isNull));
    expect(recipes.map((r) => r.imagePath).toSet(), hasLength(3));
    for (final (i, r) in recipes.indexed) {
      expect(File(r.imagePath!).readAsBytesSync(), photo(i));
    }
  });

  test('a step photo of an export goes to a file and is saved from there', () async {
    final photos = '${folder.path}/photos';
    final recipes = OwnExport.recipes({
        'version': 1,
        'cookbook': {'id': 'c', 'name': 'Mine'},
        'recipes': [
          {
            'id': 'r',
            'title': 'Cake',
            'ingredients': [
              {'id': 'i', 'name': 'flour'},
            ],
            'steps': [
              {'instruction': 'Mix.', 'imageBase64': base64Encode(photo(5))},
              {'instruction': 'Bake.'},
            ],
          },
        ],
    });
    ImportPhotos.inFolder(photos, () => recipes.forEach(ImportPhotos.release));
    expect(recipes.single.stepRows!.first.imageData, isNull);
    expect(recipes.single.stepRows!.first.hasPhoto, isTrue);
    final docs = '${folder.path}/docs';
    final stored = await ImportedRecipeSaver.storeStepImages(recipes.single, documentsDir: docs, temporaryFolder: photos);
    expect(stored.last, isNull);
    Directory(photos).deleteSync(recursive: true);
    expect(File(stored.first!).readAsBytesSync(), photo(5));
  });

  test('an ingredient longer than the table takes goes on in its note', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final long = '2 cups flour ${List.generate(60, (i) => 'word$i').join(' ')}';
    final id = await ImportedRecipeSaver.save(
      db,
      cookbookId: 'book',
      recipe: ImportedRecipe(title: 'Cake', ingredients: [long, '1 egg'], instructions: const ['Bake.']),
    );
    final rows = await (db.select(db.ingredients)..where((t) => t.recipeId.equals(id))).get();
    final first = rows.firstWhere((row) => row.sortOrder == 0);
    expect(first.name.length, lessThanOrEqualTo(200));
    expect(first.amount, '2');
    expect('${first.amount} ${first.unit} ${first.name} ${first.notes}', endsWith(long.substring(long.indexOf('flour'))));
    expect(rows.firstWhere((row) => row.sortOrder == 1).notes, isNull);
  });

  group('Meal-Master', () {
    test('note lines join their ingredient and wrapped steps are put together', () async {
      final recipe = (await import('chili.mmf', '''
MMMMM----- Recipe via Meal-Master (tm) v8.05

      Title: Pot Roast
 Categories: Beef
      Yield: 4 Servings

      3 lb Beef chuck roast
           -- trimmed of fat
      2 c  Beef stock, low in salt
      1 ea Onion
           --chopped

  Heat the oil in a heavy pot over a high flame and brown the meat on all
  sides. Bake at
  350 F for three hours, turning the roast every hour, until a fork goes
  in.

  Rest it.
  1. Slice the meat.
  2. Serve it.

MMMMM
''')).single;
      expect(recipe.ingredients, hasLength(3));
      expect(recipe.ingredients.first, contains('Beef chuck roast trimmed of fat'));
      expect(recipe.ingredients.last, endsWith('Onion chopped'));
      expect(recipe.instructions, [
        'Heat the oil in a heavy pot over a high flame and brown the meat on all sides. Bake at '
            '350 F for three hours, turning the roast every hour, until a fork goes in.',
        'Rest it.',
        '1. Slice the meat.',
        '2. Serve it.',
      ]);
    });

    test('in two columns each note goes to the ingredient above it', () async {
      String columns(String left, String right) => '${left.padRight(41)}$right';
      final recipe = (await import('two.mmf', [
        'MMMMM----- Recipe via Meal-Master (tm) v8.05',
        '',
        '      Title: Two Columns',
        '      Yield: 4 Servings',
        '',
        columns('      1 c  Flour', '      2 ea Eggs'),
        columns('           -- sifted', '           -- beaten'),
        '',
        '  Mix it all.',
        '',
        'MMMMM',
      ].join('\n'))).single;
      expect(recipe.ingredients, hasLength(2));
      expect(recipe.ingredients.first, endsWith('Flour sifted'));
      expect(recipe.ingredients.last, endsWith('Eggs beaten'));
    });
  });

  test('a pasted line that fits nowhere goes to the notes', () {
    final recipe = RecipeImportEngine.parseFromText('Apple Cake\n'
        'A cake for a cold day in autumn, with cream.\n\n'
        'Aunt Petra, 1983\n\n'
        'Ingredients\n2 cups flour\n3 apples\n\nInstructions\nMix everything.\nBake for an hour.');
    expect(recipe.title, 'Apple Cake');
    expect(recipe.notes, contains('Aunt Petra, 1983'));
  });

  group('documents', () {
    test('a Word document is read as the text it shows', () async {
      String p(String text) => '<w:p><w:r><w:t xml:space="preserve">$text</w:t></w:r></w:p>';
      final xml = '<?xml version="1.0" encoding="UTF-8"?><w:document><w:body>'
          '${p('Mac &amp; Cheese')}<w:p/>${p('Ingredients')}'
          '<w:p><w:r><w:t>2 cups </w:t></w:r><w:r><w:tab/><w:t>macaroni</w:t></w:r></w:p>${p('1 cup cheese')}'
          '<w:p><w:r><w:delText>old text</w:delText></w:r></w:p>'
          '${p('Instructions')}${p('Boil the macaroni.')}${p('Stir in the cheese.')}'
          '</w:body></w:document>';
      final recipe = (await FileImportDispatcher.importFromBytes(
              zipOf({'[Content_Types].xml': utf8.encode('<Types/>'), 'word/document.xml': utf8.encode(xml)}), 'mac.docx'))
          .single;
      expect(recipe.title, 'Mac & Cheese');
      expect(recipe.ingredients, ['2 cups macaroni', '1 cup cheese']);
      expect(recipe.instructions, ['Boil the macaroni.', 'Stir in the cheese.']);
    });

    test('rich text is read as the text it shows', () async {
      const rtf = r"{\rtf1\ansi\ansicpg1252\deff0{\fonttbl{\f0\fswiss Helvetica;}}{\colortbl;\red0\green0\blue0;}"
          r"{\*\generator Riched20;}\uc1\pard\f0\fs24 Cr\'e8me br\u251\'fbl\u233?e\par\par Ingredients\par "
          r"2 cups cream\par 4 {\b egg} yolks\par\par Instructions\par Heat the cream.\par Bake for 40 minutes.\par}";
      for (final name in ['creme.rtf', 'creme.txt']) {
        final recipe = (await import(name, rtf)).single;
        expect(recipe.title, 'Crème brûlée');
        expect(recipe.ingredients, ['2 cups cream', '4 egg yolks']);
        expect(recipe.instructions, ['Heat the cream.', 'Bake for 40 minutes.']);
      }
    });
  });
}
