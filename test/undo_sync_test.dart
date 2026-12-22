// Undo puts a deleted row back under the id it had. The recorded deletion
// used to stay, so the next sync deleted the row again everywhere.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/sync_journal.dart';
import 'package:recipespellbook/services/auth_service.dart';

import 'sync_test_server.dart';

void main() {
  late SyncTestServer server;
  late AppDatabase db;

  setUp(() async {
    server = SyncTestServer();
    db = await freshInstall();
  });

  tearDown(() async {
    AuthService.instance.debugSetSession(null, null);
    await db.close();
  });

  Future<MealPlan> oldMeal() async {
    final old = DateTime.now().subtract(const Duration(days: 3));
    await db.into(db.mealPlans).insert(MealPlansCompanion.insert(
        id: 'mp', date: DateTime(2026, 12, 24), createdAt: Value(old), updatedAt: Value(old)));
    return db.select(db.mealPlans).getSingle();
  }

  test('a deleted meal put back before the sync is not deleted by it', () async {
    final meal = await oldMeal();
    await db.mealPlanDao.deleteMealPlan('mp');
    await db.mealPlanDao.insertMealPlan(meal.toCompanion(false));

    await server.run(syncOk);

    expect(server.pushes.single['deletions'], isEmpty);
    expect(rowsOf(server.pushes.single, 'mealPlans').keys, contains('mp'));
  });

  test('a deleted meal put back after the deletion was sent goes up as edited later', () async {
    final meal = await oldMeal();
    await db.mealPlanDao.deleteMealPlan('mp');
    await server.run(syncOk);
    final deletion = (server.pushes.last['deletions'] as List).single as Map;
    await db.mealPlanDao.insertMealPlan(meal.toCompanion(false));

    await server.run(syncOk);

    expect(server.pushes.last['deletions'], isEmpty);
    final sent = rowsOf(server.pushes.last, 'mealPlans')['mp']!;
    expect(DateTime.parse(sent['updatedAt'] as String).isAfter(DateTime.parse(deletion['deletedAt'] as String)), isTrue);
  });

  test('the planner Undo, right after the deletion was sent, is dated later too', () async {
    final meal = await oldMeal();
    await db.mealPlanDao.deleteMealPlan('mp');
    await server.run(syncOk);
    final deletion = (server.pushes.last['deletions'] as List).single as Map;
    await db.mealPlanDao.restoreMealPlans([meal]);

    await server.run(syncOk);

    expect(server.pushes.last['deletions'], isEmpty);
    final sent = rowsOf(server.pushes.last, 'mealPlans')['mp']!;
    expect(DateTime.parse(sent['updatedAt'] as String).isAfter(DateTime.parse(deletion['deletedAt'] as String)), isTrue);
  });

  test('a shopping item, an aisle, a tag and a category put back stay too', () async {
    await db.shoppingDao.insertItem(ShoppingListItemsCompanion.insert(id: 'milk', listId: 'list_default', name: 'Milk'));
    final item = await (db.select(db.shoppingListItems)..where((t) => t.id.equals('milk'))).getSingle();
    final aisle = (await db.shoppingDao.getAllShoppingCategories()).first;
    final tag = (await db.tagsDao.getAllTags()).first;
    final category = (await db.categoryDao.getAllCategories()).first;
    await db.shoppingDao.deleteItem('milk');
    await db.shoppingDao.deleteShoppingCategory(aisle.id);
    await db.tagsDao.deleteTag(tag.id);
    await db.categoryDao.deleteCategory(category.id);
    await server.run(syncOk);

    await db.shoppingDao.insertItem(item.toCompanion(false));
    await db.shoppingDao.insertShoppingCategory(aisle.toCompanion(false));
    await db.tagsDao.insertTag(tag.toCompanion(false));
    await db.categoryDao.insertCategory(category.toCompanion(false));
    await server.run(syncOk);

    final push = server.pushes.last;
    expect(push['deletions'], isEmpty);
    expect(rowsOf(push, 'shoppingListItems').keys, contains('milk'));
    for (final (entity, id) in [('shoppingCategories', aisle.id), ('tags', tag.id), ('categories', category.id)]) {
      final sent = rowsOf(push, entity)[id]!;
      expect(DateTime.parse(sent['updatedAt'] as String).isAfter(DateTime.now().subtract(const Duration(minutes: 1))),
          isTrue,
          reason: '$entity counts as edited now');
    }
  });

  test('a row written back past the DAOs wins over its recorded deletion', () async {
    final meal = await oldMeal();
    await db.mealPlanDao.deleteMealPlan('mp');
    await db.into(db.mealPlans).insert(meal);

    await SyncJournal.reviveLiving(db);

    expect(await SyncJournal.pendingDeletions(db), isEmpty);
    final now = await db.select(db.mealPlans).getSingle();
    expect(now.updatedAt.isAfter(meal.updatedAt), isTrue);
  });

  test('every upgrade step can run again on a database that has it already', () async {
    final folder = Directory.systemTemp.createTempSync('rsb_upgrade');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File(p.join(folder.path, 'library.sqlite'));
    var again = AppDatabase.forTesting(NativeDatabase(file));
    await again.into(again.cookbooks).insert(CookbooksCompanion.insert(id: 'mine', name: 'Mine'));
    await again.close();
    for (var version = 1; version < 15; version++) {
      again = AppDatabase.forTesting(
          NativeDatabase(file, setup: (raw) => raw.execute('PRAGMA user_version = $version')));
      expect((await again.cookbookDao.getCookbookById('mine'))?.name, 'Mine', reason: 'from $version');
      await again.close();
    }
  });
}
