// A copy of the database is made before an upgrade, a restore and a reset;
// the last three are kept and any of them can be gone back to. And each
// account can have a library of its own.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/database/connection_native.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/library_files.dart';
import 'package:recipespellbook/database/safety_copies.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_restore_support.dart';

void main() {
  final phones = Phones.install();
  late Phone phone;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    phone = phones('phone')..use();
  });

  Future<void> addRecipe(AppDatabase db, String id, {String? image, String? extras}) =>
      db.into(db.recipes).insert(RecipesCompanion.insert(
          id: id, cookbookId: 'starter', title: id, imagePath: Value(image), extrasJson: Value(extras)));
  Future<bool> has(AppDatabase db, String id) async => await db.recipeDao.getRecipeById(id) != null;

  test('three copies are kept, and going back to one brings its recipes', () async {
    var db = AppDatabase();
    await addRecipe(db, 'first');
    expect(await SafetyCopies.make(db, SafetyReason.reset), isTrue);
    await db.recipeDao.permanentlyDeleteRecipe('first');
    await addRecipe(db, 'second');
    final copy = (await SafetyCopies.list()).single;
    expect(copy.reason, SafetyReason.reset);

    expect(await SafetyCopies.request(db, copy), isNotNull);
    await db.close();
    db = AppDatabase();
    expect(await has(db, 'first'), isTrue);
    expect(await has(db, 'second'), isFalse);
    // Going back can be undone too.
    final before = (await SafetyCopies.list()).first;
    expect(before.reason, SafetyReason.goBack);
    await SafetyCopies.request(db, before);
    await db.close();
    db = AppDatabase();
    expect(await has(db, 'second'), isTrue);

    for (var i = 0; i < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await SafetyCopies.make(db, SafetyReason.restore);
    }
    final kept = await SafetyCopies.list();
    expect(kept, hasLength(3));
    expect(kept.every((c) => c.reason == SafetyReason.restore), isTrue);
    await db.close();
  });

  test('an older database is copied before it is upgraded, once', () async {
    var db = AppDatabase();
    await addRecipe(db, 'soup');
    await db.close();
    final path = await libraryPath(LibraryFiles.mainKey);
    expect(path, p.join(phone.docs.path, 'recipespellbook.sqlite'), reason: 'it stays where it was');
    expect(databaseVersion(path), AppDatabase.currentSchema);
    void setVersion(int v) {
      final raf = File(path).openSync(mode: FileMode.append)..setPositionSync(60);
      raf.writeFromSync([0, 0, 0, v]);
      raf.closeSync();
    }

    setVersion(14);
    db = AppDatabase();
    expect(await has(db, 'soup'), isTrue);
    await db.close();
    final copy = (await SafetyCopies.list()).single;
    expect(copy.reason, SafetyReason.upgrade);
    expect(databaseVersion(copy.path), 14);
    setVersion(14); // cut short, runs again
    db = AppDatabase();
    await has(db, 'soup');
    await db.close();
    expect(await SafetyCopies.list(), hasLength(1));
  });

  test('libraries are separate files, with the pantry and the open cookbook of their own', () async {
    SharedPreferences.setMockInitialValues({'pantry_items': '["rice"]', 'themeMode': 'dark'});
    var db = AppDatabase();
    await addRecipe(db, 'anna',
        image: '/photos/anna.jpg',
        extras: const RecipeExtras(photos: [RecipePhoto(id: 'x', path: '/photos/extra.jpg')]).encode());
    await LibraryFiles.assign('anna', await LibraryFiles.current());
    final key = await LibraryFiles.createFor('ben');
    await db.close();
    await LibraryFiles.select(key);
    db = AppDatabase();
    expect(await has(db, 'anna'), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('pantry_items'), isNull);
    expect(prefs.getString('themeMode'), 'dark');
    expect(await SafetyCopies.photoPathsElsewhere(), {'/photos/anna.jpg', '/photos/extra.jpg'});

    final putBack = await LibraryFiles.keepAcrossWipe();
    await prefs.clear();
    await putBack();
    expect(await LibraryFiles.ofUser('anna'), LibraryFiles.mainKey);
    expect(await LibraryFiles.ofUser('ben'), isNull);

    await db.close();
    await LibraryFiles.select(LibraryFiles.mainKey);
    db = AppDatabase();
    expect(await has(db, 'anna'), isTrue);
    expect(prefs.getString('pantry_items'), '["rice"]');
    await db.close();
  });
}
