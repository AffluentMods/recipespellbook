import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/services/recipe_print_service.dart';

Recipe _recipe({
  String id = 'r1',
  String title = 'Roasted Carrots',
  String? imagePath,
}) {
  final now = DateTime(2026, 12, 31);
  return Recipe(
    id: id,
    cookbookId: 'cb1',
    title: title,
    description: 'Sweet caramelized carrots.',
    servings: '4',
    prepTimeMinutes: 10,
    cookTimeMinutes: 25,
    sourceUrl: null,
    imagePath: imagePath,
    imageServerPath: null,
    courseId: 'side',
    categoryId: 'vegetable',
    rating: null,
    notes: 'Serve warm.',
    nutritionJson: null,
    extrasJson: null,
    isFavorite: false,
    isPinned: false,
    deletedAt: null,
    lastViewedAt: null,
    createdAt: now,
    updatedAt: now,
  );
}

List<Ingredient> _ingredients(String recipeId) => [
      Ingredient(
        id: '${recipeId}_i0',
        recipeId: recipeId,
        sortOrder: 0,
        amount: '500',
        unit: 'g',
        name: 'carrots',
        notes: null,
      ),
    ];

List<Step> _steps(String recipeId) => [
      Step(
        id: '${recipeId}_s0',
        recipeId: recipeId,
        sortOrder: 0,
        instruction: 'Roast at 220 C until tender.',
        durationMinutes: 25,
        imagePath: null,
        imageServerPath: null,
        notes: null,
      ),
    ];

const _labels = {
  'ingredients': 'Ingredients',
  'instructions': 'Instructions',
  'notes': 'Notes',
  'prep': 'Prep',
  'cook': 'Cook',
  'footer': 'Printed from Recipe Spellbook',
  'page': 'Page',
  'of': 'of',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late File samplePhoto;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('rsb_print_service_test_');
    final image = img.Image(width: 64, height: 64);
    img.fill(image, color: img.ColorRgb8(210, 120, 60));
    samplePhoto = File(p.join(tempDir.path, 'carrot.jpg'));
    await samplePhoto.writeAsBytes(img.encodeJpg(image));
  });

  tearDownAll(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('buildDocument respects includeImage false vs true', () async {
    final recipe = _recipe(imagePath: samplePhoto.path);
    final withPhoto = await RecipePrintService.buildDocument(
      recipe: recipe,
      ingredients: _ingredients(recipe.id),
      steps: _steps(recipe.id),
      includeImage: true,
      labels: _labels,
    );
    final withoutPhoto = await RecipePrintService.buildDocument(
      recipe: recipe,
      ingredients: _ingredients(recipe.id),
      steps: _steps(recipe.id),
      includeImage: false,
      labels: _labels,
    );

    final withBytes = await withPhoto.save();
    final withoutBytes = await withoutPhoto.save();
    final withText = latin1.decode(withBytes);
    final withoutText = latin1.decode(withoutBytes);

    expect(withText, contains('/Subtype/Image'));
    expect(withoutText, isNot(contains('/Subtype/Image')));
    expect(withoutBytes.length, lessThan(withBytes.length));
  });

  test('buildDocument applies Letter and A4 page formats', () async {
    final recipe = _recipe();
    final letterDoc = await RecipePrintService.buildDocument(
      recipe: recipe,
      ingredients: _ingredients(recipe.id),
      steps: _steps(recipe.id),
      includeImage: false,
      pageFormat: PdfPageFormat.letter,
      labels: _labels,
    );
    final a4Doc = await RecipePrintService.buildDocument(
      recipe: recipe,
      ingredients: _ingredients(recipe.id),
      steps: _steps(recipe.id),
      includeImage: false,
      pageFormat: PdfPageFormat.a4,
      labels: _labels,
    );

    final letterRaw = latin1.decode(await letterDoc.save());
    final a4Raw = latin1.decode(await a4Doc.save());

    // Letter is 612 x 792 pt; A4 is ~595.28 x 841.89 pt.
    expect(letterRaw, contains('/MediaBox[0 0 612 792]'));
    expect(a4Raw, contains('/MediaBox[0 0 595.'));
    expect(a4Raw, contains('841.'));
  });

  test('buildDocument renders linkedRecipes as additional pages with matching photo and paper options', () async {
    final mainRecipe = _recipe(id: 'r_main', title: 'Roast Carrots', imagePath: samplePhoto.path);
    final sauce = _recipe(id: 'r_sauce', title: 'Whipped Labneh', imagePath: samplePhoto.path);

    final doc = await RecipePrintService.buildDocument(
      recipe: mainRecipe,
      ingredients: _ingredients(mainRecipe.id),
      steps: _steps(mainRecipe.id),
      includeImage: false,
      pageFormat: PdfPageFormat.a4,
      linkedRecipes: [
        (recipe: sauce, ingredients: _ingredients(sauce.id), steps: _steps(sauce.id)),
      ],
      labels: _labels,
    );

    final raw = latin1.decode(await doc.save());
    expect(raw, contains('/Count 2'));
    expect(raw, isNot(contains('/Subtype/Image')));
    expect(raw, contains('/MediaBox[0 0 595.'));

    final docWithPhotos = await RecipePrintService.buildDocument(
      recipe: mainRecipe,
      ingredients: _ingredients(mainRecipe.id),
      steps: _steps(mainRecipe.id),
      includeImage: true,
      pageFormat: PdfPageFormat.a4,
      linkedRecipes: [
        (recipe: sauce, ingredients: _ingredients(sauce.id), steps: _steps(sauce.id)),
      ],
      labels: _labels,
    );
    final rawWithPhotos = latin1.decode(await docWithPhotos.save());
    expect(rawWithPhotos, contains('/Count 2'));
    expect('/Subtype/Image'.allMatches(rawWithPhotos).length, 2);
  });
}
