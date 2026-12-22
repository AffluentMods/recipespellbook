// What another app shares to this one: it goes through the Add a recipe
// sheet, into the cookbook the person chooses, and never into nothing.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/material.dart' hide Step;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/services/shared_import.dart';
import 'package:recipespellbook/ui/screens/import/open_shared_import.dart';
import 'package:recipespellbook/ui/widgets/new_recipe_dialog.dart';
import 'package:recipespellbook/utils/pending_deep_link.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'import_preview_harness.dart';
import 'import_sheet_harness.dart';
import 'web_import_helpers.dart';

const _link = 'https://food.example.com/pancakes';
const _written = 'Apple Cake\nIngredients\n2 cups flour\n3 apples\nInstructions\nMix it all.\nBake for an hour.';

/// A library with the one cookbook "Family Cookbook".
Future<AppDatabase> library(WidgetTester tester) async {
  final db = await openDb(tester);
  await tester.runAsync(() => (db.delete(db.cookbooks)..where((c) => c.id.equals('book').not())).go());
  return db;
}

Future<void> share(WidgetTester tester, AppDatabase db, SharedImport shared) async {
  await pumpApp(
    tester,
    db,
    onOpen: (context) => openSharedImport(context, ProviderScope.containerOf(context).read, shared),
  );
}

Future<void> answered(WidgetTester tester) async {
  await settleUntil(tester, () => previewOpen() || find.byIcon(Icons.error_rounded).evaluate().isNotEmpty);
  await settle(tester);
}

void main() {
  useImportFolders();
  useFilePicker();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => splashActive = false);

  testWidgets('a shared link is read like a pasted one', (tester) async {
    final db = await library(tester);
    await withWeb({_link: jsonLdPage(recipeJson())}, () async {
      await share(tester, db, const SharedImport(text: 'Look at this! $_link'));
      await answered(tester);
    });
    expect(previewOpen(), isTrue);
    expect(find.text('Pancakes'), findsWidgets);
    await clearSnackbar(tester);
  });

  testWidgets('a link that does not answer leaves the text that came with it', (tester) async {
    final db = await library(tester);
    await withWeb({}, () async {
      await share(tester, db, const SharedImport(text: '$_written\n$_link'));
      await answered(tester);
    });
    expect(previewOpen(), isTrue);
    expect(find.text('Apple Cake'), findsWidgets);
    await clearSnackbar(tester);
  });

  testWidgets('it says so when nothing was recognised', (tester) async {
    final db = await library(tester);
    await withWeb({}, () async {
      await share(tester, db, const SharedImport(text: _link));
      await answered(tester);
    });
    expect(previewOpen(), isFalse);
    expect(sheetMessage(tester), isNotNull);
    await clearSnackbar(tester);
  });

  testWidgets('with two cookbooks it asks for one first', (tester) async {
    final db = await library(tester);
    await tester.runAsync(
        () => db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'second', name: 'Weeknight Book')));
    await share(tester, db, const SharedImport(text: _written));
    await settleUntil(tester, () => find.text('Weeknight Book').evaluate().isNotEmpty);
    expect(previewOpen(), isFalse);
    await settle(tester);
    await tester.tap(find.text('Weeknight Book').last);
    await answered(tester);
    expect(previewOpen(), isTrue);
    await importSelected(tester, 1);
    expect((await saved(tester, db, 'Apple Cake')).cookbookId, 'second');
    await clearSnackbar(tester);
  });

  testWidgets('a photo with the whole recipe as its caption keeps both', (tester) async {
    final db = await library(tester);
    final file = File(p.join(elsewhere.path, 'cake photo.jpg'))..writeAsBytesSync(photo(1));
    // The way iOS hands the path over.
    await share(tester, db, SharedImport(text: _written, paths: [file.path.replaceAll(' ', '%20')]));
    await answered(tester);
    expect(previewOpen(), isTrue);
    await importSelected(tester, 1);
    final recipe = await saved(tester, db, 'Apple Cake');
    expect(File(recipe.imagePath!).readAsBytesSync(), photo(1));
    expect(file.existsSync(), isTrue, reason: 'the file belongs to the other app');
    await clearSnackbar(tester);
  });

  testWidgets('every recipe of a shared file is offered', (tester) async {
    final db = await library(tester);
    final file = File(p.join(elsewhere.path, 'mine.paprikarecipes'))
      ..writeAsBytesSync(paprikaFile([
        for (final name in ['One', 'Two', 'Three'])
          {'name': name, 'ingredients': '1 cup flour', 'directions': 'Bake.'},
      ]));
    await share(tester, db, SharedImport(paths: [file.path]));
    await answered(tester);
    expect(find.text('Import 3 recipes'), findsOneWidget);
    await clearSnackbar(tester);
  });

  testWidgets('of several recipe files the first is imported, and that is said', (tester) async {
    final db = await library(tester);
    final files = [
      for (final name in ['One', 'Two'])
        File(p.join(elsewhere.path, '$name.json'))
          ..writeAsStringSync(jsonEncode([
            {'name': name, 'ingredients': '1 cup flour', 'directions': 'Bake.'},
          ])),
    ];
    await share(tester, db, SharedImport(paths: [for (final file in files) file.path]));
    await answered(tester);
    expect(find.text('Only the first file is imported. Share the others one at a time.'), findsOneWidget);
    expect(find.text('One'), findsWidgets);
    expect(find.text('Two'), findsNothing);
    await clearSnackbar(tester);
  });

  testWidgets('a file that is gone is said', (tester) async {
    final db = await library(tester);
    await share(tester, db, SharedImport(paths: [p.join(elsewhere.path, 'gone.pdf')]));
    await settle(tester, rounds: 8);
    expect(find.text('That file could not be read.'), findsOneWidget);
    expect(previewOpen(), isFalse);
    await clearSnackbar(tester);
  });

  testWidgets('Cancel stops a link that takes its time, and its answer opens nothing', (tester) async {
    final db = await library(tester);
    final answer = Completer<http.Response>();
    await http.runWithClient(() async {
      await pumpApp(tester, db,
          onOpen: (context) => showImportDialog(context, 'book', shared: const SharedImport(text: _link)));
      await settle(tester, rounds: 3);
      expect(find.text('Cancel'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      answer.complete(http.Response(jsonLdPage(recipeJson()), 200, headers: {'content-type': 'text/html'}));
      await settle(tester, rounds: 8);
    }, () => MockClient((_) => answer.future));
    expect(previewOpen(), isFalse);
    expect(find.text('Cancel'), findsNothing);
  });

  test('what is shared while the splash is up waits for it', () {
    final done = <int>[];
    splashActive = true;
    afterSplash(() => done.add(1));
    expect(done, isEmpty);
    splashActive = false;
    runAfterSplash();
    expect(done, [1]);
    runAfterSplash();
    afterSplash(() => done.add(2));
    expect(done, [1, 2]);
  });

  test('the same share twice is one, and only files of the iOS extension are moved', () {
    expect(const SharedImport(text: 'a', paths: ['x']), const SharedImport(text: 'a', paths: ['x']));
    expect(const SharedImport(text: 'a', paths: ['x']), isNot(const SharedImport(text: 'a', paths: ['y'])));
    expect(SharedImport.isExtensionFile('/private/var/mobile/Containers/Shared/AppGroup/ABC/cake.jpg'), isTrue);
    expect(SharedImport.isExtensionFile('/storage/emulated/0/DCIM/cake.jpg'), isFalse);
  });

  test('files of the iOS extension are taken out of its folder, which goes with the last one', () async {
    final folder = Directory(p.join(elsewhere.path, 'Containers/Shared/AppGroup/ABC/SharedRecipes/1'))
      ..createSync(recursive: true);
    final group = folder.parent.path.replaceAll('\\', '/');
    final names = ['cake 100% rye.jpg', 'soup.pdf'];
    for (final name in names) {
      File('$group/1/$name').writeAsStringSync(name);
    }
    final readable = await SharedImport(paths: [for (final name in names) '$group/1/$name']).withReadableFiles();
    expect(readable.paths.map(p.basename), names);
    expect(readable.paths.map((path) => File(path).readAsStringSync()), names);
    expect(folder.existsSync(), isFalse);
    expect(folder.parent.existsSync(), isTrue);
  });
}
