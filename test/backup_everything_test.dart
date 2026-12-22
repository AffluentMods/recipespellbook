// A full backup brings back everything, a restore into a library that has
// most of it already changes only what is older, and what could not be
// brought back is counted.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations_en.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/models/user_doc_items.dart';
import 'package:recipespellbook/services/cook_history_service.dart';
import 'package:recipespellbook/services/export_import_service.dart';
import 'package:recipespellbook/ui/widgets/backup_restore.dart';
import 'package:recipespellbook/utils/disk_full.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_restore_support.dart';

void main() {
  final phones = Phones.install();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('aisles, categories, history, documents, settings, extra photos and the trash come back', () async {
    final old = phones('old')..use();
    await seedLibrary(old);
    final db = old.db;
    await db.into(db.shoppingCategories).insert(
        ShoppingCategoriesCompanion.insert(id: 'aisle_asian', name: 'Asian aisle', sortOrder: const Value(3)));
    final seeded = await (db.select(db.categories)..limit(1)).getSingle();
    await (db.update(db.categories)..where((t) => t.id.equals(seeded.id)))
        .write(const CategoriesCompanion(isHidden: Value(true)));
    await db.into(db.userIngredientMappings).insert(
        UserIngredientMappingsCompanion.insert(ingredient: 'miso', shoppingCategoryId: 'aisle_asian'));
    await db.into(db.ingredientUsdaMappings)
        .insert(IngredientUsdaMappingsCompanion.insert(ingredientName: 'miso', fdcId: 172442));
    await db.userDocsDao.putItem(UserDocKeys.menus, 'menu_1', {
      'name': 'Sunday',
      'recipeIds': [pieId],
    });
    final plated = File(p.join(old.docs.path, 'plated.jpg'))..writeAsBytesSync(photo(8));
    await db.recipeDao.updateRecipeFields(
        pieId,
        RecipesCompanion(
            extrasJson: Value(RecipeExtras(
                    videoUrl: 'https://example.com/v', photos: [RecipePhoto(id: 'ph1', path: plated.path)])
                .encode())));
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'old_book', name: 'Old book'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'old_soup', cookbookId: 'old_book', title: 'Old soup'));
    await db.cookbookDao.deleteCookbook('old_book');
    final cooked = DateTime(2026, 10, 3, 18);
    await CookHistoryService.recordCooked(pieId, at: cooked);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('household_servings', 5);
    await prefs.setString('auth_note', 'of this device only');
    final zip = old.file('all.zip');
    await old.service.exportFullZipToPath(zip);

    await prefs.clear();
    final phone = phones('new')..use();
    final result = await phone.service.importFromZipPath(zip, updateExisting: true);
    expect(result.success, isTrue, reason: result.message);

    final ndb = phone.db;
    final aisle = await (ndb.select(ndb.shoppingCategories)..where((t) => t.id.equals('aisle_asian'))).getSingle();
    expect(aisle.name, 'Asian aisle');
    expect((await (ndb.select(ndb.categories)..where((t) => t.id.equals(seeded.id))).getSingle()).isHidden, isTrue);
    expect((await ndb.select(ndb.userIngredientMappings).get()).single.shoppingCategoryId, 'aisle_asian');
    expect((await ndb.select(ndb.ingredientUsdaMappings).get()).single.fdcId, 172442);
    final pie = await phone.recipeTitled('Deep-Dish Apple Pie');
    final menu = (await ndb.userDocsDao.getItems(UserDocKeys.menus)).single;
    expect(menu.data['recipeIds'], [pie.id]);
    final extras = RecipeExtras.parse(pie.extrasJson);
    expect(extras.videoUrl, 'https://example.com/v');
    expect(File(extras.photos.single.path!).readAsBytesSync(), photo(8));
    expect(p.isWithin(phone.restoredImages.path, extras.photos.single.path!), isTrue);
    expect((await CookHistoryService.lastCooked())[pie.id], cooked);
    expect(prefs.getInt('household_servings'), 5);
    expect(prefs.getString('auth_note'), isNull);

    // The trash is the trash again, and a cookbook in it can be put back.
    final trashed = (await ndb.cookbookDao.watchDeletedCookbooks().first).single;
    expect(trashed.name, 'Old book');
    await ndb.cookbookDao.restoreCookbook(trashed.id);
    expect((await phone.recipeTitled('Old soup')).cookbookId, trashed.id);
  });

  test('restoring twice adds nothing the second time', () async {
    final zip = await phones.backupZip();
    final phone = phones('new')..use();
    await phone.service.importFromZipPath(zip, updateExisting: true);
    final db = phone.db;
    Future<List<int>> counts() async => [
          (await db.select(db.cookbooks).get()).length,
          (await db.select(db.recipes).get()).length,
          (await db.select(db.mealPlans).get()).length,
          (await db.select(db.shoppingLists).get()).length,
          (await db.select(db.shoppingListItems).get()).length,
        ];
    final before = await counts();

    final again = await phone.service.importFromZipPath(zip, updateExisting: true);

    expect(again.success, isTrue, reason: again.message);
    expect(again.recipesImported, 0);
    expect(await counts(), before);
  });

  Map<String, dynamic> backup({required DateTime changed, Object? owner, String title = 'Soup'}) => {
        'version': 3,
        'exportedAt': DateTime(2026, 10, 1).toIso8601String(),
        'cookbooks': [
          {
            'cookbook': {'id': 'cb', 'name': 'Family', if (owner != null) 'sharedOwnerId': owner},
            'recipes': [
              {'id': 'soup', 'title': title, 'notes': 'from the backup', 'updatedAt': changed.toIso8601String()},
            ],
          },
        ],
      };

  test('a recipe is matched by its id, and the one changed last stays', () async {
    final phone = phones('phone')..use();
    final db = phone.db;
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb', name: 'Our family'));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
        id: 'soup', cookbookId: 'cb', title: 'Better soup', updatedAt: Value(DateTime(2026, 9, 10))));

    final older = await phone.service.importData(backup(changed: DateTime(2026, 9, 1)), updateExisting: true);
    expect((older.recipesImported, older.recipesSkipped), (0, 1));
    expect(await phone.liveTitles(), ['Better soup']);

    final newer = await phone.service.importData(backup(changed: DateTime(2026, 9, 20)), updateExisting: true);
    expect(newer.recipesImported, 1);
    final soup = await phone.recipeTitled('Soup');
    expect((soup.id, soup.cookbookId, soup.notes), ('soup', 'cb', 'from the backup'));
    expect(await phone.cookbookNames(), ['My Recipes', 'Our family']);
  });

  test('a cookbook someone shares is neither restored nor written into', () async {
    final phone = phones('phone')..use();
    final db = phone.db;
    final skipped = await phone.service.importData(
        backup(changed: DateTime(2026, 9, 1), owner: 'someone_else'), updateExisting: true);
    expect(skipped.recipesImported, 0);
    expect(await phone.cookbookNames(), ['My Recipes']);

    await db.into(db.cookbooks).insert(
        CookbooksCompanion.insert(id: 'cb', name: 'Family', sharedOwnerId: const Value('someone_else')));
    await db.into(db.recipes).insert(RecipesCompanion.insert(
        id: 'soup', cookbookId: 'cb', title: 'Their soup', updatedAt: Value(DateTime(2026, 1, 1))));

    await phone.service.importData(backup(changed: DateTime(2026, 9, 1)), updateExisting: true);

    expect((await phone.recipeTitled('Their soup')).cookbookId, 'cb');
    expect((await phone.recipeTitled('Soup')).cookbookId, isNot('cb'));
  });

  test('photos that could not be brought back are counted and told', () async {
    final phone = phones('phone')..use();
    final data = throughFile(backup(changed: DateTime(2026, 9, 1)));
    final recipe = ((data['cookbooks'] as List).single as Map)['recipes'][0] as Map<String, dynamic>;
    recipe['imageBase64'] = 'not base64 at all!';
    recipe['steps'] = [
      {'instruction': 'Stir', 'imageBase64': base64Encode(photo(3))},
    ];

    final result = await phone.service.importData(data);

    expect((result.success, result.photosFailed), (true, 1));
    expect(backupRestoreMessage(result, AppLocalizationsEn()), contains('1 photo could not be restored.'));
    expect(filesUnder(phone.restoredImages), hasLength(1));
  });

  test('a full disk is told apart from other trouble', () {
    expect(isDiskFull(const FileSystemException('writeFrom failed', 'x', OSError('', 28))), isTrue);
    expect(isDiskFull(const FileSystemException('writeFrom failed', 'x', OSError('', 112))), isTrue);
    expect(isDiskFull('SqliteException(13): database or disk is full'), isTrue);
    expect(isDiskFull(const FileSystemException('open failed', 'x', OSError('', 2))), isFalse);
    expect(backupRestoreFailureMessage(ImportFailure.diskFull, AppLocalizationsEn()), contains('not enough space'));
  });
}
