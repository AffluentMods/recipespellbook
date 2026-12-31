import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';

import 'recipe_screen.dart';
import '../cookbooks/cookbook_update_sheet.dart';
import '../../../database/database.dart';
import '../../../models/recipe_filter.dart';
import '../../../models/recipe_pair.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/recipe_pairs_provider.dart';
import '../../../providers/recipe_search_provider.dart';
import '../../../providers/recipe_taxonomy_provider.dart';
import '../../../services/recipe_search.dart';
import '../../../utils/recipe_taxonomy.dart';
import '../../../utils/recipe_title.dart';
import '../../../utils/text_scale.dart';
import '../../widgets/app_context_menu.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/desktop_week_dock.dart';
import '../../widgets/new_recipe_dialog.dart';
import '../../widgets/sub_recipe_selection_sheet.dart';
import '../../widgets/selection_action_bar.dart';
import '../../../services/sync_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/collab_service.dart';
import '../../../providers/collab_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../providers/subscription_provider.dart';
import '../../layouts/master_detail_layout.dart';
import '../../../utils/responsive_utils.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_refresh_indicator.dart';
import '../../widgets/keycap.dart';
import '../../widgets/recipe_cards.dart';
import '../../widgets/recipe_filter_sheet.dart';
import '../../widgets/sheet_chrome.dart';
import '../../widgets/taxonomy_picker_sheet.dart';
import '../../widgets/version_switch.dart' show versionRoleLabel;

/// Generic recipe list screen with filtering by course/category/tags
/// Supports view size, sorting, search, and tag filtering
class RecipeListScreen extends ConsumerStatefulWidget {
  final String cookbookId;
  final String? courseId;
  final String? categoryId;
  final String title;
  final bool showAllRecipes; // For "View All Recipes" mode

  const RecipeListScreen({
    super.key,
    required this.cookbookId,
    this.courseId,
    this.categoryId,
    required this.title,
    this.showAllRecipes = false,
  });

  @override
  ConsumerState<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends ConsumerState<RecipeListScreen> {
  _ViewSize _viewSize = _ViewSize.medium;
  _SortMode _sort = _SortMode.aToZ;
  String _searchQuery = '';
  RecipeFilter _filter = RecipeFilter.none;

  /// The chosen chip over the desktop grid: a course id, [_quick] or
  /// [_favorites]; null shows everything.
  String? _chip;
  static const _quick = '#quick';
  static const _favorites = '#favorites';
  String? _selectedRecipeId; // Desktop master-detail
  bool _detailClosedByUser = false;

  final TextEditingController _searchController = TextEditingController();

  // Keyboard navigation of the master list on desktop (arrow up/down).
  final FocusNode _listFocusNode = FocusNode(debugLabel: 'recipeListNav');

  // ── Multi-select state ──
  bool _isSelecting = false;
  final Set<String> _selectedIds = {};
  List<Recipe> _currentVisibleRecipes = [];
  List<CollapsedRecipeEntry<Recipe>> _currentVisibleEntries = [];

  /// Last plainly-clicked / toggled recipe — the anchor for Shift-click ranges.
  String? _anchorId;

  /// Count the published selection toolbar was built with (republish on change
  /// so the desktop toolbar's "N selected" stays live).
  int _publishedSelectionCount = 0;

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelecting = false;
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _enterSelection(String id) {
    setState(() {
      _isSelecting = true;
      _selectedIds.add(id);
    });
  }

  Future<void> _showFilters() async {
    // The counts in the sheet need the ingredients and tags of every recipe.
    await ref.read(recipeSearchIndexProvider.future);
    if (!mounted) return;
    await showRecipeFilterSheet(
      context,
      filter: _filter,
      cookbookId: _effectiveCookbookId,
      onChanged: (filter) {
        if (mounted) setState(() => _filter = filter);
      },
      countFor: (filter) {
        final pairs =
            ref.read(recipePairsProvider).valueOrNull ?? const <String, ResolvedRecipePair>{};
        return collapsePairedRecipes(
          recipes: _narrow(_allHere, filter: filter),
          pairs: pairs,
          idOf: (r) => r.id,
          titleOf: (r) => r.title,
        ).length;
      },
    );
  }

  void _clearNarrowing() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _filter = RecipeFilter.none;
      _chip = null;
    });
  }

  void _exitSelection() {
    setState(() {
      _isSelecting = false;
      _selectedIds.clear();
    });
  }

  void _selectAll(List<Recipe> recipes) {
    setState(() => _selectedIds.addAll(recipes.map((r) => r.id)));
  }

  /// The shared multi-select bar for the recipe grid: Category / Favorite /
  /// Copy inline, Course + Move under More, Delete pinned. Callbacks use the
  /// State's own context (stable for the widget's lifetime).
  SelectionActionBar _buildSelectionBar() {
    final l10n = AppLocalizations.of(context)!;
    return SelectionActionBar(
      actions: [
        SelectionAction(
            icon: Icons.category_outlined,
            label: l10n.bulkCategory,
            onTap: () => _bulkSetCategory(context)),
        SelectionAction(
            icon: Icons.favorite_border,
            label: l10n.bulkFavorite,
            onTap: () => _bulkFavorite()),
        SelectionAction(
            icon: Icons.copy_outlined,
            label: l10n.bulkCopyLabel,
            onTap: () => _bulkCopyToCookbook(context)),
      ],
      moreActions: [
        SelectionAction(
            icon: Icons.restaurant_outlined,
            label: l10n.bulkCourse,
            onTap: () => _bulkSetCourse(context)),
        SelectionAction(
            icon: Icons.drive_file_move_outlined,
            label: l10n.bulkMoveLabel,
            onTap: () => _bulkMoveToCookbook(context)),
      ],
      destructive: SelectionAction(
        icon: Icons.delete_outline,
        label: l10n.bulkDeleteLabel,
        destructive: true,
        onTap: () => _bulkDelete(context),
      ),
      count: _selectedIds.length,
      onClear: _exitSelection,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _listFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recipeDao = ref.watch(recipeDaoProvider);
    final useNavRail = Responsive.useNavRail(context);

    // Get cookbookId from provider if not explicitly passed
    final effectiveCookbookId = widget.cookbookId.isNotEmpty
        ? widget.cookbookId
        : (ref.watch(selectedCookbookIdProvider) ?? 'starter');

    // Rebuild when my collab permissions change so gated controls update.
    ref.watch(collabRevisionProvider);
    // Can I add/modify recipes in this cookbook? Always yes for my own; for a
    // shared-in cookbook only when I have edit/add permission.
    final canEditHere = !CollabService.instance.isCollabCookbook(effectiveCookbookId) ||
        CollabService.instance.canEditCookbook(effectiveCookbookId);

    // Which course and category a recipe counts under is decided in one place
    // (see [RecipeTaxonomy]), so the list holds what Browse counted.
    _ownCourses = ref.watch(customCoursesProvider(effectiveCookbookId)).valueOrNull ?? const [];
    _taxonomy = RecipeTaxonomy(
      courses: _ownCourses,
      categories: ref.watch(customCategoriesProvider(effectiveCookbookId)).valueOrNull ?? const [],
    );
    if (_searchQuery.trim().isNotEmpty || !_filter.isEmpty) {
      ref.watch(recipeAllergyCheckProvider);
      _index = ref.watch(recipeSearchIndexProvider);
    } else {
      _index = null;
    }
    final recipeStream = recipeDao.watchRecipesForCookbook(effectiveCookbookId);

    // Publish/withdraw the shared selection action bar (the shell renders it in
    // place of the bottom nav). Post-frame so we never mutate a provider
    // mid-build.
    final selecting = _isSelecting && _selectedIds.isNotEmpty;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final hasBar = ref.read(selectionBarProvider) != null;
      if (selecting &&
          (!hasBar || _publishedSelectionCount != _selectedIds.length)) {
        _publishedSelectionCount = _selectedIds.length;
        ref.read(selectionBarProvider.notifier).state = _buildSelectionBar();
      } else if (!selecting && hasBar) {
        _publishedSelectionCount = 0;
        ref.read(selectionBarProvider.notifier).state = null;
      }
    });

    // Desktop / pointer layout: a browsable grid, which becomes a compact list
    // beside the recipe once one is opened (resizable master/detail).
    if (Responsive.isDesktopLayout(context)) {
      return _buildDesktop(
        recipeStream: recipeStream,
        cookbookId: effectiveCookbookId,
        canEditHere: canEditHere,
      );
    }

    final c = context.appColors;
    final wide = useNavRail;

    // Phone / tablet: a paper page — title, a search field with tag and sort
    // beside it, then the library as picture cards (or rows / big cards).
    return Scaffold(
      backgroundColor: c.surface,
      appBar: _isSelecting
          ? AppBar(
              backgroundColor: c.surface,
              leading: IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: _exitSelection,
              ),
              titleSpacing: 0,
              title: TouchPageTitle(l10n.selectAllBar(_selectedIds.length, _currentVisibleRecipes.length)),
              actions: [
                TextButton(
                  onPressed: () => _selectAll(_currentVisibleRecipes),
                  child: Text(l10n.selectAll),
                ),
              ],
            )
          : AppBar(
              backgroundColor: c.surface,
              centerTitle: false,
              titleSpacing: Navigator.of(context).canPop() ? 0 : Space.xl,
              title: TouchPageTitle(widget.title),
              actions: [
                PopupMenuButton<_ViewSize>(
                  icon: Icon(_viewSize.icon, color: c.textSecondary),
                  tooltip: l10n.tooltipViewSize,
                  onSelected: (size) => setState(() => _viewSize = size),
                  itemBuilder: (ctx) => _ViewSize.values.map((size) {
                    return PopupMenuItem(
                      value: size,
                      child: Row(children: [
                        Icon(size.icon, size: 20, color: _viewSize == size ? c.accentText : c.textTertiary),
                        const SizedBox(width: Space.md),
                        Text(size.label(l10n)),
                      ]),
                    );
                  }).toList(),
                ),
                if (canEditHere) ...[
                  const SizedBox(width: Space.xs),
                  HeaderPill(
                    icon: Icons.add_rounded,
                    label: l10n.actionAdd,
                    tooltip: l10n.recipeAdd,
                    onPressed: () => _showAddRecipeDialog(context),
                  ),
                ],
                SizedBox(width: wide ? Space.xxl : Space.xl),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(62),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(wide ? Space.xxl : Space.xl, Space.xs, wide ? Space.xxl : Space.xl, Space.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: TouchSearchField(
                          controller: _searchController,
                          hintText: l10n.searchHint,
                          onChanged: (value) => setState(() => _searchQuery = value),
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      TouchFieldButton(
                        icon: Icons.tune_rounded,
                        tooltip: l10n.searchFilters,
                        active: !_filter.isEmpty,
                        badge: _filter.count,
                        onPressed: _showFilters,
                      ),
                      const SizedBox(width: Space.sm),
                      PopupMenuButton<_SortMode>(
                        tooltip: l10n.sortOrder,
                        onSelected: (sort) => setState(() => _sort = sort),
                        position: PopupMenuPosition.under,
                        itemBuilder: (ctx) => _SortMode.values.map((sort) {
                          return PopupMenuItem(
                            value: sort,
                            child: Row(children: [
                              Icon(sort.icon, size: 20, color: _sort == sort ? c.accentText : c.textTertiary),
                              const SizedBox(width: Space.md),
                              Text(sort.label(l10n)),
                            ]),
                          );
                        }).toList(),
                        child: IgnorePointer(
                          child: TouchFieldButton(
                            icon: Icons.sort_rounded,
                            tooltip: l10n.sortOrder,
                            active: _sort != _SortMode.aToZ,
                            onPressed: () {},
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      body: AppRefreshIndicator(
        onRefresh: _onRefresh,
        child: _recipesBody(recipeStream, effectiveCookbookId, _buildList),
      ),
    );
  }

  /// What this build works with: the user's own courses, the rule for courses
  /// and categories, the search index (only while something is asked of it)
  /// and the recipes this page is about.
  List<CustomCourse> _ownCourses = const [];
  RecipeTaxonomy _taxonomy = RecipeTaxonomy();
  AsyncValue<List<RecipeSearchDoc>>? _index;
  List<Recipe> _allHere = const [];

  /// The [recipes] that the search, the filter and the [chip] leave, best
  /// match first while searching.
  List<Recipe> _narrow(List<Recipe> recipes, {required RecipeFilter filter, String? chip}) {
    if (chip != null) recipes = recipes.where((r) => _matchesChip(r, chip)).toList();
    final query = RecipeQuery(_searchQuery);
    if (query.isEmpty && filter.isEmpty) return recipes;
    final index = {
      for (final d in ref.read(recipeSearchIndexProvider).valueOrNull ?? const <RecipeSearchDoc>[]) d.recipe.id: d,
    };
    final allergies = ref.read(recipeAllergyCheckProvider);
    final docs = [
      for (final r in recipes) index[r.id]?.withRecipe(r) ?? RecipeSearchDoc(recipe: r),
    ].where((d) => filter.matches(d, _taxonomy, allergies: allergies));
    return [for (final d in query.rank(docs)) d.recipe];
  }

  /// Navigate to recipe: either inline (two-pane) or full-screen (single pane).
  void _openRecipe(BuildContext context, String id) {
    if (Responsive.useTwoPane(context)) {
      setState(() {
        _selectedRecipeId = id;
        _detailClosedByUser = false;
      });
    } else {
      context.push('/recipe/$id');
    }
  }

  /// Right-click context menu for a recipe card/row (desktop/web only: the
  /// [ContextMenuRegion] is a pass-through on mobile).
  List<ContextMenuItem> _recipeContextItems(BuildContext ctx, Recipe recipe) {
    final l10n = AppLocalizations.of(ctx)!;
    final dao = ref.read(recipeDaoProvider);
    final canEdit = _canEditCookbook(recipe.cookbookId);
    final canDelete = _canDeleteInCookbook(recipe.cookbookId);
    return [
      ContextMenuItem(
        icon: Icons.open_in_new,
        label: l10n.actionView,
        onTap: () => _openRecipe(ctx, recipe.id),
      ),
      if (canEdit)
        ContextMenuItem(
          icon: Icons.edit,
          label: l10n.actionEdit,
          onTap: () => ctx.push('/recipe/${recipe.id}/edit'),
        ),
      ContextMenuItem(
        icon: recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
        label: l10n.bulkFavorite,
        onTap: () => dao.toggleFavorite(recipe.id, !recipe.isFavorite),
      ),
      if (canEdit)
        ContextMenuItem(
          icon: Icons.copy_outlined,
          label: l10n.bulkCopyLabel,
          onTap: () => dao.duplicateRecipe(recipe.id),
        ),
      ContextMenuItem(
        icon: Icons.check_circle_outline,
        label: _selectedIds.contains(recipe.id) ? l10n.selectionClear : l10n.selectAction,
        onTap: () {
          if (_selectedIds.contains(recipe.id)) {
            _toggleSelection(recipe.id);
          } else {
            _enterSelection(recipe.id);
            _anchorId = recipe.id;
          }
        },
      ),
      if (canDelete)
        ContextMenuItem(
          icon: Icons.delete_outline,
          label: l10n.actionDelete,
          isDestructive: true,
          onTap: () => _trashWithUndo(recipe.id),
        ),
    ];
  }

  // ════════════════════════════════════════════════════════════════
  //  DESKTOP (pointer) LAYOUT
  // ════════════════════════════════════════════════════════════════

  /// Pointer click semantics for a recipe card/row:
  ///  * ⌘/Ctrl-click toggles it in the multi-selection,
  ///  * Shift-click selects the range from the anchor,
  ///  * a plain click toggles while selecting, otherwise opens the recipe.
  void _onDesktopTap(String id) {
    // Keep keyboard control (arrows, Enter, Esc, Del, ⌘A) on the list.
    _listFocusNode.requestFocus();
    final kb = HardwareKeyboard.instance;
    final additive = usesCommandKey ? kb.isMetaPressed : kb.isControlPressed;
    if (kb.isShiftPressed && _anchorId != null) {
      final ids = _currentVisibleRecipes.map((r) => r.id).toList();
      final a = ids.indexOf(_anchorId!);
      final b = ids.indexOf(id);
      if (a >= 0 && b >= 0) {
        final lo = a < b ? a : b;
        final hi = a < b ? b : a;
        setState(() {
          _isSelecting = true;
          _selectedIds.addAll(ids.sublist(lo, hi + 1));
        });
        return;
      }
    }
    if (additive) {
      _anchorId = id;
      if (_isSelecting) {
        _toggleSelection(id);
      } else {
        _enterSelection(id);
      }
      return;
    }
    if (_isSelecting) {
      _anchorId = id;
      _toggleSelection(id);
      return;
    }
    _anchorId = id;
    _openRecipe(context, id);
  }

  /// The recipes of this page, narrowed, sorted, and pair-collapsed, given to [builder].
  Widget _recipesBody(
    Stream<List<Recipe>> recipeStream,
    String cookbookId,
    Widget Function(List<CollapsedRecipeEntry<Recipe>> entries) builder, {
    /// Put above the recipes, and kept when none of them match.
    Widget Function(List<Recipe> all)? header,
  }) {
    final pairs =
        ref.watch(recipePairsProvider).valueOrNull ?? const <String, ResolvedRecipePair>{};
    return StreamBuilder<List<Recipe>>(
      stream: recipeStream,
      builder: (context, snapshot) {
        final waiting = snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData;
        if (waiting || (_index != null && !_index!.hasValue && _index!.isLoading)) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = _allHere = [
          for (final r in snapshot.data ?? const <Recipe>[])
            if (widget.showAllRecipes ||
                _taxonomy.matches(r, courseId: widget.courseId, categoryId: widget.categoryId))
              r,
        ];
        Widget framed(Widget child) => header == null
            ? child
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [header(all), Expanded(child: child)],
              );
        final chip = header == null ? null : _chip;
        final found = _narrow(all, filter: _filter, chip: chip);
        // A search shows the best match first, unless an order was chosen.
        final searching = _searchQuery.trim().isNotEmpty;
        final recipes = searching && _sort == _SortMode.aToZ ? found : _sortRecipes(found);
        final entries = collapsePairedRecipes(
          recipes: recipes,
          pairs: pairs,
          idOf: (r) => r.id,
          titleOf: (r) => r.title,
        );
        _currentVisibleEntries = entries;
        _currentVisibleRecipes = [for (final e in entries) e.recipe];
        if (entries.isEmpty) {
          return framed(_EmptyState(
            title: widget.title,
            isSearching: searching || !_filter.isEmpty || chip != null,
            onClear: _clearNarrowing,
            cookbookId: cookbookId,
            courseId: widget.courseId,
            categoryId: widget.categoryId,
            canEdit: _canEditCookbook(cookbookId),
          ));
        }
        return framed(builder(entries));
      },
    );
  }

  bool _matchesChip(Recipe r, String chip) {
    if (chip == _favorites) return r.isFavorite;
    if (chip == _quick) return (recipeMinutes(r) ?? 31) <= 30;
    return _taxonomy.courseOf(r) == chip;
  }

  Widget _sortMenu({required Widget child}) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    return PopupMenuButton<_SortMode>(
      tooltip: l10n.sortOrder,
      onSelected: (sort) => setState(() => _sort = sort),
      position: PopupMenuPosition.under,
      itemBuilder: (ctx) => _SortMode.values.map((sort) {
        return PopupMenuItem(
          value: sort,
          height: 36,
          child: Row(children: [
            Icon(sort.icon, size: 18, color: _sort == sort ? c.accentText : c.textTertiary),
            const SizedBox(width: Space.md),
            Text(sort.label(l10n), style: Theme.of(context).textTheme.bodyMedium),
          ]),
        );
      }).toList(),
      child: IgnorePointer(child: child),
    );
  }

  /// Active recipe shown in the desktop detail pane: explicit user selection,
  /// else the first visible recipe unless the user closed the detail pane.
  String? _effectiveSelectedId(List<CollapsedRecipeEntry<Recipe>> entries) {
    if (_selectedRecipeId != null) return _selectedRecipeId;
    if (_detailClosedByUser || entries.isEmpty) return null;
    return entries.first.id;
  }

  Widget _wrapDraggableRecipe(
    Recipe recipe,
    Widget child, {
    String? displayTitleOverride,
  }) {
    final c = context.appColors;
    final cleanTitle = normalizeTitle(displayTitleOverride ?? recipe.title).title;
    return Draggable<RecipeDragPayload>(
      data: RecipeDragPayload.recipe(recipe),
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        elevation: 6,
        borderRadius: Radii.lgAll,
        color: c.desktopRaised,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.restaurant_menu_rounded, size: 16, color: c.accentText),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    cleanTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: child),
      child: child,
    );
  }

  Widget _desktopToolsBar(
    AppLocalizations l10n,
    AppColors c, {
    required bool narrow,
  }) {
    final padH = narrow ? 12.0 : 16.0;
    final largeText = textGrowth(context) > 1.0;
    final quickChip = _KitchenToolChip(
      key: const ValueKey('desktop-quick-filter-chip'),
      label: l10n.cravingCatUnder30,
      selected: _chip == _quick,
      compact: narrow,
      bounded: largeText,
      onTap: () => setState(
        () => _chip = _chip == _quick ? null : _quick,
      ),
    );
    final filterChip = _KitchenToolChip(
      key: const ValueKey('desktop-filter-chip'),
      icon: Icons.tune_rounded,
      label: l10n.searchFilters,
      selected: !_filter.isEmpty,
      badgeCount: _filter.count,
      compact: narrow,
      bounded: largeText,
      onTap: _showFilters,
    );
    final sortChip = _sortMenu(
      child: _KitchenToolChip(
        key: const ValueKey('desktop-sort-chip'),
        icon: Icons.sort_rounded,
        label: _sort.label(l10n),
        selected: _sort != _SortMode.aToZ,
        compact: narrow,
        bounded: largeText,
        onTap: () {},
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(padH, 0, padH, 10),
      child: largeText
          ? Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [quickChip, filterChip, sortChip],
            )
          : LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          quickChip,
                          const SizedBox(width: 6),
                          filterChip,
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: sortChip,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildDesktop({
    required Stream<List<Recipe>> recipeStream,
    required String cookbookId,
    required bool canEditHere,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final theme = Theme.of(context);
    final windowWidth = MediaQuery.sizeOf(context).width;
    final isWideWindow = windowWidth >= 1800;
    final isNarrowDesktop = windowWidth < 1180;
    final padH = isNarrowDesktop ? 12.0 : 16.0;

    final updateFor = widget.courseId == null && widget.categoryId == null
        ? (ref.watch(cookbooksProvider).valueOrNull ?? const <Cookbook>[])
            .where((b) => b.id == cookbookId && hasCommunityUpdate(b))
            .firstOrNull
        : null;

    final pairs =
        ref.watch(recipePairsProvider).valueOrNull ?? const <String, ResolvedRecipePair>{};

    Widget keys(Widget child) => Focus(
          focusNode: _listFocusNode,
          autofocus: true,
          onKeyEvent: _handleListKey,
          child: child,
        );

    return Scaffold(
      backgroundColor: c.desktopPage,
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Recipe>>(
              stream: recipeStream,
              builder: (context, snapshot) {
                final waiting =
                    snapshot.connectionState == ConnectionState.waiting &&
                        !snapshot.hasData;
                final loadingIndex =
                    _index != null && !_index!.hasValue && _index!.isLoading;
                final all = _allHere = [
                  for (final r in snapshot.data ?? const <Recipe>[])
                    if (widget.showAllRecipes ||
                        _taxonomy.matches(
                          r,
                          courseId: widget.courseId,
                          categoryId: widget.categoryId,
                        ))
                      r,
                ];
                final found = _narrow(all, filter: _filter, chip: _chip);
                final searching = _searchQuery.trim().isNotEmpty;
                final recipes = searching && _sort == _SortMode.aToZ
                    ? found
                    : _sortRecipes(found);
                final entries = collapsePairedRecipes(
                  recipes: recipes,
                  pairs: pairs,
                  idOf: (r) => r.id,
                  titleOf: (r) => r.title,
                );
                _currentVisibleEntries = entries;
                _currentVisibleRecipes = [for (final e in entries) e.recipe];

                final effectiveSelectedId = Responsive.useTwoPane(context)
                    ? _effectiveSelectedId(entries)
                    : _selectedRecipeId;

                Widget listContent;
                if (waiting || loadingIndex) {
                  listContent = const Center(child: CircularProgressIndicator());
                } else if (entries.isEmpty) {
                  listContent = _EmptyState(
                    title: widget.title,
                    isSearching: searching || !_filter.isEmpty || _chip != null,
                    onClear: _clearNarrowing,
                    cookbookId: cookbookId,
                    courseId: widget.courseId,
                    categoryId: widget.categoryId,
                    canEdit: canEditHere,
                  );
                } else if (isWideWindow) {
                  listContent = LayoutBuilder(
                    builder: (context, constraints) {
                      const gap = 12.0;
                      const horizPad = 16.0;
                      final avail =
                          (constraints.maxWidth - horizPad * 2).clamp(1.0, double.infinity);
                      final columns = ((avail + gap) /
                              (RecipePhotoTile.minTileWidth + gap))
                          .floor()
                          .clamp(1, 6);
                      return GridView.builder(
                        key: const PageStorageKey('recipe_tiles_desktop_wide'),
                        padding: const EdgeInsets.fromLTRB(
                          horizPad,
                          3,
                          horizPad,
                          16,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisExtent: RecipePhotoTile.heightFor(context),
                          crossAxisSpacing: gap,
                          mainAxisSpacing: gap,
                        ),
                        itemCount: entries.length,
                        itemBuilder: (context, i) {
                          final entry = entries[i];
                          final r = entry.recipe;
                          return _wrapDraggableRecipe(
                            r,
                            RecipePhotoTile(
                              key: ValueKey(r.id),
                              recipe: r,
                              active:
                                  entry.containsId(effectiveSelectedId) &&
                                      !_isSelecting,
                              selecting: _isSelecting,
                              selected: _selectedIds.contains(r.id),
                              isCollapsedPair: entry.isCollapsedPair,
                              displayTitleOverride: entry.displayTitleOverride,
                              contextItems: _recipeContextItems(context, r),
                              onTap: () => _onDesktopTap(r.id),
                              onToggleFavorite: () => ref
                                  .read(recipeDaoProvider)
                                  .toggleFavorite(r.id, !r.isFavorite),
                            ),
                            displayTitleOverride: entry.displayTitleOverride,
                          );
                        },
                      );
                    },
                  );
                } else {
                  listContent = ListView.builder(
                    key: const PageStorageKey('recipe_rows_desktop'),
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: entries.length,
                    itemBuilder: (context, i) {
                      final entry = entries[i];
                      final r = entry.recipe;
                      return _wrapDraggableRecipe(
                        r,
                        RecipeListRow(
                          key: ValueKey(r.id),
                          recipe: r,
                          active:
                              entry.containsId(effectiveSelectedId) &&
                                  !_isSelecting,
                          selecting: _isSelecting,
                          selected: _selectedIds.contains(r.id),
                          isCollapsedPair: entry.isCollapsedPair,
                          displayTitleOverride: entry.displayTitleOverride,
                          contextItems: _recipeContextItems(context, r),
                          onTap: () => _onDesktopTap(r.id),
                        ),
                        displayTitleOverride: entry.displayTitleOverride,
                      );
                    },
                  );
                }

                final master = Material(
                  key: const ValueKey('recipe-list-master-pane'),
                  color: c.desktopPage,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (updateFor != null)
                        CookbookUpdateBanner(
                          cookbook: updateFor,
                          padding: EdgeInsets.fromLTRB(padH, 12, padH, 0),
                        ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(padH, 16, padH, 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontSize: isWideWindow ? 26 : 23,
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.recipeCount(entries.length),
                              style: TextStyle(
                                fontSize: 13.5,
                                color: c.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _desktopToolsBar(l10n, c, narrow: isNarrowDesktop),
                      Expanded(child: keys(listContent)),
                    ],
                  ),
                );

                return MasterDetailLayout(
                  key: const ValueKey('recipe-list-master-detail'),
                  persistKey: 'recipes',
                  masterWidth: isNarrowDesktop ? 304 : 348,
                  minMasterWidth: isNarrowDesktop ? 260 : 280,
                  maxMasterWidth: isNarrowDesktop ? 460 : 560,
                  wideMasterWidth: 760,
                  wideMaxMasterWidth: 920,
                  minDetailWidth:
                      isWideWindow ? 650 : (isNarrowDesktop ? 440 : 480),
                  master: master,
                  detail: effectiveSelectedId == null
                      ? null
                      : RecipeScreen(
                          key: const ValueKey('recipe-list-detail-pane'),
                          recipeId: effectiveSelectedId,
                          isDetailPane: true,
                          onClose: () => setState(() {
                            _selectedRecipeId = null;
                            _detailClosedByUser = true;
                          }),
                          onSelectRecipe: (id) => setState(() {
                            _selectedRecipeId = id;
                            _detailClosedByUser = false;
                          }),
                        ),
                );
              },
            ),
          ),
          const DesktopWeekDock(),
        ],
      ),
    );
  }

  /// Move the desktop master-detail selection through the ordered visible list.
  void _moveSelection(int delta) {
    final entries = _currentVisibleEntries;
    if (entries.isEmpty) return;
    final activeId = _effectiveSelectedId(entries);
    final current = activeId == null
        ? -1
        : entries.indexWhere((e) => e.containsId(activeId));
    final next = (current + delta).clamp(0, entries.length - 1);
    setState(() {
      _selectedRecipeId = entries[next].id;
      _detailClosedByUser = false;
    });
  }

  /// Arrow up/down keyboard navigation of the master list on desktop.
  KeyEventResult _handleListKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final kb = HardwareKeyboard.instance;
    final hasShortcutMod =
        kb.isControlPressed || kb.isMetaPressed || kb.isAltPressed;
    if (!hasShortcutMod && event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _moveSelection(1);
      return KeyEventResult.handled;
    }
    if (!hasShortcutMod && event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _moveSelection(-1);
      return KeyEventResult.handled;
    }
    // On a card or row reached with Tab, Enter is for that one.
    if (!hasShortcutMod &&
        node.hasPrimaryFocus &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
      final id = _effectiveSelectedId(_currentVisibleEntries);
      if (id != null) {
        _openRecipe(context, id);
        return KeyEventResult.handled;
      }
    }
    if (!hasShortcutMod && event.logicalKey == LogicalKeyboardKey.delete) {
      _trashSelected();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (_isSelecting) {
        _exitSelection();
        return KeyEventResult.handled;
      }
      if (_selectedRecipeId != null || !_detailClosedByUser) {
        setState(() {
          _selectedRecipeId = null;
          _detailClosedByUser = true;
        });
        return KeyEventResult.handled;
      }
    }
    final primarySelectAll =
        usesCommandKey ? kb.isMetaPressed : kb.isControlPressed;
    final oppositeSelectAll =
        usesCommandKey ? kb.isControlPressed : kb.isMetaPressed;
    if (event.logicalKey == LogicalKeyboardKey.keyA &&
        primarySelectAll &&
        !oppositeSelectAll &&
        !kb.isAltPressed &&
        !kb.isShiftPressed) {
      setState(() {
        _isSelecting = true;
        _selectAll(_currentVisibleRecipes);
      });
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  bool _canEditCookbook(String cookbookId) =>
      !CollabService.instance.isCollabCookbook(cookbookId) ||
      CollabService.instance.canEditCookbook(cookbookId);

  /// Backend collab sync permits soft-delete only for 'edit' collaborators
  /// (never 'add' or 'read'), while non-collab cookbooks are always owned.
  bool _canDeleteInCookbook(String cookbookId) =>
      !CollabService.instance.isCollabCookbook(cookbookId) ||
      CollabService.instance.cookbookPermissionFor(cookbookId) == 'edit';

  /// Move one recipe to the trash and offer it back: Del and the context
  /// menu do it with no question asked, so a slip must be one tap to undo.
  Future<bool> _trashWithUndo(String id) async {
    final dao = ref.read(recipeDaoProvider);
    final l10n = AppLocalizations.of(context)!;
    final recipe = await dao.getRecipeById(id);
    if (!mounted || recipe == null) return false;
    if (!_canDeleteInCookbook(recipe.cookbookId)) {
      AppSnackbar.info(context, l10n.bookScanReadOnly);
      return false;
    }
    final entries = _currentVisibleEntries;
    final entryIdx = entries.indexWhere((e) => e.containsId(id));
    final pair = ref.read(recipePairsProvider).valueOrNull?[id];
    await dao.moveToTrash(id);
    if (!mounted) return true;
    if (_selectedRecipeId == id) {
      String? nextId;
      if (entryIdx >= 0) {
        final entry = entries[entryIdx];
        if (entry.isCollapsedPair) {
          // The other half stays live and replaces this collapsed row.
          nextId = entry.id == id ? entry.partnerId : entry.id;
        } else {
          final remaining = entries
              .where((e) => e.id != id)
              .map((e) => e.id)
              .toList();
          nextId = remaining.isEmpty
              ? null
              : remaining[entryIdx.clamp(0, remaining.length - 1)];
        }
      }
      setState(() => _selectedRecipeId = nextId);
    }
    final message = pair == null
        ? l10n.countRecipesMovedToTrash(1)
        : '${l10n.countRecipesMovedToTrash(1)} '
            '${l10n.versionDeleteOtherStays(versionRoleLabel(l10n, pair.role), versionRoleLabel(l10n, pair.role.opposite))}';
    AppSnackbar.successWithAction(
      context,
      message,
      actionLabel: l10n.actionUndo,
      duration: const Duration(seconds: 6),
      onAction: () => dao.restoreRecipe(id),
    );
    return true;
  }

  /// Del moves the highlighted recipe (or active multi-selection) to trash
  /// (recoverable) and advances the selection, so keyboard flow stays smooth.
  Future<void> _trashSelected() async {
    if (_isSelecting && _selectedIds.isNotEmpty) {
      await _bulkDelete(context);
      return;
    }
    final id = _effectiveSelectedId(_currentVisibleEntries);
    if (id == null) return;
    await _trashWithUndo(id);
  }

  /// The cookbook this list shows: the explicit one, else the selected one.
  String get _effectiveCookbookId => widget.cookbookId.isNotEmpty
      ? widget.cookbookId
      : (ref.read(selectedCookbookIdProvider) ?? 'starter');

  void _showAddRecipeDialog(BuildContext context) {
    showNewRecipeDialog(context, _effectiveCookbookId);
  }

  List<Recipe> _sortRecipes(List<Recipe> recipes) {
    final sorted = List<Recipe>.from(recipes);

    switch (_sort) {
      case _SortMode.aToZ:
        sorted.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case _SortMode.zToA:
        sorted.sort((a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
        break;
      case _SortMode.newest:
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case _SortMode.oldest:
        sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case _SortMode.rating:
        sorted.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
        break;
      case _SortMode.quickest:
        sorted.sort((a, b) {
          final byTime = compareByTime(a, b);
          return byTime != 0 ? byTime : a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
        break;
      case _SortMode.favorites:
        sorted.sort((a, b) {
          if (a.isFavorite && !b.isFavorite) return -1;
          if (!a.isFavorite && b.isFavorite) return 1;
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
        break;
    }

    return sorted;
  }

  /// Pull-to-refresh: trigger a sync if cloud sync is available, otherwise
  /// just briefly show the indicator (the Drift stream is already live).
  Future<void> _onRefresh() async {
    if (AuthService.instance.isSignedIn && ref.read(subscriptionProvider).tier.hasCloudSync) {
      try {
        await SyncService.instance.sync();
      } catch (_) {/* swallow — UX is more important than the error here */}
    } else {
      await Future.delayed(const Duration(milliseconds: 400));
    }
  }

  // ── Bulk actions ──

  Future<void> _bulkDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;

    // Use the sub-recipe sheet — it shows ALL selected recipes + linked sub-recipes
    // with usage counts, and skips itself when there are no sub-recipes (falls back
    // to a simple confirm dialog for that case).
    final dao = ref.read(recipeDaoProvider);
    final isDesktop = Responsive.isDesktopLayout(context);
    final hasAnyLinks = await _hasAnyLinkedSubRecipes(dao, _selectedIds);
    if (!mounted) return;

    Set<String> idsToDelete;

    if (hasAnyLinks) {
      final selection = await showSubRecipeSelectionSheetMulti(
        context: context,
        ref: ref,
        parentRecipeIds: _selectedIds.toList(),
        action: SubRecipeAction.delete,
      );
      if (selection == null || !selection.confirmed) return;
      idsToDelete = selection.selectedIds;
    } else if (isDesktop) {
      // Kitchen Table desktop: trash immediately and offer 6-second Undo.
      idsToDelete = Set.from(_selectedIds);
    } else {
      // Phone/tablet: keep the confirmation dialog.
      final count = _selectedIds.length;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: Icon(Icons.delete_outline, size: 32, color: context.appColors.destructive),
          title: Text(l10n.deleteCountRecipes(count)),
          content: Text(l10n.deleteRecipesTrashMessage),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.actionCancel)),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: context.appColors.destructive),
              child: Text(l10n.actionDelete),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      idsToDelete = Set.from(_selectedIds);
    }

    final editableIds = <String>[];
    for (final id in idsToDelete) {
      final r = await dao.getRecipeById(id);
      if (r != null && _canDeleteInCookbook(r.cookbookId)) {
        editableIds.add(id);
      }
    }
    if (editableIds.isEmpty) {
      if (mounted) {
        AppSnackbar.info(context, l10n.bookScanReadOnly);
        _exitSelection();
      }
      return;
    }

    final deleteCount = editableIds.length;
    if (deleteCount > 5 && mounted) {
      AppSnackbar.loading(context, l10n.countRecipesMovedToTrash(deleteCount));
    }
    for (final id in editableIds) {
      await dao.moveToTrash(id);
    }
    if (mounted) {
      final deletedSet = editableIds.toSet();
      final currentOpenId = _selectedRecipeId;
      if (currentOpenId != null && deletedSet.contains(currentOpenId)) {
        final nextId = _currentVisibleRecipes
            .map((r) => r.id)
            .where((rid) => !deletedSet.contains(rid))
            .firstOrNull;
        setState(() => _selectedRecipeId = nextId);
      }
      AppSnackbar.successWithAction(
        context,
        l10n.countRecipesMovedToTrash(deleteCount),
        actionLabel: l10n.actionUndo,
        duration: const Duration(seconds: 6),
        onAction: () async {
          for (final id in editableIds) {
            await dao.restoreRecipe(id);
          }
        },
      );
      _exitSelection();
    }
  }

  /// Quick check: do any of the given recipe IDs have linked sub-recipes?
  Future<bool> _hasAnyLinkedSubRecipes(RecipeDao dao, Set<String> ids) async {
    for (final id in ids) {
      final linked = await dao.getLinkedRecipes(id);
      if (linked.isNotEmpty) return true;
    }
    return false;
  }

  Future<void> _bulkSetCourse(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final selected = await showTaxonomyPicker(
      context,
      dao: ref.read(customTaxonomyDaoProvider),
      cookbookId: _effectiveCookbookId,
      course: true,
    );
    if (selected == null) return;
    final dao = ref.read(recipeDaoProvider);
    for (final id in _selectedIds) {
      await dao.updateRecipeFields(id, RecipesCompanion(courseId: Value(selected)));
    }
    if (mounted) {
      AppSnackbar.info(context, l10n.courseSetForRecipes(_selectedIds.length));
      _exitSelection();
    }
  }

  Future<void> _bulkSetCategory(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final selected = await showTaxonomyPicker(
      context,
      dao: ref.read(customTaxonomyDaoProvider),
      cookbookId: _effectiveCookbookId,
      course: false,
    );
    if (selected == null) return;
    final dao = ref.read(recipeDaoProvider);
    for (final id in _selectedIds) {
      await dao.updateRecipeFields(id, RecipesCompanion(categoryId: Value(selected)));
    }
    if (mounted) {
      AppSnackbar.info(context, l10n.categorySetForCount(_selectedIds.length));
      _exitSelection();
    }
  }

  Future<void> _bulkFavorite() async {
    final l10n = AppLocalizations.of(context)!;
    final count = _selectedIds.length;
    if (count > 5) {
      AppSnackbar.loading(context, l10n.countRecipesFavorited(count));
    }
    final dao = ref.read(recipeDaoProvider);
    for (final id in _selectedIds) {
      await dao.toggleFavorite(id, true);
    }
    if (mounted) {
      AppSnackbar.info(context, l10n.countRecipesFavorited(count));
      _exitSelection();
    }
  }

  Future<void> _bulkCopyToCookbook(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cookbooks = ref.read(cookbooksProvider).valueOrNull ?? [];
    if (cookbooks.length < 2) {
      AppSnackbar.info(context, l10n.recipeListCreateCookbookFirst);
      return;
    }

    final targetId = await Responsive.showAdaptiveSheet<String>(
      context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
      builder: (ctx) {
        return SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          SheetTitle(l10n.recipeListCopyToCookbook),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                ...cookbooks.map((c) => ListTile(
                  leading: const Icon(Icons.book),
                  title: Text(c.name),
                  onTap: () => Navigator.pop(ctx, c.id),
                )),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ]));
      },
    );
    if (targetId == null || !mounted) return;

    final dao = ref.read(recipeDaoProvider);

    // If any selected recipe has linked sub-recipes, show the selection sheet
    final hasLinks = await _hasAnyLinkedSubRecipes(dao, _selectedIds);
    Set<String> idsToCopy = Set.from(_selectedIds);
    if (hasLinks && mounted) {
      final selection = await showSubRecipeSelectionSheetMulti(
        context: context,
        ref: ref,
        parentRecipeIds: _selectedIds.toList(),
        action: SubRecipeAction.copy,
      );
      if (selection == null || !selection.confirmed) return;
      idsToCopy = selection.selectedIds;
    }

    final count = idsToCopy.length;
    if (mounted) AppSnackbar.loading(context, l10n.recipeListCopyingRecipes(count));
    for (final id in idsToCopy) {
      await dao.duplicateRecipe(id, targetCookbookId: targetId);
    }
    if (mounted) {
      AppSnackbar.success(context, l10n.recipeListRecipesCopied(count));
      _exitSelection();
    }
  }

  Future<void> _bulkMoveToCookbook(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cookbooks = ref.read(cookbooksProvider).valueOrNull ?? [];
    if (cookbooks.length < 2) {
      AppSnackbar.info(context, l10n.recipeListCreateCookbookFirst);
      return;
    }

    final targetId = await Responsive.showAdaptiveSheet<String>(
      context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
      builder: (ctx) {
        return SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          SheetTitle(l10n.recipeListMoveToCookbook),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                ...cookbooks.map((c) => ListTile(
                  leading: const Icon(Icons.book),
                  title: Text(c.name),
                  onTap: () => Navigator.pop(ctx, c.id),
                )),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ]));
      },
    );
    if (targetId == null || !mounted) return;

    final dao = ref.read(recipeDaoProvider);

    // If any selected recipe has linked sub-recipes, show the selection sheet
    final hasLinks = await _hasAnyLinkedSubRecipes(dao, _selectedIds);
    Set<String> idsToMove = Set.from(_selectedIds);
    if (hasLinks && mounted) {
      final selection = await showSubRecipeSelectionSheetMulti(
        context: context,
        ref: ref,
        parentRecipeIds: _selectedIds.toList(),
        action: SubRecipeAction.move,
      );
      if (selection == null || !selection.confirmed) return;
      idsToMove = selection.selectedIds;
    }

    final count = idsToMove.length;
    if (mounted) AppSnackbar.loading(context, l10n.recipeListMovingRecipes(count));
    for (final id in idsToMove) {
      await dao.updateRecipeFields(id, RecipesCompanion(cookbookId: Value(targetId)));
    }
    if (mounted) {
      AppSnackbar.success(context, l10n.recipeListRecipesMoved(count));
      _exitSelection();
    }
  }

  /// Touch layouts: rows, picture cards or big cards. Long-press starts
  /// multi-select; while selecting a tap toggles.
  Widget _buildList(List<CollapsedRecipeEntry<Recipe>> entries) {
    final wide = Responsive.useNavRail(context);
    final side = wide ? Space.xxl : Space.xl;
    void tap(Recipe r) => _isSelecting ? _toggleSelection(r.id) : _openRecipe(context, r.id);
    void longPress(Recipe r) {
      if (_isSelecting) return;
      HapticFeedback.selectionClick();
      _enterSelection(r.id);
    }

    if (_viewSize == _ViewSize.small) {
      return ListView.builder(
        key: const PageStorageKey('recipe_list_small'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(side - Space.sm, Space.xs, side - Space.sm, Space.xxxl),
        itemCount: entries.length,
        itemBuilder: (context, i) {
          final entry = entries[i];
          final r = entry.recipe;
          return RecipeListRow(
            key: ValueKey(r.id),
            recipe: r,
            large: true,
            selecting: _isSelecting,
            selected: _selectedIds.contains(r.id),
            isCollapsedPair: entry.isCollapsedPair,
            displayTitleOverride: entry.displayTitleOverride,
            contextItems: _recipeContextItems(context, r),
            onTap: () => tap(r),
            onLongPress: () => longPress(r),
          );
        },
      );
    }
    final byId = {for (final e in entries) e.id: e};
    return RecipeCardGrid(
      storageKey: _viewSize == _ViewSize.large ? 'recipe_grid_large' : 'recipe_grid_medium',
      recipes: [for (final e in entries) e.recipe],
      physics: const AlwaysScrollableScrollPhysics(),
      maxTileWidth: _viewSize == _ViewSize.large ? 440 : (wide ? 230 : 250),
      gap: wide ? Space.lg : Space.md,
      padding: EdgeInsets.fromLTRB(side, Space.xs, side, Space.xxxl),
      selecting: _isSelecting,
      selectedIds: _selectedIds,
      isCollapsedPairBuilder: (r) => byId[r.id]?.isCollapsedPair ?? false,
      displayTitleBuilder: (r) => byId[r.id]?.displayTitleOverride,
      contextItemsBuilder: _recipeContextItems,
      onTap: tap,
      onLongPress: longPress,
      onToggleFavorite: (r) => ref.read(recipeDaoProvider).toggleFavorite(r.id, !r.isFavorite),
    );
  }
}

// ============ ENUMS ============

enum _ViewSize {
  small(Icons.view_list),
  medium(Icons.grid_view),
  large(Icons.view_agenda);

  final IconData icon;

  const _ViewSize(this.icon);

  String label(AppLocalizations l10n) {
    switch (this) {
      case _ViewSize.small: return l10n.viewSizeSmall;
      case _ViewSize.medium: return l10n.viewSizeMedium;
      case _ViewSize.large: return l10n.viewSizeLarge;
    }
  }
}

enum _SortMode {
  aToZ(Icons.sort_by_alpha),
  zToA(Icons.sort_by_alpha),
  newest(Icons.arrow_downward),
  oldest(Icons.arrow_upward),
  rating(Icons.star),
  quickest(Icons.timer),
  favorites(Icons.favorite);

  final IconData icon;

  const _SortMode(this.icon);

  String label(AppLocalizations l10n) {
    switch (this) {
      case _SortMode.aToZ: return l10n.sortAToZ;
      case _SortMode.zToA: return l10n.sortZToA;
      case _SortMode.newest: return l10n.sortNewest;
      case _SortMode.oldest: return l10n.sortOldest;
      case _SortMode.rating: return l10n.sortRating;
      case _SortMode.quickest: return l10n.sortQuickest;
      case _SortMode.favorites: return l10n.sortFavorites;
    }
  }
}

// ============ SMALL LIST VIEW ============

// ============ MEDIUM GRID VIEW ============

// ============ LARGE CARD VIEW - Image with Overlayed Title ============

// ============ COMPACT TAG CHIPS ============

// ============ THUMBNAIL ============

// ============ EMPTY STATE ============

class _EmptyState extends StatelessWidget {
  final String title;
  final bool isSearching;

  /// Takes off the search and every filter.
  final VoidCallback onClear;
  final String cookbookId;
  final String? courseId;
  final String? categoryId;
  final bool canEdit;

  const _EmptyState({
    required this.title,
    required this.isSearching,
    required this.onClear,
    required this.cookbookId,
    this.courseId,
    this.categoryId,
    this.canEdit = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSearching ? Icons.search_off : Icons.restaurant_menu,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              isSearching
                  ? AppLocalizations.of(context)!.searchNoResults
                  : AppLocalizations.of(context)!.recipesEmpty,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (isSearching) ...[
              const SizedBox(height: 16),
              TextButton(onPressed: onClear, child: Text(AppLocalizations.of(context)!.clearFilters)),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.recipesEmptySubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                textAlign: TextAlign.center,
              ),
              if (canEdit) ...[
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _showAddRecipeDialog(context),
                  icon: const Icon(Icons.add),
                  label: Text(AppLocalizations.of(context)!.recipeAdd),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  void _showAddRecipeDialog(BuildContext context) {
    showNewRecipeDialog(context, cookbookId);
  }
}

/// Kitchen Table pill chip used in the desktop recipe list tools row
/// ("Under 30 min", "Filters", "A to Z").
class _KitchenToolChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final int badgeCount;
  final bool compact;
  final bool bounded;
  final VoidCallback onTap;

  const _KitchenToolChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.badgeCount = 0,
    this.compact = false,
    this.bounded = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final bg = selected ? c.textPrimary : c.desktopWell;
    final fg = selected ? c.desktopPage : c.textPrimary;
    final labelText = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: fg,
      ),
    );

    return Semantics(
      button: true,
      toggled: selected,
      label: label,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          hoverColor: selected ? null : c.selectedFill,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 9 : 12,
                vertical: 5,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 17, color: fg),
                    const SizedBox(width: 6),
                  ],
                  if (bounded) Flexible(child: labelText) else labelText,
                  if (badgeCount > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? c.desktopPage : c.accent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$badgeCount',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: selected ? c.textPrimary : c.onAccent,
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