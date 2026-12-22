// The one recipe matcher: every word, in any order, without accents, over
// title, description, ingredients, tags and notes, titles first.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/models/recipe_filter.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/recipe_search_provider.dart';
import 'package:recipespellbook/services/recipe_search.dart';
import 'package:recipespellbook/utils/recipe_taxonomy.dart';

Recipe recipe(
  String id,
  String title, {
  String? description,
  String? notes,
  int? prep,
  int? cook,
  int? rating,
  bool favorite = false,
  String? course,
  String? category,
}) =>
    Recipe(
      id: id,
      cookbookId: 'c',
      title: title,
      description: description,
      notes: notes,
      prepTimeMinutes: prep,
      cookTimeMinutes: cook,
      rating: rating,
      courseId: course,
      categoryId: category,
      isFavorite: favorite,
      isPinned: false,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

RecipeSearchDoc doc(Recipe r, {List<String> ingredients = const [], List<String> tags = const []}) =>
    RecipeSearchDoc(recipe: r, ingredientNames: ingredients, tagIds: {for (final t in tags) 'tag_$t'}, tagNames: tags);

List<String> found(String query, List<RecipeSearchDoc> docs) =>
    [for (final d in RecipeQuery(query).rank(docs)) d.recipe.id];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('matching', () {
    test('every word in any order, words in between are fine', () {
      final docs = [doc(recipe('g', 'Chicken Potato Gnocchi Soup')), doc(recipe('p', 'Potato Salad'))];
      expect(found('chicken soup', docs), ['g']);
      expect(found('soup   CHICKEN', docs), ['g']);
      expect(found('chicken salad', docs), isEmpty);
    });

    test('words may come from different places', () {
      final docs = [
        doc(recipe('a', 'Weeknight Stew', notes: 'Better the next day', description: 'For cold evenings'),
            ingredients: ['beef chuck'], tags: ['Slow Cooker']),
      ];
      expect(found('stew beef', docs), ['a']);
      expect(found('slow stew', docs), ['a']);
      expect(found('better evenings', docs), ['a']);
      expect(found('stew fish', docs), isEmpty);
    });

    test('accents, apostrophes and signs do not matter', () {
      final docs = [
        doc(recipe('b', 'Sauce B\u00e9arnaise')),
        doc(recipe('m', 'Grandma\u2019s Mac & Cheese')),
        doc(recipe('n', 'Cre\u0300me Bru\u0302le\u0301e')),
      ];
      expect(found('bearnaise', docs), ['b']);
      expect(found('grandmas mac cheese', docs), ['m']);
      expect(found("mac & cheese", docs), ['m']);
      expect(found('cr\u00e8me br\u00fbl\u00e9e', docs), ['n']);
    });

    test('scripts without spaces are found too', () {
      final docs = [doc(recipe('j', '\u9d8f\u8089\u306e\u30b9\u30fc\u30d7'))];
      expect(found('\u30b9\u30fc\u30d7', docs), ['j']);
    });

    test('titles first: exact, start, phrase, all words, then the rest', () {
      final docs = [
        doc(recipe('notes', 'Bread', notes: 'Dip in tomato soup')),
        doc(recipe('ingredient', 'Casserole'), ingredients: ['tomato soup, canned']),
        doc(recipe('description', 'Toast', description: 'With tomato soup')),
        doc(recipe('half', 'Soup of the Day'), ingredients: ['tomato']),
        doc(recipe('words', 'Soup with Tomato')),
        doc(recipe('phrase', 'Easy Tomato Soup')),
        doc(recipe('start', 'Tomato Soup with Basil')),
        doc(recipe('exact', 'Tomato Soup')),
      ];
      expect(found('tomato soup', docs),
          ['exact', 'start', 'phrase', 'words', 'half', 'description', 'ingredient', 'notes']);
    });

    test('a word that starts one beats a word inside one', () {
      final docs = [doc(recipe('graham', 'Graham Crackers')), doc(recipe('ham', 'Baked Ham'))];
      expect(found('ham', docs), ['ham', 'graham']);
    });

    test('only signs match nothing by accident', () {
      final docs = [doc(recipe('a', 'Soup')), doc(recipe('b', 'Party \u{1F389} Mix'))];
      expect(found('\u{1F389}', docs), ['b']);
      expect(found('???', docs), isEmpty);
    });

    test('5,000 recipes are searched in a blink', () {
      final docs = [
        for (var i = 0; i < 5000; i++)
          doc(recipe('$i', 'Recipe number $i with potatoes', description: 'A long line of words about supper $i'),
              ingredients: ['flour $i', 'butter', 'sugar', 'eggs', 'salt', 'milk', 'yeast', 'olive oil']),
      ];
      final watch = Stopwatch()..start();
      expect(found('supper oil 4999', docs), ['4999']);
      expect(watch.elapsedMilliseconds, lessThan(250));
    });
  });

  group('filters', () {
    final taxonomy = RecipeTaxonomy();
    bool passes(RecipeFilter f, RecipeSearchDoc d, {RecipeAllergyCheck? allergies}) =>
        f.matches(d, taxonomy, allergies: allergies);

    test('has, has not, time, tags, course, category, stars and favorites all have to hold', () {
      final d = doc(
        recipe('a', 'Curry', prep: 10, cook: 15, rating: 4, favorite: true, course: 'Main Dish', category: 'rice,soup'),
        ingredients: ['chicken thighs, boneless', 'coconut milk'],
        tags: ['Quick', 'Spicy'],
      );
      expect(passes(const RecipeFilter(withIngredients: ['chicken']), d), isTrue);
      expect(passes(const RecipeFilter(withIngredients: ['boneless chicken']), d), isTrue);
      expect(passes(const RecipeFilter(withIngredients: ['chicken milk']), d), isFalse, reason: 'not one ingredient');
      expect(passes(const RecipeFilter(withIngredients: ['chicken'], withoutIngredients: ['Milk']), d), isFalse);
      expect(passes(const RecipeFilter(withoutIngredients: ['cheese']), d), isTrue);
      expect(passes(const RecipeFilter(maxMinutes: 25), d), isTrue);
      expect(passes(const RecipeFilter(maxMinutes: 20), d), isFalse);
      expect(passes(const RecipeFilter(tagIds: {'tag_Quick', 'tag_Spicy'}), d), isTrue);
      expect(passes(const RecipeFilter(tagIds: {'tag_Quick', 'tag_Vegan'}), d), isFalse);
      expect(passes(const RecipeFilter(courseIds: {'main', 'side'}), d), isTrue);
      expect(passes(const RecipeFilter(categoryIds: {'soup'}), d), isTrue);
      expect(passes(const RecipeFilter(categoryIds: {'fish'}), d), isFalse);
      expect(passes(const RecipeFilter(minRating: 4, favoritesOnly: true), d), isTrue);
      expect(passes(const RecipeFilter(minRating: 5), d), isFalse);
    });

    test('a recipe without a time is not "under 30 minutes"', () {
      expect(passes(const RecipeFilter(maxMinutes: 30), doc(recipe('a', 'Curry'))), isFalse);
    });

    test('allergies ask the check, and nothing is hidden without one', () {
      final d = doc(recipe('a', 'Satay'), ingredients: ['peanuts']);
      const f = RecipeFilter(allergyFree: true);
      expect(passes(f, d), isTrue);
      expect(passes(f, d, allergies: (r) => r.id != 'a'), isFalse);
      expect(passes(f, d, allergies: (r) => r.id == 'a'), isTrue);
    });

    test('a saved filter reads back the same, and rubbish reads as nothing', () {
      const f = RecipeFilter(
        withIngredients: ['chicken'],
        withoutIngredients: ['milk'],
        maxMinutes: 30,
        tagIds: {'t'},
        courseIds: {'main'},
        categoryIds: {'soup'},
        minRating: 3,
        favoritesOnly: true,
        allergyFree: true,
      );
      expect(RecipeFilter.fromJson(f.toJson()).toJson(), f.toJson());
      expect(f.count, 9);
      expect(RecipeFilter.fromJson('x').isEmpty, isTrue);
      expect(RecipeFilter.fromJson({'with': 3, 'maxMinutes': 'soon', 'tags': [1]}).isEmpty, isTrue);
    });

    test('quickest first, recipes without a time last', () {
      final list = [recipe('none', 'A'), recipe('slow', 'B', cook: 90), recipe('fast', 'C', prep: 5)]
        ..sort(compareByTime);
      expect([for (final r in list) r.id], ['fast', 'slow', 'none']);
    });
  });

  group('courses and categories', () {
    final taxonomy = RecipeTaxonomy(
      courses: [CustomCourse(id: 'course_Mine', cookbookId: 'c', name: 'Mine', emoji: '', sortOrder: 0, createdAt: DateTime(2026))],
    );
    test('a name, another case and a custom one count; a deleted one does not', () {
      expect(taxonomy.courseOf(recipe('a', 'A', course: 'Main Dish')), 'main');
      expect(taxonomy.courseOf(recipe('a', 'A', course: 'DESSERT')), 'dessert');
      expect(taxonomy.courseOf(recipe('a', 'A', course: 'course_Mine')), 'course_Mine');
      expect(taxonomy.courseOf(recipe('a', 'A', course: 'course_gone')), isNull);
      expect(taxonomy.categoriesOf(recipe('a', 'A', category: 'gone, Soup,pasta')), {'soup', 'pasta'});
    });

    test('the list opened for a course holds exactly what was counted for it', () {
      final all = [
        recipe('a', 'A', course: 'Main Dish'),
        recipe('b', 'B', course: 'main'),
        recipe('c', 'C', course: 'course_gone'),
      ];
      expect([for (final r in all) if (taxonomy.matches(r, courseId: 'main')) r.id], ['a', 'b']);
    });
  });

  test('the index reads ingredients and tags, also of a shared cookbook, and follows changes', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
    await db.into(db.recipes).insert(RecipesCompanion.insert(id: 'r', cookbookId: 'c', title: 'Stew'));
    await db.into(db.recipes).insert(
        RecipesCompanion.insert(id: 'x', cookbookId: 'c', title: 'Gone', deletedAt: Value(DateTime(2026))));
    Future<void> line(String id, int order, String name, {String? notes}) => db.into(db.ingredients).insert(
        IngredientsCompanion.insert(id: id, recipeId: 'r', sortOrder: order, name: name, notes: Value(notes)));
    await line('1', 0, 'For the sauce', notes: '__header__');
    await line('2', 1, 'Beef');
    await db.into(db.recipeTags).insert(RecipeTagsCompanion.insert(recipeId: 'r', tagId: 'owner:tag_quick'));

    final sub = container.listen(recipeSearchIndexProvider, (_, _) {});
    var docs = await container.read(recipeSearchIndexProvider.future);
    expect(docs, hasLength(1));
    expect(docs.single.ingredientNames, ['Beef']);
    expect(docs.single.tagIds, {'tag_quick'});

    await line('3', 2, 'Carrots');
    for (var i = 0; i < 20 && container.read(recipeSearchIndexProvider).value!.single.ingredientNames.length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    docs = await container.read(recipeSearchIndexProvider.future);
    expect(docs.single.ingredientNames, ['Beef', 'Carrots']);
    sub.close();
  });
}
