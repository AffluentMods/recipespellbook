import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SliverConstraints, SliverGridLayout, SliverGridRegularTileLayout;
import '../../../utils/avatar_url.dart';
import '../../../utils/native_file_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';
import '../../../utils/share_origin.dart';
import '../../../database/database.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/bulk_nutrition_service.dart';
import '../../../services/community_cookbook_updates.dart';
import '../../../services/family_service.dart';
import '../../../services/revenuecat_service.dart';
import '../../../services/share_snapshot.dart';
import '../../shell/app_shell.dart';
import '../../widgets/app_context_menu.dart';
import '../../widgets/app_refresh_indicator.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/bulk_nutrition_sheet.dart';
import '../../widgets/cookbook_pdf_sheet.dart';
import '../../widgets/desktop_week_dock.dart';
import '../community/community_publish_screen.dart';
import 'cookbook_update_sheet.dart';
import '../../widgets/family_share_sheet.dart';
import '../../widgets/join_with_link_dialog.dart';
import '../../widgets/leave_cookbook_dialog.dart';
import '../../widgets/new_cookbook_chooser.dart';
import '../../widgets/placeholder_image.dart';
import '../../widgets/recipe_image.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/friendly_error.dart';
import '../../widgets/share_link_dialogs.dart';
import '../../widgets/sheet_chrome.dart';
import '../../widgets/app_controls.dart';
import '../../../theme/tokens.dart';
import '../../shell/shell_navigation.dart';
import '../../../utils/text_scale.dart';
/// One person with access to a shared cookbook (owner or shared-with member).
class _CookbookMember {
  final String? name;
  final String? avatarUrl;
  const _CookbookMember({this.name, this.avatarUrl});
  String get initial =>
      (name != null && name!.trim().isNotEmpty) ? name!.trim()[0].toUpperCase() : '?';
}

/// Fetches ALL family shares in one call and maps each cookbook id → its
/// members (owner + everyone it's shared with). Empty when signed out or with
/// no family, so cookbooks that aren't shared simply show no avatars.
final _cookbookMembersProvider =
    FutureProvider<Map<String, List<_CookbookMember>>>((ref) async {
  final shares = await FamilyService.instance.getAllShares();
  final map = <String, List<_CookbookMember>>{};
  final seen = <String, Set<String>>{};
  void add(String cookbookId, String? name, String? avatarUrl) {
    if ((name == null || name.isEmpty) && (avatarUrl == null || avatarUrl.isEmpty)) return;
    final key = '${name ?? ''}|${avatarUrl ?? ''}';
    if (!seen.putIfAbsent(cookbookId, () => <String>{}).add(key)) return;
    map.putIfAbsent(cookbookId, () => []).add(_CookbookMember(name: name, avatarUrl: avatarUrl));
  }

  for (final g in shares.granted.where((s) => s.isCookbook)) {
    add(g.resourceId, g.ownerName, g.ownerAvatarUrl);
    add(g.resourceId, g.sharedWithName, g.sharedWithAvatarUrl);
  }
  for (final r in shares.received.where((s) => s.isCookbook)) {
    add(r.resourceId, r.ownerName, r.ownerAvatarUrl);
    add(r.resourceId, r.sharedWithName, r.sharedWithAvatarUrl);
  }
  return map;
});

class CookbooksScreen extends ConsumerStatefulWidget {
  const CookbooksScreen({super.key});

  @override
  ConsumerState<CookbooksScreen> createState() => _CookbooksScreenState();
}

class _CookbooksScreenState extends ConsumerState<CookbooksScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cookbooksAsync = ref.watch(cookbooksProvider);
    final selectedId = ref.watch(selectedCookbookIdProvider);
    final theme = Theme.of(context);
    final wide = !Responsive.isCompact(context);
    final desktop = Responsive.isDesktopLayout(context);

    if (desktop) {
      final c = context.appColors;
      final windowWidth = MediaQuery.sizeOf(context).width;
      final isWide = windowWidth >= 1800;
      final edgePad = isWide ? Space.xxxl : Space.xxl;

      return Scaffold(
        key: const ValueKey('cookbooks-desktop'),
        backgroundColor: c.desktopPage,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _desktopHeaderBar(
              context,
              l10n,
              count: cookbooksAsync.valueOrNull?.length,
              isWide: isWide,
              edgePad: edgePad,
            ),
            Divider(height: 1, thickness: 1, color: c.hairline),
            Expanded(
              child: cookbooksAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(
                  child: Text(friendlyError(l10n, e, what: l10n.errorLoadFailed)),
                ),
                data: (cookbooks) {
                  final filtered = _query.isEmpty
                      ? cookbooks
                      : cookbooks
                          .where((cb) => cb.name.toLowerCase().contains(_query.toLowerCase()))
                          .toList();
                  return _CookbookGrid(
                    cookbooks: filtered,
                    searching: _query.isNotEmpty,
                    selectedId: selectedId,
                    onCookbookSelected: (id) {
                      unawaited(selectCookbook(ref.read, id));
                      goToDestination(ref, ShellDestination.allRecipes);
                    },
                  );
                },
              ),
            ),
            const DesktopWeekDock(),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: null,
      appBar: AppBar(
        backgroundColor: context.appColors.surface,
        centerTitle: false,
        titleSpacing: Navigator.of(context).canPop() ? 0 : Space.xl,
        title: Text(
          l10n.cookbooksTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            color: context.appColors.textPrimary,
          ),
        ),
        actions: wide
            ? [
                Center(
                  child: SizedBox(
                    width: 260,
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: l10n.searchCookbooks,
                        prefixIcon: const Icon(Icons.search, size: 20),
                        filled: true,
                        fillColor: context.appColors.surfaceHigh,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Manual way to join a cookbook someone shared (paste the
                // invite link) — links don't always open the app by themselves.
                // Labelled when there's room, icon-only on narrower windows.
                if (Responsive.width(context) >= 1200)
                  TextButton.icon(
                    onPressed: () => showJoinWithLinkDialog(context, purpose: JoinLinkPurpose.cookbook),
                    icon: const Icon(Icons.group_add_outlined),
                    label: Text(l10n.joinLinkTitleCookbook),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.group_add_outlined),
                    tooltip: l10n.joinLinkTitleCookbook,
                    onPressed: () => showJoinWithLinkDialog(context, purpose: JoinLinkPurpose.cookbook),
                  ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: FilledButton.icon(
                    onPressed: () => _showNewCookbookDialog(context, ref),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.cookbookAdd),
                  ),
                ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: l10n.searchCookbooks,
                  onPressed: () {
                    setState(() => _showSearch = !_showSearch);
                    if (_showSearch) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        FocusScope.of(context).requestFocus(_searchFocus);
                      });
                    } else {
                      _searchController.clear();
                      _query = '';
                    }
                  },
                ),
                const SizedBox(width: Space.xs),
                HeaderPill(
                  icon: Icons.add_rounded,
                  label: l10n.actionNew,
                  tooltip: l10n.cookbookAdd,
                  onPressed: () => _showNewCookbookDialog(context, ref),
                ),
                const SizedBox(width: Space.xl),
              ],
      ),
      body: cookbooksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text(friendlyError(l10n, e, what: l10n.errorLoadFailed))),
        data: (cookbooks) {
          final filtered = _query.isEmpty
              ? cookbooks
              : cookbooks.where((c) => c.name.toLowerCase().contains(_query.toLowerCase())).toList();

          return Column(
            children: [
              if (_showSearch && Responsive.isCompact(context))
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.xl, 4, Space.xl, Space.sm),
                  child: TouchSearchField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    hintText: l10n.searchCookbooks,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
              Expanded(
                child: _CookbookGrid(
                  cookbooks: filtered,
                  searching: _query.isNotEmpty,
                  selectedId: selectedId,
                  onCookbookSelected: (id) {
                    unawaited(selectCookbook(ref.read, id));
                    // Desktop: open the cookbook's recipes; phone: back to Home.
                    if (desktop) {
                      goToDestination(ref, ShellDestination.allRecipes);
                      return;
                    }
                    ref.read(currentNavIndexProvider.notifier).state = 0;
                    context.go('/');
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showNewCookbookDialog(BuildContext context, WidgetRef ref) {
    showNewCookbookChooser(context);
  }

  /// Kitchen Table desktop header: Fraunces title + count subtitle and
  /// responsive wrapping actions (search, join with link, add cookbook).
  Widget _desktopHeaderBar(
    BuildContext context,
    AppLocalizations l10n, {
    required int? count,
    required bool isWide,
    required double edgePad,
  }) {
    final c = context.appColors;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final isNarrowDesktop = windowWidth < 1180;
    final titleStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontFamily: 'Fraunces',
          fontSize: isWide ? 32 : 27,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          height: 1.15,
          color: c.textPrimary,
        );

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.cookbooksTitle,
          style: titleStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (count != null) ...[
          const SizedBox(height: Space.xs),
          Text(
            l10n.cookbooksCount(count),
            style: TextStyle(
              fontSize: isWide ? 15 : 14,
              color: c.textSecondary,
            ),
          ),
        ],
      ],
    );

    final actions = Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.end,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.desktopWell,
            borderRadius: Radii.mdAll,
          ),
          child: ToolbarSearchField(
            controller: _searchController,
            hintText: l10n.searchCookbooks,
            width: isNarrowDesktop ? 196 : (isWide ? 280 : 240),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        if (windowWidth >= 1200)
          ToolbarTextButton(
            icon: Icons.group_add_outlined,
            label: l10n.joinLinkTitleCookbook,
            onPressed: () => showJoinWithLinkDialog(context, purpose: JoinLinkPurpose.cookbook),
          )
        else
          ToolbarIconButton(
            icon: Icons.group_add_outlined,
            tooltip: l10n.joinLinkTitleCookbook,
            onPressed: () => showJoinWithLinkDialog(context, purpose: JoinLinkPurpose.cookbook),
          ),
        FilledButton.icon(
          onPressed: () => _showNewCookbookDialog(context, ref),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: Text(l10n.cookbookAdd),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(edgePad, Space.xl, edgePad, Space.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 860) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                titleBlock,
                const SizedBox(height: Space.sm),
                Align(alignment: AlignmentDirectional.centerEnd, child: actions),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              titleBlock,
              const SizedBox(width: Space.lg),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: actions,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CookbookGrid extends ConsumerWidget {
  final List<Cookbook> cookbooks;
  final String? selectedId;
  final ValueChanged<String> onCookbookSelected;

  /// A search is on: only what matches, without the ways to add one.
  final bool searching;

  const _CookbookGrid({
    this.searching = false,
    required this.cookbooks,
    required this.selectedId,
    required this.onCookbookSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final wide = !Responsive.isCompact(context);

    if (cookbooks.isEmpty) {
      final content = Column(
        mainAxisAlignment: wide ? MainAxisAlignment.start : MainAxisAlignment.center,
        crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, size: 64, color: context.appColors.textTertiary),
          const SizedBox(height: 16),
          Text(
            l10n.cookbooksEmpty,
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: wide ? TextAlign.start : TextAlign.center,
          ),
          const SizedBox(height: 8),
          if (wide)
            FilledButton.icon(
              onPressed: () => context.push('/cookbook/new/edit'),
              icon: const Icon(Icons.add),
              label: Text(l10n.cookbookAdd),
            )
          else
            Text(
              l10n.cookbookHint,
              style: theme.textTheme.bodyLarge?.copyWith(color: context.appColors.textSecondary),
              textAlign: TextAlign.center,
            ),
        ],
      );

      return wide
          ? Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: content,
              ),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: content,
              ),
            );
    }

    final desktop = Responsive.isDesktopLayout(context);
    final isWideDesktop = desktop && MediaQuery.sizeOf(context).width >= 1800;
    final side = desktop
        ? (isWideDesktop ? Space.xxxl : Space.xxl)
        : (wide ? Space.xxl : Space.xl);
    // On touch the open cookbook leads, large, unless a search is on.
    final open = desktop || searching ? null : cookbooks.where((b) => b.id == selectedId).firstOrNull;
    final rest = [
      for (final b in cookbooks)
        if (b.id != open?.id) b,
    ];
    final members = ref.watch(_cookbookMembersProvider).valueOrNull ?? const <String, List<_CookbookMember>>{};
    List<_CookbookMember> membersOf(Cookbook b) => members[b.id] ?? const [];
    List<ContextMenuItem> menuOf(Cookbook cookbook) => [
                  ContextMenuItem(
                    icon: Icons.visibility,
                    label: l10n.actionView,
                    onTap: () => onCookbookSelected(cookbook.id),
                  ),
                  ContextMenuItem(
                    icon: Icons.edit,
                    label: l10n.actionEdit,
                    onTap: () => context.push('/cookbook/${cookbook.id}/edit'),
                  ),
                  ContextMenuItem(
                    icon: Icons.share,
                    label: l10n.shareCookbook,
                    onTap: () => _showShareSheet(context, ref, cookbook),
                  ),
                  ContextMenuItem(
                    icon: Icons.merge_type,
                    label: l10n.mergeCookbooksMenu,
                    onTap: () => _showMergeCookbooksSheet(context, ref,
                        initialCookbookId: cookbook.id),
                  ),
                  if (canCalculateNutritionIn(cookbook))
                    ContextMenuItem(
                      icon: Icons.calculate_outlined,
                      label: l10n.bulkNutritionAction,
                      onTap: () => showBulkNutritionSheet(context, ref, cookbook: cookbook),
                    ),
                  ContextMenuItem(
                    icon: Icons.picture_as_pdf_outlined,
                    label: l10n.cookbookPdfAction,
                    onTap: () => showCookbookPdfSheet(context, ref, cookbook: cookbook),
                  ),
                  // Someone else's cookbook is left, never deleted.
                  if (isSharedInCookbook(cookbook))
                    ContextMenuItem(
                      icon: Icons.logout,
                      label: l10n.cookbookLeave,
                      onTap: () => confirmLeaveCookbook(context, ref, cookbook),
                      isDestructive: true,
                    )
                  else
                    ContextMenuItem(
                      icon: Icons.delete,
                      label: l10n.actionDelete,
                      onTap: () => _showDeleteConfirmation(context, ref, cookbook),
                      isDestructive: true,
                    ),
                ];

    return Column(
      children: [
        // Grid
        Expanded(
          child: AppRefreshIndicator(
          // Pulling also asks whether downloaded Community cookbooks changed.
          onRefresh: () => CommunityCookbookUpdates(ref.read(databaseProvider)).checkAll(force: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (open != null)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, Space.sm, side, Space.xxl),
                  sliver: SliverToBoxAdapter(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: GestureDetector(
                          onLongPressStart: (d) => _showContextMenu(context, ref, open, d.globalPosition),
                          child: _OpenCookbookCard(
                            cookbook: open,
                            members: membersOf(open),
                            menuItems: menuOf(open),
                            onTap: () => onCookbookSelected(open.id),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  side,
                  desktop ? Space.lg : (open == null ? Space.sm : 0),
                  side,
                  desktop ? Space.huge : Space.xl,
                ),
                // 3:4 covers, with room for a two-line name and the count.
                sliver: SliverGrid.builder(
                  gridDelegate: desktop
                      ? _CoverGrid(
                          caption: Space.md + scaledHeight(context, 58),
                          maxCrossAxisExtent: isWideDesktop ? 240 : 210,
                          mainAxisSpacing: Space.xl,
                          crossAxisSpacing: isWideDesktop ? Space.xl : Space.lg,
                        )
                      : _CoverGrid(
                          caption: Space.md + scaledHeight(context, 60),
                          maxCrossAxisExtent: 200,
                          mainAxisSpacing: Space.xl,
                          crossAxisSpacing: Space.lg,
                        ),
                  itemCount: rest.length,
                  itemBuilder: (context, index) {
                    final cookbook = rest[index];
                    final tile = _DesktopCookbookTile(
                      cookbook: cookbook,
                      isSelected: cookbook.id == selectedId,
                      members: membersOf(cookbook),
                      menuItems: menuOf(cookbook),
                      touch: !desktop,
                      onTap: () => onCookbookSelected(cookbook.id),
                    );
                    if (desktop) return ContextMenuRegion(items: menuOf(cookbook), child: tile);
                    // Touch: the menu button beside the name, and long-press
                    // for the same menu.
                    return GestureDetector(
                      onLongPressStart: (d) => _showContextMenu(context, ref, cookbook, d.globalPosition),
                      child: tile,
                    );
                  },
                ),
              ),
              if (!desktop && !searching)
                SliverToBoxAdapter(
                  child: TouchGroup(
                    margin: EdgeInsets.fromLTRB(side, 0, side, Space.xxxl),
                    children: [
                      TouchRow(
                        icon: Icons.qr_code_scanner_rounded,
                        title: l10n.isbnAddFromBarcode,
                        onTap: () => context.push('/cookbooks/add-book'),
                      ),
                      TouchRow(
                        icon: Icons.group_add_outlined,
                        title: l10n.joinLinkTitleCookbook,
                        onTap: () => showJoinWithLinkDialog(context, purpose: JoinLinkPurpose.cookbook),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          ),
        ),
      ],
    );
  }

  void _showContextMenu(BuildContext context, WidgetRef ref, Cookbook cookbook, Offset position) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(position.dx, position.dy, position.dx, position.dy),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: [
        PopupMenuItem(
          value: 'edit',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.edit, size: 20),
            title: Text(l10n.actionEdit),
          ),
        ),
        PopupMenuItem(
          value: 'share',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.share, size: 20),
            title: Text(l10n.shareCookbook),
          ),
        ),
        PopupMenuItem(
          value: 'merge',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.merge_type, size: 20),
            title: Text(l10n.mergeCookbooksMenu),
          ),
        ),
        if (canCalculateNutritionIn(cookbook))
          PopupMenuItem(
            value: 'nutrition',
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calculate_outlined, size: 20),
              title: Text(l10n.bulkNutritionAction),
            ),
          ),
        PopupMenuItem(
          value: 'pdf',
          child: ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.picture_as_pdf_outlined, size: 20),
            title: Text(l10n.cookbookPdfAction),
          ),
        ),
        if (isSharedInCookbook(cookbook))
          PopupMenuItem(
            value: 'leave',
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.logout, size: 20, color: theme.colorScheme.error),
              title: Text(l10n.cookbookLeave, style: TextStyle(color: theme.colorScheme.error)),
            ),
          )
        else
          PopupMenuItem(
            value: 'delete',
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.delete, size: 20, color: theme.colorScheme.error),
              title: Text(l10n.actionDelete, style: TextStyle(color: theme.colorScheme.error)),
            ),
          ),
      ],
    ).then((value) {
      if (value == null || !context.mounted) return;
      switch (value) {
        case 'edit':
          context.push('/cookbook/${cookbook.id}/edit');
        case 'share':
          _showShareSheet(context, ref, cookbook);
        case 'merge':
          _showMergeCookbooksSheet(context, ref, initialCookbookId: cookbook.id);
        case 'nutrition':
          showBulkNutritionSheet(context, ref, cookbook: cookbook);
        case 'pdf':
          showCookbookPdfSheet(context, ref, cookbook: cookbook);
        case 'delete':
          _showDeleteConfirmation(context, ref, cookbook);
        case 'leave':
          confirmLeaveCookbook(context, ref, cookbook);
      }
    });
  }

  void _showShareSheet(BuildContext context, WidgetRef ref, Cookbook cookbook) {
    final l10n = AppLocalizations.of(context)!;

    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetTitle(l10n.shareNamedCookbook(cookbook.name)),

            // ── One-Time Link ──
            ListTile(
              leading: const Icon(Icons.link_rounded),
              title: Text(l10n.oneTimeLink),
              subtitle: Text(l10n.shareCopyExplained),
              onTap: () {
                Navigator.pop(ctx);
                _createOneTimeLink(context, ref, cookbook);
              },
            ),

            // ── Family Share ──
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: Text(l10n.familySheetCollaborateLive),
              subtitle: Text(l10n.shareLiveExplained),
              trailing: _isFamilyTierUnlocked(ref)
                  ? null
                  : Text(
                      l10n.tierPremiumName,
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: context.appColors.accentText),
                    ),
              onTap: () {
                Navigator.pop(ctx);
                if (!_isFamilyTierUnlocked(ref)) {
                  _showUpgradePrompt(context, l10n.familyShare,
                      l10n.familyShareUpgradeMessage);
                  return;
                }
                showResourceShareSheet(
                  context,
                  resourceType: 'cookbook',
                  resourceId: cookbook.id,
                  resourceName: cookbook.name,
                  familyOnly: true,
                );
              },
            ),

            // ── Post to Community ──
            ListTile(
              leading: const Icon(Icons.public),
              title: Text(l10n.postToCommunity),
              subtitle: Text(l10n.postToCommunityDescription),
              onTap: () {
                Navigator.pop(ctx);
                // The publish screen uploads the photos, keeps sub-recipe
                // links and can retry safely; start it on this cookbook.
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => CommunityPublishScreen(cookbookId: cookbook.id),
                ));
              },
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _createOneTimeLink(BuildContext context, WidgetRef ref, Cookbook cookbook) async {
    final auth = AuthService.instance;
    if (!auth.isSignedIn) {
      AppSnackbar.info(context, AppLocalizations.of(context)!.signInToShare);
      return;
    }

    final recipes = await ref.read(recipeDaoProvider).getRecipesForCookbook(cookbook.id);
    if (!context.mounted) return;
    final includeNotes =
        await askOneTimeLink(context, hasNotes: recipes.any((r) => r.notes?.trim().isNotEmpty ?? false));
    if (includeNotes == null || !context.mounted) return;

    AppSnackbar.loading(context, AppLocalizations.of(context)!.generatingLink);

    try {
      // The link carries a copy of the cookbook (recipes and photos), so it
      // works without cloud sync and shows the cookbook as it is now.
      final result = await createCookbookShareLink(ref.read(databaseProvider), cookbook, includeNotes: includeNotes);
      if (!context.mounted) return;
      AppSnackbar.dismiss(context);

      final link = result.link;
      if (link != null) {
        _showLinkResult(context, link);
        if (result.photosLeftOut > 0) {
          AppSnackbar.info(context, AppLocalizations.of(context)!.shareLinkPhotosLeftOut(result.photosLeftOut));
        }
      } else if (result.tooLarge) {
        AppSnackbar.error(context, AppLocalizations.of(context)!.shareCookbookTooLarge);
      } else {
        AppSnackbar.error(context, AppLocalizations.of(context)!.failedToCreateLink);
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.dismiss(context);
        AppSnackbar.error(context, friendlyError(AppLocalizations.of(context)!, e, what: AppLocalizations.of(context)!.failedToCreateLink));
      }
    }
  }

  void _showLinkResult(BuildContext context, ShareLinkInfo link) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(top: 0),
              const SizedBox(height: 20),
              const Icon(Icons.check_circle, size: 48, color: Colors.green),
              const SizedBox(height: 12),
              Text(l10n.linkCreated, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(l10n.expiresIn24Hours, style: TextStyle(color: theme.colorScheme.outline, fontSize: 13)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(children: [
                  Expanded(child: Text(link.url, style: const TextStyle(fontSize: 13, fontFamily: 'monospace'),
                      maxLines: 2, overflow: TextOverflow.ellipsis)),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    tooltip: l10n.actionCopy,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: link.url));
                      AppSnackbar.success(context, l10n.linkCopied);
                    },
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.actionDone),
                )),
                const SizedBox(width: 12),
                Expanded(child: FilledButton.icon(
                  onPressed: () {
                    SharePlus.instance.share(ShareParams(
                      text: link.url,
                      subject: AppLocalizations.of(ctx)!.cookbooksShareFromApp,
                      sharePositionOrigin: shareOrigin(ctx),
                    ));
                  },
                  icon: const Icon(Icons.share, size: 18),
                  label: Text(l10n.actionShare),
                )),
              ]),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  bool _isFamilyTierUnlocked(WidgetRef ref) {
    final tier = ref.read(subscriptionProvider).tier;
    return tier.index >= SubscriptionTier.premium.index;
  }

  void _showUpgradePrompt(BuildContext context, String featureName, String message) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(top: 0),
              const SizedBox(height: 24),
              Icon(Icons.star, size: 48, color: Theme.of(context).accentText),
              const SizedBox(height: 16),
              Text(l10n.unlockFeature(featureName),
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.notNow),
                )),
                const SizedBox(width: 12),
                Expanded(child: FilledButton.icon(
                  onPressed: () { Navigator.pop(ctx); context.push('/upgrade'); },
                  icon: const Icon(Icons.star, size: 18),
                  label: Text(l10n.upgradeButton),
                )),
              ]),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showMergeCookbooksSheet(
    BuildContext context,
    WidgetRef ref, {
    required String initialCookbookId,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final allCookbooks = ref.read(cookbooksProvider).valueOrNull ?? [];
    if (allCookbooks.length < 2) {
      AppSnackbar.info(context, l10n.mergeCookbooksNeedTwo);
      return;
    }

    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => _MergeCookbooksSheet(
        allCookbooks: allCookbooks,
        initialCookbookId: initialCookbookId,
        onMerge: (selectedIds, newName) async {
          Navigator.pop(ctx);
          await _performMerge(context, ref, selectedIds, newName);
        },
      ),
    );
  }

  Future<void> _performMerge(
    BuildContext context,
    WidgetRef ref,
    List<String> cookbookIds,
    String newName,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final recipeDao = ref.read(recipeDaoProvider);
    final cookbookDao = ref.read(cookbookDaoProvider);
    final finalName = newName.trim().isEmpty ? l10n.mergeCookbooksDefaultName : newName.trim();

    // Count recipes across all selected cookbooks
    final allRecipes = <Recipe>[];
    for (final cbId in cookbookIds) {
      allRecipes.addAll(await recipeDao.getRecipesForCookbook(cbId));
    }

    if (allRecipes.isEmpty) {
      if (context.mounted) AppSnackbar.info(context, l10n.mergeCookbooksNoRecipes);
      return;
    }

    if (context.mounted) {
      AppSnackbar.loading(context, l10n.mergeCookbooksMerging(allRecipes.length));
    }

    try {
      // Create new cookbook
      final newCookbookId = 'cookbook_${DateTime.now().millisecondsSinceEpoch}';
      await cookbookDao.insertCookbook(CookbooksCompanion.insert(
        id: newCookbookId,
        name: finalName,
      ));

      // Copy all recipes into the new cookbook with unique IDs per iteration
      for (var i = 0; i < allRecipes.length; i++) {
        final recipe = allRecipes[i];
        final uniqueId = 'recipe_${DateTime.now().millisecondsSinceEpoch}_$i';
        await recipeDao.duplicateRecipe(
          recipe.id,
          newId: uniqueId,
          targetCookbookId: newCookbookId,
        );
      }

      // Always dismiss the loading snackbar
      AppSnackbar.dismiss(context);

      if (context.mounted) {
        AppSnackbar.success(
          context,
          l10n.mergeCookbooksCreated(finalName, allRecipes.length),
        );
        // Switch to the new cookbook
        await selectCookbook(ref.read, newCookbookId);
      }
    } catch (e) {
      AppSnackbar.dismiss(context);
      if (context.mounted) {
        AppSnackbar.error(context, l10n.mergeCookbooksFailed(friendlyReason(l10n, e)));
      }
    }
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, Cookbook cookbook) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cookbookDelete),
        content: Text(l10n.cookbookDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
          FilledButton(
            onPressed: () async {
              if (ctx.mounted) Navigator.pop(ctx);
              // Selects (and remembers) another cookbook when this one was
              // the selected one.
              await deleteCookbookAndMoveOn(ref.read, cookbook.id);
            },
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error, foregroundColor: Theme.of(context).colorScheme.onError),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
  }
}

/// Who a shared cookbook is shared with (tap the avatar stack on a cover).
void _showCookbookMembers(BuildContext context, Cookbook cookbook, List<_CookbookMember> members) {
  Responsive.showAdaptiveSheet(
    context,
    isScrollControlled: false,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetTitle(cookbook.name),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(AppLocalizations.of(ctx)!.cookbookPeopleTitle,
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: ctx.appColors.textTertiary)),
          ),
          for (final m in members)
            ListTile(
              leading: _Avatar(member: m, size: 40),
              title: Text(m.name ?? AppLocalizations.of(ctx)!.cookbookMember),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// The grid of 3:4 covers, with [caption] more height under each.
class _CoverGrid extends SliverGridDelegateWithMaxCrossAxisExtent {
  final double caption;
  const _CoverGrid({
    required this.caption,
    required super.maxCrossAxisExtent,
    super.mainAxisSpacing,
    super.crossAxisSpacing,
  });

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final layout = super.getLayout(constraints) as SliverGridRegularTileLayout;
    final height = layout.childCrossAxisExtent * 4 / 3 + caption;
    return SliverGridRegularTileLayout(
      crossAxisCount: layout.crossAxisCount,
      mainAxisStride: height + mainAxisSpacing,
      crossAxisStride: layout.crossAxisStride,
      childMainAxisExtent: height,
      childCrossAxisExtent: layout.childCrossAxisExtent,
      reverseCrossAxis: layout.reverseCrossAxis,
    );
  }

  @override
  bool shouldRelayout(covariant _CoverGrid oldDelegate) =>
      caption != oldDelegate.caption || super.shouldRelayout(oldDelegate);
}

/// Desktop cookbook tile: the cover as an object (3:4, rounded, hairline),
/// name and recipe count underneath. Hover lifts it, shows the pointer and
/// reveals a "⋯" menu button with the same actions as right-click.
class _DesktopCookbookTile extends ConsumerStatefulWidget {
  final Cookbook cookbook;
  final bool isSelected;
  final List<_CookbookMember> members;
  final List<ContextMenuItem> menuItems;
  final VoidCallback onTap;

  /// Phones / tablets: no hover, so the menu button stays visible.
  final bool touch;

  const _DesktopCookbookTile({
    required this.cookbook,
    required this.isSelected,
    required this.members,
    required this.menuItems,
    required this.onTap,
    this.touch = false,
  });

  @override
  ConsumerState<_DesktopCookbookTile> createState() => _DesktopCookbookTileState();
}

class _DesktopCookbookTileState extends ConsumerState<_DesktopCookbookTile> {
  final _menuKey = GlobalKey();

  void _openMenu() {
    final box = _menuKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final pos = box.localToGlobal(Offset(0, box.size.height + 4));
    showAppContextMenu(context, pos, widget.menuItems);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final cookbook = widget.cookbook;
    final count = ref.watch(recipeCountProvider(cookbook.id)).valueOrNull;
    final hasImage = cookbook.imagePath != null &&
        cookbook.imagePath!.isNotEmpty &&
        FileExistsCache.exists(cookbook.imagePath!);

    return Clickable(
      onTap: widget.onTap,
      selected: widget.isSelected,
      focusRadius: widget.touch ? Radii.photoAll : Radii.lgAll,
      builder: (context, hovered) {
        final cover = ClipRRect(
          borderRadius: widget.touch ? Radii.photoAll : Radii.mdAll,
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                hasImage
                    ? buildFileImage(cookbook.imagePath!, fit: BoxFit.cover, cacheHeight: 440)
                    : const CookbookPlaceholderImage(height: double.infinity),
                // A downloaded Community cookbook whose creator
                // changed it: open it to review the update.
                if (hasCommunityUpdate(cookbook))
                  const Positioned(
                    left: Space.sm,
                    right: Space.sm,
                    bottom: Space.sm,
                    child: Align(alignment: Alignment.bottomRight, child: CookbookUpdateBadge()),
                  ),
                if (widget.members.length > 1)
                  Positioned(
                    left: Space.sm,
                    bottom: Space.sm,
                    child: Clickable(
                      onTap: () => _showCookbookMembers(context, cookbook, widget.members),
                      tooltip: AppLocalizations.of(context)!.cookbookPeopleTitle,
                      focusRadius: BorderRadius.circular(20),
                      builder: (context, _) => ExcludeSemantics(child: _AvatarStack(members: widget.members)),
                    ),
                  ),
                if (widget.isSelected)
                  Positioned(
                    top: Space.sm,
                    left: Space.sm,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                      child: Icon(Icons.check_rounded, color: c.onAccent, size: 14),
                    ),
                  ),
                if (!widget.touch)
                  Positioned(
                    top: Space.sm,
                    right: Space.sm,
                    child: AnimatedOpacity(
                      duration: Motion.fast,
                      opacity: hovered ? 1 : 0,
                      child: Material(
                        key: _menuKey,
                        color: c.desktopRaised.withValues(alpha: 0.94),
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: Icon(Icons.more_horiz_rounded, size: 18, color: c.textPrimary),
                          tooltip: l10n.moreLabel,
                          constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                          padding: EdgeInsets.zero,
                          onPressed: _openMenu,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );

        final caption = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cookbook.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: widget.touch ? 16 : 14,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  if (count != null)
                    Text(
                      l10n.countRecipes(count),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: widget.touch ? 14 : 12, color: c.textTertiary),
                    ),
                ],
              ),
            ),
            if (widget.touch)
              IconButton(
                key: _menuKey,
                icon: Icon(Icons.more_vert_rounded, size: 20, color: c.textSecondary),
                tooltip: l10n.moreLabel,
                constraints: const BoxConstraints.tightFor(width: 40, height: 40),
                padding: EdgeInsets.zero,
                onPressed: _openMenu,
              ),
          ],
        );

        if (!widget.touch) {
          return AnimatedContainer(
            duration: Motion.fast,
            curve: Motion.standard,
            transform: Matrix4.translationValues(0, hovered ? -3 : 0, 0),
            padding: const EdgeInsets.all(Space.sm),
            decoration: BoxDecoration(
              color: c.desktopWell,
              borderRadius: Radii.lgAll,
              border: Border.all(
                color: widget.isSelected ? c.accent : c.hairline,
                width: widget.isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.shadow.withValues(alpha: hovered ? 0.14 : 0.05),
                  blurRadius: hovered ? 20 : 6,
                  offset: Offset(0, hovered ? 8 : 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                cover,
                const SizedBox(height: Space.sm + 2),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                  child: caption,
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedContainer(
              duration: Motion.fast,
              curve: Motion.standard,
              decoration: BoxDecoration(
                borderRadius: Radii.photoAll,
                border: !widget.isSelected
                    ? null
                    : Border.all(color: c.accent, width: 2),
              ),
              child: cover,
            ),
            const SizedBox(height: Space.sm + 2),
            caption,
          ],
        );
      },
    );
  }
}

/// The cookbook that is open, large at the top of the shelf: its cover with
/// the name on it, the recipe count and its menu.
class _OpenCookbookCard extends ConsumerStatefulWidget {
  final Cookbook cookbook;
  final List<_CookbookMember> members;
  final List<ContextMenuItem> menuItems;
  final VoidCallback onTap;

  const _OpenCookbookCard({
    required this.cookbook,
    required this.members,
    required this.menuItems,
    required this.onTap,
  });

  @override
  ConsumerState<_OpenCookbookCard> createState() => _OpenCookbookCardState();
}

class _OpenCookbookCardState extends ConsumerState<_OpenCookbookCard> {
  final _menuKey = GlobalKey();

  void _openMenu() {
    final box = _menuKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    showAppContextMenu(context, box.localToGlobal(Offset(0, box.size.height + 4)), widget.menuItems);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cookbook = widget.cookbook;
    final count = ref.watch(recipeCountProvider(cookbook.id)).valueOrNull;
    final hasImage = cookbook.imagePath != null &&
        cookbook.imagePath!.isNotEmpty &&
        FileExistsCache.exists(cookbook.imagePath!);

    return Material(
      color: context.appColors.fill,
      borderRadius: Radii.cardAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: Stack(
            fit: StackFit.expand,
            children: [
              hasImage
                  ? buildFileImage(cookbook.imagePath!, fit: BoxFit.cover, cacheHeight: 700)
                  : const CookbookPlaceholderImage(height: double.infinity),
              // White words need a dark ground, whatever the photo is.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.3, 0.68, 1],
                    colors: [Color(0x00000000), Color(0x99000000), Color(0xD9000000)],
                  ),
                ),
              ),
              if (hasCommunityUpdate(cookbook))
                const Positioned(top: Space.md, left: Space.md, child: CookbookUpdateBadge()),
              Positioned(
                left: Space.lg,
                right: Space.xs,
                bottom: Space.sm,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: Space.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cookbook.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontSize: 24,
                                    height: 1.2,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                            ),
                            if (count != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                l10n.cookbookOpenNow(l10n.countRecipes(count)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 14.5, color: Colors.white),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (widget.members.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Space.sm),
                        child: Clickable(
                          onTap: () => _showCookbookMembers(context, cookbook, widget.members),
                          tooltip: AppLocalizations.of(context)!.cookbookPeopleTitle,
                          focusRadius: BorderRadius.circular(20),
                          builder: (context, _) => ExcludeSemantics(child: _AvatarStack(members: widget.members)),
                        ),
                      ),
                    IconButton(
                      key: _menuKey,
                      icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
                      tooltip: l10n.moreLabel,
                      onPressed: _openMenu,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MergeCookbooksSheet extends StatefulWidget {
  final List<Cookbook> allCookbooks;
  final String initialCookbookId;
  final void Function(List<String> cookbookIds, String newName) onMerge;

  const _MergeCookbooksSheet({
    required this.allCookbooks,
    required this.initialCookbookId,
    required this.onMerge,
  });

  @override
  State<_MergeCookbooksSheet> createState() => _MergeCookbooksSheetState();
}

class _MergeCookbooksSheetState extends State<_MergeCookbooksSheet> {
  late Set<String> _selectedIds;
  late TextEditingController _nameController;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _selectedIds = {widget.initialCookbookId};
    _nameController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _nameController.text = AppLocalizations.of(context)!.mergeCookbooksDefaultName;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canMerge = _selectedIds.length >= 2;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(l10n.mergeCookbooksTitle, subtitle: l10n.cravingCountSelected(_selectedIds.length)),
          // New cookbook name field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.mergeCookbooksNameLabel,
                prefixIcon: const Icon(Icons.book_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          // Cookbook selection list
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.4,
              ),
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: widget.allCookbooks.length,
                itemBuilder: (context, index) {
                  final cb = widget.allCookbooks[index];
                  final isSelected = _selectedIds.contains(cb.id);
                  return CheckboxListTile(
                    value: isSelected,
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          _selectedIds.add(cb.id);
                        } else {
                          _selectedIds.remove(cb.id);
                        }
                      });
                    },
                    title: Text(cb.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: cb.description != null && cb.description!.isNotEmpty
                        ? Text(cb.description!, maxLines: 1, overflow: TextOverflow.ellipsis)
                        : null,
                    secondary: const Icon(Icons.book),
                    controlAffinity: ListTileControlAffinity.trailing,
                  );
                },
              ),
            ),
          ),
          // Action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.mergeCookbooksCancel),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: canMerge
                        ? () => widget.onMerge(_selectedIds.toList(), _nameController.text)
                        : null,
                    icon: const Icon(Icons.merge_type, size: 18),
                    label: Text(l10n.mergeCookbooksButton(_selectedIds.length)),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
/// A circular member avatar (photo or initial fallback).
class _Avatar extends StatelessWidget {
  final _CookbookMember member;
  final double size;
  final Color? borderColor;
  const _Avatar({required this.member, this.size = 24, this.borderColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final picture = avatarImage(member.avatarUrl);
    final hasImg = picture != null;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.primaryContainer,
        border: Border.all(color: borderColor ?? theme.colorScheme.surface, width: 2),
        image: hasImg
            ? DecorationImage(image: picture, fit: BoxFit.cover)
            : null,
      ),
      alignment: Alignment.center,
      child: hasImg
          ? null
          : Text(
              member.initial,
              style: TextStyle(
                fontSize: size * 0.42,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
    );
  }
}

/// Overlapping avatar row for a shared cookbook (shows up to 3 + a "+N" chip).
class _AvatarStack extends StatelessWidget {
  final List<_CookbookMember> members;
  const _AvatarStack({required this.members});

  @override
  Widget build(BuildContext context) {
    const size = 26.0;
    const step = size * 0.62;
    final show = members.take(3).toList();
    final extra = members.length - show.length;
    final slots = show.length + (extra > 0 ? 1 : 0);
    return SizedBox(
      width: size + (slots - 1) * step,
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < show.length; i++)
            Positioned(
              left: i * step,
              child: _Avatar(member: show[i], size: size, borderColor: Colors.white),
            ),
          if (extra > 0)
            Positioned(
              left: show.length * step,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.6),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                alignment: Alignment.center,
                child: Text('+$extra',
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }
}
