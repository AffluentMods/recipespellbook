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
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/recipe_search_provider.dart';
import '../../../providers/recipe_taxonomy_provider.dart';
import '../../../services/recipe_search.dart';
import '../../../utils/recipe_taxonomy.dart';
import '../../../utils/taxonomy_translator.dart';
import '../../widgets/app_context_menu.dart';
import '../../widgets/app_snackbar.dart';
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

  final TextEditingController _searchController = TextEditingController();

  // Keyboard navigation of the master list on desktop (arrow up/down).
  final FocusNode _listFocusNode = FocusNode(debugLabel: 'recipeListNav');

  // ── Multi-select state ──
  bool _isSelecting = false;
  final Set<String> _selectedIds = {};
  List<Recipe> _currentVisibleRecipes = [];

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
      countFor: (filter) => _narrow(_allHere, filter: filter).length,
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
              title: Text(l10n.selectAllBar(_selectedIds.length, _currentVisibleRecipes.length)),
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

  /// Navigate to recipe — either inline (two-pane) or full-screen (single pane)
  void _openRecipe(BuildContext context, String id) {
    if (Responsive.useTwoPane(context)) {
      setState(() => _selectedRecipeId = id);
    } else {
      context.push('/recipe/$id');
    }
  }

  /// Right-click context menu for a recipe card/row (desktop/web only — the
  /// [ContextMenuRegion] is a pass-through on mobile).
  List<ContextMenuItem> _recipeContextItems(BuildContext ctx, Recipe recipe) {
    final l10n = AppLocalizations.of(ctx)!;
    final dao = ref.read(recipeDaoProvider);
    return [
      ContextMenuItem(
        icon: Icons.open_in_new,
        label: l10n.actionView,
        onTap: () => _openRecipe(ctx, recipe.id),
      ),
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

  /// The recipes of this page, narrowed and sorted, given to [builder].
  Widget _recipesBody(
    Stream<List<Recipe>> recipeStream,
    String cookbookId,
    Widget Function(List<Recipe> recipes) builder, {
    /// Put above the recipes, and kept when none of them match.
    Widget Function(List<Recipe> all)? header,
  }) {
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
        _currentVisibleRecipes = recipes;
        if (recipes.isEmpty) {
          return framed(_EmptyState(
            title: widget.title,
            isSearching: searching || !_filter.isEmpty || chip != null,
            onClear: _clearNarrowing,
            cookbookId: cookbookId,
            courseId: widget.courseId,
            categoryId: widget.categoryId,
          ));
        }
        return framed(builder(recipes));
      },
    );
  }

  bool _matchesChip(Recipe r, String chip) {
    if (chip == _favorites) return r.isFavorite;
    if (chip == _quick) return (recipeMinutes(r) ?? 31) <= 30;
    return _taxonomy.courseOf(r) == chip;
  }

  /// Desktop: what there is to choose from in words, with tags and the order
  /// at the end of the row.
  Widget _desktopFilters(List<Recipe> all, {bool compact = false}) {
    final l10n = AppLocalizations.of(context)!;
    final translator = TaxonomyTranslator(l10n);
    final counts = <String, int>{};
    if (widget.courseId == null) {
      for (final r in all) {
        final id = _taxonomy.courseOf(r);
        if (id != null) counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    final courses = [
      for (final (id, _, name) in courseOptions(translator, _ownCourses))
        if (counts.containsKey(id)) (id, name),
    ]..sort((a, b) => counts[b.$1]!.compareTo(counts[a.$1]!));
    final shown = <(String?, String)>[
      (null, l10n.all),
      (_quick, l10n.cravingCatUnder30),
      (_favorites, l10n.favoritesTitle),
      ...courses.take(8),
    ];
    // The narrow list has room for a few: the chosen one is among them.
    if (compact && _chip != null) {
      final at = shown.indexWhere((s) => s.$1 == _chip);
      if (at > 1) shown.insert(1, shown.removeAt(at));
    }
    Widget chip(String label, String? value) => Padding(
          padding: const EdgeInsets.only(right: Space.sm),
          child: TouchChip(
            label: label,
            selected: _chip == value,
            onTap: () => setState(() => _chip = _chip == value ? null : value),
          ),
        );
    return Padding(
      padding: compact
          ? const EdgeInsets.fromLTRB(Space.lg, 0, 0, Space.sm)
          : const EdgeInsets.fromLTRB(Space.xxxl - 4, 0, Space.xl, Space.lg),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (value, label) in shown) chip(label, value),
                ],
              ),
            ),
          ),
          // Beside an open recipe these two are icons in the toolbar.
          if (!compact) ...[
            const SizedBox(width: Space.sm),
            Badge(
              isLabelVisible: !_filter.isEmpty,
              label: Text('${_filter.count}'),
              offset: const Offset(-2, 2),
              child: ToolbarTextButton(
                icon: Icons.tune_rounded,
                label: l10n.searchFilters,
                selected: !_filter.isEmpty,
                onPressed: _showFilters,
              ),
            ),
            _sortMenu(
              child: ToolbarTextButton(icon: Icons.sort_rounded, label: _sort.label(l10n), onPressed: () {}),
            ),
          ],
        ],
      ),
    );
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

  Widget _desktopToolbar({required bool compact, required bool canEditHere}) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    // Narrow content (small window / expanded sidebar): a slimmer field so the
    // page title keeps its room.
    final narrow = Responsive.contentWidth(context) < 900;
    final search = ToolbarSearchField(
      controller: _searchController,
      hintText: l10n.searchHint,
      width: compact ? double.infinity : (narrow ? 170 : 220),
      onChanged: (value) => setState(() => _searchQuery = value),
    );
    final filters = Badge(
      isLabelVisible: !_filter.isEmpty,
      label: Text('${_filter.count}'),
      offset: const Offset(-2, 2),
      child: ToolbarIconButton(
        icon: Icons.tune_rounded,
        tooltip: l10n.searchFilters,
        selected: !_filter.isEmpty,
        onPressed: _showFilters,
      ),
    );
    final sort = _sortMenu(
      child: ToolbarIconButton(icon: Icons.sort_rounded, tooltip: l10n.sortOrder, onPressed: () {}),
    );
    if (compact) {
      return Row(children: [
        Expanded(child: search),
        const SizedBox(width: Space.xs),
        filters,
        sort,
      ]);
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      search,
      const SizedBox(width: Space.sm),
      SegmentedButton<bool>(
        showSelectedIcon: false,
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Space.sm)),
          minimumSize: const WidgetStatePropertyAll(Size(36, 32)),
          shape: const WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: Radii.mdAll)),
          side: const WidgetStatePropertyAll(BorderSide.none),
          backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? c.selectedFill : c.fill),
          foregroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? c.accentText : c.textSecondary),
        ),
        segments: [
          ButtonSegment(value: false, icon: const Icon(Icons.grid_view_rounded, size: 17), tooltip: l10n.viewSizeMedium),
          ButtonSegment(value: true, icon: const Icon(Icons.view_list_rounded, size: 18), tooltip: l10n.viewSizeSmall),
        ],
        selected: {_viewSize == _ViewSize.small},
        onSelectionChanged: (v) =>
            setState(() => _viewSize = v.first ? _ViewSize.small : _ViewSize.medium),
      ),
    ]);
  }

  Widget _buildDesktop({
    required Stream<List<Recipe>> recipeStream,
    required String cookbookId,
    required bool canEditHere,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final twoPane = Responsive.useTwoPane(context) && _selectedRecipeId != null;
    final cookbookName = ref.watch(selectedCookbookProvider).valueOrNull?.name;

    Widget keys(Widget child) => Focus(
          focusNode: _listFocusNode,
          autofocus: true,
          onKeyEvent: _handleListKey,
          child: child,
        );

    final newButton = !canEditHere
        ? null
        : Responsive.contentWidth(context) < 900
            ? MergeSemantics(
              child: Tooltip(
                  message: withShortcut(l10n.shortcutNewRecipe, shortcutLabel(context, 'N')),
                  child: IconButton.filled(
                    onPressed: () => _showAddRecipeDialog(context),
                    icon: const Icon(Icons.add_rounded, size: 20),
                  ),
                ),
            )
            : FilledButton.icon(
                onPressed: () => _showAddRecipeDialog(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.shortcutNewRecipe),
              );

    if (!twoPane) {
      // The whole cookbook (not a course or category of it): say when its
      // Community creator has an update for it.
      final updateFor = widget.courseId == null && widget.categoryId == null
          ? (ref.watch(cookbooksProvider).valueOrNull ?? const <Cookbook>[])
              .where((b) => b.id == cookbookId && hasCommunityUpdate(b))
              .firstOrNull
          : null;
      Widget withUpdate(Widget child) => updateFor == null
          ? child
          : Column(
              children: [
                CookbookUpdateBanner(
                  cookbook: updateFor,
                  padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.sm),
                ),
                Expanded(child: child),
              ],
            );

      // ── Browse: full-width grid (or list) under a page header ──
      return Scaffold(
        backgroundColor: c.surface,
        appBar: PageHeader(
          title: widget.title,
          subtitle: cookbookName,
          actions: [
            _desktopToolbar(compact: false, canEditHere: canEditHere),
            ?newButton,
          ],
        ),
        body: withUpdate(keys(_recipesBody(recipeStream, cookbookId, (recipes) {
          if (_viewSize == _ViewSize.small) {
            return Responsive.constrainScrollable(
              maxWidth: 880,
              minHorizontal: Space.xl,
              bottom: 96,
              builder: (context, pad) => ListView.builder(
                padding: pad,
                itemCount: recipes.length,
                itemBuilder: (context, i) => RecipeListRow(
                  key: ValueKey(recipes[i].id),
                  recipe: recipes[i],
                  selecting: _isSelecting,
                  selected: _selectedIds.contains(recipes[i].id),
                  contextItems: _recipeContextItems(context, recipes[i]),
                  onTap: () => _onDesktopTap(recipes[i].id),
                ),
              ),
            );
          }
          return RecipeCardGrid(
            storageKey: 'recipe_grid_desktop',
            maxTileWidth: 205,
            recipes: recipes,
            selecting: _isSelecting,
            selectedIds: _selectedIds,
            contextItemsBuilder: _recipeContextItems,
            onTap: (r) => _onDesktopTap(r.id),
            onToggleFavorite: (r) =>
                ref.read(recipeDaoProvider).toggleFavorite(r.id, !r.isFavorite),
          );
        }, header: _desktopFilters))),
      );
    }

    // ── Reading: compact list beside the open recipe ──
    final master = Material(
      color: c.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.md, Space.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                  ),
                ),
                ToolbarIconButton(
                  icon: Icons.grid_view_rounded,
                  tooltip: l10n.viewSizeMedium,
                  shortcut: l10n.keyEsc,
                  onPressed: () => setState(() => _selectedRecipeId = null),
                ),
                if (canEditHere)
                  ToolbarIconButton(
                    icon: Icons.add_rounded,
                    tooltip: l10n.shortcutNewRecipe,
                    shortcut: shortcutLabel(context, 'N'),
                    onPressed: () => _showAddRecipeDialog(context),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.md, Space.sm),
            child: _desktopToolbar(compact: true, canEditHere: canEditHere),
          ),
          Expanded(
            child: keys(_recipesBody(recipeStream, cookbookId, (recipes) {
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 96),
                itemCount: recipes.length,
                itemBuilder: (context, i) => RecipeListRow(
                  key: ValueKey(recipes[i].id),
                  recipe: recipes[i],
                  active: recipes[i].id == _selectedRecipeId && !_isSelecting,
                  selecting: _isSelecting,
                  selected: _selectedIds.contains(recipes[i].id),
                  contextItems: _recipeContextItems(context, recipes[i]),
                  onTap: () => _onDesktopTap(recipes[i].id),
                ),
              );
            }, header: (all) => _desktopFilters(all, compact: true))),
          ),
        ],
      ),
    );

    return MasterDetailLayout(
      persistKey: 'recipes',
      masterWidth: 340,
      master: master,
      detail: RecipeScreen(
        key: ValueKey(_selectedRecipeId),
        recipeId: _selectedRecipeId!,
        isDetailPane: true,
        onClose: () => setState(() => _selectedRecipeId = null),
      ),
    );
  }

  /// Move the desktop master-detail selection through the ordered visible list.
  void _moveSelection(int delta) {
    final ids = _currentVisibleRecipes.map((r) => r.id).toList();
    if (ids.isEmpty) return;
    final current = _selectedRecipeId == null ? -1 : ids.indexOf(_selectedRecipeId!);
    final next = (current + delta).clamp(0, ids.length - 1);
    setState(() => _selectedRecipeId = ids[next]);
  }

  /// Arrow up/down keyboard navigation of the master list on desktop.
  KeyEventResult _handleListKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _moveSelection(1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _moveSelection(-1);
      return KeyEventResult.handled;
    }
    // On a card or row reached with Tab, Enter is for that one.
    if (node.hasPrimaryFocus &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
      final id = _selectedRecipeId;
      if (id != null) {
        _openRecipe(context, id);
        return KeyEventResult.handled;
      }
    }
    if (event.logicalKey == LogicalKeyboardKey.delete) {
      _trashSelected();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (_isSelecting) {
        _exitSelection();
        return KeyEventResult.handled;
      }
      if (_selectedRecipeId != null) {
        setState(() => _selectedRecipeId = null);
        return KeyEventResult.handled;
      }
    }
    final kb = HardwareKeyboard.instance;
    if (event.logicalKey == LogicalKeyboardKey.keyA &&
        (usesCommandKey ? kb.isMetaPressed : kb.isControlPressed)) {
      setState(() {
        _isSelecting = true;
        _selectAll(_currentVisibleRecipes);
      });
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Move one recipe to the trash and offer it back: Del and the context
  /// menu do it with no question asked, so a slip must be one tap to undo.
  Future<void> _trashWithUndo(String id) async {
    final dao = ref.read(recipeDaoProvider);
    final l10n = AppLocalizations.of(context)!;
    await dao.moveToTrash(id);
    if (!mounted) return;
    AppSnackbar.successWithAction(
      context,
      l10n.countRecipesMovedToTrash(1),
      actionLabel: l10n.actionUndo,
      onAction: () => dao.restoreRecipe(id),
    );
  }

  /// Del moves the highlighted recipe to trash (recoverable) and advances the
  /// selection to its neighbour, so the keyboard flow stays uninterrupted.
  Future<void> _trashSelected() async {
    final id = _selectedRecipeId;
    if (id == null) return;
    final ids = _currentVisibleRecipes.map((r) => r.id).toList();
    final idx = ids.indexOf(id);
    await _trashWithUndo(id);
    if (!mounted) return;
    final remaining = ids.where((rid) => rid != id).toList();
    setState(() {
      _selectedRecipeId = remaining.isEmpty
          ? null
          : remaining[idx.clamp(0, remaining.length - 1)];
    });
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
    final hasAnyLinks = await _hasAnyLinkedSubRecipes(dao, _selectedIds);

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
    } else {
      // No sub-recipes — keep the simple confirm dialog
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

    final deleteCount = idsToDelete.length;
    if (deleteCount > 5 && mounted) {
      AppSnackbar.loading(context, l10n.countRecipesMovedToTrash(deleteCount));
    }
    for (final id in idsToDelete) {
      await dao.moveToTrash(id);
    }
    if (mounted) {
      AppSnackbar.successWithAction(
        context,
        l10n.countRecipesMovedToTrash(deleteCount),
        actionLabel: l10n.actionUndo,
        duration: const Duration(seconds: 6),
        onAction: () async {
          for (final id in idsToDelete) {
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
        final theme = Theme.of(ctx);
        return SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 8),
          const SheetHandle(top: 0),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.recipeListCopyToCookbook, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          ),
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
        final theme = Theme.of(ctx);
        return SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 8),
          const SheetHandle(top: 0),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.recipeListMoveToCookbook, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          ),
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
  Widget _buildList(List<Recipe> recipes) {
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
        itemCount: recipes.length,
        itemBuilder: (context, i) => RecipeListRow(
          key: ValueKey(recipes[i].id),
          recipe: recipes[i],
          large: true,
          selecting: _isSelecting,
          selected: _selectedIds.contains(recipes[i].id),
          contextItems: _recipeContextItems(context, recipes[i]),
          onTap: () => tap(recipes[i]),
          onLongPress: () => longPress(recipes[i]),
        ),
      );
    }
    return RecipeCardGrid(
      storageKey: _viewSize == _ViewSize.large ? 'recipe_grid_large' : 'recipe_grid_medium',
      recipes: recipes,
      physics: const AlwaysScrollableScrollPhysics(),
      maxTileWidth: _viewSize == _ViewSize.large ? 440 : (wide ? 230 : 250),
      gap: wide ? Space.lg : Space.md,
      padding: EdgeInsets.fromLTRB(side, Space.xs, side, Space.xxxl),
      selecting: _isSelecting,
      selectedIds: _selectedIds,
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

  const _EmptyState({
    required this.title,
    required this.isSearching,
    required this.onClear,
    required this.cookbookId,
    this.courseId,
    this.categoryId,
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
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => _showAddRecipeDialog(context),
                icon: const Icon(Icons.add),
                label: Text(AppLocalizations.of(context)!.recipeAdd),
              ),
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