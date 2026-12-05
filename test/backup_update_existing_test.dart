import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/services/export_import_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late ExportImportService service;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    service = ExportImportService(db);
  });

  tearDown(() => db.close());

  test('updateExisting updates matching cookbook and recipes in place and adds new ones', () async {
    // Seed an existing cookbook with two recipes.
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(
      id: 'cb_existing',
      name: 'Breakfast and Brunch',
    ));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'rec_hash',
      cookbookId: 'cb_existing',
      title: 'Crispy Diner-Style Hash Browns',
      description: const Value('Old microwave method'),
      imageServerPath: const Value('user1/old_hash.jpg'),
    ));
    await db.into(db.ingredients).insert(IngredientsCompanion.insert(
      id: 'rec_hash_ing_0',
      recipeId: 'rec_hash',
      sortOrder: 0,
      name: 'old potato',
    ));
    await db.into(db.steps).insert(StepsCompanion.insert(
      id: 'rec_hash_step_0',
      recipeId: 'rec_hash',
      sortOrder: 0,
      instruction: 'Microwave for 2 minutes',
    ));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'rec_keep',
      cookbookId: 'cb_existing',
      title: 'Personal Family Pancakes',
    ));

    final backup = <String, dynamic>{
      'version': '2.0',
      'cookbooks': [
        {
          'cookbook': {'id': 'zip_cb_1', 'name': 'Breakfast and Brunch', 'description': 'Updated desc'},
          'recipes': [
            {
              'id': 'zip_r_1',
              'title': 'Crispy Diner-Style Hash Browns',
              'description': 'Cheesecloth + covered skillet method',
              'cookTimeMinutes': 15,
              'ingredients': [
                {'sortOrder': 0, 'name': 'russet potatoes', 'amount': '2', 'unit': 'lb'},
                {'sortOrder': 1, 'name': 'butter', 'amount': '2', 'unit': 'tbsp'},
              ],
              'steps': [
                {'sortOrder': 0, 'instruction': 'Wring dry in cheesecloth and cook covered 6-7 min'},
              ],
            },
            {
              'id': 'zip_r_2',
              'title': 'New Shakshuka',
              'ingredients': [
                {'sortOrder': 0, 'name': 'eggs', 'amount': '4'},
              ],
              'steps': [
                {'sortOrder': 0, 'instruction': 'Simmer tomatoes and poach eggs'},
              ],
            },
          ],
        },
        {
          'cookbook': {'id': 'zip_cb_2', 'name': 'Slow Cooker and Instant Pot'},
          'recipes': [
            {
              'id': 'zip_r_3',
              'title': 'Mississippi Pot Roast',
              'ingredients': [
                {'sortOrder': 0, 'name': 'chuck roast', 'amount': '3', 'unit': 'lb'},
              ],
              'steps': [
                {'sortOrder': 0, 'instruction': 'Cook on Low 8 hours'},
              ],
            },
          ],
        },
      ],
    };

    final result = await service.importData(backup, updateExisting: true);
    expect(result.success, isTrue, reason: result.message);

    // No "(imported)" duplicate cookbook created: Breakfast keeps its original ID.
    final cookbooks = await db.select(db.cookbooks).get();
    expect(cookbooks.map((c) => c.name).toSet(), containsAll(['Breakfast and Brunch', 'Slow Cooker and Instant Pot']));
    expect(cookbooks.where((c) => c.name.contains('(imported)')), isEmpty);
    final breakfast = cookbooks.firstWhere((c) => c.name == 'Breakfast and Brunch');
    expect(breakfast.id, 'cb_existing');
    expect(breakfast.description, 'Updated desc');

    // Hash browns updated in place under the same recipe ID; personal recipe kept; new recipe added.
    final breakfastRecipes = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_existing'))).get();
    expect(breakfastRecipes.map((r) => r.title).toSet(), {
      'Crispy Diner-Style Hash Browns',
      'Personal Family Pancakes',
      'New Shakshuka',
    });
    final updatedHash = breakfastRecipes.firstWhere((r) => r.id == 'rec_hash');
    expect(updatedHash.description, 'Cheesecloth + covered skillet method');
    expect(updatedHash.cookTimeMinutes, 15);

    final hashIngs = await (db.select(db.ingredients)..where((i) => i.recipeId.equals('rec_hash'))).get();
    expect(hashIngs.map((i) => i.name).toList(), ['russet potatoes', 'butter']);

    final hashSteps = await (db.select(db.steps)..where((s) => s.recipeId.equals('rec_hash'))).get();
    expect(hashSteps.single.instruction, 'Wring dry in cheesecloth and cook covered 6-7 min');

    // New cookbook created with its recipe.
    final slowCooker = cookbooks.firstWhere((c) => c.name == 'Slow Cooker and Instant Pot');
    final slowRecipes = await (db.select(db.recipes)..where((r) => r.cookbookId.equals(slowCooker.id))).get();
    expect(slowRecipes.single.title, 'Mississippi Pot Roast');
  });

  test('importFromZipPath measures packed length before decodeBuffer consumes the stream', () async {
    final tempDir = Directory.systemTemp.createTempSync('rsb_large_zip_');
    addTearDown(() => tempDir.deleteSync(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => tempDir.path,
    );
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), null));

    // Create a zip whose uncompressed payload exceeds restoreLimits(0) (64 MB)
    // but stays well within restoreLimits(packedLength).
    final zipPath = p.join(tempDir.path, 'large.zip');
    final encoder = ZipFileEncoder()..create(zipPath);
    final dataJson = jsonEncode({
      'version': '2.0',
      'cookbooks': [
        {
          'cookbook': {'id': 'cb1', 'name': 'Big Book'},
          'recipes': [
            {
              'id': 'r1',
              'title': 'Big Photo Recipe',
              'imagePath': 'images/photo.jpg',
              'ingredients': [{'sortOrder': 0, 'name': 'salt'}],
              'steps': [{'sortOrder': 0, 'instruction': 'Mix'}],
            },
          ],
        },
      ],
    });
    encoder.addArchiveFile(ArchiveFile('data.json', utf8.encode(dataJson).length, utf8.encode(dataJson)));
    // 66 MB of incompressible-ish data? Actually 2 x 34 MB stored entries = 68 MB packed & unpacked.
    final chunk = Uint8List(34 * 1024 * 1024);
    encoder.addArchiveFile(ArchiveFile.noCompress('images/photo.jpg', chunk.length, chunk));
    encoder.addArchiveFile(ArchiveFile.noCompress('images/extra.jpg', chunk.length, chunk));
    encoder.close();

    final result = await service.importFromZipPath(zipPath, updateExisting: true);
    expect(result.failure, isNot(ImportFailure.tooLarge));
    expect(result.success, isTrue, reason: result.message);
  });
}
