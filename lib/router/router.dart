import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show AsyncData;
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../ui/screens/cookbooks/cookbook_edit_screen.dart';
import '../ui/screens/cookbooks/cookbook_isbn_screen.dart';
import '../ui/screens/cookbooks/cookbooks_screen.dart';
import '../ui/screens/home/home_screen.dart';
import '../ui/screens/import/clip_import_screen.dart';
import '../ui/screens/import/import_guides_screen.dart';
import '../ui/screens/import/transfer_screen.dart';
import '../ui/screens/more/more_screen.dart';
import '../ui/screens/planner/planner_screen.dart';
import '../ui/screens/premium/family_join_screen.dart';
import '../ui/screens/premium/family_screen.dart';
import '../ui/screens/premium/paywall_screen.dart';
import '../ui/screens/recipe/categories_browse_screen.dart';
import '../ui/screens/recipe/favorite_recipes_screen.dart';
import '../ui/screens/recipe/quick_access_screen.dart';
import '../ui/screens/recipe/recent_recipes_screen.dart';
import '../ui/screens/recipe/recipe_edit_screen.dart';
import '../ui/screens/recipe/recipe_list_screen.dart';
import '../ui/screens/recipe/recipe_screen.dart';
import '../ui/screens/recipe/uncategorized_recipes_screen.dart';
// TODO: Kitchen Buddy hidden for now
// import '../ui/screens/kitchen_buddy/kitchen_buddy_screen.dart';
// import '../ui/screens/kitchen_buddy/buddy_naming_screen.dart';
import '../ui/screens/pantry_cooking/pantry_cooking_screen.dart';
import '../ui/screens/pantry_cooking/pantry_cooking_widgets.dart' show pantryCookingPath;
import '../ui/screens/search/search_screen.dart';
import '../ui/screens/settings/about_screen.dart';
import '../ui/screens/settings/allergy_settings_screen.dart';
import '../ui/screens/settings/appearance_screen.dart';
import '../ui/screens/settings/ingredient_substitutions_screen.dart';
import '../ui/screens/settings/manage_categories_screen.dart';
import '../ui/screens/settings/manage_courses_screen.dart';
import '../ui/screens/settings/manage_shopping_categories_screen.dart';
import '../ui/screens/settings/manage_tags_screen.dart';
import '../ui/screens/settings/nutrition_settings_screen.dart';
import '../ui/screens/settings/home_screen_settings_screen.dart';
import '../ui/screens/settings/ingredient_layout_settings_screen.dart';
import '../ui/screens/settings/notification_settings_screen.dart';
import '../ui/screens/settings/account_screen.dart';
import '../ui/screens/settings/blocked_people_screen.dart';
import '../ui/screens/settings/shared_links_screen.dart';
import '../ui/screens/settings/auto_backup_screen.dart';
import '../ui/screens/settings/safety_copies_screen.dart';
import '../ui/screens/settings/settings_screen.dart';
import '../ui/screens/settings/sync_status_screen.dart';
import '../ui/screens/community/community_screen.dart';
import '../ui/screens/community/community_detail_screen.dart';
import '../ui/screens/community/community_publish_screen.dart';
import '../ui/screens/community/community_my_publications_screen.dart';
import '../ui/screens/community/community_recipe_full_screen.dart';
import '../ui/screens/community/creator_profile_screen.dart';
import '../services/community_service.dart' show CommunityRecipe;
import '../ui/screens/settings/trash_screen.dart';
import '../ui/screens/shopping/kroger_callback_screen.dart';
import '../ui/screens/shopping/shopping_screen.dart';
import '../ui/screens/share/share_viewer_screen.dart';
import '../ui/screens/splash/splash_screen.dart';
import '../ui/shell/app_shell.dart';
import '../ui/widgets/app_menu_drawer.dart' show HelpSupportScreen;

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

/// The recipe page for `/recipe/:id`. `?servings=N` means it was opened from
/// a meal planned for N people: the page's servings scaler starts there.
/// `?cook=1` goes straight into cooking mode.
RecipeScreen recipeRouteScreen(GoRouterState state) {
  final planned = int.tryParse(state.uri.queryParameters['servings'] ?? '');
  return RecipeScreen(
    recipeId: state.pathParameters['id']!,
    plannedServings: planned != null && planned > 0 ? planned : null,
    startCooking: state.uri.queryParameters['cook'] == '1',
  );
}

final router = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    // ── Screens OUTSIDE the shell (truly modal / fullscreen) ──
    GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),

    // Share link viewer (public, no auth required)
    GoRoute(
      path: '/s/:code',
      name: 'share-viewer',
      builder: (context, state) {
        final code = state.pathParameters['code']!;
        return ShareViewerScreen(code: code);
      },
    ),

    // Family invite (https://recipespellbook.app/family/join/<code>, or a code
    // pasted into "Join with code or link"). Confirms, then joins.
    GoRoute(
      path: '/family/join/:code',
      name: 'family-join',
      builder: (context, state) => FamilyJoinScreen(code: state.pathParameters['code']!),
    ),

    // NOTE: recipe edit + new recipe live INSIDE the shell route (below) so the
    // desktop sidebar persists while editing (in-shell editing). AppShell
    // renders them immersively (no nav chrome) on compact/mobile widths.

    // Upgrade paywall (fullscreen modal)
    GoRoute(
      path: '/upgrade',
      name: 'upgrade',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const PaywallScreen(),
    ),

    // Transfer data (fullscreen modal)
    GoRoute(
      path: '/transfer',
      name: 'transfer',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const TransferScreen(),
    ),

    // A recipe page sent from the browser extension
    // (recipespellbook://clip?url=..., see utils/clip_request.dart).
    clipImportRoute(parentNavigatorKey: rootNavigatorKey),

    // Kroger OAuth callback
    GoRoute(
      path: '/kroger-callback',
      name: 'kroger-callback',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final code = state.uri.queryParameters['code'];
        final error = state.uri.queryParameters['error'];
        return KrogerCallbackScreen(authCode: code, error: error);
      },
    ),

    // ═══════════════════════════════════════════════════════
    // SHELL ROUTE — sidebar/nav-rail/bottom-nav visible
    // All screens that should show the sidebar on desktop
    // ═══════════════════════════════════════════════════════
    ShellRoute(
      navigatorKey: shellNavigatorKey,
      builder: (context, state, child) =>
          AppShell(navigatorKey: shellNavigatorKey, child: child),
      routes: [
        // ── Recipe editor (in-shell: sidebar stays on desktop, immersive on
        //    mobile via AppShell) ──
        GoRoute(
          path: '/recipe/:id/edit',
          name: 'recipe-edit',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return RecipeEditScreen(recipeId: id);
          },
        ),
        GoRoute(
          path: '/cookbook/:cookbookId/new-recipe',
          name: 'new-recipe',
          builder: (context, state) {
            final cookbookId = state.pathParameters['cookbookId']!;
            final extra = state.extra as Map<String, dynamic>?;
            return RecipeEditScreen(
              cookbookId: cookbookId,
              importedData: extra,
            );
          },
        ),

        // ── Main tabs (no transition animation) ──
        GoRoute(
          path: '/',
          name: 'home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomeScreen(),
          ),
        ),
        GoRoute(
          path: '/shopping',
          name: 'shopping',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ShoppingScreen(),
          ),
        ),
        GoRoute(
          path: '/cookbooks',
          name: 'cookbooks',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: CookbooksScreen(),
          ),
        ),
        GoRoute(
          path: '/planner',
          name: 'planner',
          // "?day=2026-11-25" (a prep reminder for several meals) opens
          // that day.
          pageBuilder: (context, state) => NoTransitionPage(
            child: PlannerScreen(initialDay: parsePlannerDay(state.uri.queryParameters['day'])),
          ),
        ),
        // Phone / tablet "More" tab (account, library, import, sharing,
        // settings, help). Desktop reaches these from the sidebar.
        GoRoute(
          path: '/more',
          name: 'more',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: MoreScreen(),
          ),
        ),

        // ── Recipe browse screens (sidebar visible) ──
        GoRoute(
          path: '/recipes',
          name: 'recipe-list',
          builder: (context, state) {
            final courseId = state.uri.queryParameters['course'];
            final categoryId = state.uri.queryParameters['category'];
            // No ?cookbook= → '' → RecipeListScreen follows the selected cookbook.
            final cookbookId = state.uri.queryParameters['cookbook'] ?? '';
            final l10n = AppLocalizations.of(context)!;
            return RecipeListScreen(
              title: state.uri.queryParameters['title'] ??
                  (courseId == null && categoryId == null
                      ? l10n.sidebarAllRecipes
                      : l10n.recipesTitle),
              cookbookId: cookbookId,
              courseId: courseId,
              categoryId: categoryId,
            );
          },
        ),
        GoRoute(
          path: '/recipes/all',
          name: 'all-recipes',
          builder: (context, state) {
            final cookbookId = state.uri.queryParameters['cookbook'] ?? 'starter';
            final l10n = AppLocalizations.of(context)!;
            return RecipeListScreen(
              title: l10n.browseViewAll,
              cookbookId: cookbookId,
            );
          },
        ),
        GoRoute(
          path: '/recipes/uncategorized',
          name: 'uncategorized-recipes',
          builder: (context, state) => const UncategorizedRecipesScreen(),
        ),
        GoRoute(
          path: '/recipes/recent',
          name: 'recent-recipes',
          builder: (context, state) => const RecentRecipesScreen(),
        ),
        GoRoute(
          path: '/recipes/quick-access',
          name: 'quick-access',
          builder: (context, state) => const QuickAccessScreen(),
        ),
        GoRoute(
          path: '/recipes/list',
          name: 'recipes-list-extra',
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            return RecipeListScreen(
              cookbookId: extra?['cookbookId'] ?? 'starter',
              courseId: extra?['courseId'],
              categoryId: extra?['categoryId'],
              title: extra?['title'] ?? AppLocalizations.of(context)!.recipesTitle,
            );
          },
        ),
        GoRoute(
          path: '/recipes/favorites',
          name: 'favorite-recipes',
          builder: (context, state) => const FavoriteRecipesScreen(),
        ),

        // ── Category/Course browse (sidebar visible) ──
        GoRoute(
          path: '/categories',
          name: 'categories',
          builder: (context, state) => const CategoriesBrowseScreen(mode: BrowseMode.categories),
        ),
        GoRoute(
          path: '/courses',
          name: 'courses',
          builder: (context, state) => const CategoriesBrowseScreen(mode: BrowseMode.courses),
        ),

        // ── Recipe detail view (sidebar visible on desktop) ──
        GoRoute(
          path: '/recipe/:id',
          name: 'recipe',
          builder: (context, state) => recipeRouteScreen(state),
        ),

        // ── Search (sidebar visible) ──
        GoRoute(
          path: '/search',
          name: 'search',
          builder: (context, state) => SearchScreen(
            initialQuery: state.uri.queryParameters['q'],
          ),
        ),

        // ── What can I make? Recipes ranked by the pantry (sidebar visible) ──
        GoRoute(
          path: pantryCookingPath,
          name: 'pantry-cooking',
          builder: (context, state) => const PantryCookingScreen(),
        ),

        // ── Help & import guides (in-shell so the desktop sidebar stays) ──
        GoRoute(
          path: '/help',
          name: 'help',
          builder: (context, state) => const HelpSupportScreen(),
        ),
        GoRoute(
          path: '/import-guides',
          name: 'import-guides',
          builder: (context, state) => const ImportGuidesScreen(),
        ),

        // ── Substitutions (sidebar visible) ──
        GoRoute(
          path: '/substitutions',
          name: 'substitutions',
          builder: (context, state) => IngredientSubstitutionsScreen(
            initialSearch: state.uri.queryParameters['q'],
          ),
        ),

        // ── Add a printed cookbook by ISBN barcode (sidebar visible) ──
        GoRoute(
          path: '/cookbooks/add-book',
          name: 'cookbook-add-book',
          builder: (context, state) => CookbookIsbnScreen(
            initialIsbn: state.uri.queryParameters['isbn'],
          ),
        ),

        // ── Cookbook edit (sidebar visible) ──
        GoRoute(
          path: '/cookbook/:cookbookId/edit',
          name: 'cookbook-edit',
          builder: (context, state) {
            final cookbookId = state.pathParameters['cookbookId']!;
            return CookbookEditScreen(cookbookId: cookbookId);
          },
        ),

        // ── Community (sidebar visible) ──
        GoRoute(
          path: '/community',
          name: 'community',
          // NoTransitionPage like the other bottom-nav tabs — otherwise this
          // tab's page animates while the others swap instantly, which leaves
          // both screens' FABs on screen during a fast tab switch.
          pageBuilder: (context, state) => const NoTransitionPage(
            child: CommunityScreen(),
          ),
        ),
        GoRoute(
          path: '/community/publish',
          name: 'community-publish',
          builder: (context, state) => CommunityPublishScreen(
            // ?republish=<publicationId> — when present, the publish
            // flow runs in update mode and swaps the final POST for
            // PUT /community/:id/recipes (atomic content replace).
            republishPublicationId: state.uri.queryParameters['republish'],
            // ?recipe=<id> — republish a single-recipe publication from
            // its source recipe (loads it, skips the cookbook picker).
            singleRecipeId: state.uri.queryParameters['recipe'],
            // ?cookbook=<id> — republish a cookbook publication with a
            // known source (pre-selects it, skips the picker).
            republishCookbookId: state.uri.queryParameters['cookbook'],
          ),
        ),
        GoRoute(
          path: '/community/my-publications',
          name: 'community-my-publications',
          builder: (context, state) => const CommunityMyPublicationsScreen(),
        ),
        GoRoute(
          path: '/community/creator/:userId',
          name: 'creator-profile',
          builder: (context, state) {
            final userId = state.pathParameters['userId']!;
            return CreatorProfileScreen(userId: userId);
          },
        ),
        GoRoute(
          path: '/community/:id',
          name: 'community-detail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return CommunityDetailScreen(publicationId: id);
          },
        ),
        GoRoute(
          path: '/community/:id/recipe/:recipe',
          name: 'community-recipe',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            // The recipe's id; older links carry its position instead.
            final ref = state.pathParameters['recipe'] ?? '';
            final index = int.tryParse(ref);
            // The recipe object is passed via extra when navigating from a
            // screen that already has it. URL-only navigation (deep links,
            // a reload, pushReplacement redirects for single-recipe
            // publications) has no extra: fetch the publication and find
            // the recipe by its id. The feed's extra is only a preview of
            // the recipe, shown while the whole of it loads.
            final extra = state.extra;
            final shown = extra is CommunityRecipeRouteExtra
                ? extra
                : (extra is CommunityRecipe ? CommunityRecipeRouteExtra(extra) : null);
            // One that links to other recipes loads them too: the allergy
            // warning is about those as well.
            if (shown != null && shown.complete && shown.recipe.recipeLinks.isEmpty) {
              return CommunityRecipeFullScreen(
                publicationId: id,
                recipe: shown.recipe,
                linked: const AsyncData([]),
              );
            }
            return CommunityRecipeLoaderScreen(
              publicationId: id,
              recipeId: index == null && ref.isNotEmpty ? ref : null,
              recipeIndex: index ?? 0,
              preview: shown?.recipe,
            );
          },
        ),

        // ── Settings (sidebar visible) ──
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/settings/account',
          name: 'account',
          builder: (context, state) => const AccountScreen(),
        ),
        GoRoute(
          path: '/settings/account/blocked',
          name: 'blocked-people',
          builder: (context, state) => const BlockedPeopleScreen(),
        ),
        GoRoute(
          path: '/settings/account/links',
          name: 'shared-links',
          builder: (context, state) => const SharedLinksScreen(),
        ),
        GoRoute(
          path: syncStatusPath,
          name: 'sync-status',
          builder: (context, state) => const SyncStatusScreen(),
        ),
        GoRoute(
          path: autoBackupPath,
          name: 'automatic-backups',
          builder: (context, state) => const AutoBackupScreen(),
        ),
        GoRoute(
          path: safetyCopiesPath,
          name: 'safety-copies',
          builder: (context, state) => const SafetyCopiesScreen(),
        ),
        GoRoute(
          path: '/settings/tags',
          name: 'manage-tags',
          builder: (context, state) => const ManageTagsScreen(),
        ),
        GoRoute(
          path: '/settings/appearance',
          name: 'appearance',
          builder: (context, state) => const AppearanceScreen(),
        ),
        GoRoute(
          path: '/settings/allergies',
          name: 'allergy-settings',
          builder: (context, state) => const AllergySettingsScreen(),
        ),
        GoRoute(
          path: '/settings/ingredient-layout',
          name: 'ingredient-layout',
          builder: (context, state) => const IngredientLayoutSettingsScreen(),
        ),
        GoRoute(
          path: '/settings/nutrition',
          name: 'nutrition-settings',
          builder: (context, state) => const NutritionSettingsScreen(),
        ),
        GoRoute(
          path: homeScreenSettingsPath,
          name: 'home-screen-settings',
          builder: (context, state) => const HomeScreenSettingsScreen(),
        ),
        // Settings > Quick Access became Settings > Home screen.
        GoRoute(
          path: '/settings/quick-access',
          name: 'quick-access-settings',
          builder: (context, state) => const HomeScreenSettingsScreen(),
        ),
        GoRoute(
          path: '/settings/courses',
          name: 'manage-courses',
          builder: (context, state) => const ManageCoursesScreen(),
        ),
        GoRoute(
          path: '/settings/categories',
          name: 'manage-categories',
          builder: (context, state) => const ManageCategoriesScreen(),
        ),
        GoRoute(
          path: '/settings/shopping-categories',
          name: 'manage-shopping-categories',
          builder: (context, state) => const ManageShoppingCategoriesScreen(),
        ),
        GoRoute(
          path: '/settings/trash',
          name: 'trash',
          builder: (context, state) => const TrashScreen(),
        ),
        GoRoute(
          path: '/settings/family',
          name: 'family',
          builder: (context, state) => const FamilyScreen(),
        ),
        GoRoute(
          path: '/settings/notifications',
          name: 'notification-settings',
          builder: (context, state) => const NotificationSettingsScreen(),
        ),
        GoRoute(
          path: '/about',
          name: 'about',
          builder: (context, state) => const AboutScreen(),
        ),
      ],
    ),
  ],
);
