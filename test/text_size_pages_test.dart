// Large text on the pages behind the main ones: at 1.5 and 2.0 times the text
// size nothing may run out of its box, on a phone, a tablet and a computer.
import 'package:drift/drift.dart' as drift;
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/ui/screens/community/community_my_publications_screen.dart';
import 'package:recipespellbook/ui/screens/community/community_screen.dart';
import 'package:recipespellbook/ui/screens/cookbooks/cookbooks_screen.dart';
import 'package:recipespellbook/ui/screens/more/more_screen.dart';
import 'package:recipespellbook/ui/screens/pantry_cooking/pantry_cooking_screen.dart';
import 'package:recipespellbook/ui/screens/planner/planner_screen.dart';
import 'package:recipespellbook/ui/screens/premium/family_screen.dart';
import 'package:recipespellbook/ui/screens/premium/paywall_screen.dart';
import 'package:recipespellbook/ui/screens/recipe/recipe_edit_screen.dart';
import 'package:recipespellbook/ui/screens/settings/about_screen.dart';
import 'package:recipespellbook/ui/screens/settings/account_screen.dart';
import 'package:recipespellbook/ui/screens/settings/allergy_settings_screen.dart';
import 'package:recipespellbook/ui/screens/settings/appearance_screen.dart';
import 'package:recipespellbook/ui/screens/settings/auto_backup_screen.dart';
import 'package:recipespellbook/ui/screens/settings/blocked_people_screen.dart';
import 'package:recipespellbook/ui/screens/settings/custom_theme_screen.dart';
import 'package:recipespellbook/ui/screens/settings/home_screen_settings_screen.dart';
import 'package:recipespellbook/ui/screens/settings/ingredient_layout_settings_screen.dart';
import 'package:recipespellbook/ui/screens/settings/ingredient_substitutions_screen.dart';
import 'package:recipespellbook/ui/screens/settings/manage_categories_screen.dart';
import 'package:recipespellbook/ui/screens/settings/manage_courses_screen.dart';
import 'package:recipespellbook/ui/screens/settings/manage_shopping_categories_screen.dart';
import 'package:recipespellbook/ui/screens/settings/manage_tags_screen.dart';
import 'package:recipespellbook/ui/screens/settings/notification_settings_screen.dart';
import 'package:recipespellbook/ui/screens/settings/nutrition_settings_screen.dart';
import 'package:recipespellbook/ui/screens/settings/pantry_screen.dart';
import 'package:recipespellbook/ui/screens/settings/safety_copies_screen.dart';
import 'package:recipespellbook/ui/screens/settings/shared_links_screen.dart';
import 'package:recipespellbook/ui/screens/settings/sync_status_screen.dart';
import 'package:recipespellbook/ui/screens/settings/trash_screen.dart';
import 'package:recipespellbook/ui/screens/shopping/shopping_list_generator_screen.dart';

import 'page_support.dart';

void main() {
  drift.driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final morePages = <String, TestPage>{
    'the recipe editor': TestPage(const RecipeEditScreen(recipeId: 'r0', cookbookId: 'starter')),
    'the list generator': TestPage(
      ShoppingListGeneratorScreen(resolutionResult: resolvedRecipes()),
      then: (tester) async {
        await tester.tap(find.text('Slow roasted tomato and white bean stew').first);
        await settle(tester);
      },
    ),
    'cookbooks': TestPage(const CookbooksScreen(), shell: true),
    'the pantry': TestPage(const PantryScreen()),
    'cooking from the pantry': TestPage(const PantryCookingScreen()),
    'More': TestPage(const MoreScreen(), shell: true),
    'Community': TestPage(const CommunityScreen(), shell: true),
    'my publications': TestPage(const CommunityMyPublicationsScreen(), signedIn: true),
    'Family': TestPage(const FamilyScreen(), signedIn: true),
    'Family, signed out': TestPage(const FamilyScreen()),
    'Premium': TestPage(const PaywallScreen()),
    'account': TestPage(const AccountScreen()),
    'account, signed in': TestPage(const AccountScreen(), signedIn: true),
    'sync status': TestPage(const SyncStatusScreen()),
    'automatic backups': TestPage(const AutoBackupScreen()),
    'safety copies': TestPage(const SafetyCopiesScreen()),
    'the trash': TestPage(const TrashScreen()),
    'about': TestPage(const AboutScreen()),
    'allergies': TestPage(const AllergySettingsScreen()),
    'appearance': TestPage(const AppearanceScreen()),
    'a theme of your own': TestPage(const CustomThemeScreen()),
    'the Home screen settings': TestPage(const HomeScreenSettingsScreen()),
    'the ingredient layout': TestPage(const IngredientLayoutSettingsScreen()),
    'substitutions': TestPage(const IngredientSubstitutionsScreen()),
    'categories': TestPage(const ManageCategoriesScreen()),
    'courses': TestPage(const ManageCoursesScreen()),
    'shopping categories': TestPage(const ManageShoppingCategoriesScreen()),
    'tags': TestPage(const ManageTagsScreen()),
    'notifications': TestPage(const NotificationSettingsScreen()),
    'nutrition settings': TestPage(const NutritionSettingsScreen()),
    'shared links': TestPage(const SharedLinksScreen(), signedIn: true),
    'blocked people': TestPage(const BlockedPeopleScreen(), signedIn: true),
    'saved menus': TestPage(
      const PlannerScreen(),
      prefs: const {'plannerViewMode': 'week'},
      shell: true,
      then: (tester) async {
        final l10n = AppLocalizations.of(tester.element(find.byType(PlannerScreen)))!;
        await tester.tap(find.byTooltip(l10n.plannerMoreOptions).first);
        await settle(tester);
        await tester.ensureVisible(find.text(l10n.plannerMenus).last);
        await settle(tester, rounds: 1);
        await tester.tap(find.text(l10n.plannerMenus).last);
        await settle(tester);
      },
    ),
  };

  bigTextTests(morePages, const [('a phone', phone), ('a tablet', tablet), ('a computer', desktop)]);
}
