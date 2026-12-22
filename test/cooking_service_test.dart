// The recipes being cooked and their timers outlive the cooking mode screen,
// and each time a recipe is cooked goes into its log.
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/services/cook_history_service.dart';
import 'package:recipespellbook/services/cooking_log_service.dart';
import 'package:recipespellbook/services/cooking_service.dart';
import 'package:recipespellbook/utils/unit_conversion.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  });

  group('cooking service', () {
    late CookingService service;
    setUp(() => service = CookingService());
    tearDown(() => service.dispose());

    CookingSession open(String id, {double scale = 1}) =>
        service.open(id, scale: scale, conversion: UnitConversion.none);
    Future<void> timer(String id, int seconds) => service.startTimer(
          recipeId: id,
          recipeTitle: id,
          label: 'rice',
          alertTitle: 'Done',
          seconds: seconds,
        );

    test('a recipe keeps its step and ticks when it is opened again', () {
      final soup = open('soup')..step = 2;
      soup.checked.add('i1');
      service.leave(soup, stepCount: 5);
      final again = open('soup', scale: 2);
      expect(again, same(soup));
      expect(again.step, 2);
      expect(again.checked, {'i1'});
      expect(again.scale, 2);
    });

    test('a recipe only looked at, or read to its end, is not being cooked', () {
      final soup = open('soup');
      service.leave(soup, stepCount: 5);
      expect(service.sessions, isEmpty);
      final cake = open('cake')..step = 4;
      service.leave(cake, stepCount: 5);
      expect(service.sessions, isEmpty);
    });

    test('a running timer keeps the recipe, and several can be cooked', () async {
      final soup = open('soup');
      await timer('soup', 60);
      service.leave(soup, stepCount: 5);
      open('cake');
      await timer('cake', 30);
      expect([for (final s in service.sessions) s.recipeId], ['soup', 'cake']);
      expect([for (final t in service.timers) t.recipeId], ['cake', 'soup'], reason: 'the next to ring first');
      service.finish('soup');
      expect(service.timersOf('soup'), hasLength(1), reason: 'something may still be resting');
      service.stopTimer(service.timersOf('soup').single);
      expect(service.timersOf('soup'), isEmpty);
    });

    test('a timer that runs out rings once', () async {
      open('soup');
      await timer('soup', 1);
      expect(service.takeFinished(), isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      service.tick();
      expect(service.timers, isEmpty);
      expect([for (final t in service.takeFinished()) t.label], ['rice']);
      expect(service.takeFinished(), isEmpty);
    });
  });

  group('cooking log', () {
    late AppDatabase db;
    late CookingLog log;
    var changes = 0;

    setUp(() async {
      changes = 0;
      db = AppDatabase.forTesting(NativeDatabase.memory());
      log = CookingLog(db.recipeDao, onChanged: () => changes++);
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'c', name: 'C'));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r',
            cookbookId: 'c',
            title: 'Soup',
            extrasJson: const drift.Value(
                '{"videoUrl":"https://a.bc/d","photos":[{"id":"p","serverPath":"u/x.jpg"}],"later":1}'),
          ));
    });
    tearDown(() => db.close());

    Future<RecipeExtras> extras([String id = 'r']) async =>
        RecipeExtras.parse((await db.recipeDao.getRecipeById(id))!.extrasJson);

    test('entries are added, changed and deleted, and the rest stays', () async {
      final may = await log.add('r', at: DateTime(2026, 5, 3), note: '  less salt ');
      final june = await log.add('r', at: DateTime(2026, 6, 3), note: ' ');
      var e = await extras();
      expect([for (final c in e.cookLog) c.note], ['less salt', null]);
      expect(e.videoUrl, 'https://a.bc/d');
      expect(e.photos.single.serverPath, 'u/x.jpg');
      expect((await CookHistoryService.lastCooked())['r'], DateTime(2026, 6, 3));

      await log.update('r', CookEntry(id: may.id, at: DateTime(2026, 7, 1), note: 'more salt'));
      e = await extras();
      expect([for (final c in e.cookLog) c.id], [june.id, may.id], reason: 'by date');
      expect((await CookHistoryService.lastCooked())['r'], DateTime(2026, 7, 1));

      await log.remove('r', may.id);
      expect((await CookHistoryService.lastCooked())['r'], DateTime(2026, 6, 3));
      await log.remove('r', june.id);
      expect((await extras()).cookLog, isEmpty);
      expect((await db.recipeDao.getRecipeById('r'))!.extrasJson, contains('"later":1'));
      expect(await CookHistoryService.lastCooked(), isEmpty);
      expect(changes, 5);
    });

    test('an entry for an earlier day leaves a later cook in the history', () async {
      await CookHistoryService.recordCooked('r', at: DateTime(2026, 8, 1));
      await log.add('r', at: DateTime(2026, 5, 1));
      expect((await CookHistoryService.lastCooked())['r'], DateTime(2026, 8, 1));
    });

    test('a copy takes the photos and the video, not the log', () async {
      await log.add('r');
      await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'c2', name: 'D'));
      await db.recipeDao.duplicateRecipe('r', newId: 'copy');
      await db.recipeDao.duplicateRecipe('r', newId: 'other', targetCookbookId: 'c2');
      for (final id in ['copy', 'other']) {
        final e = await extras(id);
        expect(e.cookLog, isEmpty);
        expect(e.videoUrl, 'https://a.bc/d');
        expect(e.photos, hasLength(1));
      }
      expect((await extras()).cookLog, hasLength(1));
    });
  });
}
