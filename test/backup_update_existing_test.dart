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

  test('updateExisting with a new cookbook includes recipes whose ids exist in another cookbook', () async {
    final earlier = DateTime(2026, 11, 1);
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(
      id: 'cb_library',
      name: '.Library',
      createdAt: Value(earlier),
      updatedAt: Value(earlier),
    ));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'r_negroni',
      cookbookId: 'cb_library',
      title: 'Negroni',
      description: const Value('Library version'),
      createdAt: Value(earlier),
      updatedAt: Value(earlier),
    ));
    await db.into(db.ingredients).insert(IngredientsCompanion.insert(
      id: 'r_negroni_ing_0',
      recipeId: 'r_negroni',
      sortOrder: 0,
      name: 'gin',
    ));

    final drinksFile = <String, dynamic>{
      'version': '2.0',
      'exportedAt': '2026-12-20T10:00:00.000',
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_negroni',
              'title': 'Negroni',
              'description': 'Drinks version',
              'updatedAt': '2026-12-20T10:00:00.000',
              'ingredients': [
                {'id': 'ing_c', 'sortOrder': 0, 'name': 'campari'},
              ],
              'steps': [
                {'id': 'step_c', 'sortOrder': 0, 'instruction': 'Stir over ice'},
              ],
            },
            {
              'id': 'r_gimlet',
              'title': 'Gimlet',
              'updatedAt': '2026-12-20T10:00:00.000',
              'ingredients': [
                {'id': 'ing_l', 'sortOrder': 0, 'name': 'lime juice'},
              ],
              'steps': [
                {'id': 'step_l', 'sortOrder': 0, 'instruction': 'Shake and strain'},
              ],
            },
          ],
        },
      ],
    };

    final result = await service.importData(drinksFile, updateExisting: true);
    expect(result.success, isTrue, reason: result.message);
    expect(result.cookbooksImported, 1);
    expect(result.recipesImported, 2);
    expect(result.recipesSkipped, 0);
    expect(result.importedCookbookId, 'cb_drinks');

    // Drinks gets both recipes; Negroni gets a fresh id so .Library is untouched.
    final drinksRecipes = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_drinks'))).get();
    expect(drinksRecipes.map((r) => r.title).toSet(), {'Negroni', 'Gimlet'});
    final drinksNegroni = drinksRecipes.firstWhere((r) => r.title == 'Negroni');
    expect(drinksNegroni.id, isNot('r_negroni'));
    expect(drinksNegroni.description, 'Drinks version');
    final drinksNegroniIngs =
        await (db.select(db.ingredients)..where((i) => i.recipeId.equals(drinksNegroni.id))).get();
    expect(drinksNegroniIngs.single.name, 'campari');

    // .Library keeps its own Negroni untouched.
    final libraryNegroni = await (db.select(db.recipes)..where((r) => r.id.equals('r_negroni'))).getSingle();
    expect(libraryNegroni.cookbookId, 'cb_library');
    expect(libraryNegroni.description, 'Library version');
    final libraryNegroniIngs = await (db.select(db.ingredients)..where((i) => i.recipeId.equals('r_negroni'))).get();
    expect(libraryNegroniIngs.single.name, 'gin');

    // Re-importing the same file updates Drinks in place with no duplicates.
    final drinksUpdated = jsonDecode(jsonEncode(drinksFile)) as Map<String, dynamic>;
    final drinksList = ((drinksUpdated['cookbooks'] as List).single as Map)['recipes'] as List;
    (drinksList[0] as Map)['description'] = 'Drinks v2';
    (drinksList[0] as Map)['updatedAt'] = '2099-01-01T00:00:00.000';
    (drinksList[1] as Map)['updatedAt'] = '2099-01-01T00:00:00.000';

    final second = await service.importData(drinksUpdated, updateExisting: true);
    expect(second.success, isTrue, reason: second.message);
    final drinksAfter = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_drinks'))).get();
    expect(drinksAfter, hasLength(2));
    expect(drinksAfter.firstWhere((r) => r.title == 'Negroni').id, drinksNegroni.id);
    expect(drinksAfter.firstWhere((r) => r.title == 'Negroni').description, 'Drinks v2');
    expect((await (db.select(db.recipes)..where((r) => r.id.equals('r_negroni'))).getSingle()).description,
        'Library version');
  });

  test('updateExisting with a new cookbook whose recipes are ALL held elsewhere still creates it whole', () async {
    final newerLocal = DateTime(2026, 12, 25);
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(
      id: 'cb_library',
      name: '.Library',
      createdAt: Value(newerLocal),
      updatedAt: Value(newerLocal),
    ));
    for (final (id, title) in [('r_negroni', 'Negroni'), ('r_mojito', 'Mojito')]) {
      await db.into(db.recipes).insert(RecipesCompanion.insert(
        id: id,
        cookbookId: 'cb_library',
        title: title,
        description: const Value('Library copy'),
        createdAt: Value(newerLocal),
        updatedAt: Value(newerLocal),
      ));
    }

    final drinksFile = <String, dynamic>{
      'version': '2.0',
      'exportedAt': '2026-12-01T10:00:00.000',
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_negroni',
              'title': 'Negroni',
              'description': 'Drinks copy',
              'updatedAt': '2026-12-01T10:00:00.000',
              'ingredients': [{'id': 'i1', 'sortOrder': 0, 'name': 'gin'}],
              'steps': [{'id': 's1', 'sortOrder': 0, 'instruction': 'Stir'}],
            },
            {
              'id': 'r_mojito',
              'title': 'Mojito',
              'description': 'Drinks copy',
              'updatedAt': '2026-12-01T10:00:00.000',
              'ingredients': [{'id': 'i2', 'sortOrder': 0, 'name': 'mint'}],
              'steps': [{'id': 's2', 'sortOrder': 0, 'instruction': 'Muddle'}],
            },
          ],
        },
      ],
    };

    final result = await service.importData(drinksFile, updateExisting: true);
    expect(result.success, isTrue, reason: result.message);
    expect(result.cookbooksImported, 1);
    expect(result.recipesImported, 2);
    expect(result.recipesSkipped, 0);
    expect(result.importedCookbookId, 'cb_drinks');

    final cookbooks = await db.select(db.cookbooks).get();
    expect(cookbooks.map((c) => c.id), containsAll(['cb_library', 'cb_drinks']));

    final drinksRecipes = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_drinks'))).get();
    expect(drinksRecipes.map((r) => r.title).toSet(), {'Negroni', 'Mojito'});
    expect(drinksRecipes.every((r) => r.description == 'Drinks copy'), isTrue);

    final libraryRecipes = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_library'))).get();
    expect(libraryRecipes.map((r) => r.id).toSet(), {'r_negroni', 'r_mojito'});
    expect(libraryRecipes.every((r) => r.description == 'Library copy'), isTrue);
  });

  test('updateExisting with a new cookbook keeps internal recipeLinks pointing inside the new cookbook', () async {
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb_library', name: '.Library'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'r_syrup',
      cookbookId: 'cb_library',
      title: 'Simple Syrup',
    ));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'r_mojito',
      cookbookId: 'cb_library',
      title: 'Mojito',
    ));

    final drinksFile = <String, dynamic>{
      'version': '2.0',
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_syrup',
              'title': 'Simple Syrup',
              'ingredients': [{'id': 'ing_sugar', 'sortOrder': 0, 'name': 'sugar'}],
              'steps': [{'id': 'step_sugar', 'sortOrder': 0, 'instruction': 'Dissolve'}],
            },
            {
              'id': 'r_mojito',
              'title': 'Mojito',
              'ingredients': [{'id': 'ing_syrup', 'sortOrder': 0, 'name': 'Simple Syrup'}],
              'steps': [{'id': 'step_m', 'sortOrder': 0, 'instruction': 'Build in glass'}],
              'recipeLinks': [
                {'ingredientId': 'ing_syrup', 'linkedRecipeId': 'r_syrup', 'scale': 1.0, 'sortOrder': 0},
              ],
            },
          ],
        },
      ],
    };

    final result = await service.importData(drinksFile, updateExisting: true);
    expect(result.success, isTrue, reason: result.message);

    final drinksRecipes = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_drinks'))).get();
    final drinksSyrup = drinksRecipes.singleWhere((r) => r.title == 'Simple Syrup');
    final drinksMojito = drinksRecipes.singleWhere((r) => r.title == 'Mojito');
    final links = await (db.select(db.recipeLinks)..where((l) => l.sourceRecipeId.equals(drinksMojito.id))).get();
    expect(links.single.linkedRecipeId, drinksSyrup.id);
    expect(links.single.linkedRecipeId, isNot('r_syrup'));
  });

  test('re-importing a newer cookbook after a title rename updates its own re-keyed copy and leaves other cookbooks untouched', () async {
    final older = DateTime(2026, 12, 1, 10, 0);
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb_library', name: '.Library'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'r_negroni',
      cookbookId: 'cb_library',
      title: 'Negroni',
      description: const Value('Library version'),
      createdAt: Value(older),
      updatedAt: Value(older),
    ));
    await db.into(db.ingredients).insert(IngredientsCompanion.insert(
      id: 'r_negroni_ing_0',
      recipeId: 'r_negroni',
      sortOrder: 0,
      name: 'library gin',
    ));

    // Step 1: Import Drinks with r_negroni (updateExisting: true) -> gets a fresh id in Drinks.
    final drinksV1 = <String, dynamic>{
      'version': '2.0',
      'exportedAt': '2026-12-01T12:00:00.000',
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_negroni',
              'title': 'Negroni',
              'description': 'Drinks v1',
              'updatedAt': '2026-12-01T12:00:00.000',
              'ingredients': [{'id': 'i1', 'sortOrder': 0, 'name': 'campari'}],
              'steps': [{'id': 's1', 'sortOrder': 0, 'instruction': 'Stir with ice'}],
            },
          ],
        },
      ],
    };

    final first = await service.importData(drinksV1, updateExisting: true);
    expect(first.success, isTrue, reason: first.message);
    expect(first.recipesImported, 1);

    final drinksAfterV1 = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_drinks'))).get();
    expect(drinksAfterV1, hasLength(1));
    final drinksNegroniId = drinksAfterV1.single.id;
    expect(drinksNegroniId, isNot('r_negroni'));

    // Shared export of Drinks must not leak the local importId mapping.
    final shared = await service.exportCookbook('cb_drinks');
    final sharedRecipe = (shared['recipes'] as List).single as Map<String, dynamic>;
    expect(sharedRecipe['extras'], isNull);

    // Step 2: Re-import a newer Drinks file where r_negroni was renamed to "Classic Negroni".
    final v2Time = DateTime.now().add(const Duration(days: 1)).toIso8601String();
    final drinksV2 = <String, dynamic>{
      'version': '2.0',
      'exportedAt': v2Time,
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_negroni',
              'title': 'Classic Negroni',
              'description': 'Drinks v2',
              'updatedAt': v2Time,
              'ingredients': [{'id': 'i1', 'sortOrder': 0, 'name': 'sweet vermouth'}],
              'steps': [{'id': 's1', 'sortOrder': 0, 'instruction': 'Stir over a big cube'}],
            },
          ],
        },
      ],
    };

    final second = await service.importData(drinksV2, updateExisting: true);
    expect(second.success, isTrue, reason: second.message);
    expect(second.recipesImported, 1);
    expect(second.recipesSkipped, 0);

    // Drinks copy updated in place under the same id, no duplicates.
    final drinksAfterV2 = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_drinks'))).get();
    expect(drinksAfterV2, hasLength(1));
    expect(drinksAfterV2.single.id, drinksNegroniId);
    expect(drinksAfterV2.single.title, 'Classic Negroni');
    expect(drinksAfterV2.single.description, 'Drinks v2');
    final drinksIngs = await (db.select(db.ingredients)..where((i) => i.recipeId.equals(drinksNegroniId))).get();
    expect(drinksIngs.map((i) => i.name).toList(), ['sweet vermouth']);

    // .Library's original r_negroni is completely untouched.
    final libraryAfterV2 = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_library'))).get();
    expect(libraryAfterV2, hasLength(1));
    expect(libraryAfterV2.single.id, 'r_negroni');
    expect(libraryAfterV2.single.title, 'Negroni');
    expect(libraryAfterV2.single.description, 'Library version');
    final libraryIngs = await (db.select(db.ingredients)..where((i) => i.recipeId.equals('r_negroni'))).get();
    expect(libraryIngs.map((i) => i.name).toList(), ['library gin']);

    // Step 3: Even after trashing Drinks's copy, re-importing with another title rename restores it in place.
    await (db.update(db.recipes)..where((r) => r.id.equals(drinksNegroniId)))
        .write(RecipesCompanion(deletedAt: Value(DateTime.now())));
    final v3Time = DateTime.now().add(const Duration(days: 2)).toIso8601String();
    final drinksV3 = <String, dynamic>{
      'version': '2.0',
      'exportedAt': v3Time,
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_negroni',
              'title': 'Barrel-Aged Negroni',
              'description': 'Drinks v3',
              'updatedAt': v3Time,
              'ingredients': [{'id': 'i1', 'sortOrder': 0, 'name': 'aged gin'}],
              'steps': [{'id': 's1', 'sortOrder': 0, 'instruction': 'Pour chilled'}],
            },
          ],
        },
      ],
    };

    final third = await service.importData(drinksV3, updateExisting: true);
    expect(third.success, isTrue, reason: third.message);
    final drinksAfterV3 = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_drinks'))).get();
    expect(drinksAfterV3, hasLength(1));
    expect(drinksAfterV3.single.id, drinksNegroniId);
    expect(drinksAfterV3.single.deletedAt, isNull);
    expect(drinksAfterV3.single.title, 'Barrel-Aged Negroni');

    final libraryAfterV3 = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_library'))).get();
    expect(libraryAfterV3.single.title, 'Negroni');
    expect(libraryAfterV3.single.description, 'Library version');
  });

  test('duplicating a re-keyed recipe strips importId so re-import restores the original and leaves duplicate untouched', () async {
    final older = DateTime(2026, 12, 1, 10, 0);
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb_library', name: '.Library'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'r_negroni',
      cookbookId: 'cb_library',
      title: 'Negroni',
      description: const Value('Library version'),
      createdAt: Value(older),
      updatedAt: Value(older),
    ));

    final drinksV1 = <String, dynamic>{
      'version': '2.0',
      'exportedAt': '2026-12-01T12:00:00.000',
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_negroni',
              'title': 'Negroni',
              'description': 'Drinks v1',
              'updatedAt': '2026-12-01T12:00:00.000',
              'extras': '{"myNotes":"Keep my note"}',
              'ingredients': [{'id': 'i1', 'sortOrder': 0, 'name': 'campari'}],
              'steps': [{'id': 's1', 'sortOrder': 0, 'instruction': 'Stir'}],
            },
          ],
        },
      ],
    };

    final first = await service.importData(drinksV1, updateExisting: true);
    expect(first.success, isTrue, reason: first.message);
    final originalDrinksRow =
        (await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_drinks'))).get()).single;
    final drinksNegroniId = originalDrinksRow.id;
    expect(drinksNegroniId, isNot('r_negroni'));

    // Duplicate the re-keyed Drinks recipe; duplicate must NOT inherit importId (but keeps myNotes).
    await db.recipeDao.duplicateRecipe(drinksNegroniId, newId: 'r_user_dup');
    final dupRow = (await db.recipeDao.getRecipeById('r_user_dup'))!;
    final dupExtras = jsonDecode(dupRow.extrasJson!) as Map<String, dynamic>;
    expect(dupExtras.containsKey('importId'), isFalse);
    expect(dupExtras['myNotes'], 'Keep my note');

    // Trash the original Drinks row and re-import a newer renamed Drinks file.
    await (db.update(db.recipes)..where((r) => r.id.equals(drinksNegroniId)))
        .write(RecipesCompanion(deletedAt: Value(DateTime.now())));

    final v2Time = DateTime.now().add(const Duration(days: 1)).toIso8601String();
    final drinksV2 = <String, dynamic>{
      'version': '2.0',
      'exportedAt': v2Time,
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_negroni',
              'title': 'Classic Negroni',
              'description': 'Drinks v2',
              'updatedAt': v2Time,
              'ingredients': [{'id': 'i1', 'sortOrder': 0, 'name': 'sweet vermouth'}],
              'steps': [{'id': 's1', 'sortOrder': 0, 'instruction': 'Stir over ice'}],
            },
          ],
        },
      ],
    };

    final second = await service.importData(drinksV2, updateExisting: true);
    expect(second.success, isTrue, reason: second.message);

    // Original Drinks row is restored and updated; user's duplicate and .Library are untouched.
    final restoredOriginal = (await db.recipeDao.getRecipeById(drinksNegroniId))!;
    expect(restoredOriginal.deletedAt, isNull);
    expect(restoredOriginal.title, 'Classic Negroni');
    expect(restoredOriginal.description, 'Drinks v2');

    final dupAfter = (await db.recipeDao.getRecipeById('r_user_dup'))!;
    expect(dupAfter.title, dupRow.title);
    expect(dupAfter.description, 'Drinks v1');

    final libraryAfter = (await db.recipeDao.getRecipeById('r_negroni'))!;
    expect(libraryAfter.title, 'Negroni');
    expect(libraryAfter.description, 'Library version');
  });

  test('skipped older import matched by title backfills importId so a later renamed update targets that copy', () async {
    final older = DateTime(2026, 12, 1, 10, 0);
    final newerLocal = DateTime(2026, 12, 20, 10, 0);

    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb_library', name: '.Library'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'r_negroni',
      cookbookId: 'cb_library',
      title: 'Negroni',
      description: const Value('Library version'),
      createdAt: Value(older),
      updatedAt: Value(older),
    ));

    // Legacy re-keyed Drinks row without importId, newer than the first re-import.
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb_drinks', name: 'Drinks'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'legacy_drinks_negroni',
      cookbookId: 'cb_drinks',
      title: 'Negroni',
      description: const Value('Drinks legacy'),
      createdAt: Value(newerLocal),
      updatedAt: Value(newerLocal),
    ));

    // Older Drinks import matches legacy_drinks_negroni by title and skips it, backfilling importId.
    final olderDrinks = <String, dynamic>{
      'version': '2.0',
      'exportedAt': '2026-12-05T10:00:00.000',
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_negroni',
              'title': 'Negroni',
              'description': 'Older Drinks file',
              'updatedAt': '2026-12-05T10:00:00.000',
              'ingredients': [{'id': 'i1', 'sortOrder': 0, 'name': 'campari'}],
              'steps': [{'id': 's1', 'sortOrder': 0, 'instruction': 'Stir'}],
            },
          ],
        },
      ],
    };

    final skippedResult = await service.importData(olderDrinks, updateExisting: true);
    expect(skippedResult.success, isTrue, reason: skippedResult.message);
    expect(skippedResult.recipesSkipped, 1);
    expect(skippedResult.recipesImported, 0);

    final afterSkip = (await db.recipeDao.getRecipeById('legacy_drinks_negroni'))!;
    expect(afterSkip.description, 'Drinks legacy');
    expect(afterSkip.updatedAt, newerLocal);
    expect((jsonDecode(afterSkip.extrasJson!) as Map<String, dynamic>)['importId'], 'r_negroni');

    // Subsequent newer renamed import updates legacy_drinks_negroni in place and leaves .Library untouched.
    final v2Time = DateTime.now().add(const Duration(days: 1)).toIso8601String();
    final renamedDrinks = <String, dynamic>{
      'version': '2.0',
      'exportedAt': v2Time,
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_negroni',
              'title': 'Classic Negroni',
              'description': 'Drinks renamed v2',
              'updatedAt': v2Time,
              'ingredients': [{'id': 'i1', 'sortOrder': 0, 'name': 'sweet vermouth'}],
              'steps': [{'id': 's1', 'sortOrder': 0, 'instruction': 'Stir chilled'}],
            },
          ],
        },
      ],
    };

    final updatedResult = await service.importData(renamedDrinks, updateExisting: true);
    expect(updatedResult.success, isTrue, reason: updatedResult.message);
    expect(updatedResult.recipesImported, 1);
    expect(updatedResult.recipesSkipped, 0);

    final drinksRows = await (db.select(db.recipes)..where((r) => r.cookbookId.equals('cb_drinks'))).get();
    expect(drinksRows, hasLength(1));
    expect(drinksRows.single.id, 'legacy_drinks_negroni');
    expect(drinksRows.single.title, 'Classic Negroni');
    expect(drinksRows.single.description, 'Drinks renamed v2');

    final libraryRow = (await db.recipeDao.getRecipeById('r_negroni'))!;
    expect(libraryRow.title, 'Negroni');
    expect(libraryRow.description, 'Library version');
  });

  test('skipped older import does not backfill importId when two live recipes in the cookbook share the same title', () async {
    final older = DateTime(2026, 12, 1, 10, 0);
    final newerLocal = DateTime(2026, 12, 20, 10, 0);

    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb_library', name: '.Library'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'r_negroni',
      cookbookId: 'cb_library',
      title: 'Negroni',
      description: const Value('Library version'),
      createdAt: Value(older),
      updatedAt: Value(older),
    ));

    // Two live recipes in Drinks sharing the title "Negroni" with different ingredients.
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb_drinks', name: 'Drinks'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'drinks_negroni_gin',
      cookbookId: 'cb_drinks',
      title: 'Negroni',
      description: const Value('Gin Negroni'),
      createdAt: Value(newerLocal),
      updatedAt: Value(newerLocal),
    ));
    await db.into(db.ingredients).insert(IngredientsCompanion.insert(
      id: 'drinks_negroni_gin_ing_0',
      recipeId: 'drinks_negroni_gin',
      sortOrder: 0,
      name: 'London dry gin',
    ));

    await db.into(db.recipes).insert(RecipesCompanion.insert(
      id: 'drinks_negroni_mezcal',
      cookbookId: 'cb_drinks',
      title: 'Negroni',
      description: const Value('Mezcal Negroni'),
      createdAt: Value(newerLocal),
      updatedAt: Value(newerLocal),
    ));
    await db.into(db.ingredients).insert(IngredientsCompanion.insert(
      id: 'drinks_negroni_mezcal_ing_0',
      recipeId: 'drinks_negroni_mezcal',
      sortOrder: 0,
      name: 'mezcal',
    ));

    final olderDrinks = <String, dynamic>{
      'version': '2.0',
      'exportedAt': '2026-12-05T10:00:00.000',
      'cookbooks': [
        {
          'cookbook': {'id': 'cb_drinks', 'name': 'Drinks'},
          'recipes': [
            {
              'id': 'r_negroni',
              'title': 'Negroni',
              'description': 'Older Drinks file',
              'updatedAt': '2026-12-05T10:00:00.000',
              'ingredients': [{'id': 'i1', 'sortOrder': 0, 'name': 'campari'}],
              'steps': [{'id': 's1', 'sortOrder': 0, 'instruction': 'Stir'}],
            },
          ],
        },
      ],
    };

    final result = await service.importData(olderDrinks, updateExisting: true);
    expect(result.success, isTrue, reason: result.message);
    expect(result.recipesSkipped, 1);
    expect(result.recipesImported, 0);

    // Neither live row gets stamped with importId because the title match is ambiguous.
    final ginRow = (await db.recipeDao.getRecipeById('drinks_negroni_gin'))!;
    final mezcalRow = (await db.recipeDao.getRecipeById('drinks_negroni_mezcal'))!;
    expect(ginRow.extrasJson, isNull);
    expect(mezcalRow.extrasJson, isNull);
    expect(ginRow.updatedAt, newerLocal);
    expect(mezcalRow.updatedAt, newerLocal);
  });
}
