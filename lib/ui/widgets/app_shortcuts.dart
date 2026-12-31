import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/cookbook_provider.dart';
import '../../router/router.dart';
import '../../utils/platform_utils.dart';
import '../shell/app_shell.dart';
import '../shell/shell_navigation.dart';
import 'command_palette.dart';
import 'keycap.dart';
import 'shortcuts_cheat_sheet.dart';
import 'new_recipe_dialog.dart';

/// App-wide keyboard shortcuts (desktop + web; no-op on phones/tablets).
/// The primary modifier is Cmd on macOS and Ctrl elsewhere.
///
///   Cmd/Ctrl+K        Command palette          Cmd/Ctrl+/   Keyboard shortcuts
///   Cmd/Ctrl+N        New recipe (in the selected cookbook)
///   Cmd/Ctrl+F        Search (native desktop only; on web browser keeps Ctrl+F)
///   Cmd/Ctrl+B        Toggle sidebar           Cmd/Ctrl+,   Settings
///   Cmd/Ctrl+1 .. 4   Sidebar destinations, in sidebar order
///                     (Home, Recipes, Planner, Shopping; see [ShellDestination])
class AppShortcuts extends ConsumerWidget {
  final Widget child;
  const AppShortcuts({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // On mobile, skip shortcuts entirely
    if (isMobile) return child;

    return CallbackShortcuts(
      bindings: _buildBindings(context, ref),
      child: Focus(autofocus: true, child: child),
    );
  }

  Map<ShortcutActivator, VoidCallback> _buildBindings(
    BuildContext context,
    WidgetRef ref,
  ) {
    BuildContext navContext() => rootNavigatorKey.currentContext ?? context;

    void go(ShellDestination d) {
      final tab = d.mobileTabIndex;
      if (tab != null) ref.read(currentNavIndexProvider.notifier).state = tab;
      goToDestination(ref, d, context: navContext());
    }

    return {
      primaryShortcut(LogicalKeyboardKey.keyK): () => openCommandPalette(ref),
      primaryShortcut(LogicalKeyboardKey.slash): () =>
          toggleShortcutsCheatSheet(ref),
      primaryShortcut(LogicalKeyboardKey.keyN): () {
        final cookbookId = ref.read(selectedCookbookIdProvider) ?? 'starter';
        showNewRecipeDialog(navContext(), cookbookId);
      },
      // Web: leave Cmd/Ctrl+F to the browser's find-in-page. The palette (Cmd/Ctrl+K)
      // covers quick search there.
      if (!isWeb)
        primaryShortcut(LogicalKeyboardKey.keyF): () =>
            guardedGo(ref, '/search', context: navContext()),
      primaryShortcut(LogicalKeyboardKey.keyB): () =>
          ref.read(sidebarCollapsedProvider.notifier).toggle(),
      primaryShortcut(LogicalKeyboardKey.comma): () =>
          go(ShellDestination.settings),
      // Cmd/Ctrl+[: back (desktop convention). The router's popRoute is what the
      // system back button does: it asks the page first (maybePop), so the
      // recipe editor's PopScope can offer to keep unsaved changes. A plain
      // pop() skipped PopScope and threw the edits away.
      primaryShortcut(LogicalKeyboardKey.bracketLeft): () {
        final ctx = navContext();
        if (GoRouter.maybeOf(ctx)?.canPop() ?? false) {
          GoRouter.of(ctx).routerDelegate.popRoute();
        }
      },
      for (final d in ShellDestination.numbered)
        primaryShortcut(d.shortcutKey!): () => go(d),
    };
  }
}
