import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/models/recipe_pair.dart';
import 'package:recipespellbook/services/community_cookbook_writer.dart';
import 'package:recipespellbook/services/community_publish_pipeline.dart';
import 'package:recipespellbook/services/community_service.dart';

CommunityRecipe _communityRecipe(
  String title, {
  CommunityRecipePair? pair,
  String? description,
}) {
  return CommunityRecipe(
    title: title,
    description: description,
    ingredients: const [
      CommunityIngredient(sortOrder: 0, amount: '1', unit: 'tsp', name: 'salt'),
    ],
    steps: const [
      CommunityStep(sortOrder: 0, instruction: 'Cook well.'),
    ],
    tags: const ['dinner'],
    pair: pair,
  );
}

CommunityDetail _detail(List<CommunityRecipe> recipes, {int version = 1}) {
  return CommunityDetail(
    id: 'pub_pairs_1',
    title: 'Paired Classics',
    description: 'Two versions of great dishes',
    recipeCount: recipes.length,
    downloadCount: 0,
    createdAt: DateTime(2026, 12, 31),
    publisher: const CommunityPublisher(id: 'author_1', name: 'Chef'),
    recipes: recipes,
    version: version,
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('CommunityRecipePair parsing', () {
    test('parses valid pair and returns null on missing or malformed JSON', () {
      final parsed = CommunityRecipePair.fromJson({'withIndex': 2, 'as': 'chef'});
      expect(parsed, const CommunityRecipePair(withIndex: 2, role: PairRole.chef));
      expect(parsed!.toJson(), {'withIndex': 2, 'as': 'chef'});

      expect(CommunityRecipePair.fromJson(null), isNull);
      expect(CommunityRecipePair.fromJson('bad'), isNull);
      expect(CommunityRecipePair.fromJson({'withIndex': -1, 'as': 'home'}), isNull);
      expect(CommunityRecipePair.fromJson({'withIndex': 1.5, 'as': 'home'}), isNull);
      expect(CommunityRecipePair.fromJson({'withIndex': 1, 'as': 'other'}), isNull);
      expect(CommunityRecipePair.fromJson({'withIndex': 1}), isNull);

      final fromOlderServer = CommunityRecipe.fromJson({
        'title': 'Legacy Soup',
        'ingredients': const <Object>[],
        'steps': const <Object>[],
        'tags': const <Object>[],
      });
      expect(fromOlderServer.pair, isNull);

      final withPair = CommunityRecipe.fromJson({
        'title': 'Short Ribs',
        'ingredients': const <Object>[],
        'steps': const <Object>[],
        'tags': const <Object>[],
        'pair': {'withIndex': 1, 'as': 'home'},
      });
      expect(
        withPair.pair,
        const CommunityRecipePair(withIndex: 1, role: PairRole.home),
      );
    });
  });

  group('CommunityPublishPipeline pair publishing', () {
    test('emits mutual pairs with indices, drops cross-cookbook/dangling pairs, never sends myNotes', () async {
      await db.into(db.cookbooks).insert(
            CookbooksCompanion.insert(id: 'cb_pub', name: 'Published'),
          );
      await db.into(db.cookbooks).insert(
            CookbooksCompanion.insert(id: 'cb_other', name: 'Other'),
          );

      // Mutual pair inside cb_pub: r_home (0) <-> r_chef (1), plus private myNotes.
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_home',
            cookbookId: 'cb_pub',
            title: 'Short Ribs (At Home)',
            extrasJson: drift.Value(
              const RecipeExtras(
                pair: RecipePair(withId: 'r_chef', role: PairRole.home),
                myNotes: 'Secret home note',
              ).encode(),
            ),
          ));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_chef',
            cookbookId: 'cb_pub',
            title: 'Short Ribs',
            extrasJson: drift.Value(
              const RecipeExtras(
                pair: RecipePair(withId: 'r_home', role: PairRole.chef),
                myNotes: 'Secret chef note',
              ).encode(),
            ),
          ));

      // Cross-cookbook pair: r_cross (2) in cb_pub paired with r_external in cb_other.
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_cross',
            cookbookId: 'cb_pub',
            title: 'Cross Dish',
            extrasJson: drift.Value(
              const RecipeExtras(
                pair: RecipePair(withId: 'r_external', role: PairRole.home),
              ).encode(),
            ),
          ));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_external',
            cookbookId: 'cb_other',
            title: 'External Partner',
            extrasJson: drift.Value(
              const RecipeExtras(
                pair: RecipePair(withId: 'r_cross', role: PairRole.chef),
              ).encode(),
            ),
          ));

      // Dangling one-sided pair inside cb_pub.
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_dangling',
            cookbookId: 'cb_pub',
            title: 'Dangling Dish',
            extrasJson: drift.Value(
              const RecipeExtras(
                pair: RecipePair(withId: 'r_plain', role: PairRole.home),
              ).encode(),
            ),
          ));
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: 'r_plain',
            cookbookId: 'cb_pub',
            title: 'Plain Dish',
          ));

      final recipes = [
        await (db.select(db.recipes)..where((r) => r.id.equals('r_home'))).getSingle(),
        await (db.select(db.recipes)..where((r) => r.id.equals('r_chef'))).getSingle(),
        await (db.select(db.recipes)..where((r) => r.id.equals('r_cross'))).getSingle(),
        await (db.select(db.recipes)..where((r) => r.id.equals('r_dangling'))).getSingle(),
        await (db.select(db.recipes)..where((r) => r.id.equals('r_plain'))).getSingle(),
      ];

      final pipeline = CommunityPublishPipeline(
        recipeDao: db.recipeDao,
        tagsDao: db.tagsDao,
      );
      final prepared = await pipeline.prepare(
        recipes: recipes,
        title: 'Published',
        includeImages: false,
        kind: 'cookbook',
        sourceId: 'cb_pub',
      );

      expect(prepared.recipeMaps[0]['pair'], {'withIndex': 1, 'as': 'home'});
      expect(prepared.recipeMaps[1]['pair'], {'withIndex': 0, 'as': 'chef'});
      expect(prepared.recipeMaps[2].containsKey('pair'), isFalse);
      expect(prepared.recipeMaps[3].containsKey('pair'), isFalse);
      expect(prepared.recipeMaps[4].containsKey('pair'), isFalse);

      // Private extras / myNotes are never emitted.
      for (final rm in prepared.recipeMaps) {
        expect(rm.containsKey('extras'), isFalse);
        expect(rm.containsKey('extrasJson'), isFalse);
        expect(rm.containsKey('myNotes'), isFalse);
      }

      // Single-recipe publish never emits pair.
      final single = await pipeline.prepare(
        recipes: [recipes.first],
        title: recipes.first.title,
        includeImages: false,
        kind: 'recipe',
        sourceId: recipes.first.id,
      );
      expect(single.recipeMaps.single.containsKey('pair'), isFalse);
    });
  });

  group('CommunityRecipeWriter and download pair handling', () {
    test('downloading a paired Community cookbook pairs both halves in SQLite', () async {
      final recipes = [
        _communityRecipe(
          'Short Ribs (At Home)',
          pair: const CommunityRecipePair(withIndex: 1, role: PairRole.home),
        ),
        _communityRecipe(
          'Short Ribs',
          pair: const CommunityRecipePair(withIndex: 0, role: PairRole.chef),
        ),
        _communityRecipe('Plain Salad'),
      ];

      final ids = await saveCommunityDownload(
        db: db,
        publicationId: 'pub_pairs_1',
        detail: _detail(recipes),
        indexes: const [0, 1, 2],
        cookbookId: 'community_cb_1',
        newCookbook: true,
        photos: CommunityPhotoPlan.none(),
        withImages: false,
      );

      final rows = await db.select(db.recipes).get();
      final claims = {
        for (final r in rows)
          if (RecipeExtras.parse(r.extrasJson).pair case final p?) r.id: p,
      };
      final resolved = resolveRecipePairs(claims);

      expect(resolved[ids[0]], ResolvedRecipePair(partnerId: ids[1]!, role: PairRole.home));
      expect(resolved[ids[1]], ResolvedRecipePair(partnerId: ids[0]!, role: PairRole.chef));
      expect(resolved[ids[2]], isNull);
    });

    test('partial download without partner writes no dangling pair; with both halves pairs them', () async {
      final recipes = [
        _communityRecipe(
          'Short Ribs (At Home)',
          pair: const CommunityRecipePair(withIndex: 1, role: PairRole.home),
        ),
        _communityRecipe(
          'Short Ribs',
          pair: const CommunityRecipePair(withIndex: 0, role: PairRole.chef),
        ),
        _communityRecipe('Plain Salad'),
      ];

      // Only index 0 and 2 selected (partner index 1 left out).
      final partialOne = await saveCommunityDownload(
        db: db,
        publicationId: 'pub_pairs_1',
        detail: _detail(recipes),
        indexes: const [0, 2],
        cookbookId: 'community_part_one',
        newCookbook: true,
        photos: CommunityPhotoPlan.none(),
        withImages: false,
      );

      final homeOnly = await (db.select(db.recipes)
            ..where((r) => r.id.equals(partialOne[0]!)))
          .getSingle();
      expect(RecipeExtras.parse(homeOnly.extrasJson).pair, isNull);

      // Both halves selected in a partial download (0 and 1, omitting 2).
      final partialBoth = await saveCommunityDownload(
        db: db,
        publicationId: 'pub_pairs_1',
        detail: _detail(recipes),
        indexes: const [0, 1],
        cookbookId: 'community_part_both',
        newCookbook: true,
        photos: CommunityPhotoPlan.none(),
        withImages: false,
      );

      final r0 = await (db.select(db.recipes)
            ..where((r) => r.id.equals(partialBoth[0]!)))
          .getSingle();
      final r1 = await (db.select(db.recipes)
            ..where((r) => r.id.equals(partialBoth[1]!)))
          .getSingle();
      expect(
        RecipeExtras.parse(r0.extrasJson).pair,
        RecipePair(withId: partialBoth[1]!, role: PairRole.home),
      );
      expect(
        RecipeExtras.parse(r1.extrasJson).pair,
        RecipePair(withId: partialBoth[0]!, role: PairRole.chef),
      );
    });

    test('updating downloaded cookbook applies new pairs while preserving myNotes and existing manual pairs', () async {
      // Initial download without pairs.
      final initialRecipes = [
        _communityRecipe('Ramen (At Home)'),
        _communityRecipe('Ramen'),
        _communityRecipe('Soup (At Home)'),
        _communityRecipe('Soup'),
      ];
      final ids = await saveCommunityDownload(
        db: db,
        publicationId: 'pub_pairs_1',
        detail: _detail(initialRecipes, version: 1),
        indexes: const [0, 1, 2, 3],
        cookbookId: 'community_cb_upd',
        newCookbook: true,
        photos: CommunityPhotoPlan.none(),
        withImages: false,
      );

      // User adds personal myNotes on Ramen (At Home), and manually pairs
      // Soup (At Home) <-> Soup in their own way (reversed roles or manual pair).
      await (db.update(db.recipes)..where((r) => r.id.equals(ids[0]!))).write(
        RecipesCompanion(
          extrasJson: drift.Value(
            const RecipeExtras(myNotes: 'Add extra chili oil').encode(),
          ),
        ),
      );
      await (db.update(db.recipes)..where((r) => r.id.equals(ids[2]!))).write(
        RecipesCompanion(
          extrasJson: drift.Value(
            RecipeExtras(
              myNotes: 'My soup note',
              pair: RecipePair(withId: ids[3]!, role: PairRole.chef),
            ).encode(),
          ),
        ),
      );
      await (db.update(db.recipes)..where((r) => r.id.equals(ids[3]!))).write(
        RecipesCompanion(
          extrasJson: drift.Value(
            RecipeExtras(
              pair: RecipePair(withId: ids[2]!, role: PairRole.home),
            ).encode(),
          ),
        ),
      );

      // Update v2 adds pair on Ramen (0 <-> 1) and tries to pair Soup (2 <-> 3)
      // with opposite roles; Soup already has a valid manual pair so it must stay.
      final v2Recipes = [
        _communityRecipe(
          'Ramen (At Home)',
          description: 'Updated broth',
          pair: const CommunityRecipePair(withIndex: 1, role: PairRole.home),
        ),
        _communityRecipe(
          'Ramen',
          description: 'Updated chef broth',
          pair: const CommunityRecipePair(withIndex: 0, role: PairRole.chef),
        ),
        _communityRecipe(
          'Soup (At Home)',
          description: 'Updated soup',
          pair: const CommunityRecipePair(withIndex: 3, role: PairRole.home),
        ),
        _communityRecipe(
          'Soup',
          description: 'Updated chef soup',
          pair: const CommunityRecipePair(withIndex: 2, role: PairRole.chef),
        ),
      ];

      final writer = CommunityRecipeWriter(db);
      await db.transaction(() async {
        for (var i = 0; i < v2Recipes.length; i++) {
          await writer.replace(
            ids[i]!,
            v2Recipes[i],
            i,
            CommunityPhotoPlan.none(),
            keepPhoto: true,
          );
        }
        await writer.writePairs(v2Recipes, const [0, 1, 2, 3], (j) => ids[j]);
      });

      final ramenHome = await (db.select(db.recipes)..where((r) => r.id.equals(ids[0]!))).getSingle();
      final ramenChef = await (db.select(db.recipes)..where((r) => r.id.equals(ids[1]!))).getSingle();
      final soupA = await (db.select(db.recipes)..where((r) => r.id.equals(ids[2]!))).getSingle();
      final soupB = await (db.select(db.recipes)..where((r) => r.id.equals(ids[3]!))).getSingle();

      // Ramen got the new pair AND preserved myNotes.
      final ramenHomeExtras = RecipeExtras.parse(ramenHome.extrasJson);
      expect(ramenHomeExtras.myNotes, 'Add extra chili oil');
      expect(ramenHomeExtras.pair, RecipePair(withId: ids[1]!, role: PairRole.home));
      expect(
        RecipeExtras.parse(ramenChef.extrasJson).pair,
        RecipePair(withId: ids[0]!, role: PairRole.chef),
      );

      // Soup preserved the user's existing manual pair and myNotes.
      final soupAExtras = RecipeExtras.parse(soupA.extrasJson);
      expect(soupAExtras.myNotes, 'My soup note');
      expect(soupAExtras.pair, RecipePair(withId: ids[3]!, role: PairRole.chef));
      expect(
        RecipeExtras.parse(soupB.extrasJson).pair,
        RecipePair(withId: ids[2]!, role: PairRole.home),
      );

      // Update v3 with NO pairs must NOT erase existing pairs.
      final v3Recipes = [
        _communityRecipe('Ramen (At Home)', description: 'v3'),
        _communityRecipe('Ramen', description: 'v3'),
      ];
      await db.transaction(() async {
        for (var i = 0; i < v3Recipes.length; i++) {
          await writer.replace(
            ids[i]!,
            v3Recipes[i],
            i,
            CommunityPhotoPlan.none(),
            keepPhoto: true,
          );
        }
        await writer.writePairs(v3Recipes, const [0, 1], (j) => ids[j]);
      });

      final ramenHomeV3 = await (db.select(db.recipes)..where((r) => r.id.equals(ids[0]!))).getSingle();
      expect(
        RecipeExtras.parse(ramenHomeV3.extrasJson).pair,
        RecipePair(withId: ids[1]!, role: PairRole.home),
      );
      expect(RecipeExtras.parse(ramenHomeV3.extrasJson).myNotes, 'Add extra chili oil');
    });
  });
}
