// Pantry matching: does what the user has cover what a recipe asks for?
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/services/pantry_matcher.dart';

void main() {
  IngredientCover cover(String ingredient, List<String> pantry,
          {List<String> basics = const ['water', 'salt', 'black pepper'], String? notes}) =>
      PantryMatcher(pantry: pantry, basics: basics).coverOf(ingredientKeyFor(ingredient, notes: notes));

  bool has(String ingredient, List<String> pantry) =>
      cover(ingredient, pantry, basics: const []) == IngredientCover.covered;

  group('normalising an ingredient line', () {
    test('drops amounts, units, prep words and notes', () {
      expect(ingredientKeyFor('2 large eggs, beaten').signature, 'egg');
      expect(ingredientKeyFor('1 cup finely chopped fresh parsley').signature, 'parsley');
      expect(ingredientKeyFor('3 cloves garlic, minced').signature, 'garlic');
      expect(ingredientKeyFor('1 (14 oz) can diced tomatoes, drained').signature, 'tomato');
      expect(ingredientKeyFor('2 tbsp extra-virgin olive oil').signature, 'olive oil');
      expect(ingredientKeyFor('500g boneless skinless chicken thighs').signature, 'chicken thigh');
    });

    test('makes plurals singular', () {
      expect(singularize('tomatoes'), 'tomato');
      expect(singularize('berries'), 'berry');
      expect(singularize('peaches'), 'peach');
      expect(singularize('olives'), 'olive');
      expect(singularize('leaves'), 'leaf');
      expect(singularize('molasses'), 'molasses');
      expect(singularize('asparagus'), 'asparagus');
      expect(singularize('glass'), 'glass');
      expect(ingredientKeyFor('Onions').signature, ingredientKeyFor('onion').signature);
      expect(ingredientKeyFor('2 potatoes').signature, 'potato');
    });

    test('folds accents and synonyms', () {
      expect(ingredientKeyFor('1 courgette').signature, 'zucchini');
      expect(ingredientKeyFor('Jalapeño').signature, 'jalapeno');
      expect(ingredientKeyFor('4 spring onions').signature, 'scallion');
    });

    test('splits "or" into alternatives and "and" into parts', () {
      final either = ingredientKeyFor('2 tbsp butter or margarine');
      expect(either.alternatives.length, 2);
      final both = ingredientKeyFor('Salt and pepper, to taste');
      expect(both.alternatives.single.map((p) => p.text), ['salt', 'pepper']);
      expect(ingredientKeyFor('1 cup half and half').alternatives.single.length, 1);
    });

    test('knows optional and garnish lines, but not "plus more for"', () {
      expect(ingredientKeyFor('Parsley, for garnish').optional, isTrue);
      expect(ingredientKeyFor('chili flakes (optional)').optional, isTrue);
      expect(ingredientKeyFor('Cilantro', notes: 'optional').optional, isTrue);
      expect(ingredientKeyFor('2 cups flour, plus more for dusting').optional, isFalse);
    });

    test('keeps a readable label for adding to the pantry', () {
      expect(ingredientKeyFor('2 large eggs, beaten').label, 'eggs');
      expect(ingredientKeyFor('1/2 cup grated parmesan cheese').label, 'parmesan cheese');
    });

    test('section titles and filler leave nothing to match', () {
      expect(ingredientKeyFor('to taste').isEmpty, isTrue);
      expect(ingredientKeyFor('1 cup').isEmpty, isTrue);
    });
  });

  group('pantry coverage', () {
    test('same food in any form', () {
      expect(has('3 large eggs', ['eggs']), isTrue);
      expect(has('1 egg', ['Eggs']), isTrue);
      expect(has('2 cups all-purpose flour', ['flour']), isTrue);
      expect(has('1 red onion, diced', ['onions']), isTrue);
      expect(has('kosher salt', ['salt']), isTrue);
      expect(has('freshly ground black pepper', ['pepper']), isTrue);
      expect(has('2 tbsp oil', ['olive oil']), isTrue);
      expect(has('unsalted butter, softened', ['butter']), isTrue);
    });

    test('a part of a food the pantry has', () {
      expect(has('2 chicken breasts', ['chicken']), isTrue);
      expect(has('juice of 1 lemon', ['lemons']), isTrue);
      expect(has('1 tbsp lemon juice', ['lemon']), isTrue);
      expect(has('2 egg yolks', ['eggs']), isTrue);
      expect(has('1/2 cup grated parmesan cheese', ['parmesan']), isTrue);
      expect(has('parmesan', ['parmesan cheese']), isTrue);
    });

    test('a word that makes a different food is not covered', () {
      expect(has('1 red bell pepper', ['pepper']), isFalse);
      expect(has('2 jalapeno peppers', ['black pepper']), isFalse);
      expect(has('1/2 cup peanut butter', ['butter']), isFalse);
      expect(has('1 cup sour cream', ['cream']), isFalse);
      expect(has('8 oz cream cheese', ['cream']), isFalse);
      expect(has('1 can coconut milk', ['milk']), isFalse);
      expect(has('1/2 cup brown sugar', ['sugar']), isFalse);
      expect(has('1 tsp garlic powder', ['garlic']), isFalse);
      expect(has('2 tbsp soy sauce', ['sauce']), isFalse);
      expect(has('1 tsp sesame oil', ['oil']), isFalse);
      expect(has('2 cups chicken broth', ['chicken']), isFalse);
      expect(has('egg noodles', ['eggs']), isFalse);
      expect(has('red pepper flakes', ['pepper']), isFalse);
    });

    test('a pantry item that names the kind covers its varieties', () {
      expect(has('1 red bell pepper', ['bell peppers']), isTrue);
      expect(has('1 capsicum', ['bell pepper']), isTrue);
      expect(has('2 tbsp milk', ['coconut milk']), isFalse);
    });

    test('either alternative will do; every part is needed', () {
      expect(has('2 tbsp butter or margarine', ['margarine']), isTrue);
      expect(has('flour and sugar', ['flour']), isFalse);
      expect(has('flour and sugar', ['flour', 'sugar']), isTrue);
    });
  });

  group('always-have basics', () {
    test('water, salt and pepper are not counted', () {
      expect(cover('1 cup warm water', const []), IngredientCover.basic);
      expect(cover('Salt and freshly ground black pepper', const []), IngredientCover.basic);
      expect(cover('1 tsp sea salt', const []), IngredientCover.basic);
      expect(cover('pepper to taste', const []), IngredientCover.basic);
    });

    test('but foods named after them are', () {
      expect(cover('1 cup coconut water', const []), IngredientCover.missing);
      expect(cover('1 tsp garlic salt', const []), IngredientCover.missing);
      expect(cover('1 green bell pepper', const []), IngredientCover.missing);
    });

    test('the user chooses the basics', () {
      expect(cover('2 tbsp olive oil', const [], basics: ['olive oil']), IngredientCover.basic);
      expect(cover('salt', const [], basics: const []), IngredientCover.missing);
    });

    test('optional lines are ignored, needed ones are not', () {
      expect(cover('Parsley, to garnish', const []), IngredientCover.ignored);
      expect(cover('2 cups flour, plus more for dusting', const []), IngredientCover.missing);
    });
  });

  group("the basics in the app's other languages", () {
    test('water, salt and pepper count as basics in all twelve', () {
      for (final line in [
        '1 TL Salz', 'Salz und Pfeffer', 'eine Prise Salz', 'schwarzer Pfeffer aus der Mühle', '200 ml Wasser',
        'sal al gusto', 'sal y pimienta', 'pimienta negra molida', 'agua',
        'sel et poivre', '1 c. à café de sel', 'poivre noir', "500 ml d'eau",
        'sale e pepe q.b.', 'pepe nero', 'acqua',
        'zout en peper', 'zwarte peper', 'water',
        'sal e pimenta a gosto', 'pimenta-do-reino', 'água',
        'szczypta soli', 'sól i pieprz do smaku', 'pieprz czarny mielony', 'woda',
        'щепотка соли', 'Соль и перец по вкусу', 'перец черный молотый', 'вода',
        '塩 少々', '塩こしょう 少々', '黒こしょう', '水 200ml', '小さじ1 塩',
        '盐 适量', '黑胡椒粉', '清水',
        '소금 약간', '후추 약간', '물 2컵',
      ]) {
        expect(cover(line, const []), IngredientCover.basic, reason: line);
      }
    });

    test('foods named after them are still foods', () {
      expect(cover('beurre salé', const []), IngredientCover.missing);
      expect(cover('agua de coco', const []), IngredientCover.missing);
      expect(cover('1 rote Paprika', const []), IngredientCover.missing);
    });

    test('a pantry item in another language covers the English line', () {
      expect(has('1 tsp salt', ['Salz']), isTrue);
      expect(has('2 cups water', ['agua']), isTrue);
    });
  });

  group('Chinese, Japanese and Korean names', () {
    test('a one-character name only covers itself', () {
      expect(has('酱油 2汤匙', ['油']), isFalse, reason: 'soy sauce is not oil');
      expect(has('黄油 50克', ['油']), isFalse, reason: 'butter is not oil');
      expect(has('油 1汤匙', ['油']), isTrue);
      expect(has('油', ['酱油']), isFalse, reason: 'soy sauce does not cover oil');
    });

    test('longer names cover the lines they are part of', () {
      expect(has('老抽酱油 1汤匙', ['酱油']), isTrue);
      expect(has('酱油', ['生抽酱油']), isTrue);
      expect(has('鸡蛋 2个', ['鸡蛋']), isTrue);
      expect(has('醤油 大さじ2', ['醤油']), isTrue);
      expect(has('간장 2큰술', ['간장']), isTrue);
    });
  });

  group('the pantry having a part of a food', () {
    test('a part taken out of it does not give the food', () {
      expect(has('1 lemon', ['lemon juice']), isFalse);
      expect(has('3 eggs', ['egg whites']), isFalse);
      expect(has('1 orange', ['orange zest']), isFalse);
    });

    test('a cut of it still does', () {
      expect(has('1 lb chicken', ['chicken thighs']), isTrue);
      expect(has('broccoli', ['broccoli florets']), isTrue);
      expect(has('2 egg whites', ['eggs']), isTrue, reason: 'the other way round is fine');
    });
  });

  test('says which pantry item covers a line', () {
    final matcher = PantryMatcher(pantry: ['Lemons', 'chicken thighs', 'flour'], basics: ['salt']);
    expect(matcher.pantryItemsFor(ingredientKeyFor('2 tbsp lemon juice')), ['Lemons']);
    expect(matcher.pantryItemsFor(ingredientKeyFor('flour and salt')), ['flour'], reason: 'basics are left out');
    expect(matcher.pantryItemsFor(ingredientKeyFor('1 cup sugar')), isEmpty);
  });

  test('pantry items already covered are recognised for quick add', () {
    final matcher = PantryMatcher(pantry: ['eggs', 'olive oil'], basics: ['salt']);
    expect(matcher.hasItem('Egg'), isTrue);
    expect(matcher.hasItem('kosher salt'), isTrue);
    expect(matcher.hasItem('flour'), isFalse);
  });

  group('garnish and optional sections', () {
    test('section titles for a garnish, a decoration, extras or serving, in every language', () {
      for (final title in [
        // English.
        'Garnish', 'For the garnish', 'Garnishes', 'To garnish', 'Decoration', 'To decorate', 'Optional',
        'Optional extras', 'To serve', 'For serving', 'Serving suggestions', 'Serve with', 'For dusting',
        // German, Spanish, French, Italian, Portuguese, Dutch.
        'Zum Garnieren', 'Für die Garnitur', 'Dekoration', 'Zum Servieren', 'Nach Belieben', 'Zum Anrichten',
        'Para decorar', 'Decoración', 'Para servir', 'Opcional',
        'Pour la décoration', 'Décoration', 'Facultatif', 'Pour servir',
        'Per guarnire', 'Guarnizione', 'Facoltativo', 'Per servire',
        'Para enfeitar', 'Decoração', 'Opcionais',
        'Ter garnering', 'Garnering', 'Optioneel', 'Om te serveren',
        // Polish, Russian.
        'Do dekoracji', 'Przybranie', 'Do podania', 'Opcjonalnie',
        'Для украшения', 'Украшение', 'Для подачи', 'По желанию',
        // Japanese, Korean, Chinese.
        '飾り', '飾り用', 'お好みで', '장식', '고명', '선택 재료', '装饰', '點綴', '可选',
      ]) {
        expect(isOptionalSectionTitle(title), isTrue, reason: title);
      }
    });

    test('titles for a part of the dish are not, nor look-alikes that mean a filling or a side', () {
      for (final title in [
        'Red layer', 'White layer', 'For the sauce', 'Topping', 'For the topping', 'Filling', 'Dressing',
        'Serves 4', 'Für die Füllung', 'Teig', 'Beilage', 'Contorno', 'Начинка', 'Тесто',
        // French "garniture" is a filling.
        'Garniture', 'Pour la garniture',
        // Spanish "guarnición" and Portuguese "guarnição" are side dishes.
        'Guarnición', 'Para la guarnición', 'Guarnição', 'Acompanhamento',
        // A side, a topping, a decorative cut of a food the dish needs.
        '付け合わせ', 'トッピング', '飾り切り', '곁들임', '配菜', '',
      ]) {
        expect(isOptionalSectionTitle(title), isFalse, reason: title);
      }
    });

    test('a line can say it is a garnish itself', () {
      for (final line in [
        'Garnish: lime wheel', 'Garnishes: mint sprigs', 'lime wheels, for garnish', 'mint to garnish',
        'Petersilie zum Garnieren', 'hojas de menta para decorar', 'feuilles de menthe pour décorer',
        'basilico per guarnire', 'мята для украшения', '飾り用ミント', '香菜（装饰）',
      ]) {
        expect(ingredientKeyFor(line).optional, isTrue, reason: line);
      }
      for (final line in [
        'garniture de champignons', 'arroz de guarnición', '人参（飾り切り）', 'pineapple leaf and maraschino cherry',
      ]) {
        expect(ingredientKeyFor(line).optional, isFalse, reason: line);
      }
    });

    test('a line partly on hand needs only the rest', () {
      final matcher = PantryMatcher(pantry: ['pineapple', 'pineapple juice']);
      final key = ingredientKeyFor('pineapple leaf and maraschino cherry');
      expect(matcher.coverOf(key), IngredientCover.missing);
      expect(key.label, 'pineapple', reason: 'the first food, which is on hand');
      expect([for (final p in matcher.missingFoodsFor(key)) key.labelOf(p)], ['maraschino cherry']);

      final plural = ingredientKeyFor('2 pineapple leaves and 3 maraschino cherries');
      expect([for (final p in matcher.missingFoodsFor(plural)) plural.labelOf(p)], ['maraschino cherries'],
          reason: 'as the line writes it');

      // Adding what it names covers the line.
      expect(PantryMatcher(pantry: ['pineapple', 'maraschino cherry']).coverOf(key), IngredientCover.covered);
      expect(PantryMatcher(pantry: ['pineapple', 'maraschino cherries']).coverOf(key), IngredientCover.covered);
      expect(PantryMatcher(pantry: ['pineapple', 'maraschino cherry']).missingFoodsFor(key), isEmpty);
    });

    test('of several alternatives, the one closest to on hand', () {
      final either = ingredientKeyFor('butter and sugar or margarine');
      expect(PantryMatcher(pantry: const []).missingFoodsFor(either).map((p) => p.text), ['margarine'],
          reason: 'one thing to get beats two');
      expect(PantryMatcher(pantry: ['butter']).missingFoodsFor(either).map((p) => p.text), ['sugar'],
          reason: 'a tie goes to the first');
      expect(PantryMatcher(pantry: ['margarine']).missingFoodsFor(either), isEmpty);
      expect(PantryMatcher(pantry: const []).missingFoodsFor(ingredientKeyFor('to taste')), isEmpty);
    });
  });

  group('gluten free, dairy free and vegan are foods of their own', () {
    const freeFlour = [
      'gluten-free flour', 'gluten free flour', 'glutenfreies Mehl', 'harina sin gluten', 'farinha sem glúten',
      'farine sans gluten', 'farina senza glutine', 'glutenvrije bloem', 'mąka bezglutenowa', 'мука без глютена',
      'безглютеновая мука', 'グルテンフリー小麦粉', '글루텐프리 밀가루', '无麸质面粉',
    ];
    const plainFlour = [
      'flour', 'flour', 'Mehl', 'harina', 'farinha', 'farine', 'farina', 'bloem', 'mąka', 'мука', 'мука',
      '小麦粉', '밀가루', '面粉',
    ];
    for (var i = 0; i < freeFlour.length; i++) {
      test(freeFlour[i], () {
        expect(has(freeFlour[i], [freeFlour[i]]), isTrue);
        expect(has(freeFlour[i], [plainFlour[i]]), isFalse, reason: 'plain flour is not gluten free');
        expect(has(plainFlour[i], [freeFlour[i]]), isFalse);
      });
    }

    test('said in brackets, after the comma or in the notes', () {
      expect(has('flour (gluten free)', ['flour']), isFalse);
      expect(has('2 cups flour, certified gluten-free', ['gluten free flour']), isTrue);
      expect(cover('flour', ['flour'], notes: 'gluten free'), IngredientCover.missing);
      // Only a suggestion.
      expect(has('flour (or gluten free flour)', ['flour']), isTrue);
    });

    test('dairy free, lactose free and vegan', () {
      expect(has('vegan butter', ['butter']), isFalse);
      expect(has('butter', ['vegan butter']), isFalse);
      expect(has('dairy-free butter', ['vegan butter']), isTrue);
      expect(has('vegan butter', ['dairy free butter']), isFalse);
      expect(has('lactose free milk', ['milk']), isFalse);
      expect(has('gluten and dairy free flour', ['gluten free flour']), isFalse);
      expect(has('gluten and dairy free flour', ['dairy-free gluten-free flour']), isTrue);
    });

    test('fat free and plain vegetable oil stay what they were', () {
      expect(has('fat free milk', ['milk']), isTrue);
      expect(has('sugar free ketchup', ['ketchup']), isTrue);
      expect(ingredientKeyFor('aceite vegetal').alternatives.single.single.diet, isEmpty);
    });

    test('the label keeps the words', () {
      expect(ingredientKeyFor('2 cups gluten-free flour').label, 'gluten-free flour');
    });
  });
}
