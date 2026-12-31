import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cookbook_provider.dart';
import '../../providers/database_provider.dart';
import '../../providers/navigation_guard_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/subscription_provider.dart';
import '../../providers/sync_provider.dart';
import '../../router/router.dart' show rootNavigatorKey;
import '../../services/feature_gate.dart' show SubscriptionTierL10n;
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/avatar_url.dart';
import '../../utils/native_file_image.dart';
import '../../utils/share_origin.dart';
import '../screens/pantry_cooking/pantry_cooking_widgets.dart' show pantryCookingPath;
import '../widgets/app_controls.dart';
import '../widgets/join_with_link_dialog.dart';
import '../widgets/keycap.dart';
import '../widgets/placeholder_image.dart';
import '../widgets/recipe_image.dart' show FileExistsCache;
import 'shell_navigation.dart';

/// Kitchen Table desktop sidebar:
///  * Full width 232 dp; narrow/collapsed width 84 dp with compact labels
///    underneath every icon (never icon-only without labels).
///  * Auto-narrows below 1180 dp unless explicitly toggled with Cmd/Ctrl+B.
///  * Six main places in order: Home (1), Recipes (2), Planner (3),
///    Shopping (4), What can I make?, Community.
///  * Cookbooks section header with "+" menu (new cookbook / join with link /
///    manage cookbooks), followed by Favorites and the user's cookbooks list
///    (hidden cleanly when collapsed to 84 dp).
///  * Footer: Help, Settings (Cmd/Ctrl+,), Account row.
class DesktopSidebar extends ConsumerWidget {
  final ShellDestination? selected;
  final int shoppingCount;

  const DesktopSidebar({
    super.key,
    required this.selected,
    required this.shoppingCount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final collapsed = isSidebarCollapsed(ref, windowWidth);
    final c = context.appColors;

    final cookbooks =
        ref.watch(cookbooksProvider).valueOrNull ?? const <Cookbook>[];
    final selectedCookbookId = ref.watch(selectedCookbookIdProvider);
    final favoriteCount = !collapsed
        ? ref.watch(favoriteRecipesProvider).valueOrNull?.length
        : null;

    // Group live recipe counts per cookbook from one global stream when
    // cookbooks are shown in the expanded sidebar.
    Map<String, int> countsByCookbook = const {};
    if (!collapsed && cookbooks.isNotEmpty) {
      final allRecipes = ref.watch(allRecipesProvider).valueOrNull;
      if (allRecipes != null) {
        final counts = <String, int>{};
        for (final r in allRecipes) {
          counts[r.cookbookId] = (counts[r.cookbookId] ?? 0) + 1;
        }
        countsByCookbook = counts;
      }
    }

    final currentPath =
        GoRouter.maybeOf(context)?.routerDelegate.currentConfiguration.uri.path;
    final onPantryCooking = currentPath == pantryCookingPath;

    Widget destItem(
      ShellDestination d, {
      int? count,
      bool emphasizeCount = false,
    }) {
      final shortcut = d.shortcutLabel == null
          ? null
          : shortcutLabel(context, d.shortcutLabel!);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: _SidebarNavItem(
          key: ValueKey('sidebar-nav-${d.name}'),
          icon: d.icon,
          selectedIcon: d.selectedIcon,
          label: d.label(l10n),
          selected: !onPantryCooking && selected == d,
          narrow: collapsed,
          tooltip: withShortcut(d.label(l10n), shortcut),
          count: count,
          emphasizeCount: emphasizeCount,
          onTap: () => goToDestination(ref, d, context: context),
        ),
      );
    }

    final targetWidth = collapsed
        ? DesktopMetrics.sidebarCollapsedWidth
        : DesktopMetrics.sidebarWidth;

    return AnimatedContainer(
      duration: Motion.base,
      curve: Motion.standard,
      width: targetWidth,
      color: context.desktopChromeColor,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 0,
          maxWidth: targetWidth,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      collapsed ? 6 : 10,
                      6,
                      collapsed ? 6 : 10,
                      10,
                    ),
                    children: [
                      // Six main places in Kitchen Table order.
                      destItem(ShellDestination.home),
                      destItem(ShellDestination.allRecipes),
                      destItem(ShellDestination.planner),
                      destItem(
                        ShellDestination.shopping,
                        count: shoppingCount,
                        emphasizeCount: true,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        child: _SidebarNavItem(
                          key: const ValueKey('sidebar-nav-pantry'),
                          icon: Icons.kitchen_outlined,
                          selectedIcon: Icons.kitchen_rounded,
                          label: l10n.pantryCookTitle,
                          selected: onPantryCooking,
                          narrow: collapsed,
                          tooltip: l10n.pantryCookTitle,
                          onTap: () => guardedGo(
                            ref,
                            pantryCookingPath,
                            context: context,
                          ),
                        ),
                      ),
                      destItem(ShellDestination.community),

                      // Cookbooks section: hidden cleanly when collapsed to 84 dp.
                      if (!collapsed) ...[
                        _CookbooksHeader(
                          title: l10n.navCookbooks,
                          onOpenCookbooks: () => goToDestination(
                            ref,
                            ShellDestination.cookbooks,
                            context: context,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: _SidebarNavItem(
                            key: const ValueKey('sidebar-favorites-row'),
                            icon: Icons.favorite_rounded,
                            selectedIcon: Icons.favorite_rounded,
                            iconColor: c.favorite,
                            label: l10n.favoritesTitle,
                            selected:
                                !onPantryCooking &&
                                selected == ShellDestination.favorites,
                            narrow: false,
                            count: favoriteCount,
                            onTap: () => goToDestination(
                              ref,
                              ShellDestination.favorites,
                              context: context,
                            ),
                          ),
                        ),
                        for (final cb in cookbooks)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 1),
                            child: _CookbookRow(
                              key: ValueKey('sidebar-cookbook-${cb.id}'),
                              cookbook: cb,
                              count: countsByCookbook[cb.id],
                              selected:
                                  !onPantryCooking &&
                                  selected == ShellDestination.allRecipes &&
                                  cb.id == selectedCookbookId,
                              onTap: () async {
                                if (!await confirmDiscardBeforeLeaving(ref)) {
                                  return;
                                }
                                final ctx =
                                    rootNavigatorKey.currentContext ?? context;
                                if (!ctx.mounted) return;
                                ref
                                    .read(selectedCookbookIdProvider.notifier)
                                    .state = cb.id;
                                ref
                                    .read(settingsProvider.notifier)
                                    .setCurrentCookbook(cb.id);
                                GoRouter.maybeOf(
                                  ctx,
                                )?.go(ShellDestination.allRecipes.path);
                              },
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: collapsed ? 6 : 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      destItem(ShellDestination.help),
                      destItem(ShellDestination.settings),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    collapsed ? 6 : 10,
                    Space.xs,
                    collapsed ? 6 : 10,
                    10,
                  ),
                  child: _AccountRow(
                    collapsed: collapsed,
                    selected: selected == ShellDestination.account,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Kitchen Table sidebar row (expanded 232 dp & narrow 84 dp with label) ──

class _SidebarNavItem extends StatelessWidget {
  final IconData icon;
  final IconData? selectedIcon;
  final Color? iconColor;
  final String label;
  final bool selected;
  final bool narrow;
  final String? tooltip;
  final int? count;
  final bool emphasizeCount;
  final VoidCallback onTap;

  const _SidebarNavItem({
    super.key,
    required this.icon,
    this.selectedIcon,
    this.iconColor,
    required this.label,
    required this.selected,
    required this.narrow,
    this.tooltip,
    this.count,
    this.emphasizeCount = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeIcon = selected ? (selectedIcon ?? icon) : icon;
    final resolvedIconColor =
        iconColor ?? (selected ? c.accentText : c.textSecondary);
    final hasCount = count != null && count! > 0;

    final BoxDecoration decoration = BoxDecoration(
      color: selected ? c.desktopPage : Colors.transparent,
      borderRadius: Radii.mdAll,
      boxShadow: selected
          ? [
              BoxShadow(
                color: Theme.of(context).colorScheme.shadow.withValues(
                  alpha: isDark ? 0.28 : 0.08,
                ),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ]
          : null,
    );

    Widget content;
    if (narrow) {
      Widget glyph = Icon(activeIcon, size: 20, color: resolvedIconColor);
      if (hasCount) {
        glyph = Badge(
          label: Text(count! > 99 ? '99+' : '$count'),
          backgroundColor: c.accent,
          textColor: c.onAccent,
          offset: const Offset(10, -6),
          textStyle: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700),
          child: glyph,
        );
      }
      content = Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            glyph,
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.15,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: c.textPrimary,
              ),
            ),
          ],
        ),
      );
    } else {
      content = SizedBox(
        height: DesktopMetrics.rowHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(activeIcon, size: 20, color: resolvedIconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.2,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
              ),
              if (hasCount) ...[
                const SizedBox(width: Space.sm),
                RowCount(count!, emphasized: emphasizeCount),
              ],
            ],
          ),
        ),
      );
    }

    Widget tile = DecoratedBox(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: Radii.mdAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: Radii.mdAll,
          hoverColor: c.hoverFill,
          highlightColor: c.pressedFill,
          splashFactory: NoSplash.splashFactory,
          child: content,
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      tile = Tooltip(
        message: tooltip!,
        waitDuration: const Duration(milliseconds: 550),
        preferBelow: false,
        child: tile,
      );
    }

    return Semantics(
      selected: selected,
      button: true,
      label: hasCount ? '$label, $count' : label,
      child: tile,
    );
  }
}

// ── Cookbooks section header with "+" action menu ──

class _CookbooksHeader extends ConsumerWidget {
  final String title;
  final VoidCallback onOpenCookbooks;

  const _CookbooksHeader({
    required this.title,
    required this.onOpenCookbooks,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 18, 6, 6),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onOpenCookbooks,
              borderRadius: Radii.xsAll,
              hoverColor: c.hoverFill,
              splashFactory: NoSplash.splashFactory,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: c.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          MenuAnchor(
            alignmentOffset: const Offset(0, 4),
            style: MenuStyle(
              minimumSize: const WidgetStatePropertyAll(Size(216, 0)),
              shape: const WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: Radii.lgAll),
              ),
              backgroundColor: WidgetStatePropertyAll(c.desktopRaised),
              side: WidgetStatePropertyAll(BorderSide(color: c.hairline)),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.all(Space.xs + 2),
              ),
            ),
            menuChildren: [
              MenuItemButton(
                leadingIcon: Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: c.textSecondary,
                ),
                style: _menuItemStyle(c),
                onPressed: () =>
                    guardedGo(ref, '/cookbook/new/edit', context: context),
                child: Text(l10n.cookbookNew),
              ),
              MenuItemButton(
                leadingIcon: Icon(
                  Icons.group_add_outlined,
                  size: 18,
                  color: c.textSecondary,
                ),
                style: _menuItemStyle(c),
                onPressed: () => showJoinWithLinkDialog(context),
                child: Text(l10n.joinLinkMenuLabel),
              ),
              const Divider(height: Space.sm + 1),
              MenuItemButton(
                leadingIcon: Icon(
                  Icons.menu_book_outlined,
                  size: 18,
                  color: c.textSecondary,
                ),
                style: _menuItemStyle(c),
                onPressed: onOpenCookbooks,
                child: Text(l10n.sidebarManageCookbooks),
              ),
            ],
            builder: (context, controller, _) => ToolbarIconButton(
              key: const ValueKey('sidebar-cookbooks-add'),
              icon: Icons.add_rounded,
              tooltip: l10n.cookbookNew,
              size: 28,
              iconSize: 18,
              onPressed: () =>
                  controller.isOpen ? controller.close() : controller.open(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CookbookRow extends StatelessWidget {
  final Cookbook cookbook;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  const _CookbookRow({
    super.key,
    required this.cookbook,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final hasCount = count != null && count! > 0;
    return Semantics(
      selected: selected,
      button: true,
      label: hasCount ? '${cookbook.name}, $count' : cookbook.name,
      child: Material(
        color: selected ? c.selectedFill : Colors.transparent,
        borderRadius: Radii.mdAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: Radii.mdAll,
          hoverColor: c.hoverFill,
          highlightColor: c.pressedFill,
          splashFactory: NoSplash.splashFactory,
          child: SizedBox(
            height: DesktopMetrics.rowHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11),
              child: Row(
                children: [
                  _CookbookThumb(cookbook: cookbook, size: 22),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      cookbook.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.2,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  if (hasCount) ...[
                    const SizedBox(width: Space.sm),
                    RowCount(count!),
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

ButtonStyle _menuItemStyle(AppColors c) => ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(Size(0, 34)),
  padding: const WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: Space.sm + 2),
  ),
  shape: const WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: Radii.smAll),
  ),
  textStyle: const WidgetStatePropertyAll(
    TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
  ),
  foregroundColor: WidgetStatePropertyAll(c.textPrimary),
  overlayColor: WidgetStateProperty.resolveWith((s) {
    if (s.contains(WidgetState.pressed)) return c.pressedFill;
    if (s.contains(WidgetState.hovered) || s.contains(WidgetState.focused)) {
      return c.hoverFill;
    }
    return null;
  }),
);

class _CookbookThumb extends StatelessWidget {
  final Cookbook cookbook;
  final double size;
  const _CookbookThumb({required this.cookbook, required this.size});

  @override
  Widget build(BuildContext context) {
    final path = cookbook.imagePath;
    final hasImage =
        path != null && path.isNotEmpty && FileExistsCache.exists(path);
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: SizedBox(
        width: size,
        height: size,
        child: hasImage
            ? buildFileImage(
                path,
                fit: BoxFit.cover,
                cacheHeight: 96,
                errorWidget: const CookbookPlaceholderImage(),
              )
            : const CookbookPlaceholderImage(),
      ),
    );
  }
}

// ── Account row: avatar, name, sync status, overflow menu ──

class _AccountRow extends ConsumerWidget {
  final bool collapsed;
  final bool selected;
  const _AccountRow({required this.collapsed, required this.selected});

  String _syncLine(
    AppLocalizations l10n,
    BuildContext context,
    SyncState sync,
    bool signedIn,
    bool hasCloud,
    String tierName,
  ) {
    if (!signedIn) return l10n.sidebarSignInToSync;
    if (!hasCloud) return tierName;
    if (sync.isSyncing) return l10n.syncing;
    if (sync.hasError) {
      return sync.notEntitled ? l10n.syncNotInPlan : l10n.syncFailed;
    }
    if (sync.photosStuck) return l10n.syncPhotosStuck;
    final last = sync.lastSyncAt;
    if (last == null) return l10n.syncStatusLocal;
    final diff = DateTime.now().difference(last);
    if (diff.inMinutes < 1) return l10n.syncStatusJustNow;
    if (diff.inMinutes < 60) return l10n.syncStatusMinutes(diff.inMinutes);
    if (diff.inHours < 24) return l10n.syncStatusHours(diff.inHours);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return l10n.lastSynced(DateFormat.MMMd(locale).format(last));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final auth = ref.watch(authProvider);
    final sub = ref.watch(subscriptionProvider);
    final sync = ref.watch(syncProvider);
    final signedIn = auth.isSignedIn;
    final user = auth.user;
    final name = signedIn
        ? (user?.displayName ?? l10n.accountTitle)
        : l10n.signIn;
    final status = _syncLine(
      l10n,
      context,
      sync,
      signedIn,
      sub.tier.hasCloudSync,
      sub.tier.localizedName(l10n),
    );

    final picture = signedIn ? avatarImage(user?.avatarUrl) : null;
    final hasAvatar = picture != null;
    final avatar = CircleAvatar(
      radius: 13,
      backgroundColor: c.accent.withValues(alpha: 0.16),
      backgroundImage: picture,
      onBackgroundImageError: hasAvatar ? (_, _) {} : null,
      child: hasAvatar
          ? null
          : (signedIn && name.isNotEmpty
                ? Text(
                    name[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.accentText,
                    ),
                  )
                : Icon(
                    Icons.person_outline_rounded,
                    size: 16,
                    color: c.accentText,
                  )),
    );

    void openAccount() =>
        goToDestination(ref, ShellDestination.account, context: context);

    if (collapsed) {
      return Tooltip(
        message: '$name\n$status',
        child: Material(
          color: selected ? c.desktopPage : Colors.transparent,
          borderRadius: Radii.mdAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('sidebar-account-row'),
            onTap: openAccount,
            borderRadius: Radii.mdAll,
            hoverColor: c.hoverFill,
            splashFactory: NoSplash.splashFactory,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  avatar,
                  const SizedBox(height: 3),
                  Text(
                    signedIn ? l10n.accountTitle : l10n.signIn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.15,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: selected ? c.desktopPage : Colors.transparent,
      borderRadius: Radii.mdAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('sidebar-account-row'),
        onTap: openAccount,
        borderRadius: Radii.mdAll,
        hoverColor: c.hoverFill,
        splashFactory: NoSplash.splashFactory,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.sm,
            Space.xs + 2,
            Space.xxs,
            Space.xs + 2,
          ),
          child: Row(
            children: [
              avatar,
              const SizedBox(width: Space.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        if (signedIn && sync.isSyncing)
                          Padding(
                            padding: const EdgeInsets.only(right: Space.xs),
                            child: SizedBox(
                              width: 9,
                              height: 9,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: c.textTertiary,
                              ),
                            ),
                          ),
                        Flexible(
                          child: Text(
                            status,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: signedIn && sync.hasError
                                  ? c.destructive
                                  : c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _AccountMenu(),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountMenu extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    return MenuAnchor(
      style: MenuStyle(
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: Radii.lgAll),
        ),
        backgroundColor: WidgetStatePropertyAll(c.desktopRaised),
        side: WidgetStatePropertyAll(BorderSide(color: c.hairline)),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(Space.xs + 2)),
      ),
      menuChildren: [
        MenuItemButton(
          leadingIcon: Icon(
            Icons.download_outlined,
            size: 18,
            color: c.textSecondary,
          ),
          style: _menuItemStyle(c),
          onPressed: () =>
              guardedGo(ref, '/import-guides', context: context),
          child: Text(l10n.importGuides),
        ),
        MenuItemButton(
          leadingIcon: Icon(
            Icons.swap_horiz_rounded,
            size: 18,
            color: c.textSecondary,
          ),
          style: _menuItemStyle(c),
          onPressed: () => GoRouter.maybeOf(context)?.push('/transfer'),
          child: Text(l10n.transferTitle),
        ),
        MenuItemButton(
          leadingIcon: Icon(
            Icons.favorite_border_rounded,
            size: 18,
            color: c.textSecondary,
          ),
          style: _menuItemStyle(c),
          onPressed: () => SharePlus.instance.share(
            ShareParams(
              text: l10n.menuShareMessage,
              subject: l10n.appTitle,
              sharePositionOrigin: shareOrigin(context),
            ),
          ),
          child: Text(l10n.inviteFriends),
        ),
      ],
      builder: (context, controller, _) => ToolbarIconButton(
        icon: Icons.more_horiz_rounded,
        tooltip: l10n.moreLabel,
        size: 28,
        iconSize: 17,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
