import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/cookbook_provider.dart';
import '../../router/router.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/platform_utils.dart';
import '../widgets/command_palette.dart';
import '../widgets/keycap.dart';
import '../widgets/new_recipe_dialog.dart';
import '../widgets/update_pill.dart';
import 'shell_navigation.dart';

/// Height of the unified Kitchen Table desktop title bar.
const double kDesktopTitleBarHeight = DesktopMetrics.titleBarHeight;

/// Width kept clear on macOS for the native traffic-light buttons.
const double _kMacTrafficLightInset = 76;

/// Unified Kitchen Table window title bar drawn in the desktop chrome tone so
/// it reads as one continuous frame with the sidebar.
///
///  * Left: macOS traffic-light clearance (76 px), app icon + brand title
///    (tapping goes Home; brand label hides when sidebar is collapsed), and the
///    sidebar collapse toggle (Ctrl+B / Cmd+B).
///  * Center: clickable search trigger pill with Ctrl+K / Cmd+K keycap that
///    opens the Command Palette.
///  * Right: primary accent "Add recipe" button (Ctrl+N / Cmd+N) plus themed
///    minimize / maximize / close controls on Windows and Linux.
///  * Empty areas act as window drag regions with double-click to maximize.
class DesktopTitleBar extends ConsumerStatefulWidget {
  const DesktopTitleBar({super.key});

  @override
  ConsumerState<DesktopTitleBar> createState() => _DesktopTitleBarState();
}

class _DesktopTitleBarState extends ConsumerState<DesktopTitleBar>
    with WindowListener {
  bool _maximized = false;

  @override
  void initState() {
    super.initState();
    try {
      windowManager.addListener(this);
    } catch (_) {}
    _syncMaximized();
  }

  @override
  void dispose() {
    try {
      windowManager.removeListener(this);
    } catch (_) {}
    super.dispose();
  }

  Future<void> _syncMaximized() async {
    try {
      final m = await windowManager.isMaximized();
      if (mounted && m != _maximized) setState(() => _maximized = m);
    } catch (_) {}
  }

  @override
  void onWindowMaximize() {
    if (mounted) setState(() => _maximized = true);
  }

  @override
  void onWindowUnmaximize() {
    if (mounted) setState(() => _maximized = false);
  }

  Future<void> _toggleMaximize() async {
    try {
      if (await windowManager.isMaximized()) {
        await windowManager.unmaximize();
      } else {
        await windowManager.maximize();
      }
    } catch (_) {}
  }

  void _startDragging() {
    try {
      windowManager.startDragging();
    } catch (_) {}
  }

  void _minimize() {
    try {
      windowManager.minimize();
    } catch (_) {}
  }

  void _close() {
    try {
      windowManager.close();
    } catch (_) {}
  }

  void _goHome() {
    goToDestination(ref, ShellDestination.home, context: context);
  }

  void _openNewRecipe() {
    final navCtx = rootNavigatorKey.currentContext ??
        (Navigator.maybeOf(context) != null ? context : null);
    if (navCtx == null || !navCtx.mounted) return;
    final cookbookId = ref.read(selectedCookbookIdProvider) ?? 'starter';
    showNewRecipeDialog(navCtx, cookbookId);
  }

  String _shortcut(BuildContext context, AppLocalizations? l10n, String key) {
    if (l10n != null) return shortcutLabel(context, key);
    return usesCommandKey ? '⌘$key' : 'Ctrl+$key';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final windowWidth = MediaQuery.sizeOf(context).width;
    final collapsed = isSidebarCollapsed(ref, windowWidth);
    final appTitle = l10n?.appTitle ?? 'Recipe Spellbook';
    final searchPrompt = l10n?.paletteHint ?? 'Search recipes and commands...';
    final addLabel = l10n?.recipeAdd ?? 'Add recipe';
    final toggleTooltip = collapsed
        ? (l10n?.sidebarExpand ?? 'Expand sidebar')
        : (l10n?.sidebarCollapse ?? 'Collapse sidebar');

    final bShortcut = _shortcut(context, l10n, 'B');
    final kShortcut = _shortcut(context, l10n, 'K');
    final nShortcut = _shortcut(context, l10n, 'N');

    // Mounted in MaterialApp.builder, above any Scaffold. The Material gives
    // all text a proper DefaultTextStyle (no fallback yellow underline).
    return Material(
      color: context.desktopChromeColor,
      child: SizedBox(
        height: kDesktopTitleBarHeight,
        child: Row(
          children: [
            if (isMacOS)
              const SizedBox(width: _kMacTrafficLightInset)
            else
              const SizedBox(width: 14),
            _BrandButton(
              collapsed: collapsed,
              title: appTitle,
              onTap: _goHome,
            ),
            const SizedBox(width: Space.xs),
            _TitleIconButton(
              key: const ValueKey('desktop-title-sidebar-toggle'),
              icon: Icons.view_sidebar_outlined,
              tooltip: withShortcut(toggleTooltip, bShortcut),
              onTap: () => ref.read(sidebarCollapsedProvider.notifier).toggle(),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final pillWidth =
                      (constraints.maxWidth - Space.md * 2).clamp(0.0, 460.0);
                  Widget dragRegion(Key key) => GestureDetector(
                    key: key,
                    behavior: HitTestBehavior.opaque,
                    onDoubleTap: _toggleMaximize,
                    onPanStart: (_) => _startDragging(),
                    child: const SizedBox(height: kDesktopTitleBarHeight),
                  );
                  return Row(
                    children: [
                      Expanded(
                        child: dragRegion(
                          const ValueKey('desktop-title-drag-region-left'),
                        ),
                      ),
                      if (pillWidth >= 140)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.md,
                          ),
                          child: SizedBox(
                            width: pillWidth,
                            child: _SearchTriggerPill(
                              key: const ValueKey('desktop-title-search-pill'),
                              prompt: searchPrompt,
                              shortcut: kShortcut,
                              onTap: () => openCommandPalette(ref),
                            ),
                          ),
                        ),
                      Expanded(
                        child: dragRegion(
                          const ValueKey('desktop-title-drag-region-right'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const UpdatePill(),
            _AddRecipeButton(
              key: const ValueKey('desktop-title-add-recipe'),
              label: addLabel,
              tooltip: withShortcut(addLabel, nShortcut),
              onTap: _openNewRecipe,
            ),
            if (!isMacOS) ...[
              const SizedBox(width: Space.sm),
              _WindowButton(
                icon: Icons.remove_rounded,
                tooltip: l10n?.windowMinimize ?? 'Minimize',
                onTap: _minimize,
              ),
              _WindowButton(
                icon: _maximized
                    ? Icons.filter_none_rounded
                    : Icons.crop_square_rounded,
                iconSize: _maximized ? 13 : 15,
                tooltip: _maximized
                    ? (l10n?.windowRestore ?? 'Restore')
                    : (l10n?.windowMaximize ?? 'Maximize'),
                onTap: _toggleMaximize,
              ),
              _WindowButton(
                icon: Icons.close_rounded,
                tooltip: l10n?.windowClose ?? 'Close',
                isClose: true,
                onTap: _close,
              ),
            ] else
              const SizedBox(width: Space.md),
          ],
        ),
      ),
    );
  }
}

class _BrandButton extends StatelessWidget {
  final bool collapsed;
  final String title;
  final VoidCallback onTap;

  const _BrandButton({
    required this.collapsed,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final icon = ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: Image.asset(
        'assets/images/icon.png',
        width: 28,
        height: 28,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: 28,
          height: 28,
          color: c.accent,
          alignment: Alignment.center,
          child: Icon(Icons.menu_book_rounded, size: 17, color: c.onAccent),
        ),
      ),
    );

    return Semantics(
      button: true,
      label: title,
      child: Tooltip(
        message: title,
        waitDuration: const Duration(milliseconds: 700),
        child: Material(
          color: Colors.transparent,
          borderRadius: Radii.mdAll,
          child: InkWell(
            key: const ValueKey('desktop-title-brand'),
            onTap: onTap,
            borderRadius: Radii.mdAll,
            hoverColor: c.hoverFill,
            highlightColor: c.pressedFill,
            splashFactory: NoSplash.splashFactory,
            child: AnimatedContainer(
              duration: Motion.base,
              curve: Motion.standard,
              height: 36,
              padding: EdgeInsets.symmetric(
                horizontal: collapsed ? Space.xs + 2 : Space.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  if (!collapsed) ...[
                    const SizedBox(width: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 152),
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Fraunces',
                          fontSize: 16.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.15,
                          color: c.textPrimary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TitleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _TitleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        waitDuration: const Duration(milliseconds: 500),
        child: Material(
          color: Colors.transparent,
          borderRadius: Radii.mdAll,
          child: InkWell(
            onTap: onTap,
            borderRadius: Radii.mdAll,
            hoverColor: c.hoverFill,
            highlightColor: c.pressedFill,
            splashFactory: NoSplash.splashFactory,
            child: SizedBox(
              width: 34,
              height: 34,
              child: Icon(icon, size: 19, color: c.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchTriggerPill extends StatefulWidget {
  final String prompt;
  final String shortcut;
  final VoidCallback onTap;

  const _SearchTriggerPill({
    super.key,
    required this.prompt,
    required this.shortcut,
    required this.onTap,
  });

  @override
  State<_SearchTriggerPill> createState() => _SearchTriggerPillState();
}

class _SearchTriggerPillState extends State<_SearchTriggerPill> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      button: true,
      label: '${widget.prompt}, ${widget.shortcut}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Material(
          color: c.desktopPage,
          shape: StadiumBorder(
            side: BorderSide(color: _hover ? c.outline : c.hairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            hoverColor: c.hoverFill,
            highlightColor: c.pressedFill,
            splashFactory: NoSplash.splashFactory,
            child: SizedBox(
              height: DesktopMetrics.controlHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.md),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: c.textSecondary,
                    ),
                    const SizedBox(width: Space.sm + 2),
                    Expanded(
                      child: Text(
                        widget.prompt,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          color: c.textSecondary,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.sm),
                    Keycap(widget.shortcut, dense: true),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddRecipeButton extends StatelessWidget {
  final String label;
  final String tooltip;
  final VoidCallback onTap;

  const _AddRecipeButton({
    super.key,
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: Material(
        color: c.accent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: Colors.white.withValues(alpha: 0.10),
          highlightColor: Colors.black.withValues(alpha: 0.08),
          splashFactory: NoSplash.splashFactory,
          child: SizedBox(
            height: 36,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, size: 18, color: c.onAccent),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.onAccent,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The app under its title bar. The bar sits above the Navigator, so it
/// brings the overlay its tooltips need. The overlay covers the window, so
/// they can hang over the page; clicks below the bar go through to the page.
class DesktopWindowFrame extends StatelessWidget {
  final Widget child;
  const DesktopWindowFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: kDesktopTitleBarHeight),
        child: child,
      ),
      Overlay.wrap(
        child: const Align(
          alignment: Alignment.topCenter,
          child: DesktopTitleBar(),
        ),
      ),
    ],
  );
}

class _WindowButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isClose;
  final double iconSize;
  const _WindowButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isClose = false,
    this.iconSize = 16,
  });

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final Color bg = _hover
        ? (widget.isClose ? scheme.error : c.pressedFill)
        : Colors.transparent;
    final Color fg = _hover && widget.isClose
        ? scheme.onError
        : c.textSecondary;
    return Tooltip(
      message: widget.tooltip,
      waitDuration: const Duration(milliseconds: 700),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: Motion.fast,
            width: 44,
            height: kDesktopTitleBarHeight,
            color: bg,
            alignment: Alignment.center,
            child: Icon(widget.icon, size: widget.iconSize, color: fg),
          ),
        ),
      ),
    );
  }
}
