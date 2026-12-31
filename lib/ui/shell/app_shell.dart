import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:window_manager/window_manager.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/database_provider.dart';
import '../../providers/subscription_provider.dart';
import '../../providers/navigation_guard_provider.dart';
import '../../providers/update_providers.dart';
import '../../services/auth_service.dart';
import '../../services/background_update.dart' show BackgroundReady;
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../../utils/platform_utils.dart';
import '../../utils/responsive_utils.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/auth_error_message.dart';
import '../widgets/cooking_timer_bar.dart';
import '../widgets/selection_action_bar.dart';
import '../widgets/sign_in_prompt.dart';
import '../widgets/update_banner.dart';
import '../widgets/update_dialog.dart';
import 'desktop_sidebar.dart';
import 'shell_navigation.dart';
// TODO: Kitchen Buddy hidden for now
// import '../widgets/kitchen_buddy/coin_toast_overlay.dart';

/// Provider to track current navigation index
final currentNavIndexProvider = StateProvider<int>((ref) => 0);

/// Bottom-nav badge: total unchecked items across ALL lists (so a full
/// Costco list still nudges you even when you're viewing Safeway).
/// Counts come from shoppingListCountsProvider (in database_provider).
final shoppingBadgeCountProvider = Provider<int>((ref) {
  final counts = ref.watch(shoppingListCountsProvider);
  return counts.maybeWhen(
    data: (m) => m.values.fold<int>(0, (a, b) => a + b),
    orElse: () => 0,
  );
});

class AppShell extends ConsumerStatefulWidget {
  final Widget child;

  /// The shell's own navigator (the tabs and the pages pushed over them).
  /// System back gives its page the first say (Planner and Shopping use it to
  /// clear a multi-selection) before going Home or offering to exit.
  final GlobalKey<NavigatorState>? navigatorKey;

  const AppShell({super.key, required this.child, this.navigatorKey});

  /// How long "Press back again to exit" waits for the second press.
  static const exitConfirmWindow = Duration(seconds: 2);

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WindowListener {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _servicesInitialized = false;
  bool _windowListenerAttached = false;
  bool _closingWindow = false;
  bool _preventCloseActive = false;
  String? _lastLocation;

  /// Running while a second back press on Home would exit the app.
  Timer? _exitWindow;

  @override
  void initState() {
    super.initState();
    if (isDesktop && ref.read(inAppUpdateSupportedProvider)) {
      try {
        windowManager.addListener(this);
        _windowListenerAttached = true;
      } catch (_) {}
      UpdateRestart.endApp = _endAppForUpdate;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _initServices());
  }

  @override
  void dispose() {
    _exitWindow?.cancel();
    if (UpdateRestart.endApp == _endAppForUpdate) {
      UpdateRestart.endApp = null;
    }
    if (_windowListenerAttached) {
      _windowListenerAttached = false;
      try {
        windowManager.removeListener(this);
      } catch (_) {}
      if (_preventCloseActive) {
        _preventCloseActive = false;
        unawaited(_setPreventCloseSafe(false));
      }
    }
    super.dispose();
  }

  Future<void> _setPreventCloseSafe(bool prevent) async {
    try {
      await windowManager.setPreventClose(prevent);
    } catch (_) {}
  }

  Future<void> _destroyWindowSafe() async {
    _preventCloseActive = false;
    await _setPreventCloseSafe(false);
    try {
      await windowManager.destroy();
    } catch (_) {}
  }

  void _syncPreventClose() {
    if (!isDesktop || !_windowListenerAttached || !mounted) return;
    final bg = ref.read(backgroundUpdateProvider);
    final hasReadyAtQuit = bg is BackgroundReady && bg.atQuit;
    final hasEditorGuard = ref.read(unsavedEditorGuardProvider) != null;
    final shouldPrevent = hasReadyAtQuit || hasEditorGuard;
    if (shouldPrevent == _preventCloseActive) return;
    _preventCloseActive = shouldPrevent;
    unawaited(_setPreventCloseSafe(shouldPrevent));
  }

  @override
  Future<void> onWindowClose() async {
    if (!isDesktop || !_windowListenerAttached || _closingWindow) return;
    _closingWindow = true;
    try {
      if (!await confirmDiscardBeforeLeaving(ref)) return;
      await QuitUpdate.run();
      await _destroyWindowSafe();
    } finally {
      _closingWindow = false;
    }
  }

  Future<bool> _endAppForUpdate(Future<void> Function() launch) async {
    if (_closingWindow) return false;
    _closingWindow = true;
    var launched = false;
    try {
      await launch();
      launched = true;
      await _destroyWindowSafe();
      return true;
    } finally {
      if (!launched) _closingWindow = false;
    }
  }

  Future<void> _initServices() async {
    if (_servicesInitialized) return;
    _servicesInitialized = true;

    // main.dart has started both. Each runs once, so these wait for those
    // same runs instead of starting them again (the session used to be
    // checked with the server twice at every launch). Either one that fails
    // still settles, and the listener below is set up all the same.
    await ref.read(authProvider.notifier).initialize();
    await ref.read(subscriptionProvider.notifier).initialize();
    if (!mounted) return;
    if (AuthService.instance.sessionJustEnded) _askToSignInAgain();

    if (ref.read(inAppUpdateSupportedProvider)) {
      ref.listenManual(autoUpdateStartProvider, (prev, next) {
        if (next != null && mounted) {
          ref.read(autoUpdateStartProvider.notifier).set(null);
          showUpdateDialog(context, next, autoStart: true);
        }
      });
      ref.listenManual(backgroundUpdateProvider, (_, _) => _syncPreventClose());
      ref.listenManual(unsavedEditorGuardProvider, (_, _) => _syncPreventClose());

      // Kick desktop updater check & background updater.
      ref.read(updateBannerProvider);
      ref.read(backgroundUpdateProvider);
      _syncPreventClose();

      final pendingAuto = ref.read(autoUpdateStartProvider);
      if (pendingAuto != null && mounted) {
        ref.read(autoUpdateStartProvider.notifier).set(null);
        unawaited(showUpdateDialog(context, pendingAuto, autoStart: true));
      }

      unawaited(() async {
        final last = await ref
            .read(lastUpdateProvider.future)
            .catchError((_) => null);
        if (last != null && mounted) {
          showLastUpdateResult(context, ref, last);
        }
      }());
    }

    ref.listenManual(authProvider, (prev, next) {
      if (next.error == AuthError.sessionEnded) {
        ref.read(subscriptionProvider.notifier).logout();
        if (mounted) _askToSignInAgain();
        return;
      }
      final wasSignedIn = prev?.isSignedIn ?? false;
      final isSignedIn = next.isSignedIn;
      final wasLoading = prev?.isLoading ?? false;

      if (isSignedIn && !wasSignedIn && next.user != null) {
        ref.read(subscriptionProvider.notifier).login(next.user!.id);
        if (mounted) {
          AppSnackbar.success(context, AppLocalizations.of(context)!.authSignedInAs(next.user!.displayName));
        }
      } else if (!isSignedIn && wasSignedIn) {
        ref.read(subscriptionProvider.notifier).logout();
        if (mounted) {
          AppSnackbar.info(context, AppLocalizations.of(context)!.authSignedOut);
        }
      }

      if (next.error != null && !next.isLoading && wasLoading) {
        if (mounted) {
          AppSnackbar.error(context, authErrorMessage(AppLocalizations.of(context)!, next.error!));
          ref.read(authProvider.notifier).clearError();
        }
      }
    });
  }

  /// The server ended the session. Until now the app was simply signed out,
  /// and nobody noticed that nothing synced any more.
  void _askToSignInAgain() => AppSnackbar.errorWithAction(
        context,
        AppLocalizations.of(context)!.sessionEndedMessage,
        actionLabel: AppLocalizations.of(context)!.signIn,
        onAction: () => promptSignIn(context, ref, message: AppLocalizations.of(context)!.sessionEndedMessage),
        duration: const Duration(seconds: 10),
      );

  Future<void> _navigateTo(int index) async {
    // An in-shell recipe editor (desktop / large tablet) publishes a guard so
    // switching tabs prompts to save first instead of silently discarding.
    if (!await confirmDiscardBeforeLeaving(ref)) return;
    if (!mounted) return;
    HapticFeedback.selectionClick();
    ref.read(currentNavIndexProvider.notifier).state = index;
    if (mounted) context.go(MobileTab.values[index].path);
  }

  /// System back (Android) once the router has nothing left to pop: the page
  /// pushed over a tab, a sheet or a dialog all close first, as before. Then
  /// the tab's own page may still hold back (multi-select); otherwise any
  /// tab but Home goes Home, and on Home a second press within
  /// [AppShell.exitConfirmWindow] closes the app.
  Future<void> _onSystemBack() async {
    // The router asks the root navigator once the shell's own has a single
    // page, so a tab page's PopScope would never hear about it otherwise.
    final shellNavigator = widget.navigatorKey?.currentState;
    if (shellNavigator != null && await shellNavigator.maybePop()) return;
    if (!mounted) return;

    if (_lastLocation != MobileTab.home.path) {
      _exitWindow?.cancel();
      _exitWindow = null;
      if (!await confirmDiscardBeforeLeaving(ref)) return;
      if (!mounted) return;
      ref.read(currentNavIndexProvider.notifier).state = MobileTab.home.index;
      context.go(MobileTab.home.path);
      return;
    }

    if (_exitWindow?.isActive ?? false) {
      _exitWindow!.cancel();
      _exitWindow = null;
      AppSnackbar.dismiss(context);
      await SystemNavigator.pop();
      return;
    }
    _exitWindow = Timer(AppShell.exitConfirmWindow, () => _exitWindow = null);
    AppSnackbar.info(
      context,
      AppLocalizations.of(context)!.pressBackAgainToExit,
      duration: AppShell.exitConfirmWindow,
    );
  }

  /// The recipe editor / new-recipe routes render as a full editing surface
  /// (no bottom nav / selection bar), but keep the desktop sidebar.
  bool _isImmersiveRoute(String location) =>
      location.endsWith('/edit') || location.contains('/new-recipe');

  /// Reading a recipe on a phone: its own cook bar takes the tab bar's place
  /// (back returns to the tab it was opened from).
  static final _recipeReading = RegExp(r'^/recipe/[^/]+$');

  @override
  Widget build(BuildContext context) {
    // Phones and tablets: system back never leaves the app from a tab
    // without asking (see _onSystemBack). Desktop keeps the plain behaviour.
    final handlesBack = !Responsive.useExpandedSidebar(context);
    return PopScope(
      canPop: !handlesBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && handlesBack) _onSystemBack();
      },
      child: CookingTimerFrame(child: _buildLayout(context)),
    );
  }

  Widget _buildLayout(BuildContext context) {
    final currentIndex = ref.watch(currentNavIndexProvider);
    final shoppingCount = ref.watch(shoppingBadgeCountProvider);

    // The tab a location belongs to; detail routes (a recipe, search, a
    // cookbook…) keep the tab the user came from lit. Remember the tab of
    // every tab-owned route so detail pages opened from it inherit it.
    final location = GoRouterState.of(context).uri.path;
    final routeTab = MobileTab.forLocation(location);
    final effectiveIndex = routeTab?.index ?? currentIndex;
    if (routeTab != null && routeTab.index != currentIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(currentNavIndexProvider.notifier).state = routeTab.index;
      });
    }

    // Contextual selection bar (published by the selecting screen). It replaces
    // the bottom nav so the two never stack. Clear any stale bar when the route
    // changes — the destination screen re-publishes if it is itself selecting.
    final selectionBar = ref.watch(selectionBarProvider);
    if (_lastLocation != null && _lastLocation != location) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(selectionBarProvider.notifier).state = null;
      });
    }
    _lastLocation = location;

    // Desktop (≥900dp): sidebar + inset content panel. Immersive routes
    // (recipe editor / new recipe) keep the sidebar so editing stays in-shell.
    if (Responsive.useExpandedSidebar(context)) {
      final routeDestination = destinationForLocation(location);
      final lastDestination = ref.watch(lastShellDestinationProvider);
      if (routeDestination != null && routeDestination != lastDestination) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(lastShellDestinationProvider.notifier).state = routeDestination;
          }
        });
      }
      return _DesktopShellLayout(
        scaffoldKey: _scaffoldKey,
        selected: routeDestination ?? lastDestination,
        shoppingCount: shoppingCount,
        selectionBar: _isImmersiveRoute(location) ? null : selectionBar,
        child: widget.child,
      );
    }

    // Compact immersive routes go full-screen (the mobile behaviour, unchanged).
    if (_isImmersiveRoute(location)) {
      return widget.child;
    }

    // Tablet (600–899dp): a slim tab rail on the window chrome tone.
    if (Responsive.useNavRail(context)) {
      return ColoredBox(
        color: context.chromeColor,
        child: Row(
          children: [
            _TabRail(
              currentIndex: effectiveIndex,
              shoppingCount: shoppingCount,
              onSelect: _navigateTo,
            ),
            Expanded(
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border(left: BorderSide(color: context.appColors.hairline)),
                ),
                child: Scaffold(
                  key: _scaffoldKey,
                  body: widget.child,
                  bottomNavigationBar: selectionBar,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Phone: the tab bar (swapped for the selection bar while multi-selecting).
    // Reading a recipe hides it; the recipe's cook bar sits at the foot
    // instead, and gets the system inset since there is no bar below it.
    final reading = selectionBar == null && _recipeReading.hasMatch(location);
    return Scaffold(
      key: _scaffoldKey,
      body: widget.child,
      bottomNavigationBar: reading
          ? null
          : AnimatedSwitcher(
              duration: Motion.base,
              switchInCurve: Motion.emphasized,
              switchOutCurve: Motion.standard,
              transitionBuilder: (child, animation) => SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                    .animate(animation),
                child: child,
              ),
              child: selectionBar != null
                  ? KeyedSubtree(
                      key: const ValueKey('selection-bar'),
                      child: selectionBar,
                    )
                  : KeyedSubtree(
                      key: const ValueKey('nav-bar'),
                      child: _TabBar(
                        currentIndex: effectiveIndex,
                        shoppingCount: shoppingCount,
                        onSelect: _navigateTo,
                      ),
                    ),
            ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// PHONE TAB BAR / TABLET TAB RAIL — the same five tabs, on the chrome tone
// ═══════════════════════════════════════════════════════════════════

/// Phone bottom navigation: five labelled tabs on the window chrome tone
/// under a hairline, the selected tab marked by an accent icon on a soft
/// pill. The shopping tab carries the unchecked-item count.
class _TabBar extends StatelessWidget {
  final int currentIndex;
  final int shoppingCount;
  final ValueChanged<int> onSelect;

  const _TabBar({
    required this.currentIndex,
    required this.shoppingCount,
    required this.onSelect,
  });

  static const double height = 64;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.chromeColor,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              for (final tab in MobileTab.values)
                Expanded(
                  child: _TabItem(
                    tab: tab,
                    selected: tab.index == currentIndex,
                    badge: tab == MobileTab.shopping ? shoppingCount : 0,
                    onTap: () => onSelect(tab.index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tablet navigation (600–899dp): the same tabs stacked in a slim rail, with
/// the app mark and search on top and More at the foot (where the desktop
/// sidebar keeps Settings).
class _TabRail extends StatelessWidget {
  final int currentIndex;
  final int shoppingCount;
  final ValueChanged<int> onSelect;

  const _TabRail({
    required this.currentIndex,
    required this.shoppingCount,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    Widget item(MobileTab tab) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xxs),
      child: SizedBox(
        height: 60,
        child: _TabItem(
          tab: tab,
          selected: tab.index == currentIndex,
          badge: tab == MobileTab.shopping ? shoppingCount : 0,
          onTap: () => onSelect(tab.index),
        ),
      ),
    );
    return SizedBox(
      width: 84,
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          right: false,
          child: Column(
            children: [
              const SizedBox(height: Space.lg),
              ClipRRect(
                borderRadius: Radii.mdAll,
                child: Image.asset('assets/images/icon.png', width: 34, height: 34),
              ),
              const SizedBox(height: Space.md),
              IconButton(
                icon: Icon(Icons.search_rounded, color: c.textSecondary),
                tooltip: l10n.searchRecipes,
                onPressed: () => context.push('/search'),
              ),
              const SizedBox(height: Space.sm),
              for (final tab in MobileTab.values)
                if (tab != MobileTab.more) item(tab),
              const Spacer(),
              item(MobileTab.more),
              const SizedBox(height: Space.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final MobileTab tab;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  const _TabItem({
    required this.tab,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  /// The bar has room for five short words: like the system's own tab bars, it
  /// grows with the text only so far.
  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Builder(builder: _buildItem),
      );

  Widget _buildItem(BuildContext context) {
    final c = context.appColors;
    final label = tab.label(AppLocalizations.of(context)!);
    Widget icon = Icon(
      selected ? tab.selectedIcon : tab.icon,
      size: 22,
      color: selected ? c.accentText : c.textTertiary,
    );
    if (badge > 0) {
      icon = Badge(
        label: Text(badge > 99 ? '99+' : '$badge'),
        backgroundColor: c.accent,
        textColor: c.onAccent,
        offset: const Offset(10, -6),
        textStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        child: icon,
      );
    }
    return Semantics(
      selected: selected,
      button: true,
      label: badge > 0 ? '$label, $badge' : label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        hoverColor: c.hoverFill,
        borderRadius: Radii.lgAll,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: Motion.base,
              curve: Motion.standard,
              width: selected ? 56 : 40,
              height: 30,
              decoration: BoxDecoration(
                color: selected ? c.selectedFill : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: Alignment.center,
              child: icon,
            ),
            const SizedBox(height: Space.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.1,
                letterSpacing: 0.1,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? c.textPrimary : c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// DESKTOP SHELL: sidebar + Kitchen Table inset content page (>=900dp)
// ═══════════════════════════════════════════════════════════════════

/// The Kitchen Table desktop frame: the sidebar sits on the quiet desktop
/// chrome tone and the page renders inside a lighter inset sheet with a
/// rounded top-left corner (Radius.circular(16)). Publishes the real content
/// width ([ShellMetrics]) and applies [AppTheme.forDesktopPage] inside the
/// page so every desktop screen uses the lighter page and soft well surfaces
/// while phone and tablet layouts stay untouched.
class _DesktopShellLayout extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final ShellDestination? selected;
  final int shoppingCount;
  final Widget? selectionBar;
  final Widget child;

  const _DesktopShellLayout({
    required this.scaffoldKey,
    required this.selected,
    required this.shoppingCount,
    required this.selectionBar,
    required this.child,
  });

  static const BorderRadius _pageRadius = BorderRadius.only(
    topLeft: Radius.circular(DesktopMetrics.pageCornerRadius),
  );

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);
    final c = context.appColors;
    final pageTheme = AppTheme.forDesktopPage(baseTheme);
    final isDark = baseTheme.brightness == Brightness.dark;
    return ColoredBox(
      color: context.desktopChromeColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DesktopSidebar(selected: selected, shoppingCount: shoppingCount),
          Expanded(
            child: DecoratedBox(
              key: const ValueKey('desktop-content-page'),
              decoration: BoxDecoration(
                color: c.desktopPage,
                borderRadius: _pageRadius,
                boxShadow: [
                  BoxShadow(
                    color: baseTheme.colorScheme.shadow.withValues(
                      alpha: isDark ? 0.35 : 0.08,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: _pageRadius,
                child: Theme(
                  data: pageTheme,
                  child: LayoutBuilder(
                    builder: (context, constraints) => ShellMetrics(
                      contentWidth: constraints.maxWidth,
                      child: Scaffold(
                        key: scaffoldKey,
                        backgroundColor: pageTheme.scaffoldBackgroundColor,
                        body: Column(
                          children: [
                            const UpdateBanner(),
                            Expanded(
                              child: Stack(
                                children: [
                                  Positioned.fill(child: child),
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: Space.lg,
                                    child: Center(
                                      child: AnimatedSwitcher(
                                        duration: Motion.base,
                                        switchInCurve: Motion.emphasized,
                                        switchOutCurve: Motion.standard,
                                        transitionBuilder: (child, animation) =>
                                            FadeTransition(
                                              opacity: animation,
                                              child: SlideTransition(
                                                position: Tween<Offset>(
                                                  begin: const Offset(0, 0.4),
                                                  end: Offset.zero,
                                                ).animate(animation),
                                                child: child,
                                              ),
                                            ),
                                        child: selectionBar ??
                                            const SizedBox.shrink(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

