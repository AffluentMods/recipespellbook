// Large text: at 1.5 and 2.0 times the text size nothing may run out of its
// box, on a narrow phone, a tablet and a computer. The pages behind these are in
// text_size_pages_test.dart.
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/ui/screens/home/home_screen.dart';
import 'package:recipespellbook/ui/screens/planner/planner_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/categories_browse_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_list_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_screen.dart';
import 'package:recipespellbook/ui/screens/search/search_screen.dart';
import 'package:recipespellbook/ui/screens/settings/settings_screen.dart';
import 'package:recipespellbook/ui/screens/shopping/shopping_screen.dart';
import 'package:recipespellbook/ui/widgets/app_controls.dart';
import 'package:recipespellbook/ui/widgets/cooking_mode_screen.dart';

import 'page_support.dart';

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final pages = <String, TestPage>{
    'Home': TestPage(const HomeScreen(), shell: true),
    'the recipe list': TestPage(const RecipeListScreen(cookbookId: 'starter', title: 'Family cookbook', showAllRecipes: true)),
    'Browse': TestPage(const CategoriesBrowseScreen(mode: BrowseMode.categories)),
    'search': TestPage(const SearchScreen(initialQuery: 'chicken')),
    'the recipe page': TestPage(const RecipeScreen(recipeId: 'r0')),
    'the planner day': TestPage(const PlannerScreen(), prefs: {'plannerViewMode': 'day'}, shell: true),
    'the planner week': TestPage(const PlannerScreen(), prefs: {'plannerViewMode': 'week'}, shell: true),
    'the planner month': TestPage(const PlannerScreen(), prefs: {'plannerViewMode': 'month'}, shell: true),
    'adding a meal': TestPage(
      const PlannerScreen(),
      prefs: {'plannerViewMode': 'week'},
      shell: true,
      then: (tester) async {
        final button = find.byType(AccentFab).evaluate().isNotEmpty;
        await tester.tap(button ? find.byType(AccentFab) : find.byIcon(Icons.add_rounded).hitTestable().first);
        await settle(tester);
      },
    ),
    'editing a meal': TestPage(
      const PlannerScreen(),
      prefs: {'plannerViewMode': 'week'},
      shell: true,
      then: (tester) async {
        await tester.tap(find.text('Chicken pie 1').first);
        await settle(tester);
      },
    ),
    'the recipe filters': TestPage(
      const RecipeListScreen(cookbookId: 'starter', title: 'Family cookbook', showAllRecipes: true),
      then: (tester) async {
        await tester.tap(find.byIcon(Icons.tune_rounded).first);
        await settle(tester);
      },
    ),
    'shopping': TestPage(const ShoppingScreen(), shell: true),
    'settings': TestPage(const SettingsScreen(), shell: true),
    for (final group in SettingsGroup.values)
      'settings, ${group.name}': TestPage(SettingsScreen(group: group)),
    'cooking mode': TestPage(const CookingModeScreen(recipeId: 'r0')),
  };
  for (final MapEntry(key: name, value: p) in pages.entries) {
    for (final (scale, locale) in [(1.5, const Locale('en')), (2.0, const Locale('en')), (2.0, const Locale('de'))]) {
      testWidgets('$name fits at $scale in ${locale.languageCode}', (tester) async {
        await expectFits(tester, p, const Size(320, 640), scale, locale);
      }, timeout: const Timeout(Duration(seconds: 60)));
    }
  }

  bigTextTests(pages, const [('a tablet', tablet), ('a computer', desktop)]);
}
