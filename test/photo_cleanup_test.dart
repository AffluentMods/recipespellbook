// Photo files nothing points at go, but only after a month, and never when
// it is not certain that they are unused. Also: local data is deleted only
// after all of it is in the cloud, and a safety copy brings it back.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/database/safety_copies.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/local_reset.dart';
import 'package:recipespellbook/services/photo_cleanup.dart';
import 'package:recipespellbook/services/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_restore_support.dart';
import 'sync_test_server.dart';

void main() {
  final phones = Phones.install();
  late Phone phone;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    phone = phones('phone')..use();
  });

  File saved(String path) => File(p.join(phone.docs.path, path))
    ..createSync(recursive: true)
    ..writeAsBytesSync(photo(1));
  final start = DateTime(2026, 1, 1);
  Future<int> run(int day) => PhotoCleanup.run(phone.db, now: start.add(Duration(days: day)));

  test('an unused photo goes after a month, everything in use or not ours stays', () async {
    final cover = saved('images/recipe_pie_1.jpg');
    final step = saved('images/steps/step_pie_0.jpg');
    final extra = saved('images/imported/abc_0.jpg');
    final mentioned = saved('images/book_scan/scan_7.jpg');
    final theirs = saved('images/holiday.jpg');
    final replaced = saved('images/recipe_pie_0.jpg');
    final gone = saved('images/transferred/old.jpg');
    (await SharedPreferences.getInstance()).setString('scan_draft', '{"photo":"scan_7.jpg"}');
    final db = phone.db;
    await db.into(db.recipes).insert(RecipesCompanion.insert(
        id: 'pie',
        cookbookId: 'starter',
        title: 'Pie',
        // As an older version of an iPhone app wrote it.
        imagePath: const Value('/old/container/Documents/images/recipe_pie_1.jpg'),
        deletedAt: Value(start),
        extrasJson: Value(RecipeExtras(photos: [RecipePhoto(id: 'e', path: extra.path)]).encode())));
    await db.into(db.steps).insert(StepsCompanion.insert(
        id: 's', recipeId: 'pie', sortOrder: 0, instruction: 'Bake', imagePath: Value(step.path)));

    expect(await run(0), 0);
    expect(await run(1), 0, reason: 'looked a day ago');
    expect(await run(20), 0);
    expect(await run(40), 2);
    expect([replaced, gone].any((f) => f.existsSync()), isFalse);
    expect([cover, step, extra, mentioned, theirs].every((f) => f.existsSync()), isTrue);
  });

  test('a photo that only a safety copy knows stays, and nothing goes when a copy cannot be read', () async {
    final cover = saved('images/recipe_pie_1.jpg');
    final db = phone.db;
    await db.into(db.recipes).insert(
        RecipesCompanion.insert(id: 'pie', cookbookId: 'starter', title: 'Pie', imagePath: Value(cover.path)));
    expect(await SafetyCopies.make(db, SafetyReason.restore), isTrue);
    await db.delete(db.recipes).go();
    await run(0);
    expect(await run(40), 0);
    expect(cover.existsSync(), isTrue);

    File((await SafetyCopies.list()).single.path).writeAsStringSync('not a database');
    await run(80);
    expect(await run(120), 0);
    expect(cover.existsSync(), isTrue);
  });

  group('deleting local data', () {
    late SyncTestServer server;
    setUp(() {
      server = SyncTestServer();
      SyncService.instance.setDatabase(phone.db);
      AuthService.instance.debugSetSession(AuthUser(id: 'user1', email: 'cook@example.com', tier: 'premium'), 'token');
    });
    tearDown(() {
      SyncService.instance.reset();
      AuthService.instance.debugSetSession(null, null);
    });
    Future<void> addPie() => phone.db.into(phone.db.recipes)
        .insert(RecipesCompanion.insert(id: 'pie', cookbookId: 'starter', title: 'Pie'));

    test('all of it has to be in the cloud first', () async {
      await addPie();
      expect(await server.run(LocalReset.saveToCloud), isTrue);

      server.pushAnswer = (_) => {
            'rejected': [
              {'entity': 'recipes', 'id': 'pie', 'reason': 'too_long:notes'},
            ],
          };
      await phone.db.recipeDao.updateRecipeFields('pie', const RecipesCompanion(notes: Value('long')));
      expect(await server.run(LocalReset.saveToCloud), isFalse);

      server.pushAnswer = (_) => {};
      server.other = (_) async => SyncTestServer.json({'error': 'down'}, 500);
      expect(await server.run(LocalReset.saveToCloud), isFalse);
      AuthService.instance.debugSetSession(null, null);
      expect(await LocalReset.saveToCloud(), isFalse);
    });

    test('the next sync starts over, and a safety copy was made', () async {
      await addPie();
      await server.run(() => SyncService.instance.sync());
      expect(await SyncService.instance.getLastSyncAt('user1'), isNotNull);

      await LocalReset.deleteRecipes(phone.db);

      expect(await phone.liveTitles(), isEmpty);
      expect(await SyncService.instance.getLastSyncAt('user1'), isNull);
      expect((await SafetyCopies.list()).single.reason, SafetyReason.reset);
      await server.run(() => SyncService.instance.sync());
      expect((server.pushes.last['deletions'] as List).where((d) => (d as Map)['entity'] == 'recipes'), isEmpty);
    });
  });
}
