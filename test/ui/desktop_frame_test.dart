import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/data/app_enums.dart';
import 'package:recipespellbook/database/database.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:recipespellbook/providers/auth_provider.dart';
import 'package:recipespellbook/providers/cookbook_provider.dart';
import 'package:recipespellbook/providers/database_provider.dart';
import 'package:recipespellbook/providers/navigation_guard_provider.dart';
import 'package:recipespellbook/providers/subscription_provider.dart';
import 'package:recipespellbook/theme/app_colors.dart';
import 'package:recipespellbook/theme/app_theme.dart';
import 'package:recipespellbook/theme/meal_color_palette.dart';
import 'package:recipespellbook/ui/shell/app_shell.dart';
import 'package:recipespellbook/ui/shell/desktop_sidebar.dart';
import 'package:recipespellbook/ui/shell/desktop_title_bar.dart';
import 'package:recipespellbook/ui/shell/shell_navigation.dart';
import 'package:recipespellbook/ui/widgets/command_palette.dart';
import 'package:recipespellbook/ui/widgets/shortcuts_cheat_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoAuth extends AuthNotifier {
  _NoAuth(super.ref);

  @override
  Future<void> initialize() async {}
}

class _NoSubscription extends SubscriptionNotifier {
  @override
  Future<void> initialize() async {}
}

Cookbook _cookbook(String id, String name) => Cookbook(
  id: id,
  name: name,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

Recipe _recipe(String id, String cookbookId, String title, {bool favorite = false}) => Recipe(
  id: id,
  cookbookId: cookbookId,
  title: title,
  isFavorite: favorite,
  isPinned: false,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

GoRouter _buildRouter() {
  final rootKey = GlobalKey<NavigatorState>();
  final shellKey = GlobalKey<NavigatorState>();
  NoTransitionPage<void> page(String label) => NoTransitionPage(
    child: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: Text(
            label,
            key: ValueKey('page-$label'),
          ),
        ),
      ),
    ),
  );
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/',
    routes: [
      ShellRoute(
        navigatorKey: shellKey,
        builder: (context, state, child) =>
            AppShell(navigatorKey: shellKey, child: child),
        routes: [
          GoRoute(path: '/', pageBuilder: (_, _) => page('HomePage')),
          GoRoute(path: '/recipes', pageBuilder: (_, _) => page('RecipesPage')),
          GoRoute(
            path: '/recipes/favorites',
            pageBuilder: (_, _) => page('FavoritesPage'),
          ),
          GoRoute(path: '/planner', pageBuilder: (_, _) => page('PlannerPage')),
          GoRoute(
            path: '/shopping',
            pageBuilder: (_, _) => page('ShoppingPage'),
          ),
          GoRoute(
            path: '/pantry-cooking',
            pageBuilder: (_, _) => page('PantryPage'),
          ),
          GoRoute(
            path: '/community',
            pageBuilder: (_, _) => page('CommunityPage'),
          ),
          GoRoute(
            path: '/cookbooks',
            pageBuilder: (_, _) => page('CookbooksPage'),
          ),
          GoRoute(
            path: '/cookbook/new/edit',
            pageBuilder: (_, _) => page('NewCookbookPage'),
          ),
          GoRoute(path: '/help', pageBuilder: (_, _) => page('HelpPage')),
          GoRoute(
            path: '/settings',
            pageBuilder: (_, _) => page('SettingsPage'),
          ),
          GoRoute(
            path: '/settings/account',
            pageBuilder: (_, _) => page('AccountPage'),
          ),
        ],
      ),
    ],
  );
}

Future<({GoRouter router, ProviderContainer container})> _pumpDesktopApp(
  WidgetTester tester, {
  required Size size,
  ThemeData? theme,
  bool includeTitleBar = true,
  List<Cookbook>? cookbooks,
  List<Recipe>? recipes,
  int shoppingCount = 3,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});

  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('window_manager'),
    (call) async => call.method == 'isMaximized' ? false : null,
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      null,
    ),
  );

  final books = cookbooks ??
      [
        _cookbook('starter', 'My Recipes'),
        _cookbook('baking', 'Weekend Baking'),
      ];
  final allRecs = recipes ??
      [
        _recipe('r1', 'starter', 'Lemon Pasta', favorite: true),
        _recipe('r2', 'starter', 'Tomato Soup', favorite: false),
        _recipe('r3', 'baking', 'Sourdough Loaf', favorite: true),
      ];
  final favs = allRecs.where((r) => r.isFavorite).toList();

  final router = _buildRouter();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authProvider.overrideWith(_NoAuth.new),
        subscriptionProvider.overrideWith((ref) => _NoSubscription()),
        shoppingBadgeCountProvider.overrideWithValue(shoppingCount),
        cookbooksProvider.overrideWith((ref) => Stream.value(books)),
        allRecipesProvider.overrideWith((ref) => Stream.value(allRecs)),
        favoriteRecipesProvider.overrideWith((ref) => Stream.value(favs)),
        recentRecipesProvider.overrideWith((ref) => Stream.value(const [])),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: theme ?? AppTheme.lightTheme(AppColorTheme.spellbook),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) {
          Widget w = child!;
          if (includeTitleBar) {
            w = DesktopWindowFrame(child: w);
          }
          return ShortcutsCheatSheetHost(child: CommandPaletteHost(child: w));
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(AppShell)),
  );
  return (router: router, container: container);
}

void main() {
  group('Kitchen Table colors and contrast across all themes', () {
    void verifyDesktopTheme(String name, ThemeData base) {
      final pageTheme = AppTheme.forDesktopPage(base);
      final c = base.roles;
      final dc = pageTheme.roles;

      void atLeast(double min, String what, Color fg, Color bg) => expect(
        contrastRatio(fg, bg),
        greaterThanOrEqualTo(min),
        reason: '$name: $what',
      );

      expect(pageTheme.scaffoldBackgroundColor, c.desktopPage, reason: name);
      expect(pageTheme.cardTheme.color, c.desktopWell, reason: name);
      expect(dc.surface, c.desktopPage, reason: name);
      expect(dc.card, c.desktopWell, reason: name);

      // Every desktop surface tier must keep text, accent text, outline and
      // focus ring readable.
      for (final ground in [
        c.desktopChrome,
        c.desktopPage,
        c.desktopWell,
        c.desktopRaised,
      ]) {
        atLeast(4.5, 'textPrimary', dc.textPrimary, ground);
        atLeast(4.5, 'textSecondary', dc.textSecondary, ground);
        atLeast(4.5, 'textTertiary', dc.textTertiary, ground);
        atLeast(4.5, 'accentText', dc.accentText, ground);
        atLeast(4.5, 'destructive', dc.destructive, ground);
        atLeast(3.0, 'outline', dc.outline, ground);
        atLeast(3.0, 'positive', dc.positive, ground);
      }
      atLeast(3.0, 'focusBorder on page', dc.focusBorder, c.desktopPage);
      atLeast(3.0, 'focusBorder on well', dc.focusBorder, c.desktopWell);
      atLeast(3.0, 'focusBorder on raised', dc.focusBorder, c.desktopRaised);
      atLeast(4.5, 'onAccent on accent', dc.onAccent, dc.accent);

      // Meal colors meet WCAG AA (>= 4.5:1) against onMeal in light and dark.
      atLeast(4.5, 'breakfast onMeal', c.onMeal, c.mealBreakfast);
      atLeast(4.5, 'lunch onMeal', c.onMeal, c.mealLunch);
      atLeast(4.5, 'dinner onMeal', c.onMeal, c.mealDinner);
    }

    test('warm spellbook light and dark match Kitchen Table tokens', () {
      final light = AppTheme.lightTheme(AppColorTheme.spellbook).roles;
      expect(light.desktopPage, const Color(0xFFFFF6EE));
      expect(light.desktopWell, const Color(0xFFFCEEDE));
      expect(
        light.desktopChrome.computeLuminance(),
        lessThan(light.desktopWell.computeLuminance()),
      );
      expect(light.mealBreakfast, const Color(0xFF8A5B00));
      expect(light.mealLunch, const Color(0xFF0B6F67));
      expect(light.mealDinner, const Color(0xFFA8431F));

      final dark = AppTheme.darkTheme(AppColorTheme.spellbook).roles;
      expect(dark.desktopChrome, const Color(0xFF131110));
      expect(
        dark.desktopPage.computeLuminance(),
        greaterThan(dark.desktopChrome.computeLuminance()),
      );
      expect(
        dark.desktopWell.computeLuminance(),
        greaterThan(dark.desktopPage.computeLuminance()),
      );
      expect(dark.mealBreakfast, const Color(0xFF7D5300));
      expect(dark.mealLunch, const Color(0xFF0A625B));
      expect(dark.mealDinner, const Color(0xFF963B1B));
    });

    test('all 11 built-in themes + custom theme pass desktop contrast in light and dark', () {
      for (final t in AppColorTheme.values) {
        verifyDesktopTheme('${t.name} light', AppTheme.lightTheme(t));
        verifyDesktopTheme('${t.name} dark', AppTheme.darkTheme(t));
      }

      const customPicks = [
        (Color(0xFFFFFFFF), Color(0xFFFFEB3B)),
        (Color(0xFFFFF59D), Color(0xFFFFC107)),
        (Color(0xFF000000), Color(0xFF1A237E)),
        (Color(0xFF263238), Color(0xFF37474F)),
      ];
      for (final (bg, primary) in customPicks) {
        final dark = bg.computeLuminance() < 0.5;
        final palette = ThemePalette.deriveFrom(
          bg: bg,
          primary: primary,
          accent: primary,
          isDark: dark,
        );
        final theme = dark
            ? AppTheme.darkTheme(AppColorTheme.custom, customPalette: palette)
            : AppTheme.lightTheme(AppColorTheme.custom, customPalette: palette);
        verifyDesktopTheme('custom $bg', theme);
      }
    });

    test('MealPalette covers all meal types with >= 4.5:1 onMeal contrast', () {
      for (final brightness in Brightness.values) {
        for (final type in [
          'breakfast',
          'lunch',
          'dinner',
          'snack',
          'appetizer',
          'dessert',
          'other',
        ]) {
          final bg = MealPalette.colorFor(type, brightness);
          final fg = MealPalette.onMealFor(bg, brightness);
          expect(
            contrastRatio(fg, bg),
            greaterThanOrEqualTo(4.5),
            reason: '$brightness $type',
          );
        }
      }
    });
  });

  group('Unified desktop title bar', () {
    testWidgets('height is 52, search pill opens command palette, Add recipe present', (tester) async {
      final app = await _pumpDesktopApp(tester, size: const Size(1280, 800));
      expect(kDesktopTitleBarHeight, 52);
      expect(tester.getSize(find.byType(DesktopTitleBar)).height, 52);
      expect(find.text('Recipe Spellbook'), findsOneWidget);
      expect(find.byKey(const ValueKey('desktop-title-add-recipe')), findsOneWidget);
      expect(find.text('Add recipe'), findsOneWidget);

      // Clicking search pill opens the Command Palette.
      expect(app.container.read(commandPaletteOpenProvider), isFalse);
      await tester.tap(find.byKey(const ValueKey('desktop-title-search-pill')));
      await tester.pumpAndSettle();
      expect(app.container.read(commandPaletteOpenProvider), isTrue);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('works safely in tests without window_manager mock or GoRouter', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.darkTheme(AppColorTheme.spellbook),
            builder: (context, child) => DesktopWindowFrame(child: child!),
            home: const Scaffold(body: Center(child: Text('Body'))),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(DesktopTitleBar)).height, 52);

      // Tapping brand, add recipe, and window controls must not throw.
      await tester.tap(find.byKey(const ValueKey('desktop-title-brand')));
      await tester.tap(find.byKey(const ValueKey('desktop-title-add-recipe')));
      await tester.tap(find.byIcon(Icons.remove_rounded));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Kitchen Table desktop sidebar, widths and navigation', () {
    testWidgets('232px at 1280px with 6 main places, Favorites, cookbooks and footer', (tester) async {
      final app = await _pumpDesktopApp(tester, size: const Size(1280, 800));
      expect(tester.getSize(find.byType(DesktopSidebar)).width, 232);

      // Inset content page has rounded top-left corner (Radius.circular(16)).
      final pageBox = tester.widget<DecoratedBox>(
        find.byKey(const ValueKey('desktop-content-page')),
      );
      final decoration = pageBox.decoration as BoxDecoration;
      expect(
        decoration.borderRadius,
        const BorderRadius.only(topLeft: Radius.circular(16)),
      );
      expect(
        decoration.color,
        AppTheme.lightTheme(AppColorTheme.spellbook).roles.desktopPage,
      );

      // Verify vertical order of the 6 main places.
      final yHome = tester.getTopLeft(find.byKey(const ValueKey('sidebar-nav-home'))).dy;
      final yRecipes = tester.getTopLeft(find.byKey(const ValueKey('sidebar-nav-allRecipes'))).dy;
      final yPlanner = tester.getTopLeft(find.byKey(const ValueKey('sidebar-nav-planner'))).dy;
      final yShopping = tester.getTopLeft(find.byKey(const ValueKey('sidebar-nav-shopping'))).dy;
      final yPantry = tester.getTopLeft(find.byKey(const ValueKey('sidebar-nav-pantry'))).dy;
      final yCommunity = tester.getTopLeft(find.byKey(const ValueKey('sidebar-nav-community'))).dy;
      expect(yHome, lessThan(yRecipes));
      expect(yRecipes, lessThan(yPlanner));
      expect(yPlanner, lessThan(yShopping));
      expect(yShopping, lessThan(yPantry));
      expect(yPantry, lessThan(yCommunity));

      // Cookbooks section header, "+" button, Favorites with count, and cookbooks list.
      expect(find.byKey(const ValueKey('sidebar-cookbooks-add')), findsOneWidget);
      expect(find.byKey(const ValueKey('sidebar-favorites-row')), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.byKey(const ValueKey('sidebar-cookbook-starter')), findsOneWidget);
      expect(find.text('My Recipes'), findsOneWidget);
      expect(find.byKey(const ValueKey('sidebar-cookbook-baking')), findsOneWidget);
      expect(find.text('Weekend Baking'), findsOneWidget);

      // Footer items.
      expect(find.byKey(const ValueKey('sidebar-nav-help')), findsOneWidget);
      expect(find.byKey(const ValueKey('sidebar-nav-settings')), findsOneWidget);
      expect(find.byKey(const ValueKey('sidebar-account-row')), findsOneWidget);

      // Tapping Favorites goes to /recipes/favorites.
      await tester.tap(find.byKey(const ValueKey('sidebar-favorites-row')));
      await tester.pumpAndSettle();
      expect(app.router.routerDelegate.currentConfiguration.uri.path, '/recipes/favorites');

      // Tapping a cookbook selects it and goes to /recipes.
      await tester.tap(find.byKey(const ValueKey('sidebar-cookbook-baking')));
      await tester.pumpAndSettle();
      expect(app.container.read(selectedCookbookIdProvider), 'baking');
      expect(app.router.routerDelegate.currentConfiguration.uri.path, '/recipes');

      // Tapping "+" shows New cookbook and Join with invite link.
      await tester.tap(find.byKey(const ValueKey('sidebar-cookbooks-add')));
      await tester.pumpAndSettle();
      expect(find.text('New cookbook'), findsOneWidget);
      expect(find.text('Join with invite link'), findsOneWidget);
    });

    testWidgets('collapsing to 84px keeps compact labels under icons and hides Cookbooks', (tester) async {
      await _pumpDesktopApp(tester, size: const Size(1280, 800));
      expect(tester.getSize(find.byType(DesktopSidebar)).width, 232);

      // Click the title bar sidebar collapse button.
      await tester.tap(find.byKey(const ValueKey('desktop-title-sidebar-toggle')));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(DesktopSidebar)).width, 84);
      // Labels stay visible underneath icons (not icon-only).
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sidebar-nav-home')),
          matching: find.text('Home'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sidebar-nav-planner')),
          matching: find.text('Planner'),
        ),
        findsOneWidget,
      );
      // Cookbooks list and brand title hide cleanly.
      expect(find.byKey(const ValueKey('sidebar-favorites-row')), findsNothing);
      expect(find.byKey(const ValueKey('sidebar-cookbook-baking')), findsNothing);
      expect(find.text('Recipe Spellbook'), findsNothing);
    });

    testWidgets('auto-narrows to 84px at 1100px and toggles open to 232px on demand', (tester) async {
      await _pumpDesktopApp(tester, size: const Size(1100, 760));
      expect(tester.getSize(find.byType(DesktopSidebar)).width, 84);
      expect(find.byKey(const ValueKey('sidebar-cookbook-baking')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sidebar-nav-recipes')),
          matching: find.text('Recipes'),
        ),
        findsNothing, // key is sidebar-nav-allRecipes
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sidebar-nav-allRecipes')),
          matching: find.text('Recipes'),
        ),
        findsOneWidget,
      );

      // Explicit toggle opens the sidebar to 232px even at 1100px.
      await tester.tap(find.byKey(const ValueKey('desktop-title-sidebar-toggle')));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(DesktopSidebar)).width, 232);
      expect(find.byKey(const ValueKey('sidebar-cookbook-baking')), findsOneWidget);
    });

    testWidgets('renders cleanly in dark theme at 960x640 narrow desktop', (tester) async {
      await _pumpDesktopApp(
        tester,
        size: const Size(960, 640),
        theme: AppTheme.darkTheme(AppColorTheme.spellbook),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(DesktopSidebar)).width, 84);
      expect(tester.getSize(find.byType(DesktopTitleBar)).height, 52);
    });

    testWidgets('sidebar cookbook tap leaves selectedCookbookId unchanged when discard guard cancels', (tester) async {
      final app = await _pumpDesktopApp(tester, size: const Size(1280, 800));
      expect(app.container.read(selectedCookbookIdProvider), 'starter');

      // Cancelling the unsaved-editor guard must not mutate selectedCookbookId.
      app.container.read(unsavedEditorGuardProvider.notifier).state =
          () async => false;
      await tester.tap(find.byKey(const ValueKey('sidebar-cookbook-baking')));
      await tester.pumpAndSettle();
      expect(app.container.read(selectedCookbookIdProvider), 'starter');
      expect(find.byKey(const ValueKey('page-HomePage')), findsOneWidget);

      // Confirming the guard switches cookbook and navigates to Recipes.
      app.container.read(unsavedEditorGuardProvider.notifier).state =
          () async => true;
      await tester.tap(find.byKey(const ValueKey('sidebar-cookbook-baking')));
      await tester.pumpAndSettle();
      expect(app.container.read(selectedCookbookIdProvider), 'baking');
      expect(find.byKey(const ValueKey('page-RecipesPage')), findsOneWidget);
    });
  });

  group('Shortcuts numbering', () {
    test('Planner is 3 and Shopping is 4 in ShellDestination.numbered', () {
      expect(ShellDestination.numbered, [
        ShellDestination.home,
        ShellDestination.allRecipes,
        ShellDestination.planner,
        ShellDestination.shopping,
      ]);
      expect(ShellDestination.home.shortcutLabel, '1');
      expect(ShellDestination.allRecipes.shortcutLabel, '2');
      expect(ShellDestination.planner.shortcutLabel, '3');
      expect(ShellDestination.shopping.shortcutLabel, '4');
      expect(ShellDestination.planner.shortcutKey, LogicalKeyboardKey.digit3);
      expect(ShellDestination.shopping.shortcutKey, LogicalKeyboardKey.digit4);
    });

    testWidgets('shortcuts cheat sheet lists updated Planner=3, Shopping=4, and Your week=J', (tester) async {
      final app = await _pumpDesktopApp(tester, size: const Size(1280, 800));
      app.container.read(shortcutsCheatSheetOpenProvider.notifier).state = true;
      await tester.pumpAndSettle();

      expect(find.text('Ctrl+3'), findsOneWidget);
      expect(find.text('Ctrl+4'), findsOneWidget);
      expect(find.text('Ctrl+B'), findsOneWidget);
      expect(find.text('Ctrl+J'), findsOneWidget);
    });
  });

  group('Phone and tablet layouts stay untouched', () {
    testWidgets('phone (<600px) keeps bottom tab bar and base page surface', (tester) async {
      final baseTheme = AppTheme.lightTheme(AppColorTheme.spellbook);
      await _pumpDesktopApp(
        tester,
        size: const Size(400, 860),
        theme: baseTheme,
        includeTitleBar: false,
      );
      expect(find.byType(DesktopSidebar), findsNothing);
      expect(find.byKey(const ValueKey('desktop-content-page')), findsNothing);
      // Base scaffold color on phone remains #FCEEDE (not desktop #FFF6EE).
      final pageContext = tester.element(find.byKey(const ValueKey('page-HomePage')));
      expect(Theme.of(pageContext).scaffoldBackgroundColor, const Color(0xFFFCEEDE));
      expect(Theme.of(pageContext).cardTheme.color, const Color(0xFFFFF6EE));
    });

    testWidgets('tablet (600-899px) keeps 84px tab rail and base page surface', (tester) async {
      final baseTheme = AppTheme.lightTheme(AppColorTheme.spellbook);
      await _pumpDesktopApp(
        tester,
        size: const Size(760, 1000),
        theme: baseTheme,
        includeTitleBar: false,
      );
      expect(find.byType(DesktopSidebar), findsNothing);
      expect(find.byKey(const ValueKey('desktop-content-page')), findsNothing);
      final pageContext = tester.element(find.byKey(const ValueKey('page-HomePage')));
      expect(Theme.of(pageContext).scaffoldBackgroundColor, const Color(0xFFFCEEDE));
      expect(Theme.of(pageContext).cardTheme.color, const Color(0xFFFFF6EE));
    });
  });
}
