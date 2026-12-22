import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/course_category_data.dart';
import 'package:recipespellbook/utils/category_suggestions.dart';

void main() {
  List<String> category(String title) => CategorySuggestions.forTitle(title, course: false);
  List<String> course(String title) => CategorySuggestions.forTitle(title, course: true);

  test('the word that names the dish comes first', () {
    expect(category('Chicken Noodle Soup'), ['soup', 'pasta']);
    expect(category('Apple Pie'), ['dessert', 'fruit']);
    expect(course('Blueberry Pancakes'), ['breakfast']);
  });

  test('accents and punctuation do not matter', () {
    expect(category('Caramelized Plantain Crème Brûlée'), ['dessert']);
    expect(category('Shrimp, "Taco" style!'), contains('burrito-taco'));
  });

  test('a word inside another word is no match, and an unknown dish has no guess', () {
    expect(category('Steamed Greens'), isEmpty);
    expect(category('Pineapple'), isEmpty);
    expect(category(''), isEmpty);
  });

  test('every id it can suggest exists', () {
    final categories = {for (final c in CategoryData.categories) c.id};
    final courses = {for (final c in CourseData.courses) c.id};
    const titles = [
      'soup', 'salad', 'pasta', 'taco', 'sandwich', 'muffin', 'bread', 'cake', 'casserole', 'salmon', 'chicken', //
      'rice', 'beans', 'pesto', 'smoothie', 'banana', 'broccoli', 'pancakes', 'bruschetta', 'popcorn',
    ];
    for (final t in titles) {
      expect(categories, containsAll(category(t)), reason: t);
      expect(courses, containsAll(course(t)), reason: t);
    }
  });
}
