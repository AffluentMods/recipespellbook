// Which recipe of a PDF gets which photo: by the page the recipe starts on,
// however many blank lines and page numbers were cleaned away before it.
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/services/pdf_recipe_text.dart';
import 'package:recipespellbook/services/recipe_import_engine.dart';

String recipe(String title) => '$title\n\nIngredients\n\n2 cups flour\n1 cup sugar\n2 eggs\n\n'
    'Instructions\n\n1. Mix the flour and the sugar.\n2. Bake for 40 minutes until golden.\n';

PdfPagePhoto photo(String path, double middle, {double score = 0.9}) =>
    PdfPagePhoto(path: path, score: score, middle: middle);

void main() {
  test('blank lines do not move a photo to the wrong recipe', () {
    final text = joinPdfPages([
      '\n\n\n${recipe('Apple Cake')}\n\n\n\n\n\n\n',
      '\n\n${recipe('Plum Tart')}',
      '\n\n\n\n${recipe('Cherry Pie')}',
    ]);
    final recipes = RecipeImportEngine.parseOcrTextMulti(text, pagePhotos: [
      [photo('one.jpg', 0.2)],
      [],
      [photo('three.jpg', 0.2)],
    ]);
    expect(recipes.map((r) => r.title), ['Apple Cake', 'Plum Tart', 'Cherry Pie']);
    expect(recipes.map((r) => r.imagePath), ['one.jpg', null, 'three.jpg']);
    expect(recipes.expand((r) => [...r.ingredients, ...r.instructions]).join(), isNot(contains(pdfPageBreak)));
  });

  test('two recipes on one page each get a photo of it, in order', () {
    final text = joinPdfPages(['${recipe('Apple Cake')}\n${recipe('Plum Tart')}']);
    final recipes = RecipeImportEngine.parseOcrTextMulti(text, pagePhotos: [
      [photo('low.jpg', 0.7), photo('high.jpg', 0.2)],
    ]);
    expect(recipes.map((r) => r.title), ['Apple Cake', 'Plum Tart']);
    expect(recipes.map((r) => r.imagePath), ['high.jpg', 'low.jpg']);
  });
}
