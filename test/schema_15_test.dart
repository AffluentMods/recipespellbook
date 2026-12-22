// Schema 15: recipes gain extras_json, and there is a table for personal
// documents. Upgrading keeps every recipe and is safe to repeat.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/models/user_doc_items.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final halfDone in [false, true]) {
    test('upgrades from 14${halfDone ? ' after an interrupted upgrade' : ''}', () async {
      final dir = await Directory.systemTemp.createTemp('rsb_schema15_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File(p.join(dir.path, 'app.sqlite'));
      var db = AppDatabase.forTesting(NativeDatabase(file));
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'book', name: 'Book'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'chili', cookbookId: 'book', title: 'Chili'));
      if (!halfDone) {
        await db.customStatement('ALTER TABLE recipes DROP COLUMN extras_json');
        await db.customStatement('DROP TABLE user_docs');
      }
      await db.customStatement('PRAGMA user_version = 14');
      await db.close();

      db = AppDatabase.forTesting(NativeDatabase(file));
      final recipe = await db.recipeDao.getRecipeById('chili');
      expect(recipe!.title, 'Chili');
      expect(recipe.extrasJson, isNull);
      await db.userDocsDao.putItem(UserDocKeys.menus, 'm', {'name': 'Week A'});
      expect((await db.userDocsDao.getItems(UserDocKeys.menus)).single.data['name'], 'Week A');
      await db.userDocsDao.removeItem(UserDocKeys.menus, 'm');
      expect(await db.userDocsDao.getItems(UserDocKeys.menus), isEmpty);
      await db.close();
    });
  }

  test('extras survive a round trip, unknown keys included', () {
    const source = '{"later":1,"videoUrl":"https://example.com/v","cookLog":[{"id":"a","at":"2026-12-01T10:00:00.000Z"}]}';
    final extras = RecipeExtras.parse(source);
    expect(extras.cookLog.single.id, 'a');
    final again = extras.copyWith(videoUrl: () => null).encode()!;
    expect(again, contains('"later":1'));
    expect(again, isNot(contains('videoUrl')));
    expect(const RecipeExtras().encode(), isNull);
    expect(RecipeExtras.parse('not json').isEmpty, isTrue);
  });

  test('merging documents is the same from both sides', () {
    final t = DateTime.utc(2026, 12, 1);
    final a = [UserDocItem(id: '1', updatedAt: t, data: const {'v': 1}), UserDocItem(id: '2', updatedAt: t)];
    final b = [
      UserDocItem(id: '1', updatedAt: t.add(const Duration(minutes: 1)), data: const {'v': 2}),
      UserDocItem(id: '2', updatedAt: t, deleted: true),
    ];
    for (final merged in [UserDocItems.merge(a, b), UserDocItems.merge(b, a)]) {
      expect(merged.firstWhere((i) => i.id == '1').data['v'], 2);
      expect(merged.firstWhere((i) => i.id == '2').deleted, isTrue);
    }
  });
}
