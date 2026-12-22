// What a web page says besides the plain recipe: groups, nutrition, resting
// time, step photos and more than one recipe. And where its links may lead.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/data/nutrition_data.dart';
import 'package:recipespellbook/models/imported_recipe.dart';
import 'package:recipespellbook/services/imported_nutrition.dart';
import 'package:recipespellbook/services/recipe_import_engine.dart';
import 'package:recipespellbook/services/video_recipe_import.dart';
import 'package:recipespellbook/utils/host_lookup_io.dart';

import 'web_import_helpers.dart';

const url = 'https://food.example.com/cake';

Map<String, dynamic> section(String name, List<String> steps) => {
      '@type': 'HowToSection',
      'name': name,
      'itemListElement': [
        for (final step in steps) {'@type': 'HowToStep', 'text': step},
      ],
    };

NutritionData facts(String? json) => NutritionData.fromJson(jsonDecode(json!) as Map<String, dynamic>);

void main() {
  group('step groups', () {
    test('two named groups keep their names', () async {
      final recipe = await importPage(
          url,
          jsonLdPage(recipeJson({
            'recipeInstructions': [
              section('For the cake', ['Mix the batter.', 'Bake it.']),
              section('Frosting:', ['Beat the butter.']),
            ],
          })));
      expect(recipe.instructions, ['For the cake:', 'Mix the batter.', 'Bake it.', 'Frosting:', 'Beat the butter.']);
    });

    test('one group, and a group for every step, are no groups', () async {
      final one = await importPage(
          url, jsonLdPage(recipeJson({'recipeInstructions': [section('Instructions', ['Mix.', 'Bake.'])]})));
      expect(one.instructions, ['Mix.', 'Bake.']);
      final each = await importPage(
          url,
          jsonLdPage(recipeJson({
            'recipeInstructions': [
              section('Step 1', ['Mix the batter.']),
              section('Bake the cake', ['Bake the cake for an hour.']),
            ],
          })));
      expect(each.instructions, ['Mix the batter.', 'Bake the cake for an hour.']);
    });
  });

  group('ingredient groups', () {
    final json = recipeJson({
      'recipeIngredient': ['1 cup flour', '2 eggs', '1 cup sugar'],
    });
    String wprm(List<(String?, List<String>)> groups) => '<div class="wprm-recipe-ingredients-container">'
        '<h3 class="wprm-recipe-header">Ingredients</h3>${[
          for (final (name, items) in groups)
            '<div class="wprm-recipe-ingredient-group">'
                '${name == null ? '' : '<h4 class="wprm-recipe-group-name wprm-recipe-ingredient-group-name">$name</h4>'}'
                '<ul class="wprm-recipe-ingredients">'
                '${items.map((i) => '<li class="wprm-recipe-ingredient"><span>$i</span></li>').join()}</ul></div>',
        ].join()}</div>';

    test('come from a WP Recipe Maker card with as many ingredients', () async {
      final recipe = await importPage(
          url,
          jsonLdPage(json, body: wprm([
            ('Cake', ['1 cup flour', '2 eggs']),
            ('Glaze', ['1 cup sugar']),
          ])));
      expect(recipe.ingredients, ['Cake:', '1 cup flour', '2 eggs', 'Glaze:', '1 cup sugar']);
    });

    test('come from a Tasty Recipes card', () async {
      final recipe = await importPage(
          url,
          jsonLdPage(json,
              body: '<div class="tasty-recipes-ingredients"><h3>Ingredients</h3><div>'
                  '<ul><li>1 cup flour</li><li>2 eggs</li></ul><h4>For the glaze</h4><ul><li>1 cup sugar</li></ul>'
                  '</div></div>'));
      expect(recipe.ingredients, ['1 cup flour', '2 eggs', 'For the glaze:', '1 cup sugar']);
    });

    test('are left out when the counts differ, or one name covers the list', () async {
      for (final groups in [
        [
          ('Cake', ['1 cup flour']),
          ('Glaze', ['1 cup sugar']),
        ],
        [
          ('Shopping', ['1 cup flour', '2 eggs', '1 cup sugar']),
        ],
      ]) {
        final recipe = await importPage(url, jsonLdPage(json, body: wprm(groups)));
        expect(recipe.ingredients, ['1 cup flour', '2 eggs', '1 cup sugar']);
      }
    });
  });

  group('nutrition', () {
    test('goes into the nutrition fields, for one serving', () async {
      final recipe = await importPage(
          url,
          jsonLdPage(recipeJson({
            'nutrition': {
              '@type': 'NutritionInformation',
              'calories': '1,250 kcal',
              'proteinContent': '21,5 g',
              'fatContent': '9 grams',
              'sodiumContent': '0.4 g',
              'cholesterolContent': '35 mg',
              'servingSize': '1 slice',
            },
          })));
      final read = facts(recipe.nutritionJson);
      expect(read.calories, 1250);
      expect(read.protein, 21.5);
      expect(read.fat, 9);
      expect(read.sodium, 400);
      expect(read.cholesterol, 35);
      expect(read.servingSize, '1 slice');
      expect(read.calculatedServings, isNull);
      expect(recipe.notes, isNull);
    });

    test('microdata is read too', () async {
      final recipe = await importPage(
          url,
          '<html><body><div itemscope itemtype="https://schema.org/Recipe"><h2 itemprop="name">Soup</h2>'
          '<ul><li itemprop="recipeIngredient">1 onion</li></ul><p itemprop="recipeInstructions">Cook it well.</p>'
          '<div itemprop="nutrition" itemscope itemtype="https://schema.org/NutritionInformation">'
          '<span itemprop="calories">836 kJ</span><span itemprop="fatContent">3g</span></div></div></body></html>');
      expect(facts(recipe.nutritionJson).calories, closeTo(199.8, 0.1));
      expect(facts(recipe.nutritionJson).fat, 3);
    });

    test('text of other apps is read by its labels', () {
      final read = ImportedNutrition.fromText('503 calories: 1 piece, 27g fat, 36g protein')!;
      expect(read.complete, isTrue);
      expect(facts(read.json).calories, 503);
      expect(facts(read.json).protein, 36);
      expect(facts(read.json).servingSize, '1 piece');
      final cook = ImportedNutrition.fromText('Per serving: 266 Calories; 11g Fat (36% calories from fat); 5g Protein')!;
      expect(cook.complete, isTrue);
      expect(facts(cook.json).fat, 11);
      expect(ImportedNutrition.fromText('Calories: 300, lots of love')!.complete, isFalse);
      expect(ImportedNutrition.fromText('Calories: 250 per 100 g'), isNull);
      expect(ImportedNutrition.fromText('Whole recipe: 2400 kcal'), isNull);
      expect(ImportedNutrition.fromText('A light dish'), isNull);
    });
  });

  test('time that is neither preparing nor cooking is kept in the notes', () async {
    final recipe = await importPage(
        url, jsonLdPage(recipeJson({'prepTime': 'PT15M', 'cookTime': 'PT30M', 'totalTime': 'PT2H50M'})));
    expect(recipe.prepTimeMinutes, 15);
    expect(recipe.cookTimeMinutes, 30);
    expect(recipe.notes, 'Resting or chilling: 2 hr 5 min');
    final exact = await importPage(
        url, jsonLdPage(recipeJson({'prepTime': 'PT15M', 'cookTime': 'PT30M', 'totalTime': 'PT45M'})));
    expect(exact.notes, isNull);
  });

  test('photos of the steps are kept, the picture of the dish on every step is not', () async {
    Map<String, dynamic> step(String text, String? image) =>
        {'@type': 'HowToStep', 'text': text, 'image': ?image};
    final recipe = await importPage(
        url,
        jsonLdPage(recipeJson({
          'recipeInstructions': [step('1. Mix.', '/img/mix.jpg'), step('Bake.', null)],
        })));
    expect(recipe.stepRows!.map((row) => (row.instruction, row.imageUrl)),
        [('Mix.', 'https://food.example.com/img/mix.jpg'), ('Bake.', null)]);
    expect(recipe.instructions, ['Mix.', 'Bake.']);
    final same = await importPage(
        url,
        jsonLdPage(recipeJson({
          'recipeInstructions': [step('Mix.', '/dish.jpg'), step('Bake.', '/dish.jpg')],
        })));
    expect(same.stepRows, isNull);
  });

  test('every whole recipe of a page is offered', () async {
    Future<List<ImportedRecipe>> all(String page) => http.runWithClient(
        () => RecipeImportEngine.parseAllFromUrl(url), () => MockClient((_) async => htmlResponse(page)));
    final page = jsonLdPage({
      '@graph': [
        recipeJson({'name': 'Cake'}),
        recipeJson({'name': 'Frosting', 'recipeIngredient': ['1 cup butter']}),
        recipeJson({'name': 'Cake'}),
        {'@type': 'Recipe', 'name': 'Related'},
      ],
    });
    final recipes = await all(page);
    expect(recipes.map((r) => r.title), ['Cake', 'Frosting']);
    expect(recipes.map((r) => r.sourceUrl).toSet(), {url});
    expect(await all(jsonLdPage(recipeJson())), hasLength(1));
  });

  group('short links', () {
    test('never lead into the home network', () async {
      final asked = <String>[];
      final answer = await importFailure('https://bit.ly/abc', (request) async {
        asked.add(request.url.toString());
        return http.Response('', 302, headers: {'location': 'http://192.168.1.1/admin'});
      });
      expect(answer, noRecipeFound);
      expect(asked, ['https://bit.ly/abc']);
    });

    test('still lead to the recipe', () async {
      final recipe = await importUrl('https://bit.ly/abc', (request) async {
        if (request.url.host == 'bit.ly') return http.Response('', 301, headers: {'location': url});
        return htmlResponse(jsonLdPage(recipeJson()));
      });
      expect(recipe.title, 'Pancakes');
      expect(recipe.sourceUrl, url);
    });

    test('an address of a private network is told from a public one', () {
      for (final address in ['127.0.0.1', '10.1.2.3', '192.168.0.9', '172.20.0.1', '100.64.0.1', '169.254.1.1', '::1',
        'fe80::1', 'fd00::1', '::ffff:192.168.0.9']) {
        expect(isPrivateAddress(InternetAddress(address)), isTrue, reason: address);
      }
      for (final address in ['93.184.216.34', '172.32.0.1', '2606:2800:220:1::1', '::ffff:93.184.216.34']) {
        expect(isPrivateAddress(InternetAddress(address)), isFalse, reason: address);
      }
    });
  });

  test('live and embedded YouTube videos are video links', () {
    const watch = 'https://www.youtube.com/watch?v=dQw4w9WgXcQ';
    for (final link in [
      'https://www.youtube.com/live/dQw4w9WgXcQ?feature=share',
      'https://youtube.com/embed/dQw4w9WgXcQ',
      'https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ?rel=0',
    ]) {
      expect(VideoLink.parse(link)?.url, watch, reason: link);
    }
    expect(VideoLink.parse('https://www.youtube.com/embed/videoseries'), isNull);
  });
}
