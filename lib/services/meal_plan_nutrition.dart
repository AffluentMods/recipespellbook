import '../data/nutrition_data.dart';
import '../database/database.dart';
import '../utils/planned_servings.dart';
import 'bulk_nutrition_service.dart' show parseStoredNutrition;

/// What one person eats from the planned meals of a day or a week, from the
/// nutrition stored with each recipe.
class PlannedNutrition {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  /// Meals planned in all.
  final int meals;

  /// The meals that are not in the sums, because nothing is known about
  /// them.
  final List<MealPlanWithRecipe> missing;

  const PlannedNutrition({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.meals,
    required this.missing,
  });

  int get counted => meals - missing.length;

  factory PlannedNutrition.of(Iterable<MealPlanWithRecipe> planned) {
    var calories = 0.0, protein = 0.0, carbs = 0.0, fat = 0.0;
    var meals = 0;
    final missing = <MealPlanWithRecipe>[];
    for (final meal in planned) {
      meals++;
      final one = nutritionPerPerson(meal);
      if (one == null) {
        missing.add(meal);
        continue;
      }
      calories += one.calories ?? 0;
      protein += one.protein ?? 0;
      carbs += one.carbohydrates ?? 0;
      fat += one.fat ?? 0;
    }
    return PlannedNutrition(
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      meals: meals,
      missing: missing,
    );
  }
}

/// One person's share of [meal], or null when its recipe has no calories
/// stored (or there is no recipe).
///
/// The food is what the planner cooks: the recipe scaled to the people it is
/// planned for, shared between them. A recipe that says how many it serves
/// comes out as one serving; one that makes "12 cookies", planned for 4, as
/// three of them.
NutritionData? nutritionPerPerson(MealPlanWithRecipe meal) {
  final recipe = meal.recipe;
  final stored = parseStoredNutrition(recipe?.nutritionJson);
  if (recipe == null || stored?.calories == null) return null;
  final makes = servingsCountOf(recipe.servings);
  final people = meal.mealPlan.servings;
  if (people == null || people <= 0) return stored!.perServingOf(makes);
  return stored!.totalOf(makes).scaled(plannedServingsScale(people, recipe.servings) / people);
}
