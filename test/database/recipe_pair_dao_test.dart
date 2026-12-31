import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/models/recipe_pair.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/recipe_pairs_provider.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  final oldTime = DateTime(2025, 1, 1);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb1', name: 'Main'));
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: 'cb2', name: 'Other'));
  });

  tearDown(() => db.close());

  Future<void> addRecipe(
    String id, {
    String cookbookId = 'cb1',
    String? extrasJson,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) =>
      db.into(db.recipes).insert(RecipesCompanion.insert(
            id: id,
            cookbookId: cookbookId,
            title: 'Recipe $id',
            extrasJson: Value(extrasJson),
            updatedAt: Value(updatedAt ?? oldTime),
            deletedAt: Value(deletedAt),
          ));

  Future<Recipe> row(String id) =>
      (db.select(db.recipes)..where((r) => r.id.equals(id))).getSingle();

  Future<RecipeExtras> extrasOf(String id) async =>
      RecipeExtras.parse((await row(id)).extrasJson);

  group('RecipeDao pairRecipes and unpairRecipe', () {
    test('pairRecipes links both sides, stamps updatedAt, and preserves other extras', () async {
      await addRecipe(
        'r_home',
        extrasJson: jsonEncode({
          'videoUrl': 'https://example.com/home',
          'myNotes': 'Weeknight favorite',
          'later': 1,
        }),
      );
      await addRecipe(
        'r_chef',
        extrasJson: jsonEncode({
          'cookLog': [
            {'id': 'c1', 'at': '2026-05-01T12:00:00.000Z', 'note': 'Great'}
          ],
          'later': 2,
        }),
      );

      final before = DateTime.now().subtract(const Duration(seconds: 2));
      await db.recipeDao.pairRecipes('r_home', 'r_chef');

      final home = await row('r_home');
      final chef = await row('r_chef');
      expect(home.updatedAt.isAfter(before), isTrue);
      expect(chef.updatedAt.isAfter(before), isTrue);

      final homeExtras = RecipeExtras.parse(home.extrasJson);
      final chefExtras = RecipeExtras.parse(chef.extrasJson);
      expect(homeExtras.pair, const RecipePair(withId: 'r_chef', role: PairRole.home));
      expect(homeExtras.videoUrl, 'https://example.com/home');
      expect(homeExtras.myNotes, 'Weeknight favorite');
      expect(home.extrasJson, contains('"later":1'));

      expect(chefExtras.pair, const RecipePair(withId: 'r_home', role: PairRole.chef));
      expect(chefExtras.cookLog.single.id, 'c1');
      expect(chef.extrasJson, contains('"later":2'));

      expect(await loadRecipePairs(db), {
        'r_home': const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
        'r_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
      });
    });

    test('pairRecipes refuses self, empty id, missing recipe, and trashed recipe', () async {
      await addRecipe('r_alive');
      await addRecipe('r_trashed', deletedAt: DateTime(2026, 6, 1));

      await expectLater(db.recipeDao.pairRecipes('r_alive', 'r_alive'), throwsArgumentError);
      await expectLater(db.recipeDao.pairRecipes('', 'r_alive'), throwsArgumentError);
      await expectLater(db.recipeDao.pairRecipes('r_alive', '  '), throwsArgumentError);
      await expectLater(db.recipeDao.pairRecipes('r_alive', 'r_missing'), throwsStateError);
      await expectLater(db.recipeDao.pairRecipes('r_missing', 'r_alive'), throwsStateError);
      await expectLater(db.recipeDao.pairRecipes('r_alive', 'r_trashed'), throwsStateError);
      await expectLater(db.recipeDao.pairRecipes('r_trashed', 'r_alive'), throwsStateError);

      // Refused attempts leave r_alive completely untouched.
      final alive = await row('r_alive');
      expect(alive.extrasJson, isNull);
      expect(alive.updatedAt, oldTime);
    });

    test('re-pairing clears both old partners and stamps updatedAt on all affected rows', () async {
      for (final id in ['h1', 'c1', 'h2', 'c2']) {
        await addRecipe(id);
      }
      await db.recipeDao.pairRecipes('h1', 'c1');
      await db.recipeDao.pairRecipes('h2', 'c2');

      // Reset updatedAt so we can verify every affected row gets stamped.
      await (db.update(db.recipes)).write(RecipesCompanion(updatedAt: Value(oldTime)));

      final before = DateTime.now().subtract(const Duration(seconds: 2));
      await db.recipeDao.pairRecipes('h1', 'c2');

      for (final id in ['h1', 'c1', 'h2', 'c2']) {
        expect((await row(id)).updatedAt.isAfter(before), isTrue, reason: '$id updatedAt');
      }
      expect((await extrasOf('h1')).pair, const RecipePair(withId: 'c2', role: PairRole.home));
      expect((await extrasOf('c2')).pair, const RecipePair(withId: 'h1', role: PairRole.chef));
      expect((await extrasOf('c1')).pair, isNull);
      expect((await extrasOf('h2')).pair, isNull);

      expect(await loadRecipePairs(db), {
        'h1': const ResolvedRecipePair(partnerId: 'c2', role: PairRole.home),
        'c2': const ResolvedRecipePair(partnerId: 'h1', role: PairRole.chef),
      });
    });

    test('re-pairing a stale copy does not break the unrelated real pair', () async {
      await addRecipe('real_home');
      await addRecipe('real_chef');
      await addRecipe('new_chef');
      await db.recipeDao.pairRecipes('real_home', 'real_chef');
      // Simulate an older app copying real_home with its pair claim intact.
      await addRecipe(
        'stale_copy',
        extrasJson: jsonEncode({
          'pair': {'with': 'real_chef', 'as': 'home'},
        }),
      );

      await db.recipeDao.pairRecipes('stale_copy', 'new_chef');

      expect(await loadRecipePairs(db), {
        'real_home': const ResolvedRecipePair(partnerId: 'real_chef', role: PairRole.home),
        'real_chef': const ResolvedRecipePair(partnerId: 'real_home', role: PairRole.chef),
        'stale_copy': const ResolvedRecipePair(partnerId: 'new_chef', role: PairRole.home),
        'new_chef': const ResolvedRecipePair(partnerId: 'stale_copy', role: PairRole.chef),
      });
    });

    test('pairRecipes can swap roles of an already-paired dish', () async {
      await addRecipe('a');
      await addRecipe('b');
      await db.recipeDao.pairRecipes('a', 'b');
      await db.recipeDao.pairRecipes('b', 'a');

      expect(await loadRecipePairs(db), {
        'b': const ResolvedRecipePair(partnerId: 'a', role: PairRole.home),
        'a': const ResolvedRecipePair(partnerId: 'b', role: PairRole.chef),
      });
    });

    test('unpairRecipe works from either side and stamps updatedAt on both rows', () async {
      for (final unpairTarget in ['r_home', 'r_chef']) {
        await db.delete(db.recipes).go();
        await addRecipe('r_home');
        await addRecipe('r_chef');
        await db.recipeDao.pairRecipes('r_home', 'r_chef');
        await (db.update(db.recipes)).write(RecipesCompanion(updatedAt: Value(oldTime)));

        final before = DateTime.now().subtract(const Duration(seconds: 2));
        await db.recipeDao.unpairRecipe(unpairTarget);

        expect((await row('r_home')).updatedAt.isAfter(before), isTrue);
        expect((await row('r_chef')).updatedAt.isAfter(before), isTrue);
        expect((await extrasOf('r_home')).pair, isNull);
        expect((await extrasOf('r_chef')).pair, isNull);
        expect(await loadRecipePairs(db), isEmpty);
      }
    });

    test('unpairRecipe on a stale copy clears only the stale copy', () async {
      await addRecipe('real_home');
      await addRecipe('real_chef');
      await db.recipeDao.pairRecipes('real_home', 'real_chef');
      await addRecipe(
        'stale_copy',
        extrasJson: jsonEncode({
          'pair': {'with': 'real_chef', 'as': 'home'},
        }),
      );

      await db.recipeDao.unpairRecipe('stale_copy');

      expect((await extrasOf('stale_copy')).pair, isNull);
      expect((await extrasOf('real_chef')).pair, const RecipePair(withId: 'real_home', role: PairRole.chef));
    });
  });

  group('duplicateRecipe and copy to cookbook', () {
    test('strips pair claim on same-cookbook duplicate and cross-cookbook copy, keeps myNotes', () async {
      await addRecipe(
        'r_home',
        extrasJson: jsonEncode({
          'videoUrl': 'https://example.com/v',
          'myNotes': 'Double the garlic',
          'cookLog': [
            {'id': 'c1', 'at': '2026-04-01T10:00:00.000Z'}
          ],
          'later': true,
        }),
      );
      await addRecipe('r_chef');
      await db.recipeDao.pairRecipes('r_home', 'r_chef');

      await db.recipeDao.duplicateRecipe('r_home', newId: 'dup_same');
      await db.recipeDao.duplicateRecipe('r_home', newId: 'copy_other', targetCookbookId: 'cb2');

      for (final copyId in ['dup_same', 'copy_other']) {
        final copyExtras = await extrasOf(copyId);
        expect(copyExtras.pair, isNull, reason: '$copyId must not inherit pair');
        expect(copyExtras.cookLog, isEmpty, reason: '$copyId must not inherit cookLog');
        expect(copyExtras.myNotes, 'Double the garlic');
        expect(copyExtras.videoUrl, 'https://example.com/v');
        expect((await row(copyId)).extrasJson, contains('"later":true'));
      }

      // Original pair stays intact.
      expect(await loadRecipePairs(db), {
        'r_home': const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
        'r_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
      });
    });
  });

  group('trash, restore, and recipePairsProvider', () {
    test('trashing one half hides the pair, restoring brings it back, and provider reacts', () async {
      await addRecipe('r_home');
      await addRecipe('r_chef');
      await addRecipe(
        'r_unpaired_with_word_pair_in_notes',
        extrasJson: jsonEncode({'myNotes': 'Needs a "pair" of pans'}),
      );

      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      // Keep the provider listened to so table updates invalidate it.
      final sub = container.listen(recipePairsProvider, (_, __) {});
      addTearDown(sub.close);

      expect(await container.read(recipePairsProvider.future), isEmpty);

      await db.recipeDao.pairRecipes('r_home', 'r_chef');
      await Future<void>.delayed(const Duration(milliseconds: 180));
      expect(await container.read(recipePairsProvider.future), {
        'r_home': const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
        'r_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
      });

      // Soft-delete chef -> pair disappears while claims remain on disk.
      await db.recipeDao.softDeleteRecipe('r_chef');
      await Future<void>.delayed(const Duration(milliseconds: 180));
      expect(await container.read(recipePairsProvider.future), isEmpty);
      expect((await extrasOf('r_home')).pair, const RecipePair(withId: 'r_chef', role: PairRole.home));

      // Restore chef -> pair reappears automatically.
      await db.recipeDao.restoreRecipe('r_chef');
      await Future<void>.delayed(const Duration(milliseconds: 180));
      expect(await container.read(recipePairsProvider.future), {
        'r_home': const ResolvedRecipePair(partnerId: 'r_chef', role: PairRole.home),
        'r_chef': const ResolvedRecipePair(partnerId: 'r_home', role: PairRole.chef),
      });
    });

    test('loadRecipePairs stays fast with 3,500 recipes', () async {
      await db.batch((b) {
        for (var i = 0; i < 3500; i++) {
          b.insert(
            db.recipes,
            RecipesCompanion.insert(
              id: 'r_$i',
              cookbookId: 'cb1',
              title: 'Recipe $i',
              extrasJson: i == 10
                  ? Value(jsonEncode({
                      'pair': {'with': 'r_11', 'as': 'home'}
                    }))
                  : i == 11
                      ? Value(jsonEncode({
                          'pair': {'with': 'r_10', 'as': 'chef'}
                        }))
                      : const Value(null),
            ),
          );
        }
      });

      final sw = Stopwatch()..start();
      final pairs = await loadRecipePairs(db);
      sw.stop();

      expect(pairs, {
        'r_10': const ResolvedRecipePair(partnerId: 'r_11', role: PairRole.home),
        'r_11': const ResolvedRecipePair(partnerId: 'r_10', role: PairRole.chef),
      });
      expect(sw.elapsed, lessThan(const Duration(seconds: 1)));
    });
  });
}
