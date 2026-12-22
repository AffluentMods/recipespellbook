import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/services/recipe_file_importers/file_import_dispatcher.dart';
import 'package:recipespellbook/services/recipe_file_importers/skipped_recipes.dart';

Uint8List _paprika(Map<String, List<int>> files) {
  final archive = Archive();
  files.forEach((name, bytes) => archive.addFile(ArchiveFile(name, bytes.length, bytes)));
  return Uint8List.fromList(ZipEncoder().encode(archive)!);
}

List<int> _recipe(String name) => GZipEncoder().encode(
    utf8.encode(jsonEncode({'name': name, 'ingredients': '1 cup rice', 'directions': 'Cook it.'})))!;

void main() {
  test('a damaged recipe in an export is counted, the others come in', () async {
    var skipped = 0;
    final recipes = await FileImportDispatcher.importFile(
      'export.paprikarecipes',
      bytes: _paprika({
        'a.paprikarecipe': _recipe('Rice'),
        'b.paprikarecipe': utf8.encode('not a recipe at all'),
        'c.paprikarecipe': _recipe('More rice'),
      }),
      onSkipped: (n) => skipped = n,
    );
    expect(recipes, hasLength(2));
    expect(skipped, 1);
  });

  test('a clean export reports nothing', () async {
    var called = false;
    await FileImportDispatcher.importFile(
      'export.zip',
      bytes: _paprika({'a.paprikarecipe': _recipe('Rice')}),
      onSkipped: (_) => called = true,
    );
    expect(called, isFalse);
  });

  test('the count belongs to one import and is ignored outside of one', () async {
    SkippedRecipes.add();
    final (_, first) = await SkippedRecipes.count(() async => SkippedRecipes.add());
    final (_, second) = await SkippedRecipes.count(() async {});
    expect((first, second), (1, 0));
  });
}
