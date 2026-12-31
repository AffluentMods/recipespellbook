import 'dart:async';

import '../../../utils/native_file_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/community_tags_data.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../services/admin_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/community_blocks.dart';
import '../../../services/community_service.dart';
import '../../../theme/app_colors.dart';
import '../admin/admin_moderation_screen.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/community/community_cookbook_card.dart';
import '../../widgets/community/community_feed_card.dart';
import '../../widgets/community/community_recipe_preview_sheet.dart';
import '../../widgets/community/community_recipe_save.dart';
import 'community_recipe_full_screen.dart' show CommunityRecipeRouteExtra, communityRecipeLocation;
import '../../widgets/placeholder_image.dart';
import '../../widgets/person_avatar.dart';
import '../../widgets/recipe_image.dart';
import 'community_publish_screen.dart';
import '../../widgets/sheet_chrome.dart';
import '../../widgets/app_controls.dart';
import '../../../theme/tokens.dart';
import '../../widgets/tap_area.dart';

// ════════════════════════════════════════════
//  COMMUNITY SCREEN — Browse & Search
// ════════════════════════════════════════════

enum _ViewMode { grid, list }
enum _BrowseMode { recipes, cookbooks }

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  final _community = CommunityService.instance;
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  _ViewMode _viewMode = _ViewMode.grid; // default to large image tiles
  _BrowseMode _browseMode = _BrowseMode.recipes; // Default to recipes
  String _sort = 'recent';
  String _query = '';
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  // The next page failed to load: show a retry instead of loading on scroll.
  bool _loadMoreFailed = false;
  // The first page failed to load: an error with a retry, not "nothing yet".
  bool _loadFailed = false;
  // Bumped by every fresh load, so a page that was still loading for the
  // old search or filter is dropped instead of appended.
  int _feedGeneration = 0;
  List<CommunityListItem> _items = [];
  List<CommunityRecipeFeedItem> _recipeItems = [];
  final Set<String> _selectedTags = {};
  bool _filterHasImages = false;

  /// Desktop: the most loved cookbooks, over the recipes. Empty until loaded,
  /// and when they cannot be.
  List<CommunityListItem> _featured = const [];
  bool _featuredAsked = false;

  /// Recipes saved this session — fills the card's bookmark in place.
  final Set<String> _savedRecipeIds = {};

  // Admin: hidden 10-tap trigger
  int _adminTapCount = 0;
  DateTime? _adminTapStart;
  int _pendingAdminCount = 0;

  @override
  void initState() {
    super.initState();
    _loadViewMode();
    _load();
    CommunityBlocks.instance.addListener(_dropBlocked);
    unawaited(CommunityBlocks.instance.refresh());
    _scrollController.addListener(_onScroll);
    _loadAdminCount();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_featuredAsked && Responsive.isDesktopLayout(context)) {
      _featuredAsked = true;
      _loadFeatured();
    }
  }

  /// Someone was blocked: what they shared leaves the page at once, and the
  /// rest stays where it is.
  void _dropBlocked() {
    if (!mounted) return;
    final blocks = CommunityBlocks.instance;
    setState(() {
      _recipeItems = _recipeItems.where((r) => !blocks.isBlocked(r.cookbook.publisherId)).toList();
      _items = _items.where((p) => !blocks.isBlocked(p.publisher.id)).toList();
      _featured = _featured.where((p) => !blocks.isBlocked(p.publisher.id)).toList();
    });
    _fillIfEmpty();
  }

  /// A page can be empty because everything on it was from blocked people:
  /// go on to the next instead of saying there is nothing.
  void _fillIfEmpty() {
    final empty = _browseMode == _BrowseMode.recipes ? _recipeItems.isEmpty : _items.isEmpty;
    if (empty && _hasMore && !_loading && !_loadFailed && !_loadMoreFailed && CommunityBlocks.instance.people.isNotEmpty) {
      _loadMore();
    }
  }

  Future<void> _loadFeatured() async {
    final result = await _community.browse(sort: 'popular', limit: 6);
    if (!mounted || result == null) return;
    setState(() => _featured = result.publications.where((p) => !p.isSingleRecipe).take(3).toList());
  }

  void _showMode(_BrowseMode mode) {
    setState(() => _browseMode = mode);
    _load();
  }

  @override
  void dispose() {
    CommunityBlocks.instance.removeListener(_dropBlocked);
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAdminCount() async {
    if (!AdminService.instance.isAdmin) return;
    final count = await AdminService.instance.getPendingCount();
    if (mounted) setState(() => _pendingAdminCount = count);
  }

  void _handleAdminTap() {
    if (!AdminService.instance.isAdmin) return;
    final now = DateTime.now();
    if (_adminTapStart == null || now.difference(_adminTapStart!) > const Duration(seconds: 3)) {
      _adminTapCount = 1;
      _adminTapStart = now;
    } else {
      _adminTapCount++;
      if (_adminTapCount >= 5) {
        _adminTapCount = 0;
        _adminTapStart = null;
        _openModeration();
      }
    }
  }

  void _openModeration() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AdminModerationScreen()))
        .then((_) => _loadAdminCount());
  }

  Future<void> _loadViewMode() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = prefs.getString('community_view_mode') ?? 'grid';
    if (mounted) setState(() => _viewMode = mode == 'list' ? _ViewMode.list : _ViewMode.grid);
  }

  Future<void> _saveViewMode(_ViewMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('community_view_mode', mode == _ViewMode.list ? 'list' : 'grid');
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_loading && _hasMore && !_loadMoreFailed) _loadMore();
    }
  }

  Future<void> _load() async {
    final generation = ++_feedGeneration;
    setState(() { _loading = true; _page = 1; _loadMoreFailed = false; });

    if (_browseMode == _BrowseMode.recipes) {
      final result = await _community.browseRecipes(
        sort: _sort == 'top_rated' ? 'popular' : _sort,
        page: 1,
        query: _query.isEmpty ? null : _query,
        tags: _selectedTags.isNotEmpty ? _selectedTags.toList() : null,
        hasImages: _filterHasImages ? true : null,
      );
      if (mounted && generation == _feedGeneration) {
        setState(() {
          _recipeItems = result?.recipes ?? [];
          _hasMore = result != null && result.page < result.totalPages;
          _loadFailed = result == null;
          _loading = false;
        });
      }
    } else {
      final result = await _community.browse(
        sort: _sort,
        page: 1,
        query: _query.isEmpty ? null : _query,
        tags: _selectedTags.isNotEmpty ? _selectedTags.toList() : null,
        hasImages: _filterHasImages ? true : null,
      );
      if (mounted && generation == _feedGeneration) {
        setState(() {
          // The cookbook tab shows cookbook publications only — single
          // recipes live in the recipes feed. The server filters this
          // too; this client-side guard covers older backends.
          _items = (result?.publications ?? [])
              .where((p) => !p.isSingleRecipe)
              .toList();
          _hasMore = result != null && result.page < result.totalPages;
          _loadFailed = result == null;
          _loading = false;
        });
      }
    }
    if (mounted && generation == _feedGeneration) _fillIfEmpty();
  }

  Future<void> _loadMore() async {
    if (_loading) return;
    final generation = _feedGeneration;
    final page = _page + 1;
    setState(() { _loading = true; _loadMoreFailed = false; });

    if (_browseMode == _BrowseMode.recipes) {
      final result = await _community.browseRecipes(
        sort: _sort == 'top_rated' ? 'popular' : _sort,
        page: page,
        query: _query.isEmpty ? null : _query,
        tags: _selectedTags.isNotEmpty ? _selectedTags.toList() : null,
        hasImages: _filterHasImages ? true : null,
      );
      if (mounted && generation == _feedGeneration) {
        setState(() {
          _loading = false;
          // A failed page keeps _hasMore and _page as they were, so the
          // retry asks for the same page again.
          if (result == null) {
            _loadMoreFailed = true;
            return;
          }
          _page = page;
          // New items can shift pages between requests (sort by recent,
          // random), so a recipe may come back twice: keep the first.
          final seen = {for (final r in _recipeItems) if (r.id != null) r.id};
          _recipeItems.addAll(result.recipes.where((r) => r.id == null || seen.add(r.id)));
          _hasMore = result.page < result.totalPages;
        });
      }
    } else {
      final result = await _community.browse(
        sort: _sort,
        page: page,
        query: _query.isEmpty ? null : _query,
        tags: _selectedTags.isNotEmpty ? _selectedTags.toList() : null,
        hasImages: _filterHasImages ? true : null,
      );
      if (mounted && generation == _feedGeneration) {
        setState(() {
          _loading = false;
          if (result == null) {
            _loadMoreFailed = true;
            return;
          }
          _page = page;
          // Same single-recipe guard as _load (older backends), and the
          // same duplicate guard as the recipe feed.
          final seen = {for (final p in _items) p.id};
          _items.addAll(
            result.publications.where((p) => !p.isSingleRecipe && seen.add(p.id)),
          );
          _hasMore = result.page < result.totalPages;
        });
      }
    }
    if (mounted && generation == _feedGeneration) _fillIfEmpty();
  }

  /// The row under the feed: a spinner while the next page loads, a retry
  /// when it failed.
  Widget _feedFooter() {
    if (_loadMoreFailed && !_loading) {
      final l10n = AppLocalizations.of(context)!;
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.communityFeedLoadMoreFailed,
                  style: TextStyle(color: Theme.of(context).colorScheme.outline)),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _loadMore,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.actionRetry),
              ),
            ],
          ),
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  bool get _showFeedFooter => _loading || _loadMoreFailed;

  /// The feed did not load: say so and offer a retry, instead of an empty
  /// feed that looks like nothing was ever published. Scrollable, so pull
  /// to refresh works too.
  Widget _loadFailedView(ThemeData theme, AppLocalizations l10n) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.2),
        Icon(Icons.cloud_off_rounded, size: 80, color: theme.colorScheme.outline),
        const SizedBox(height: 16),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              l10n.communityLoadFailed,
              style: TextStyle(color: theme.colorScheme.outline, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.actionRetry),
          ),
        ),
      ],
    );
  }

  /// Desktop Kitchen Table header: Fraunces title (admin tap preserved) with
  /// wrapping actions so long German labels never overflow at 1024px.
  Widget _desktopHeaderBar(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    final c = context.appColors;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final isWide = windowWidth >= 1800;
    final edgePad = isWide ? Space.xxxl : Space.xxl;
    final titleStyle = theme.textTheme.headlineSmall?.copyWith(
      fontFamily: 'Fraunces',
      fontSize: isWide ? 32 : 27,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
      height: 1.15,
      color: c.textPrimary,
    );

    final actions = Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.end,
      children: [
        Badge(
          isLabelVisible: _selectedTags.isNotEmpty || _filterHasImages,
          label: Text('${_selectedTags.length + (_filterHasImages ? 1 : 0)}'),
          offset: const Offset(-2, 2),
          child: ToolbarTextButton(
            icon: Icons.label_outline_rounded,
            label: l10n.communityPublishTags,
            selected: _selectedTags.isNotEmpty || _filterHasImages,
            onPressed: _showFilterSheet,
          ),
        ),
        ToolbarIconButton(
          icon: _viewMode == _ViewMode.grid ? Icons.view_list_rounded : Icons.grid_view_rounded,
          tooltip: _viewMode == _ViewMode.grid ? l10n.communityListView : l10n.communityGridView,
          onPressed: () {
            final newMode = _viewMode == _ViewMode.grid ? _ViewMode.list : _ViewMode.grid;
            setState(() => _viewMode = newMode);
            _saveViewMode(newMode);
          },
        ),
        if (AdminService.instance.isAdmin)
          ToolbarIconButton(
            icon: Icons.shield_outlined,
            tooltip: l10n.adminModerationPanel,
            onPressed: _openModeration,
          ),
        ToolbarTextButton(
          icon: Icons.inventory_2_outlined,
          label: l10n.communityMyPublications,
          onPressed: () => context.push('/community/my-publications').then((_) { if (mounted) _load(); }),
        ),
        FilledButton.icon(
          onPressed: () => _showPublishChooser(context),
          icon: Icon(Icons.publish_rounded, size: 18, color: c.onAccent),
          label: Text(l10n.communityPublish),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(edgePad, Space.xl, edgePad, Space.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final title = GestureDetector(
            excludeFromSemantics: true,
            onTap: _handleAdminTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    l10n.navCommunity,
                    style: titleStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_pendingAdminCount > 0 && AdminService.instance.isAdmin) ...[
                  const SizedBox(width: Space.sm),
                  RowCount(_pendingAdminCount, emphasized: true),
                ],
              ],
            ),
          );
          if (constraints.maxWidth < 920) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                title,
                const SizedBox(height: Space.sm),
                Align(alignment: AlignmentDirectional.centerEnd, child: actions),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              title,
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

  /// Desktop: search, Recipes/Cookbooks and sort on a soft Kitchen Table well bar.
  Widget _desktopFilterRow(BuildContext context, AppLocalizations l10n) {
    final c = context.appColors;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final isWide = windowWidth >= 1800;
    final isNarrowDesktop = windowWidth < 1180;
    final edgePad = isWide ? Space.xxxl : Space.xxl;
    return Padding(
      padding: EdgeInsets.fromLTRB(edgePad, 0, edgePad, Space.sm),
      child: Container(
        key: const ValueKey('community-desktop-filter-well'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm + 2),
        decoration: BoxDecoration(
          color: c.desktopWell,
          borderRadius: Radii.lgAll,
          border: Border.all(color: c.hairline),
        ),
        child: Wrap(
          spacing: Space.md,
          runSpacing: Space.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ToolbarSearchField(
              controller: _searchController,
              hintText: l10n.communitySearchHint,
              width: isNarrowDesktop ? 220 : (isWide ? 340 : 280),
              onChanged: (v) {
                if (v.isEmpty && _query.isNotEmpty) {
                  setState(() => _query = '');
                  _load();
                }
              },
              onSubmitted: (v) {
                setState(() => _query = v.trim());
                _load();
              },
            ),
            TouchSegmented<_BrowseMode>(
              segments: [
                TouchSegment(value: _BrowseMode.recipes, label: l10n.communityBrowseRecipes),
                TouchSegment(value: _BrowseMode.cookbooks, label: l10n.communityBrowseCookbooks),
              ],
              selected: _browseMode,
              onChanged: _showMode,
            ),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                _SortChip(label: l10n.communitySortRecent, value: 'recent', selected: _sort, onSelected: _onSortChanged),
                _SortChip(label: l10n.communitySortPopular, value: 'popular', selected: _sort, onSelected: _onSortChanged),
                _SortChip(label: l10n.communitySortMostDownloaded, value: 'downloads', selected: _sort, onSelected: _onSortChanged),
                _SortChip(label: l10n.communitySortTopRated, value: 'top_rated', selected: _sort, onSelected: _onSortChanged),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Soft Kitchen Table card surface used around desktop community cards.
  Widget _desktopWellCard(BuildContext context, Widget child) {
    final c = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.desktopWell,
        borderRadius: Radii.xlAll,
        border: Border.all(color: c.hairline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final desktop = Responsive.isDesktopLayout(context);

    return Scaffold(
      key: desktop ? const ValueKey('community-desktop') : null,
      backgroundColor: desktop ? context.appColors.desktopPage : context.appColors.surface,
      appBar: desktop ? null : AppBar(
        backgroundColor: context.appColors.surface,
        centerTitle: false,
        titleSpacing: Navigator.of(context).canPop() ? 0 : Space.xl,
        title: GestureDetector(
          excludeFromSemantics: true,
          onTap: _handleAdminTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: TouchPageTitle(l10n.navCommunity)),
              if (_pendingAdminCount > 0 && AdminService.instance.isAdmin) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$_pendingAdminCount',
                    style: TextStyle(color: theme.colorScheme.onError, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: l10n.moreLabel,
            icon: Icon(Icons.more_horiz_rounded, color: context.appColors.textSecondary),
            onSelected: (value) {
              if (value == 'admin') {
                _openModeration();
                return;
              }
              if (value == 'mine') {
                context.push('/community/my-publications').then((_) { if (mounted) _load(); });
                return;
              }
              final newMode = _viewMode == _ViewMode.grid ? _ViewMode.list : _ViewMode.grid;
              setState(() => _viewMode = newMode);
              _saveViewMode(newMode);
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'mine', child: Text(l10n.communityMyPublications)),
              if (AdminService.instance.isAdmin) PopupMenuItem(value: 'admin', child: Text(l10n.adminModerationPanel)),
              if (_browseMode == _BrowseMode.recipes)
                PopupMenuItem(
                  value: 'view',
                  child: Text(_viewMode == _ViewMode.grid ? l10n.communityListView : l10n.communityGridView),
                ),
            ],
          ),
          HeaderPill(label: l10n.communityPublish, onPressed: () => _showPublishChooser(context)),
          const SizedBox(width: Space.xl),
        ],
      ),
      body: Responsive.constrainWidth(context, maxWidth: 1800, child: Column(
        children: [
          if (desktop) _desktopHeaderBar(context, theme, l10n),
          if (desktop) _desktopFilterRow(context, l10n),
          // ── Search bar ──
          if (!desktop) Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, 0),
            child: Row(
              children: [
                Expanded(
                  child: TouchSearchField(
                    controller: _searchController,
                    hintText: l10n.communitySearchHint,
                    onChanged: (v) {
                      if (v.isEmpty && _query.isNotEmpty) {
                        setState(() => _query = '');
                        _load();
                      }
                    },
                    onSubmitted: (v) {
                      setState(() => _query = v.trim());
                      _load();
                    },
                  ),
                ),
                const SizedBox(width: Space.sm),
                TouchFieldButton(
                  icon: Icons.tune_rounded,
                  tooltip: l10n.communityPublishTags,
                  active: _selectedTags.isNotEmpty || _filterHasImages,
                  badge: _selectedTags.length + (_filterHasImages ? 1 : 0),
                  onPressed: _showFilterSheet,
                ),
              ],
            ),
          ),

          // ── Recipes or cookbooks ──
          if (!desktop) Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, 0),
            child: TouchTabs<_BrowseMode>(
              selected: _browseMode,
              onChanged: (v) {
                setState(() => _browseMode = v);
                _load();
              },
              segments: [
                TouchSegment(value: _BrowseMode.recipes, label: l10n.communityBrowseRecipes),
                TouchSegment(value: _BrowseMode.cookbooks, label: l10n.communityBrowseCookbooks),
              ],
            ),
          ),

          // ── Followed creators rail (only when user has follows) ──
          const _CreatorsYouFollowRail(),

          // ── Sort chips ──
          if (!desktop) Container(
            padding: const EdgeInsets.only(top: Space.md),
            alignment: AlignmentDirectional.centerStart,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Space.xl),
              child: Row(
                children: [
                  _SortChip(label: l10n.communitySortRecent, value: 'recent', selected: _sort, onSelected: _onSortChanged),
                  const SizedBox(width: 8),
                  _SortChip(label: l10n.communitySortPopular, value: 'popular', selected: _sort, onSelected: _onSortChanged),
                  const SizedBox(width: 8),
                  _SortChip(label: l10n.communitySortMostDownloaded, value: 'downloads', selected: _sort, onSelected: _onSortChanged),
                  const SizedBox(width: 8),
                  _SortChip(label: l10n.communitySortTopRated, value: 'top_rated', selected: _sort, onSelected: _onSortChanged),
                ],
              ),
            ),
          ),

          // ── Active filter indicator ──
          if (_selectedTags.isNotEmpty || _filterHasImages)
            Padding(
              padding: EdgeInsets.fromLTRB(desktop ? 16 : Space.xl, 8, desktop ? 16 : Space.xl, 0),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (_filterHasImages)
                    _ActiveFilterChip(
                      label: l10n.communityHasImages,
                      icon: Icons.image,
                      onRemove: () { setState(() => _filterHasImages = false); _load(); },
                    ),
                  ..._selectedTags.map((tagId) {
                    final tagData = communityTags.where((t) => t.id == tagId).firstOrNull;
                    return _ActiveFilterChip(
                      label: tagData != null ? '${tagData.emoji} ${tagData.name}' : tagId,
                      onRemove: () { setState(() => _selectedTags.remove(tagId)); _load(); },
                    );
                  }),
                ],
              ),
            ),

          // ── Feed ──
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              // Touch swipe only: on desktop a mouse drag selects text.
              onHorizontalDragEnd: desktop ? null : (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity.abs() < 300) return; // ignore weak swipes
                setState(() {
                  // Swipe left → cookbooks (next), swipe right → recipes (prev)
                  _browseMode = velocity < 0 ? _BrowseMode.cookbooks : _BrowseMode.recipes;
                });
                _load();
              },
              child: RefreshIndicator(
                onRefresh: () async => _load(),
                child: _browseMode == _BrowseMode.recipes
                    ? _buildRecipeFeed(context, theme, l10n)
                    : (_items.isEmpty && !_loading && _loadFailed
                  ? _loadFailedView(theme, l10n)
                  : _items.isEmpty && !_loading
                  ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                  Icon(Icons.menu_book_outlined, size: 80, color: theme.colorScheme.outline),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      _query.isNotEmpty ? l10n.communityNoResultsFor(_query) : l10n.communityNoCookbooksYet,
                      style: TextStyle(color: theme.colorScheme.outline, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        _query.isNotEmpty
                            ? l10n.communityTryDifferentSearch
                            : l10n.communityBeFirstToShare,
                        style: TextStyle(color: theme.colorScheme.outline, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  if (_query.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(onPressed: () { _searchController.clear(); setState(() => _query = ''); _load(); },
                          child: Text(l10n.communityClearSearch)),
                    ),
                  ],
                ],
              )
                  : _viewMode == _ViewMode.grid
                  ? _buildGridView(context)
                  : _buildListView(context)),
              ),
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildRecipeFeed(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    if (_recipeItems.isEmpty && !_loading && _loadFailed) return _loadFailedView(theme, l10n);
    if (_recipeItems.isEmpty && !_loading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          Icon(Icons.restaurant_menu, size: 80, color: theme.colorScheme.outline),
          const SizedBox(height: 16),
          Center(
            child: Text(
              _query.isNotEmpty ? l10n.communityNoResultsFor(_query) : l10n.communityNoRecipesYet,
              style: TextStyle(color: theme.colorScheme.outline, fontSize: 16),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _query.isNotEmpty
                    ? l10n.communityTryDifferentSearch
                    : l10n.communityPublishToShare,
                style: TextStyle(color: theme.colorScheme.outline, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    }

    if (_viewMode == _ViewMode.grid) {
      return _buildRecipeGridView(context, theme);
    }
    return _buildRecipeListView(context, theme);
  }

  /// Publish entry point: choose between publishing a whole cookbook
  /// (the original flow) or a single recipe (search → pick → publish).
  void _showPublishChooser(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            TouchRow(
              icon: Icons.menu_book_outlined,
              title: l10n.communityPublishCookbookOption,
              subtitle: l10n.communityPublishCookbookOptionSub,
              onTap: () {
                Navigator.pop(ctx);
                context.push('/community/publish').then((_) { if (mounted) _load(); });
              },
            ),
            TouchRow(
              icon: Icons.restaurant_menu_rounded,
              title: l10n.communityPublishSingleRecipeOption,
              subtitle: l10n.communityPublishSingleRecipeOptionSub,
              onTap: () {
                Navigator.pop(ctx);
                _showSingleRecipePicker(context);
              },
            ),
            const SizedBox(height: Space.md),
          ],
        ),
      ),
    );
  }

  /// Searchable picker over the user's local recipes; tapping one opens
  /// the single-recipe publish flow for it.
  Future<void> _showSingleRecipePicker(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final all = await ref.read(recipeDaoProvider).watchAllRecipesGlobal().first;
    if (!context.mounted) return;

    Responsive.showAdaptiveSheet(
      context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        var query = '';
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final q = query.trim().toLowerCase();
            final filtered = q.isEmpty
                ? all
                : all.where((r) => r.title.toLowerCase().contains(q)).toList();
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.7,
                child: Column(
                  children: [
                    SheetTitle(l10n.communityPickRecipeToPublish),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.sm),
                      child: Column(
                        children: [
                          TextField(
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText: l10n.communitySearchYourRecipes,
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              isDense: true,
                            ),
                            onChanged: (v) => setSheetState(() => query = v),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(child: Text(l10n.searchNoResults, style: TextStyle(color: Theme.of(ctx).colorScheme.outline)))
                          : ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (_, i) {
                                final r = filtered[i];
                                return ListTile(
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      width: 44, height: 44,
                                      child: RecipeImage.thumbnail(
                                        imagePath: r.imagePath,
                                        recipeId: r.id,
                                        recipeName: r.title,
                                        course: r.courseId,
                                        category: r.categoryId,
                                        width: 44, height: 44,
                                      ),
                                    ),
                                  ),
                                  title: Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    Navigator.of(context, rootNavigator: true).push(
                                      MaterialPageRoute(
                                        builder: (_) => CommunityPublishScreen(singleRecipeId: r.id),
                                      ),
                                    ).then((_) { if (mounted) _load(); });
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Coming back from a cookbook, recipe or author keeps the feed as it was:
  /// the place on the page and what was loaded. Only publishing reloads it.
  VoidCallback? _openAuthor(CommunityRecipeFeedItem recipe) {
    final id = recipe.cookbook.publisherId;
    return id == null || id.isEmpty ? null : () => context.push('/community/creator/$id');
  }

  void _onRecipeTap(BuildContext context, CommunityRecipeFeedItem recipe) {
    showCommunityRecipePreview(
      context,
      recipe: recipe,
      alreadySaved: recipe.id != null && _savedRecipeIds.contains(recipe.id),
      // Single-recipe publications have no cookbook to view — null hides the
      // button and the attribution tap target.
      onViewCookbook: recipe.cookbook.isSingleRecipe
          ? null
          : () {
              context.push('/community/${recipe.cookbook.id}');
            },
      onOpenAuthor: _openAuthor(recipe),
      // Saves in place: returns true so the sheet swaps to "Saved" and the
      // feed card's bookmark fills.
      onSaveRecipe: (closePreview) => _saveRecipeFromPreview(context, recipe, closePreview),
      onExpandRecipe: () {
        // The feed only has a preview of the recipe: it shows at once while
        // the page loads the whole of it (nutrition, notes, source and so
        // on), found by its id, which also survives a reload.
        final preview = CommunityRecipe(
          id: recipe.id,
          cookCount: recipe.cookCount,
          title: recipe.title,
          description: recipe.description,
          imagePath: recipe.imagePath,
          servings: recipe.servings,
          prepTimeMinutes: recipe.prepTimeMinutes,
          cookTimeMinutes: recipe.cookTimeMinutes,
          courseId: recipe.courseId,
          ingredients: recipe.ingredients,
          steps: recipe.steps,
          tags: recipe.tags,
        );
        context.push(
          communityRecipeLocation(recipe.cookbook.id, preview, 0),
          extra: CommunityRecipeRouteExtra(preview, complete: false),
        );
      },
    );
  }

  /// Save directly to the user's single cookbook, or open the picker when
  /// there is a choice. Returns true when the recipe was saved (so the
  /// preview sheet can flip to its "Saved" state).
  Future<bool> _saveRecipeFromPreview(
      BuildContext context, CommunityRecipeFeedItem recipe, VoidCallback closePreview) async {
    final cookbooks = ref.read(cookbooksProvider).valueOrNull ?? [];
    if (cookbooks.length == 1) {
      await _saveRecipeToCookbook(context, recipe, cookbooks.first.id);
      return recipe.id == null || _savedRecipeIds.contains(recipe.id);
    }
    // Zero or many cookbooks: hand off to the picker sheet (which closes this
    // preview first), so the preview does not falsely claim a save.
    if (context.mounted) {
      closePreview();
      _showSaveRecipeSheet(context, recipe);
    }
    return false;
  }

  // One card widget serves both the single-column feed and the grid toggle
  // (community handoff, recipes feed).

  EdgeInsets _feedPadding(BuildContext context) {
    if (!Responsive.isDesktopLayout(context)) {
      return const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.xxxl);
    }
    final isWide = MediaQuery.sizeOf(context).width >= 1800;
    final edgePad = isWide ? Space.xxxl : Space.xxl;
    return EdgeInsets.fromLTRB(edgePad, Space.md, edgePad, Space.xxxl);
  }

  CommunityFeedCard _feedCard(BuildContext context, CommunityRecipeFeedItem recipe, {required bool dense}) {
    return CommunityFeedCard(
      recipe: recipe,
      dense: dense,
      saved: recipe.id != null && _savedRecipeIds.contains(recipe.id),
      onOpen: () => _onRecipeTap(context, recipe),
      onOpenCookbook: recipe.cookbook.isSingleRecipe
          ? null
          : () => context.push('/community/${recipe.cookbook.id}'),
      onOpenAuthor: _openAuthor(recipe),
      onSave: () => _showSaveRecipeSheet(context, recipe),
    );
  }

  Widget _buildRecipeGridView(BuildContext context, ThemeData theme) {
    final desktop = Responsive.isDesktopLayout(context);
    if (!desktop) {
      final columns = Responsive.cookbookColumns(context).clamp(2, 4);
      final lead = _recipeItems.isEmpty ? 0 : 1;
      final rows = ((_recipeItems.length - lead) / columns).ceil() + lead;
      return ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: _feedPadding(context),
        itemCount: rows + (_showFeedFooter ? 1 : 0),
        itemBuilder: (context, row) {
          if (row >= rows) return _feedFooter();
          if (row < lead) {
            final recipe = _recipeItems.first;
            return Padding(
              padding: const EdgeInsets.only(bottom: Space.xl),
              child: CommunityLeadCard(
                recipe: recipe,
                saved: recipe.id != null && _savedRecipeIds.contains(recipe.id),
                onOpen: () => _onRecipeTap(context, recipe),
                onSave: () => _showSaveRecipeSheet(context, recipe),
              ),
            );
          }
          final start = lead + (row - lead) * columns;
          return Padding(
            padding: const EdgeInsets.only(bottom: Space.xl),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < columns; c++) ...[
                  if (c > 0) const SizedBox(width: 12),
                  Expanded(
                    child: start + c < _recipeItems.length
                        ? _feedCard(context, _recipeItems[start + c], dense: true)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          );
        },
      );
    }

    final isWide = MediaQuery.sizeOf(context).width >= 1800;
    final pad = _feedPadding(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final avail =
            (constraints.maxWidth - pad.horizontal).clamp(1.0, double.infinity);
        final columns =
            ((avail + Space.lg) / (isWide ? 280 : 252)).floor().clamp(2, isWide ? 6 : 4);
        final featured = _featured.isNotEmpty &&
            _query.isEmpty &&
            _selectedTags.isEmpty &&
            !_filterHasImages;
        final lead = featured ? 1 : 0;
        final rows = (_recipeItems.length / columns).ceil() + lead;
        return ListView.builder(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: pad,
          itemCount: rows + (_showFeedFooter ? 1 : 0),
          itemBuilder: (context, row) {
            if (row >= rows) return _feedFooter();
            if (row < lead) return _featuredRow(context, availWidth: avail);
            final start = (row - lead) * columns;
            return Padding(
              padding: const EdgeInsets.only(bottom: Space.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < columns; c++) ...[
                    if (c > 0) const SizedBox(width: Space.lg),
                    Expanded(
                      child: start + c < _recipeItems.length
                          ? _desktopWellCard(
                              context,
                              _feedCard(context, _recipeItems[start + c], dense: true),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Featured cookbooks across, then the heading of the recipes below them.
  Widget _featuredRow(BuildContext context, {required double availWidth}) {
    final l10n = AppLocalizations.of(context)!;
    final featuredCols = availWidth >= 820 ? 3 : 2;
    Widget title(String text, {VoidCallback? onSeeAll}) => Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFamily: 'Fraunces',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: context.appColors.textPrimary,
                    ),
              ),
            ),
            if (onSeeAll != null) TextButton(onPressed: onSeeAll, child: Text(l10n.seeAll)),
          ],
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title(l10n.communityBrowseCookbooks, onSeeAll: () => _showMode(_BrowseMode.cookbooks)),
          const SizedBox(height: Space.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < featuredCols; i++) ...[
                if (i > 0) const SizedBox(width: Space.lg),
                Expanded(
                  child: i < _featured.length
                      ? _desktopWellCard(
                          context,
                          CommunityCookbookCard(
                            item: _featured[i],
                            onTap: () => context.push('/community/${_featured[i].id}'),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
          const SizedBox(height: Space.xxl),
          title(l10n.communityBrowseRecipes),
        ],
      ),
    );
  }

  Widget _buildRecipeListView(BuildContext context, ThemeData theme) {
    final desktop = Responsive.isDesktopLayout(context);
    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: _feedPadding(context),
      itemCount: _recipeItems.length + (_showFeedFooter ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _recipeItems.length) return _feedFooter();
        final card = _feedCard(context, _recipeItems[index], dense: false);
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: desktop ? _desktopWellCard(context, card) : card,
        );
      },
    );
  }

  // Cookbook feed: one wide cover after another on a phone, a grid of them
  // where there is room.
  Widget _buildGridView(BuildContext context) {
    final desktop = Responsive.isDesktopLayout(context);
    if (!desktop) {
      final columns = Responsive.useNavRail(context)
          ? Responsive.cookbookColumns(context).clamp(2, 4)
          : 1;
      final rows = (_items.length / columns).ceil();
      return ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: _feedPadding(context),
        itemCount: rows + (_showFeedFooter ? 1 : 0),
        itemBuilder: (context, row) {
          if (row >= rows) return _feedFooter();
          final start = row * columns;
          return Padding(
            padding: const EdgeInsets.only(bottom: Space.xxl),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var c = 0; c < columns; c++) ...[
                  if (c > 0) const SizedBox(width: 12),
                  Expanded(
                    child: start + c < _items.length
                        ? CommunityCookbookCard(
                            item: _items[start + c],
                            dense: columns > 2,
                            onTap: () => context.push('/community/${_items[start + c].id}'),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          );
        },
      );
    }

    final isWide = MediaQuery.sizeOf(context).width >= 1800;
    final pad = _feedPadding(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final avail =
            (constraints.maxWidth - pad.horizontal).clamp(1.0, double.infinity);
        final columns =
            ((avail + Space.lg) / (isWide ? 300 : 272)).floor().clamp(2, isWide ? 5 : 4);
        final rows = (_items.length / columns).ceil();
        return ListView.builder(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: pad,
          itemCount: rows + (_showFeedFooter ? 1 : 0),
          itemBuilder: (context, row) {
            if (row >= rows) return _feedFooter();
            final start = row * columns;
            return Padding(
              padding: const EdgeInsets.only(bottom: Space.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < columns; c++) ...[
                    if (c > 0) const SizedBox(width: Space.lg),
                    Expanded(
                      child: start + c < _items.length
                          ? _desktopWellCard(
                              context,
                              CommunityCookbookCard(
                                item: _items[start + c],
                                dense: columns > 2,
                                onTap: () => context.push('/community/${_items[start + c].id}'),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildListView(BuildContext context) => _buildGridView(context);

  void _onSortChanged(String value) {
    setState(() => _sort = value);
    _load();
  }

  void _showSaveRecipeSheet(BuildContext context, CommunityRecipeFeedItem recipe) {
    final l10n = AppLocalizations.of(context)!;
    final cookbooks = ref.read(cookbooksProvider).valueOrNull ?? [];

    Responsive.showAdaptiveSheet(
      context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return SafeArea(child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SheetTitle(l10n.communitySaveRecipeTo(recipe.title)),
            if (cookbooks.isEmpty)
              ListTile(
                leading: const Icon(Icons.add_circle_outline),
                title: Text(l10n.communityNewCookbook),
                subtitle: Text(l10n.communityCreateCookbookFirstToSave),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/cookbooks');
                },
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: cookbooks.map((c) => ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 40, height: 40,
                        child: c.imagePath != null && c.imagePath!.isNotEmpty && FileExistsCache.exists(c.imagePath!)
                            ? buildFileImage(c.imagePath!, fit: BoxFit.cover, cacheHeight: 80)
                            : const CookbookPlaceholderImage(width: 40, height: 40),
                      ),
                    ),
                    title: Text(c.name),
                    onTap: () async {
                      Navigator.pop(ctx);
                      await _saveRecipeToCookbook(context, recipe, c.id);
                    },
                  )).toList(),
                ),
              ),
            const SizedBox(height: 16),
          ]),
        ));
      },
    );
  }

  /// Saves the whole recipe, not the feed's preview of it: the publication
  /// is fetched and the recipe written as a cookbook download writes it
  /// (photos, step photos, tags, nutrition, notes, source, sub-recipes).
  Future<void> _saveRecipeToCookbook(BuildContext context, CommunityRecipeFeedItem recipe, String cookbookId) async {
    final saved = await saveCommunityRecipeWithFeedback(
      context,
      ref,
      publicationId: recipe.cookbook.id,
      recipeId: recipe.id,
      title: recipe.title,
      cookbookId: cookbookId,
    );
    if (saved && mounted && recipe.id != null) {
      setState(() => _savedRecipeIds.add(recipe.id!));
    }
  }

  void _showFilterSheet() {
    final l10n = AppLocalizations.of(context)!;
    // Snapshot current state for the sheet
    final sheetTags = Set<String>.from(_selectedTags);
    bool sheetHasImages = _filterHasImages;

    // Trending tags & search state
    List<CommunityTagItem> trendingTags = [];
    List<CommunityTagItem> searchResults = [];
    bool trendingLoaded = false;
    bool searching = false;
    String searchQuery = '';
    final tagSearchController = TextEditingController();
    Timer? debounceTimer;

    // Live result count for the apply button (community handoff): the only
    // reason anyone opens a filter is to see how many results it produces.
    int? resultCount;
    bool countLoading = false;
    bool countStarted = false;
    Timer? countTimer;

    Responsive.showAdaptiveSheet(
      context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final theme = Theme.of(ctx);

          // Load trending on first build
          if (!trendingLoaded) {
            trendingLoaded = true;
            final tagContext = _browseMode == _BrowseMode.recipes ? 'recipes' : 'cookbooks';
            _community.getTrendingTags(limit: 12, context: tagContext).then((tags) {
              if (ctx.mounted) {
                setSheetState(() => trendingTags = tags);
              }
            });
          }

          void onSearchChanged(String value) {
            debounceTimer?.cancel();
            final q = value.trim();
            if (q.isEmpty) {
              setSheetState(() { searchQuery = ''; searchResults = []; searching = false; });
              return;
            }
            setSheetState(() { searchQuery = q; searching = true; });
            debounceTimer = Timer(const Duration(milliseconds: 350), () {
              _community.searchTags(q, limit: 15).then((results) {
                if (ctx.mounted) {
                  setSheetState(() { searchResults = results; searching = false; });
                }
              });
            });
          }

          // Debounced live count of the tentative filter, read from the
          // browse endpoint's total for the current browse mode.
          void refreshCount() {
            countTimer?.cancel();
            setSheetState(() => countLoading = true);
            countTimer = Timer(const Duration(milliseconds: 300), () async {
              final tags = sheetTags.isNotEmpty ? sheetTags.toList() : null;
              final images = sheetHasImages ? true : null;
              int total;
              if (_browseMode == _BrowseMode.recipes) {
                final r = await _community.browseRecipes(
                  sort: _sort == 'top_rated' ? 'popular' : _sort,
                  page: 1, tags: tags, hasImages: images,
                );
                total = r?.total ?? 0;
              } else {
                final r = await _community.browse(
                  sort: _sort, page: 1, tags: tags, hasImages: images,
                );
                total = r?.total ?? 0;
              }
              if (ctx.mounted) {
                setSheetState(() { resultCount = total; countLoading = false; });
              }
            });
          }

          if (!countStarted) {
            countStarted = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (ctx.mounted) refreshCount();
            });
          }

          // Build the tag list to show (search results or trending + curated fallback)
          final bool isSearching = searchQuery.isNotEmpty;
          final displayTags = isSearching ? searchResults : trendingTags;

          // Also build curated tags as fallback when trending is empty
          final curatedFallback = communityTags.map((t) => CommunityTagItem(
            tagName: t.id,
            displayName: t.name,
            emoji: t.emoji,
            isCurated: true,
          )).toList();

          final tagsToShow = displayTags.isEmpty && !isSearching ? curatedFallback : displayTags;

          return AdaptiveDraggableSheet(
            initialChildSize: 0.55,
            minChildSize: 0.35,
            maxChildSize: 0.85,
            builder: (_, scrollController) => Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: SheetPresentation.surfaceRadius(ctx),
              ),
              child: Material(type: MaterialType.transparency, child: Column(
                children: [
                  // ── Drag handle ──
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: Center(
                      child: const SheetHandle(top: 0),
                    ),
                  ),

                  // ── Selected chips row ──
                  if (sheetTags.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: SizedBox(
                        height: 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: sheetTags.map((tagId) {
                            // Find display info from any source
                            final curated = communityTags.where((t) => t.id == tagId).firstOrNull;
                            final label = curated != null ? '${curated.emoji} ${curated.name}' : '#$tagId';
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: InputChip(
                                label: Text(label, style: const TextStyle(fontSize: 12)),
                                onDeleted: () {
                                  setSheetState(() => sheetTags.remove(tagId));
                                  refreshCount();
                                },
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                selectedColor: theme.colorScheme.primaryContainer,
                                selected: true,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                  // ── Search field ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: TextField(
                      controller: tagSearchController,
                      decoration: InputDecoration(
                        hintText: l10n.communitySearchTags,
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                tooltip: l10n.communityClearSearch,
                                onPressed: () {
                                  tagSearchController.clear();
                                  onSearchChanged('');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: theme.colorScheme.surfaceContainerHighest,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        isDense: true,
                      ),
                      onChanged: onSearchChanged,
                    ),
                  ),

                  // ── Section header ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    child: Row(
                      children: [
                        Text(
                          isSearching ? l10n.communityPublishTags : l10n.communitySortPopular,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.outline,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Tag list ──
                  Expanded(
                    child: searching
                        ? const Center(child: CircularProgressIndicator())
                        : tagsToShow.isEmpty && isSearching
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    l10n.communityNoTagsFound(searchQuery),
                                    style: TextStyle(color: theme.colorScheme.outline),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                controller: scrollController,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                itemCount: tagsToShow.length,
                                itemBuilder: (_, i) {
                                  final tag = tagsToShow[i];
                                  final isSelected = sheetTags.contains(tag.tagName);
                                  // Selectable row with the standard checkbox
                                  // (community handoff): selection stays visible
                                  // after the sheet closes. Tapping the row
                                  // never navigates away.
                                  return InkWell(
                                    onTap: () {
                                      setSheetState(() {
                                        if (isSelected) {
                                          sheetTags.remove(tag.tagName);
                                        } else {
                                          sheetTags.add(tag.tagName);
                                        }
                                      });
                                      refreshCount();
                                    },
                                    child: Container(
                                      constraints: const BoxConstraints(minHeight: 48),
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 30, height: 30,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: theme.colorScheme.surfaceContainerHighest,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(tag.displayEmoji, style: const TextStyle(fontSize: 16)),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  tag.displayName,
                                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                                                ),
                                                if (tag.useCount > 0)
                                                  Text(
                                                    l10n.countRecipes(tag.useCount),
                                                    style: TextStyle(fontSize: 12, color: theme.colorScheme.outline),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          _FilterCheckbox(checked: isSelected),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),

                  // ── Has photos only (checkbox, same as tag rows) ──
                  InkWell(
                    onTap: () {
                      setSheetState(() => sheetHasImages = !sheetHasImages);
                      refreshCount();
                    },
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.filterHasPhotosOnly,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                                Text(l10n.filterHasPhotosOnlySub,
                                    style: TextStyle(fontSize: 12, color: theme.colorScheme.outline)),
                              ],
                            ),
                          ),
                          _FilterCheckbox(checked: sheetHasImages),
                        ],
                      ),
                    ),
                  ),

                  // ── Clear + Apply (live count) ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setSheetState(() {
                                  sheetTags.clear();
                                  sheetHasImages = false;
                                });
                                refreshCount();
                              },
                              child: Text(l10n.actionClear),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: FilledButton(
                              // Disabled at zero, with "No matches" — a filter
                              // whose result is invisible until applied gets
                              // used once.
                              onPressed: (resultCount == 0 && !countLoading)
                                  ? null
                                  : () {
                                      debounceTimer?.cancel();
                                      countTimer?.cancel();
                                      Navigator.pop(ctx);
                                      setState(() {
                                        _selectedTags
                                          ..clear()
                                          ..addAll(sheetTags);
                                        _filterHasImages = sheetHasImages;
                                      });
                                      _load();
                                    },
                              child: Text(
                                countLoading || resultCount == null
                                    ? l10n.filterApply(resultCount ?? 0)
                                    : (resultCount == 0
                                        ? l10n.filterNoMatches
                                        : l10n.filterApply(resultCount!)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )),
            ),
          );
        },
      ),
    ).whenComplete(() {
      debounceTimer?.cancel();
      countTimer?.cancel();
      tagSearchController.dispose();
    });
  }
}

// ════════════════════════════════════════════
//  FILTER CHECKBOX (filter sheet rows)
// ════════════════════════════════════════════

/// The selection control shared by every filter row (community handoff): a
/// 26px rounded checkbox, accent-filled when checked. Orange only ever means
/// selection here, never status.
class _FilterCheckbox extends StatelessWidget {
  final bool checked;
  const _FilterCheckbox({required this.checked});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      checked: checked,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: checked ? colors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: checked ? colors.accent : colors.outline,
            width: 2,
          ),
        ),
        child: checked
            ? Icon(Icons.check, size: 18, color: colors.onAccent)
            : null,
      ),
    );
  }
}

// ════════════════════════════════════════════
//  ACTIVE FILTER CHIP (dismissible)
// ════════════════════════════════════════════

class _ActiveFilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onRemove;

  const _ActiveFilterChip({required this.label, this.icon, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.only(left: 8, right: 2, top: 2, bottom: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: theme.accentText),
            const SizedBox(width: 4),
          ],
          Text(label, style: TextStyle(fontSize: 11, color: theme.accentText, fontWeight: FontWeight.w500)),
          TapArea(
            child: Tooltip(
              message: AppLocalizations.of(context)!.actionRemove,
              child: InkWell(
                onTap: onRemove,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.close, size: 12, color: theme.accentText),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════
//  SORT CHIP
// ════════════════════════════════════════════

class _SortChip extends StatelessWidget {
  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onSelected;

  const _SortChip({required this.label, required this.value, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return TouchChip(label: label, selected: value == selected, onTap: () => onSelected(value));
  }
}

// ════════════════════════════════════════════
//  STAR RATING WIDGET
// ════════════════════════════════════════════

class StarRating extends StatelessWidget {
  final double rating;
  final int count;
  final double size;
  final bool showCount;

  const StarRating({super.key, required this.rating, this.count = 0, this.size = 14, this.showCount = true});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: AppLocalizations.of(context)!.ratingOutOfFive(rating.round()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...List.generate(5, (i) {
            final starValue = i + 1;
            if (rating >= starValue) {
              return Icon(Icons.star, size: size, color: Theme.of(context).accentText);
            } else if (rating >= starValue - 0.5) {
              return Icon(Icons.star_half, size: size, color: Theme.of(context).accentText);
            }
            return Icon(Icons.star_border, size: size, color: theme.colorScheme.outline.withValues(alpha: 0.3));
          }),
          if (showCount && count > 0) ...[
            const SizedBox(width: 4),
            Text('(${MaterialLocalizations.of(context).formatDecimal(count)})', style: TextStyle(fontSize: size - 2, color: theme.colorScheme.outline)),
          ],
        ],
      ),
    );
  }
}


// ════════════════════════════════════════════
//  CREATORS YOU FOLLOW (horizontal rail)
// ════════════════════════════════════════════

/// Horizontally-scrolling list of creators the user follows. Hidden when
/// the user follows nobody (no point taking up vertical space). Tapping
/// a creator goes to their profile screen. Tapping their latest pub goes
/// straight to it.
class _CreatorsYouFollowRail extends ConsumerStatefulWidget {
  const _CreatorsYouFollowRail();

  @override
  ConsumerState<_CreatorsYouFollowRail> createState() => _CreatorsYouFollowRailState();
}

class _CreatorsYouFollowRailState extends ConsumerState<_CreatorsYouFollowRail> {
  List<FollowedCreator>? _follows;

  @override
  void initState() {
    super.initState();
    CommunityBlocks.instance.addListener(_blocksChanged);
    _load();
  }

  @override
  void dispose() {
    CommunityBlocks.instance.removeListener(_blocksChanged);
    super.dispose();
  }

  void _blocksChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    if (!AuthService.instance.isSignedIn) {
      setState(() => _follows = const []);
      return;
    }
    final list = await CommunityService.instance.getMyFollows();
    if (mounted) setState(() => _follows = list);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final follows = _follows?.where((c) => !CommunityBlocks.instance.isBlocked(c.id)).toList();
    if (follows == null) return const SizedBox.shrink();
    if (follows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.creatorsYouFollow,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          SizedBox(
            // The picture and two lines of name, at any text size.
            height: 60 + MediaQuery.textScalerOf(context).scale(34),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: follows.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (ctx, i) {
                final c = follows[i];
                return _CreatorChip(creator: c);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CreatorChip extends StatelessWidget {
  final FollowedCreator creator;
  const _CreatorChip({required this.creator});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        // Tap creator → their profile
        context.push('/community/creator/${creator.id}');
      },
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            PersonAvatar(
              avatarUrl: creator.avatarUrl,
              name: creator.name,
              radius: 28,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.18),
              foregroundColor: theme.accentText,
            ),
            const SizedBox(height: 4),
            Text(
              creator.name,
              style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w500),
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
