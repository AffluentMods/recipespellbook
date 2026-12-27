import 'dart:io';
import 'dart:convert';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' hide Step;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/data/localized_units.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/services/auth_service.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:recipespellbook/services/community_service.dart';
import 'package:recipespellbook/services/google_web_translator.dart';
import 'package:recipespellbook/services/recipe_translation_service.dart';
import 'package:recipespellbook/services/translation_original.dart';
import 'package:recipespellbook/ui/screens/community/community_recipe_full_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Recipe _sampleRecipe() => Recipe(
      id: 'r_en',
      cookbookId: 'starter',
      title: 'Classic Garlic Butter Chicken',
      description: 'Seared chicken thighs simmered in a rich garlic butter sauce until tender.',
      servings: '4',
      prepTimeMinutes: 10,
      cookTimeMinutes: 25,
      sourceUrl: null,
      imagePath: null,
      imageServerPath: null,
      courseId: 'dinner',
      categoryId: 'poultry',
      rating: 5,
      notes: 'Serve over warm rice and garnish with fresh parsley.',
      nutritionJson: null,
      isFavorite: false,
      isPinned: false,
      lastViewedAt: null,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
      deletedAt: null,
    );

List<Ingredient> _sampleIngredients() => const [
      Ingredient(
        id: 'i_hdr',
        recipeId: 'r_en',
        sortOrder: 0,
        amount: null,
        unit: null,
        name: 'For the Sauce',
        notes: '__header__',
      ),
      Ingredient(
        id: 'i_1',
        recipeId: 'r_en',
        sortOrder: 1,
        amount: '2',
        unit: 'tbsp',
        name: 'unsalted butter',
        notes: 'divided',
      ),
      Ingredient(
        id: 'i_2',
        recipeId: 'r_en',
        sortOrder: 2,
        amount: '4',
        unit: 'cloves',
        name: 'garlic',
        notes: 'minced',
      ),
    ];

List<Step> _sampleSteps() => const [
      Step(
        id: 's_hdr',
        recipeId: 'r_en',
        sortOrder: 0,
        instruction: 'Cooking',
        durationMinutes: null,
        imagePath: null,
        imageServerPath: null,
        notes: '__header__',
      ),
      Step(
        id: 's_1',
        recipeId: 'r_en',
        sortOrder: 1,
        instruction: 'Melt the butter in a large pan over medium heat and cook the garlic until fragrant.',
        durationMinutes: 5,
        imagePath: null,
        imageServerPath: null,
        notes: null,
      ),
    ];

/// What a request asks to be translated: in its form, or in its address.
String _sentText(http.Request req) =>
    (req.method == 'POST' ? req.bodyFields['q'] : req.url.queryParameters['q']) ?? '';

/// Mock Google Translate web endpoint: prefixes every segment with `<tl>: `.
MockClient _mockGoogleClient(void Function(Uri uri)? onRequest, {void Function(String text)? onText}) =>
    MockClient((req) async {
      onRequest?.call(req.url);
      onText?.call(_sentText(req));
      final tl = req.url.queryParameters['tl'] ?? 'es';
      final q = _sentText(req);
      final translated = q
          .split('\n[[[RSB_SEP]]]\n')
          .map((part) => '$tl: $part')
          .join('\n[[[RSB_SEP]]]\n');
      return http.Response(
        jsonEncode([
          [
            [translated, q, null, null, 1]
          ],
        ]),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    RecipeTranslationService.instance.resetForTesting();
    AuthService.instance.debugSetSession(null, null);
  });

  tearDown(() {
    RecipeTranslationService.instance.resetForTesting();
    AuthService.instance.debugSetSession(null, null);
  });

  group('detectTextLanguage', () {
    test('detects English, Spanish, French, German, Japanese, Korean, Chinese, Russian', () {
      expect(
        RecipeTranslationService.detectTextLanguage(
          'Classic Garlic Butter Chicken. Melt the butter in a large pan over medium heat and stir until tender.',
        ),
        'en',
      );
      expect(
        RecipeTranslationService.detectTextLanguage(
          'Pollo al Ajillo. Calienta el aceite en una sartén, agrega el ajo y la cebolla y cocina hasta dorar.',
        ),
        'es',
      );
      expect(
        RecipeTranslationService.detectTextLanguage(
          'Poulet à la crème. Faire fondre le beurre dans une poêle avec les oignons et mélanger jusqu\'à cuisson.',
        ),
        'fr',
      );
      expect(
        RecipeTranslationService.detectTextLanguage(
          'Kartoffelsuppe mit Zwiebel und Knoblauch. Alles in den Topf geben und 20 Minuten bei mittlerer Hitze kochen.',
        ),
        'de',
      );
      expect(
        RecipeTranslationService.detectTextLanguage(
          '親子丼の作り方。鶏肉と玉ねぎをだし汁で煮て、溶き卵を加えて蓋をします。',
        ),
        'ja',
      );
      expect(
        RecipeTranslationService.detectTextLanguage(
          '김치찌개 만들기. 냄비에 돼지고기와 김치를 넣고 중불에서 끓입니다.',
        ),
        'ko',
      );
      expect(
        RecipeTranslationService.detectTextLanguage(
          '宫保鸡丁做法：将鸡胸肉切丁，热锅倒油爆香干辣椒和花生米，翻炒均匀出锅。',
        ),
        'zh',
      );
      expect(
        RecipeTranslationService.detectTextLanguage(
          'Борщ классический. Нарежьте свёклу и лук, обжарьте на сковороде и варите в кастрюле до готовности.',
        ),
        'ru',
      );
    });

    test('returns null for very short or ambiguous text', () {
      expect(RecipeTranslationService.detectTextLanguage('Tacos'), isNull);
      expect(RecipeTranslationService.detectTextLanguage('12345'), isNull);
    });
  });

  group('RecipeTranslationService', () {
    test('translates recipe, preserves amounts and __header__ sentinels, and caches', () async {
      var hits = 0;
      RecipeTranslationService.instance.debugHttpClient = _mockGoogleClient((_) => hits++);

      final recipe = _sampleRecipe();
      final ings = _sampleIngredients();
      final steps = _sampleSteps();

      final first = await RecipeTranslationService.instance.translateRecipe(
        recipe: recipe,
        ingredients: ings,
        steps: steps,
        targetLang: 'es',
        sourceLang: 'en',
      );

      expect(hits, 1);
      expect(first.title, 'es: Classic Garlic Butter Chicken');
      expect(first.description, startsWith('es: Seared chicken'));
      // Notes are translated by default.
      expect(first.notes, 'es: ${recipe.notes}');
      // Header sentinel is untouched, header text is translated.
      expect(first.ingredients[0].notes, '__header__');
      expect(first.ingredients[0].name, 'es: For the Sauce');
      // Amounts and units the app knows are preserved; name and notes are translated.
      expect(first.ingredients[1].amount, '2');
      expect(first.ingredients[1].unit, 'tbsp');
      expect(first.ingredients[1].name, 'es: unsalted butter');
      expect(first.ingredients[1].notes, 'es: divided');
      // Step header sentinel & durationMinutes preserved.
      expect(first.steps[0].notes, '__header__');
      expect(first.steps[0].instruction, 'es: Cooking');
      expect(first.steps[1].durationMinutes, 5);
      expect(first.steps[1].instruction, startsWith('es: Melt the butter'));

      // Second call hits cache -> 0 new network calls.
      final second = await RecipeTranslationService.instance.translateRecipe(
        recipe: recipe,
        ingredients: ings,
        steps: steps,
        targetLang: 'es',
        sourceLang: 'en',
      );
      expect(hits, 1);
      expect(second.title, first.title);
    });

    test('signed in too, the text goes nowhere but to Google, and not in the address', () async {
      AuthService.instance.debugSetSession(const AuthUser(id: 'u1', email: 'cook@example.com'), 'jwt-token');
      final asked = <Uri>[];
      final client = _mockGoogleClient(asked.add);
      RecipeTranslationService.instance.debugHttpClient = client;
      await http.runWithClient(
        () => RecipeTranslationService.instance.translateRecipe(
          recipe: _sampleRecipe(),
          ingredients: _sampleIngredients(),
          steps: _sampleSteps(),
          targetLang: 'fr',
        ),
        () => client,
      );
      expect(asked.single.host, 'translate.googleapis.com');
      expect(asked.single.queryParameters, isNot(contains('q')));
    });

    test('notes are translated by default, and can still be excluded when asked', () async {
      final sent = <String>[];
      RecipeTranslationService.instance.debugHttpClient = _mockGoogleClient(null, onText: sent.add);
      Future<TranslatedRecipe> translate({bool? notes}) => RecipeTranslationService.instance.translateRecipe(
          recipe: _sampleRecipe(),
          ingredients: const [],
          steps: const [],
          targetLang: 'es',
          includeNotes: notes ?? true);

      // Default includes notes.
      final defaultResult = await RecipeTranslationService.instance.translateRecipe(
        recipe: _sampleRecipe(),
        ingredients: const [],
        steps: const [],
        targetLang: 'es',
      );
      expect(defaultResult.notes, startsWith('es: Serve over warm rice'));
      expect(defaultResult.notesIncluded, isTrue);
      expect(sent.single, contains('warm rice'));

      // Explicitly excluding notes skips them and caches separately.
      expect((await translate(notes: false)).notes, _sampleRecipe().notes);
      expect(sent, hasLength(2));
      expect(sent.last, isNot(contains('warm rice')));
      expect((await translate(notes: false)).notesIncluded, isFalse);
      expect(sent, hasLength(2));
    });

    test('requests are split by how long the text is on its way, and long texts too', () async {
      final sent = <String>[];
      final translator = GoogleWebTranslator(
        MockClient((req) async {
          final q = _sentText(req);
          sent.add(q);
          return http.Response(jsonEncode([[[q.toUpperCase(), q]]]), 200,
              headers: {'content-type': 'application/json; charset=utf-8'});
        }),
        targetLang: 'en',
      );
      const sentence = 'Нарежьте лук и обжарьте на сковороде до золотистого цвета.';
      final long = List.filled(60, sentence).join(' ');
      final paragraphs = '$long\n\n$long';
      final answers = await translator.translate(['борщ', long, paragraphs, 'соль']);

      expect(answers, ['БОРЩ', long.toUpperCase(), paragraphs.toUpperCase(), 'СОЛЬ']);
      expect(sent.length, greaterThan(3));
      for (final text in sent) {
        expect(GoogleWebTranslator.encodedLength(text), lessThan(7000));
      }
      // Without a space or a full stop anywhere there is still a way to cut.
      expect(GoogleWebTranslator.split('汤' * 3000).map((p) => p.$1).join(), '汤' * 3000);
      expect(GoogleWebTranslator.split('汤' * 3000).length, 5);
    });

    test('an endpoint that takes no form is asked with a link', () async {
      final methods = <String>[];
      final translator = GoogleWebTranslator(
        MockClient((req) async {
          methods.add(req.method);
          if (req.method == 'POST') return http.Response('', 405);
          return http.Response(jsonEncode([[['hola', 'hello']]]), 200);
        }),
        targetLang: 'es',
      );
      expect(await translator.translate(['hello']), ['hola']);
      expect(await translator.translate(['hello']), ['hola']);
      expect(methods, ['POST', 'GET', 'GET']);
    });

    test('units the app knows are the ones it can show', () {
      final l10n = lookupAppLocalizations(const Locale('ru'));
      for (final unit in ['Tbsp', 'cups', 'fl oz', 'g', 'cloves']) {
        expect(LocalizedUnits.isKnown(unit), isTrue, reason: unit);
        expect(LocalizedUnits(l10n).localizeUnit(unit), isNot(unit), reason: unit);
      }
      expect(LocalizedUnits.isKnown('handful'), isFalse);
    });

    test('saveTranslationToDatabase updates recipe, ingredients, and steps cleanly', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final recipe = _sampleRecipe();
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: recipe.id,
            cookbookId: recipe.cookbookId,
            title: recipe.title,
            description: Value(recipe.description),
            notes: Value(recipe.notes),
            servings: Value(recipe.servings),
          ));
      for (final ing in _sampleIngredients()) {
        await db.into(db.ingredients).insert(IngredientsCompanion.insert(
              id: ing.id,
              recipeId: ing.recipeId,
              sortOrder: ing.sortOrder,
              amount: Value(ing.amount),
              unit: Value(ing.unit),
              name: ing.name,
              notes: Value(ing.notes),
            ));
      }
      for (final stp in _sampleSteps()) {
        await db.into(db.steps).insert(StepsCompanion.insert(
              id: stp.id,
              recipeId: stp.recipeId,
              sortOrder: stp.sortOrder,
              instruction: stp.instruction,
              durationMinutes: Value(stp.durationMinutes),
              notes: Value(stp.notes),
            ));
      }

      RecipeTranslationService.instance.debugHttpClient = _mockGoogleClient(null);
      final translated = await RecipeTranslationService.instance.translateRecipe(
        recipe: recipe,
        ingredients: _sampleIngredients(),
        steps: _sampleSteps(),
        targetLang: 'es',
      );

      await RecipeTranslationService.instance.saveTranslationToDatabase(db, recipe, translated);

      final savedRecipe = await db.recipeDao.getRecipeById(recipe.id);
      final savedIngs = await db.recipeDao.getIngredientsForRecipe(recipe.id);
      final savedSteps = await db.recipeDao.getStepsForRecipe(recipe.id);

      expect(savedRecipe!.title, 'es: Classic Garlic Butter Chicken');
      expect(savedIngs[0].notes, '__header__');
      expect(savedIngs[0].name, 'es: For the Sauce');
      expect(savedIngs[1].amount, '2');
      expect(savedIngs[1].name, 'es: unsalted butter');
      expect(savedSteps[0].notes, '__header__');
      expect(savedSteps[1].durationMinutes, 5);
      expect(savedSteps[1].instruction, startsWith('es: Melt the butter'));

      // The way back: the text returns, an amount changed since stays.
      expect(TranslationOriginal.isKept(savedRecipe), isTrue);
      await (db.update(db.ingredients)..where((i) => i.id.equals('i_1')))
          .write(const IngredientsCompanion(amount: Value('3')));
      expect(await TranslationOriginal.restore(db, recipe.id), isTrue);
      final back = (await db.recipeDao.getRecipeById(recipe.id))!;
      expect(back.title, recipe.title);
      expect(back.description, recipe.description);
      expect(back.notes, recipe.notes);
      expect(TranslationOriginal.isKept(back), isFalse);
      final backIngs = await db.recipeDao.getIngredientsForRecipe(recipe.id);
      expect([for (final i in backIngs) (i.amount, i.unit, i.name, i.notes)], [
        (null, null, 'For the Sauce', '__header__'),
        ('3', 'tbsp', 'unsalted butter', 'divided'),
        ('4', 'cloves', 'garlic', 'minced'),
      ]);
      final backSteps = await db.recipeDao.getStepsForRecipe(recipe.id);
      expect(backSteps[1].instruction, _sampleSteps()[1].instruction);
      expect(await TranslationOriginal.restore(db, recipe.id), isFalse);
    });

    test('the first text is kept through a second translation and rows saved anew', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final recipe = _sampleRecipe();
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: recipe.id,
            cookbookId: recipe.cookbookId,
            title: recipe.title,
            extrasJson: const Value('{"videoUrl":"https://youtu.be/dQw4w9WgXcQ","later":1}'),
          ));
      Future<void> rows(List<Ingredient> list) async {
        await db.recipeDao.deleteIngredientsForRecipe(recipe.id);
        for (final (i, row) in list.indexed) {
          await db.recipeDao.insertIngredient(IngredientsCompanion.insert(
              id: '${row.id}_new', recipeId: recipe.id, sortOrder: i, name: row.name, amount: Value(row.amount)));
        }
      }

      Future<void> translateInto(String lang) async {
        final now = (await db.recipeDao.getRecipeById(recipe.id))!;
        final translated = await RecipeTranslationService.instance.translateRecipe(
          recipe: now,
          ingredients: await db.recipeDao.getIngredientsForRecipe(recipe.id),
          steps: const [],
          targetLang: lang,
        );
        expect(await RecipeTranslationService.instance.saveTranslationToDatabase(db, now, translated), isTrue);
      }

      RecipeTranslationService.instance.debugHttpClient = _mockGoogleClient(null);
      await rows(_sampleIngredients());
      await translateInto('es');
      await translateInto('de');
      // The editor writes all rows with new ids.
      await rows(await db.recipeDao.getIngredientsForRecipe(recipe.id));
      expect(await TranslationOriginal.restore(db, recipe.id), isTrue);
      final names = [for (final i in await db.recipeDao.getIngredientsForRecipe(recipe.id)) i.name];
      expect(names, ['For the Sauce', 'unsalted butter', 'garlic']);
      final back = (await db.recipeDao.getRecipeById(recipe.id))!;
      expect(back.title, recipe.title);
      expect(jsonDecode(back.extrasJson!), {'videoUrl': 'https://youtu.be/dQw4w9WgXcQ', 'later': 1});

      // A row removed since: they come back as they were.
      await translateInto('es');
      await rows((await db.recipeDao.getIngredientsForRecipe(recipe.id)).take(1).toList());
      expect(await TranslationOriginal.restore(db, recipe.id), isTrue);
      expect([for (final i in await db.recipeDao.getIngredientsForRecipe(recipe.id)) (i.amount, i.name)],
          [(null, 'For the Sauce'), ('2', 'unsalted butter'), ('4', 'garlic')]);
    });

    test('saveTranslationToDatabase marks recipe dirty in editable shared cookbooks', () async {
      CollabService.instance.resetForTesting();
      addTearDown(CollabService.instance.resetForTesting);
      await CollabService.instance.markCollabCookbook('shared_cb', 'edit');

      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final recipe = _sampleRecipe().copyWith(id: 'r_shared', cookbookId: 'shared_cb');
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: recipe.id,
            cookbookId: recipe.cookbookId,
            title: recipe.title,
            description: Value(recipe.description),
            notes: Value(recipe.notes),
          ));

      RecipeTranslationService.instance.debugHttpClient = _mockGoogleClient(null);
      final translated = await RecipeTranslationService.instance.translateRecipe(
        recipe: recipe,
        ingredients: const [],
        steps: const [],
        targetLang: 'es',
      );
      await RecipeTranslationService.instance.saveTranslationToDatabase(db, recipe, translated);

      expect(CollabService.instance.dirtyCookbookRecipeIds, contains('r_shared'));
    });

    test('translateCommunityRecipe translates, caches, and preserves amounts and headers', () async {
      var hits = 0;
      RecipeTranslationService.instance.debugHttpClient = _mockGoogleClient((_) => hits++);

      const commRecipe = CommunityRecipe(
        id: 'cr_1',
        title: 'Classic Garlic Butter Chicken',
        description: 'Seared chicken thighs simmered in a rich garlic butter sauce until tender.',
        notes: 'Serve over warm rice.',
        ingredients: [
          CommunityIngredient(sortOrder: 0, name: 'Sauce', notes: '__header__'),
          CommunityIngredient(sortOrder: 1, amount: '2', unit: 'tbsp', name: 'butter', notes: 'unsalted'),
        ],
        steps: [
          CommunityStep(sortOrder: 0, instruction: 'Prep', notes: '__header__'),
          CommunityStep(sortOrder: 1, instruction: 'Melt the butter in a large pan.', durationMinutes: 5),
        ],
        tags: ['dinner'],
      );

      final translated = await RecipeTranslationService.instance.translateCommunityRecipe(
        recipe: commRecipe,
        publicationId: 'pub_1',
        targetLang: 'es',
      );

      expect(hits, 1);
      expect(translated.title, 'es: Classic Garlic Butter Chicken');
      expect(translated.ingredients[0].notes, '__header__');
      expect(translated.ingredients[0].name, 'es: Sauce');
      expect(translated.ingredients[1].amount, '2');
      expect(translated.ingredients[1].name, 'es: butter');
      expect(translated.steps[0].notes, '__header__');
      expect(translated.steps[1].durationMinutes, 5);

      // Cached on second call
      await RecipeTranslationService.instance.translateCommunityRecipe(
        recipe: commRecipe,
        publicationId: 'pub_1',
        targetLang: 'es',
      );
      expect(hits, 1);

      // clearCache() clears memory cache
      RecipeTranslationService.instance.clearCache();
      await RecipeTranslationService.instance.translateCommunityRecipe(
        recipe: commRecipe,
        publicationId: 'pub_1',
        targetLang: 'es',
      );
      expect(hits, 2);

      // Updated community publication content invalidates cache
      const updatedComm = CommunityRecipe(
        id: 'cr_1',
        title: 'Classic Garlic Butter Chicken (Updated)',
        description: 'Seared chicken thighs simmered in a rich garlic butter sauce until tender.',
        ingredients: [
          CommunityIngredient(sortOrder: 1, amount: '3', unit: 'tbsp', name: 'butter'),
        ],
        steps: [
          CommunityStep(sortOrder: 1, instruction: 'Melt the butter in a large pan.', durationMinutes: 5),
        ],
        tags: ['dinner'],
      );
      final updatedTranslated = await RecipeTranslationService.instance.translateCommunityRecipe(
        recipe: updatedComm,
        publicationId: 'pub_1',
        targetLang: 'es',
      );
      expect(hits, 3);
      expect(updatedTranslated.title, 'es: Classic Garlic Butter Chicken (Updated)');
    });

    test('cached translation rehydrates updated ingredient amounts and step durations', () async {
      var hits = 0;
      RecipeTranslationService.instance.debugHttpClient = _mockGoogleClient((_) => hits++);

      final recipe = _sampleRecipe();
      final ings = _sampleIngredients();
      final steps = _sampleSteps();

      await RecipeTranslationService.instance.translateRecipe(
        recipe: recipe,
        ingredients: ings,
        steps: steps,
        targetLang: 'es',
      );
      expect(hits, 1);

      // Amount changes from 2 -> 6 and duration from 5 -> 12 without text changing.
      final updatedIngs = [
        ings[0],
        ings[1].copyWith(amount: const Value('6')),
        ings[2],
      ];
      final updatedSteps = [
        steps[0],
        steps[1].copyWith(durationMinutes: const Value(12)),
      ];

      final cached = await RecipeTranslationService.instance.translateRecipe(
        recipe: recipe,
        ingredients: updatedIngs,
        steps: updatedSteps,
        targetLang: 'es',
      );
      expect(hits, 1);
      expect(cached.ingredients[1].amount, '6');
      expect(cached.ingredients[1].name, 'es: unsalted butter');
      expect(cached.steps[1].durationMinutes, 12);
    });

    test('saveTranslationToDatabase aborts if recipe changed since translation', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final recipe = _sampleRecipe();
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: recipe.id,
            cookbookId: recipe.cookbookId,
            title: recipe.title,
            description: Value(recipe.description),
            notes: Value(recipe.notes),
          ));

      RecipeTranslationService.instance.debugHttpClient = _mockGoogleClient(null);
      final translated = await RecipeTranslationService.instance.translateRecipe(
        recipe: recipe,
        ingredients: const [],
        steps: const [],
        targetLang: 'es',
      );

      // Simulate concurrent edit before user confirms Save translation.
      await (db.update(db.recipes)..where((r) => r.id.equals(recipe.id)))
          .write(const RecipesCompanion(title: Value('Newer Edited Title')));

      final ok = await RecipeTranslationService.instance
          .saveTranslationToDatabase(db, recipe, translated);
      expect(ok, isFalse);

      final current = await db.recipeDao.getRecipeById(recipe.id);
      expect(current!.title, 'Newer Edited Title');
    });

    test('clearCache prevents in-flight translation from repopulating cache', () async {
      var hits = 0;
      RecipeTranslationService.instance.debugHttpClient = MockClient((req) async {
        hits++;
        // Simulate wipe/sign-out happening while the request is in flight.
        if (hits == 1) RecipeTranslationService.instance.clearCache();
        final q = _sentText(req);
        final translated = q
            .split('\n[[[RSB_SEP]]]\n')
            .map((part) => 'es: $part')
            .join('\n[[[RSB_SEP]]]\n');
        return http.Response(
          jsonEncode([
            [
              [translated, q]
            ]
          ]),
          200,
        );
      });

      final recipe = _sampleRecipe();
      await RecipeTranslationService.instance.translateRecipe(
        recipe: recipe,
        ingredients: const [],
        steps: const [],
        targetLang: 'es',
      );
      // Because clearCache() ran mid-flight, nothing was written to cache.
      final cached = await RecipeTranslationService.instance.getCached(
        recipe: recipe,
        ingredients: const [],
        steps: const [],
        targetLang: 'es',
      );
      expect(cached, isNull);
    });
  });

  group('RecipeScreen translate UI', () {
    Future<AppDatabase> seedEnglishRecipe() async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final recipe = _sampleRecipe();
      await db.into(db.recipes).insert(RecipesCompanion.insert(
            id: recipe.id,
            cookbookId: recipe.cookbookId,
            title: recipe.title,
            description: Value(recipe.description),
            notes: Value(recipe.notes),
            servings: Value(recipe.servings),
          ));
      for (final ing in _sampleIngredients()) {
        await db.into(db.ingredients).insert(IngredientsCompanion.insert(
              id: ing.id,
              recipeId: ing.recipeId,
              sortOrder: ing.sortOrder,
              amount: Value(ing.amount),
              unit: Value(ing.unit),
              name: ing.name,
              notes: Value(ing.notes),
            ));
      }
      for (final stp in _sampleSteps()) {
        await db.into(db.steps).insert(StepsCompanion.insert(
              id: stp.id,
              recipeId: stp.recipeId,
              sortOrder: stp.sortOrder,
              instruction: stp.instruction,
              durationMinutes: Value(stp.durationMinutes),
              notes: Value(stp.notes),
            ));
      }
      return db;
    }

    Future<void> pumpRounds(WidgetTester tester, {int rounds = 6}) async {
      for (var i = 0; i < rounds; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> closeScreenAndDb(WidgetTester tester, ProviderContainer container, AppDatabase db) async {
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      var closed = false;
      db.close().whenComplete(() => closed = true);
      for (var round = 0; round < 20 && !closed; round++) {
        await pumpRounds(tester, rounds: 1);
      }
      expect(closed, isTrue);
    }

    testWidgets('auto-translates on open when app language differs, keeps emojis, translates notes, and toggles original', (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({'languageCode': 'es'});
      final db = (await tester.runAsync(seedEnglishRecipe))!;
      final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
      // Return a translated ingredient name that would never match English emoji keywords.
      RecipeTranslationService.instance.debugHttpClient = MockClient((req) async {
        final q = _sentText(req);
        final out = q.split('\n[[[RSB_SEP]]]\n').map((part) {
          if (part == 'unsalted butter') return 'mantequilla sin sal';
          if (part == 'garlic') return 'ajo';
          return 'es: $part';
        }).join('\n[[[RSB_SEP]]]\n');
        return http.Response(
          jsonEncode([
            [
              [out, q]
            ]
          ]),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('es'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: RecipeScreen(recipeId: 'r_en', isDetailPane: true),
          ),
        ),
      );
      await pumpRounds(tester, rounds: 10);

      // App is Spanish, recipe is English -> automatically translated on open,
      // including notes, while keeping the original ingredient emojis.
      expect(find.textContaining('es: Classic Garlic Butter Chicken'), findsWidgets);
      expect(find.textContaining('es: Serve over warm rice', findRichText: true), findsWidgets);
      expect(find.text('🧈'), findsOneWidget);
      expect(find.text('🧄'), findsOneWidget);
      expect(find.text('Ver original'), findsOneWidget);
      expect(find.text('Guardar traducción'), findsOneWidget);

      // Tap Show original -> original title returns and stays without re-auto-translating.
      await tester.ensureVisible(find.text('Ver original'));
      await tester.tap(find.text('Ver original'));
      await pumpRounds(tester, rounds: 4);

      expect(find.text('Classic Garlic Butter Chicken'), findsWidgets);
      expect(find.text('Traducir a Español'), findsOneWidget);
      expect(find.text('🧈'), findsOneWidget);

      // Tap Translate again -> switches back to translated view.
      await tester.ensureVisible(find.text('Traducir a Español'));
      await tester.tap(find.text('Traducir a Español'));
      await pumpRounds(tester, rounds: 4);
      expect(find.textContaining('es: Classic Garlic Butter Chicken'), findsWidgets);
      expect(find.text('🧈'), findsOneWidget);

      // Saved over the recipe, original emojis stay intact and original is one tap away.
      await tester.ensureVisible(find.text('Guardar traducción'));
      await tester.tap(find.text('Guardar traducción'));
      await pumpRounds(tester);
      await tester.tap(find.text('Guardar'));
      await pumpRounds(tester, rounds: 12);
      expect(find.text('Volver al original'), findsOneWidget);
      expect(find.text('🧈'), findsOneWidget);
      expect(find.text('🧄'), findsOneWidget);

      // Restoring original keeps original displayed without immediately re-translating.
      await tester.ensureVisible(find.text('Volver al original'));
      await tester.tap(find.text('Volver al original'));
      await pumpRounds(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Volver al original'));
      await pumpRounds(tester, rounds: 12);
      expect(find.text('Classic Garlic Butter Chicken'), findsWidgets);
      expect(find.text('Volver al original'), findsNothing);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      await closeScreenAndDb(tester, container, db);
    });

    testWidgets('keeps Translate recipe in the menu when the recipe matches the app language', (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({'languageCode': 'en'});
      final db = (await tester.runAsync(seedEnglishRecipe))!;
      final container = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: RecipeScreen(recipeId: 'r_en', isDetailPane: true),
          ),
        ),
      );
      await pumpRounds(tester, rounds: 8);

      // App is English, recipe is English: nothing on the page, one tap away
      // in the menu.
      expect(find.text('Translate recipe'), findsNothing);
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await pumpRounds(tester, rounds: 3);
      expect(find.text('Translate recipe'), findsOneWidget);
      await tester.tapAt(const Offset(5, 1100));
      await pumpRounds(tester, rounds: 3);

      await closeScreenAndDb(tester, container, db);
    });

    test('every language has its flag picture', () {
      for (final lang in kTranslationLanguages) {
        expect(File('assets/images/flags/${lang.code}.png').existsSync(), isTrue, reason: lang.code);
      }
    });

    testWidgets('CommunityRecipeFullScreen auto-translates, keeps emojis, and toggles original', (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({'languageCode': 'es'});
      RecipeTranslationService.instance.debugHttpClient = MockClient((req) async {
        final q = _sentText(req);
        final out = q.split('\n[[[RSB_SEP]]]\n').map((part) {
          if (part == 'butter') return 'mantequilla';
          return 'es: $part';
        }).join('\n[[[RSB_SEP]]]\n');
        return http.Response(
          jsonEncode([
            [
              [out, q]
            ]
          ]),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      const commRecipe = CommunityRecipe(
        title: 'Classic Garlic Butter Chicken',
        description: 'Seared chicken thighs simmered in a rich garlic butter sauce until tender.',
        ingredients: [
          CommunityIngredient(sortOrder: 0, amount: '2', unit: 'tbsp', name: 'butter'),
        ],
        steps: [
          CommunityStep(sortOrder: 0, instruction: 'Melt the butter in a large pan over medium heat.'),
        ],
        tags: ['dinner'],
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            locale: Locale('es'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: CommunityRecipeFullScreen(
              publicationId: 'pub_1',
              recipe: commRecipe,
              linked: AsyncData([]),
            ),
          ),
        ),
      );
      await pumpRounds(tester, rounds: 6);

      // Auto-translated on open and original butter emoji is preserved.
      expect(find.text('es: Classic Garlic Butter Chicken'), findsOneWidget);
      expect(find.text('🧈'), findsOneWidget);
      expect(find.text('Ver original'), findsOneWidget);

      await tester.ensureVisible(find.text('Ver original'));
      await tester.tap(find.text('Ver original'));
      await pumpRounds(tester, rounds: 4);

      expect(find.text('Classic Garlic Butter Chicken'), findsOneWidget);
      expect(find.text('Traducir a Español'), findsOneWidget);
    });

    testWidgets('CommunityRecipeFullScreen re-translates when recipe body changes with same title', (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({'languageCode': 'es'});
      RecipeTranslationService.instance.debugHttpClient = _mockGoogleClient(null);

      const recipeV1 = CommunityRecipe(
        id: 'cr_1',
        title: 'Classic Garlic Butter Chicken',
        description: 'Seared chicken thighs simmered in a rich garlic butter sauce until tender.',
        ingredients: [
          CommunityIngredient(sortOrder: 0, amount: '2', unit: 'tbsp', name: 'butter'),
        ],
        steps: [
          CommunityStep(sortOrder: 0, instruction: 'Melt the butter in a large pan over medium heat.'),
        ],
        tags: ['dinner'],
      );
      const recipeV2 = CommunityRecipe(
        id: 'cr_1',
        title: 'Classic Garlic Butter Chicken',
        description: 'Seared chicken thighs simmered in a rich garlic butter sauce until tender.',
        ingredients: [
          CommunityIngredient(sortOrder: 0, amount: '3', unit: 'tbsp', name: 'salted butter'),
        ],
        steps: [
          CommunityStep(sortOrder: 0, instruction: 'Melt the butter and sear chicken until golden brown.'),
        ],
        tags: ['dinner'],
      );

      Widget buildApp(CommunityRecipe recipe) => ProviderScope(
            child: MaterialApp(
              locale: const Locale('es'),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: CommunityRecipeFullScreen(
                publicationId: 'pub_1',
                recipe: recipe,
                linked: const AsyncData([]),
              ),
            ),
          );

      await tester.pumpWidget(buildApp(recipeV1));
      await pumpRounds(tester, rounds: 6);
      expect(find.text('Ver original'), findsOneWidget);
      expect(find.textContaining('es: butter', findRichText: true), findsOneWidget);

      // Update widget with same id/title/publicationId but different body -> resets and translates V2.
      await tester.pumpWidget(buildApp(recipeV2));
      await pumpRounds(tester, rounds: 6);

      expect(find.text('Ver original'), findsOneWidget);
      expect(find.textContaining('es: salted butter', findRichText: true), findsOneWidget);
    });
  });
}
