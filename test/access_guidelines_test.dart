// Every control on the main screens has a name, is large enough for a finger
// on a phone, and is written in a colour that can be read.
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/ui/screens/community/community_screen.dart';
import 'package:recipespellbook/ui/screens/cookbooks/cookbooks_screen.dart';
import 'package:recipespellbook/ui/screens/home/home_screen.dart';
import 'package:recipespellbook/ui/screens/planner/planner_screen.dart';
import 'package:recipespellbook/ui/screens/premium/family_screen.dart';
import 'package:recipespellbook/ui/screens/premium/paywall_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_edit_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_list_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_screen.dart';
import 'package:recipespellbook/ui/screens/search/search_screen.dart';
import 'package:recipespellbook/ui/screens/settings/pantry_screen.dart';
import 'package:recipespellbook/ui/screens/settings/settings_screen.dart';
import 'package:recipespellbook/ui/screens/shopping/shopping_screen.dart';

import 'page_support.dart';

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final pages = <String, TestPage>{
    'Home': TestPage(const HomeScreen(), shell: true),
    'the recipe list': TestPage(const RecipeListScreen(cookbookId: 'starter', title: 'Family cookbook', showAllRecipes: true)),
    'the recipe page': TestPage(const RecipeScreen(recipeId: 'r0')),
    'the recipe editor': TestPage(const RecipeEditScreen(recipeId: 'r0', cookbookId: 'starter')),
    'search': TestPage(const SearchScreen(initialQuery: 'chicken')),
    'the planner': TestPage(const PlannerScreen(), shell: true),
    'shopping': TestPage(const ShoppingScreen(), shell: true),
    'the pantry': TestPage(const PantryScreen()),
    'cookbooks': TestPage(const CookbooksScreen(), shell: true),
    'settings': TestPage(const SettingsScreen(), shell: true),
    'Community': TestPage(const CommunityScreen(), shell: true),
    'Premium': TestPage(const PaywallScreen()),
    'Family': TestPage(const FamilyScreen(), signedIn: true),
  };

  /// What [guidelines] have to say about [p], at the top and scrolled down.
  Future<void> meets(
    WidgetTester tester,
    TestPage p,
    Size size,
    List<AccessibilityGuideline> guidelines, {
    ThemeData? theme,
  }) async {
    final semantics = tester.ensureSemantics();
    final wrong = <String>{};
    Future<void> look() async {
      for (final guideline in guidelines) {
        final result = await guideline.evaluate(tester);
        if (!result.passed) wrong.add('${guideline.description}:\n${result.reason}');
      }
    }

    await withPage(
      tester,
      p.page,
      size: size,
      theme: theme,
      prefs: p.prefs,
      shell: p.shell,
      signedIn: p.signedIn,
      body: () async {
        await p.then?.call(tester);
        await look();
        await scrollThrough(tester);
        await look();
      },
    );
    semantics.dispose();
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  }

  for (final MapEntry(key: name, value: p) in pages.entries) {
    testWidgets('$name on a phone: every control has a name and is large enough', (tester) async {
      await meets(tester, p, phone, [labeledTapTargetGuideline, androidTapTargetGuideline]);
    });

    testWidgets('$name on a computer: every control has a name', (tester) async {
      await meets(tester, p, desktop, [labeledTapTargetGuideline]);
    });

    for (final (light, theme) in [
      ('light', AppTheme.lightTheme(AppColorTheme.values.first)),
      ('dark', AppTheme.darkTheme(AppColorTheme.values.first)),
    ]) {
      testWidgets('$name is readable in $light', (tester) async {
        // White on the coloured meal cards is the owner's choice: the planner
        // keeps its look.
        const onMealCards = {
          'Breakfast', 'Lunch', 'Dinner', '4 servings', 'Chicken pie 1', //
          'Leftovers from the weekend', 'Slow roasted tomato and white bean stew',
        };
        await meets(
          tester, p, phone,
          [ReadableTextGuideline(except: name == 'the planner' ? onMealCards : const {})],
          theme: theme,
        );
      });
    }
  }

  testWidgets('a recipe card opens the recipe, and its heart is a button of its own', (tester) async {
    final semantics = tester.ensureSemantics();
    await withPage(tester, pages['the recipe list']!.page, body: () async {
      final card = tester.getSemantics(find.text('Chicken pie 1'));
      expect(card.label, contains('Chicken pie 1'));
      expect(card.tooltip, isEmpty);
      expect(find.byTooltip('Remove from favorites'), findsWidgets);
    });
    semantics.dispose();
  });
}
