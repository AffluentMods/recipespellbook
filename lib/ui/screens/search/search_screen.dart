import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:recipespellbook/l10n/app_localizations.dart';
import '../../../database/database.dart';
import '../../../models/recipe_filter.dart';
import '../../../models/recipe_pair.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/pantry_cooking_provider.dart';
import '../../../providers/recipe_pairs_provider.dart';
import '../../../providers/recipe_search_provider.dart';
import '../../../services/pantry_cooking_service.dart' show PantryRecipeMatch;
import '../../../services/recipe_search.dart';
import '../../../utils/recipe_similarity.dart';
import '../../../utils/recipe_taxonomy.dart';
import '../../../utils/recipe_title.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/friendly_error.dart';
import '../../widgets/allergy_banner.dart' show AllergyMark;
import '../../widgets/app_snackbar.dart';
import '../../widgets/desktop_week_dock.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/keycap.dart' show usesCommandKey;
import '../../widgets/recipe_image.dart';
import '../../widgets/sub_recipe_selection_sheet.dart';
import '../../widgets/app_context_menu.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/recipe_cards.dart';
import '../../widgets/recipe_filter_sheet.dart';
import '../../widgets/version_switch.dart';
import '../../layouts/master_detail_layout.dart';
import '../../../theme/tokens.dart';
import '../recipe/recipe_screen.dart';
import '../../widgets/sheet_chrome.dart';

/// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

/// What the search is narrowed to, next to the words typed.
final searchFilterProvider = StateProvider<RecipeFilter>((ref) => RecipeFilter.none);

/// Search results: every cookbook, best match first (see [RecipeQuery]).
/// Searching inside one cookbook is the field on its recipe list. A filter
/// alone, with nothing typed, lists everything it leaves.
///
/// Ties are broken by favorite > the open cookbook > recently viewed > title.
/// The same recipe in several cookbooks shows once, the first copy in that order.
final searchResultsProvider = FutureProvider<List<Recipe>>((ref) async {
  final query = RecipeQuery(ref.watch(searchQueryProvider));
  final filter = ref.watch(searchFilterProvider);
  if (query.isEmpty && filter.isEmpty) return [];

  final cookbookId = ref.watch(selectedCookbookIdProvider);
  // Only a filter on them asks for the user's own courses and categories.
  final taxonomy = filter.courseIds.isEmpty && filter.categoryIds.isEmpty
      ? RecipeTaxonomy()
      : ref.watch(recipeTaxonomyProvider);
  final allergies = ref.watch(recipeAllergyCheckProvider);
  final index = ref.watch(recipeSearchIndexProvider.future);

  // Wait for a pause between letters.
  var replaced = false;
  ref.onDispose(() => replaced = true);
  await Future<void>.delayed(const Duration(milliseconds: 180));
  if (replaced) return [];

  final docs = (await index).where((d) => filter.matches(d, taxonomy, allergies: allergies));
  final ranked = query.rank(docs, tieBreak: (x, y) {
    final a = x.recipe, b = y.recipe;
    if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
    final aHere = a.cookbookId == cookbookId;
    if (aHere != (b.cookbookId == cookbookId)) return aHere ? -1 : 1;
    final aViewed = a.lastViewedAt;
    final bViewed = b.lastViewedAt;
    if (aViewed != null && bViewed != null && aViewed != bViewed) return bViewed.compareTo(aViewed);
    if ((aViewed == null) != (bViewed == null)) return aViewed != null ? -1 : 1;
    final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
    return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
  });

  // The same title with the same ingredients is the same recipe, such as a
  // sub-recipe copied into each cookbook that uses it. A copy someone changed
  // is a recipe of its own, and stays. Paired At home and Chef versions also
  // stay distinct even if they share a title and ingredients.
  final pairs = await ref.watch(recipePairsProvider.future);
  final seen = <String>{};
  return [
    for (final d in ranked)
      if (seen.add(
        '${RecipeSimilarity.copyKey(d.recipe.title, d.ingredients)}|${pairs[d.recipe.id]?.role.wire ?? ''}',
      ))
        d.recipe,
  ];
});

class SearchScreen extends ConsumerStatefulWidget {
  /// Pre-fills the query (e.g. from the command palette's "Search all").
  final String? initialQuery;
  const SearchScreen({super.key, this.initialQuery});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  /// Desktop: the result shown in the preview pane.
  String? _previewId;

  /// Whether the shared query has been set to this screen's own (the one it
  /// opened with, else empty). Until then the provider can still hold the
  /// query of an earlier visit, whose results must not show under an empty
  /// box.
  bool _querySynced = false;

  /// The question the results on screen answer, and the results.
  ((String, RecipeFilter), List<Recipe>)? _shown;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuery;
    if (initial != null && initial.isNotEmpty) {
      _controller.text = initial;
    }
    // A provider cannot be written while the tree builds: on the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(searchQueryProvider.notifier).state = _controller.text;
      ref.read(searchFilterProvider.notifier).state = RecipeFilter.none;
      setState(() => _querySynced = true);
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = _querySynced ? ref.watch(searchQueryProvider) : _controller.text;
    final filter = _querySynced ? ref.watch(searchFilterProvider) : RecipeFilter.none;
    final asked = (query, filter);
    var resultsAsync = _querySynced
        ? ref.watch(searchResultsProvider)
        : const AsyncValue<List<Recipe>>.data([]);
    // Read again because a recipe changed: the list on screen stays until the
    // new one is there. Another question never shows the last one's answers.
    if (resultsAsync.isLoading) {
      if (_shown case (final question, final results) when question == asked) {
        resultsAsync = AsyncValue.data(results);
      }
    } else if (resultsAsync case AsyncData(:final value)) {
      _shown = (asked, value);
    }
    final nothingAsked = query.trim().isEmpty && filter.isEmpty;

    if (Responsive.isDesktopLayout(context)) {
      return _buildDesktop(context, nothingAsked, filter, resultsAsync);
    }

    return Scaffold(
      backgroundColor: context.appColors.surface,
      appBar: AppBar(
        backgroundColor: context.appColors.surface,
        titleSpacing: Navigator.of(context).canPop() ? 0 : Space.xl,
        toolbarHeight: 64,
        title: TouchSearchField(
          controller: _controller,
          focusNode: _focusNode,
          hintText: l10n.searchHint,
          onChanged: (value) {
            ref.read(searchQueryProvider.notifier).state = value;
          },
        ),
        actions: [
          const SizedBox(width: Space.sm),
          TouchFieldButton(
            icon: Icons.tune_rounded,
            tooltip: l10n.searchFilters,
            active: !filter.isEmpty,
            badge: filter.count,
            onPressed: _showFilters,
          ),
          const SizedBox(width: Space.xl),
        ],
      ),
      body: nothingAsked
          ? const _RecentlyViewed()
          : resultsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(friendlyError(l10n, e, what: l10n.errorLoadFailed))),
        data: (results) => results.isEmpty
            ? _NoResultsState(onClearFilters: filter.isEmpty ? null : _clearFilters)
            : _SearchResults(results: results),
      ),
    );
  }

  void _clearFilters() => ref.read(searchFilterProvider.notifier).state = RecipeFilter.none;

  Future<void> _showFilters() async {
    // The counts in the sheet need the whole index.
    final docs = await ref.read(recipeSearchIndexProvider.future);
    if (!mounted) return;
    final query = RecipeQuery(_controller.text);
    final found = query.rank(docs);
    await showRecipeFilterSheet(
      context,
      filter: ref.read(searchFilterProvider),
      onChanged: (filter) {
        if (mounted) ref.read(searchFilterProvider.notifier).state = filter;
      },
      countFor: (filter) {
        final taxonomy = ref.read(recipeTaxonomyProvider);
        final allergies = ref.read(recipeAllergyCheckProvider);
        final pairs =
            ref.read(recipePairsProvider).valueOrNull ?? const <String, ResolvedRecipePair>{};
        final seen = <String>{};
        final matched = [
          for (final d in found)
            if (filter.matches(d, taxonomy, allergies: allergies) &&
                seen.add(
                  '${RecipeSimilarity.copyKey(d.recipe.title, d.ingredients)}|${pairs[d.recipe.id]?.role.wire ?? ''}',
                ))
              d.recipe,
        ];
        return collapsePairedRecipes(
          recipes: matched,
          pairs: pairs,
          idOf: (r) => r.id,
          titleOf: (r) => r.title,
        ).length;
      },
    );
  }

  /// Desktop: Kitchen Table split results beside a live recipe preview, plus
  /// the collapsible "Your week" dock along the bottom for dragging results.
  Widget _buildDesktop(
    BuildContext context,
    bool nothingAsked,
    RecipeFilter filter,
    AsyncValue<List<Recipe>> resultsAsync,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final dao = ref.read(recipeDaoProvider);
    final windowWidth = MediaQuery.sizeOf(context).width;
    final isWide = windowWidth >= 1800;
    final isNarrowDesktop = windowWidth < 1180;
    final padH = isNarrowDesktop ? Space.md : Space.lg;

    void open(Recipe r) {
      if (Responsive.useTwoPane(context)) {
        setState(() => _previewId = r.id);
      } else {
        context.pushNamed('recipe', pathParameters: {'id': r.id});
      }
    }

    List<ContextMenuItem> menu(Recipe r) => [
          ContextMenuItem(icon: Icons.open_in_new, label: l10n.actionView, onTap: () => context.push('/recipe/${r.id}')),
          ContextMenuItem(icon: Icons.edit, label: l10n.actionEdit, onTap: () => context.push('/recipe/${r.id}/edit')),
          ContextMenuItem(
            icon: r.isFavorite ? Icons.favorite : Icons.favorite_border,
            label: l10n.bulkFavorite,
            onTap: () => dao.toggleFavorite(r.id, !r.isFavorite),
          ),
        ];

    final Widget results = nothingAsked
        ? _EmptySearchState()
        : resultsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(friendlyError(l10n, e, what: l10n.errorLoadFailed))),
            data: (list) => list.isEmpty
                ? _NoResultsState(onClearFilters: filter.isEmpty ? null : _clearFilters)
                : _SearchResults(
                    results: list,
                    desktop: true,
                    activeId: _previewId,
                    onOpen: open,
                    contextItems: menu,
                  ),
          );

    final master = Material(
      key: const ValueKey('search-desktop-master-pane'),
      color: c.desktopPage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(padH + 4, Space.lg + 2, padH, Space.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.searchTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontFamily: 'Fraunces',
                          fontSize: isWide ? 26 : 23,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                          color: c.textPrimary,
                        ),
                  ),
                ),
                Badge(
                  isLabelVisible: !filter.isEmpty,
                  label: Text('${filter.count}'),
                  offset: const Offset(-2, 2),
                  child: ToolbarIconButton(
                    icon: Icons.tune_rounded,
                    tooltip: l10n.searchFilters,
                    selected: !filter.isEmpty,
                    onPressed: _showFilters,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(padH, 0, padH, Space.sm),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.desktopWell,
                borderRadius: Radii.mdAll,
              ),
              child: ToolbarSearchField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                width: double.infinity,
                hintText: l10n.searchHint,
                onChanged: (value) {
                  ref.read(searchQueryProvider.notifier).state = value;
                },
              ),
            ),
          ),
          Expanded(child: results),
        ],
      ),
    );

    final mainBody = Responsive.useTwoPane(context)
        ? MasterDetailLayout(
            persistKey: 'search',
            masterWidth: isNarrowDesktop ? 304 : 348,
            minMasterWidth: isNarrowDesktop ? 260 : 280,
            maxMasterWidth: isNarrowDesktop ? 460 : 560,
            wideMasterWidth: 420,
            wideMaxMasterWidth: 560,
            minDetailWidth: isWide ? 650 : (isNarrowDesktop ? 440 : 480),
            master: master,
            detail: _previewId == null
                ? null
                : RecipeScreen(
                    key: const ValueKey('search-detail-pane'),
                    recipeId: _previewId!,
                    isDetailPane: true,
                    onClose: () => setState(() => _previewId = null),
                    onSelectRecipe: (id) => setState(() => _previewId = id),
                  ),
          )
        : Responsive.constrainScrollable(
            maxWidth: 760,
            minHorizontal: 0,
            builder: (context, pad) => Padding(padding: pad, child: master),
          );

    return Scaffold(
      key: const ValueKey('search-desktop'),
      backgroundColor: c.desktopPage,
      body: Column(
        children: [
          Expanded(child: mainBody),
          const DesktopWeekDock(),
        ],
      ),
    );
  }
}

/// Before typing (phones / tablets): the recipes you looked at last, one tap
/// away — search is usually "that thing I had open yesterday".
class _RecentlyViewed extends ConsumerWidget {
  const _RecentlyViewed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final recent = ref.watch(recentRecipesProvider).valueOrNull ?? const <Recipe>[];
    if (recent.isEmpty) return _EmptySearchState();
    return Responsive.constrainScrollable(
      maxWidth: 720,
      minHorizontal: Space.sm,
      builder: (context, pad) => ListView(
        padding: pad.copyWith(bottom: Space.xxxl),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          GroupLabel(
            l10n.homeRecentRecipes,
            large: true,
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.sm, Space.xs + 2),
          ),
          for (final r in recent)
            RecipeListRow(
              key: ValueKey(r.id),
              recipe: r,
              large: true,
              onTap: () {
                context.pushNamed('recipe', pathParameters: {'id': r.id});
              },
            ),
        ],
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 64, color: theme.colorScheme.outline),
          const SizedBox(height: 16),
          Text(
            l10n.searchHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoResultsState extends StatelessWidget {
  /// Set while filters are on: they may be why nothing was found.
  final VoidCallback? onClearFilters;
  const _NoResultsState({this.onClearFilters});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EmptyState(
      icon: Icons.search_off,
      title: l10n.searchNoResults,
      message: onClearFilters == null ? l10n.searchHint : null,
      actionLabel: onClearFilters == null ? null : l10n.clearFilters,
      onAction: onClearFilters,
    );
  }
}

class _SearchResults extends ConsumerStatefulWidget {
  final List<Recipe> results;

  /// Compact rows with hover, right-click and Ctrl or Shift to select.
  final bool desktop;

  /// The one open beside the list.
  final String? activeId;
  final void Function(Recipe recipe)? onOpen;
  final List<ContextMenuItem> Function(Recipe recipe)? contextItems;

  const _SearchResults({
    required this.results,
    this.desktop = false,
    this.activeId,
    this.onOpen,
    this.contextItems,
  });

  @override
  ConsumerState<_SearchResults> createState() => _SearchResultsState();
}

enum _Filter { all, quick, favorites, pantry }

class _SearchResultsState extends ConsumerState<_SearchResults> {
  _Filter _filter = _Filter.all;

  bool _isSelecting = false;
  final Set<String> _selectedIds = {};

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

  /// Where a Shift-click range starts.
  String? _anchorId;

  void _open(Recipe r) {
    if (widget.onOpen case final open?) {
      open(r);
    } else {
      context.pushNamed('recipe', pathParameters: {'id': r.id});
    }
  }

  /// A click selects while selecting or with Ctrl (Command on a Mac) held,
  /// Shift takes the range from the last one clicked; else it opens.
  void _tap(Recipe r, List<Recipe> shown) {
    final keys = HardwareKeyboard.instance;
    if (widget.desktop && keys.isShiftPressed && _anchorId != null) {
      final from = shown.indexWhere((s) => s.id == _anchorId);
      final to = shown.indexOf(r);
      if (from >= 0 && to >= 0) {
        setState(() {
          _isSelecting = true;
          _selectedIds.addAll([
            for (var i = from < to ? from : to; i <= (from < to ? to : from); i++) shown[i].id,
          ]);
        });
        return;
      }
    }
    _anchorId = r.id;
    if (_isSelecting) {
      _toggleSelection(r.id);
    } else if (widget.desktop && (usesCommandKey ? keys.isMetaPressed : keys.isControlPressed)) {
      _enterSelection(r.id);
    } else {
      _open(r);
    }
  }

  @override
  void didUpdateWidget(covariant _SearchResults old) {
    super.didUpdateWidget(old);
    // What is no longer found is no longer selected either.
    if (_selectedIds.isEmpty || identical(old.results, widget.results)) return;
    final here = {for (final r in widget.results) r.id};
    _selectedIds.removeWhere((id) => !here.contains(id));
    if (_selectedIds.isEmpty) _isSelecting = false;
  }

  void _enterSelection(String id) {
    setState(() {
      _isSelecting = true;
      _selectedIds.add(id);
    });
  }

  void _exitSelection() {
    setState(() {
      _isSelecting = false;
      _selectedIds.clear();
    });
  }

  void _selectAll(List<CollapsedRecipeEntry<Recipe>> entries) {
    setState(() => _selectedIds.addAll(entries.map((e) => e.id)));
  }

  Future<void> _bulkFavorite() async {
    final dao = ref.read(recipeDaoProvider);
    // If ALL selected are already favorites, unfavorite them; else favorite all.
    final selected = _visible.where((r) => _selectedIds.contains(r.id)).toList();
    final allFav = selected.every((r) => r.isFavorite);
    final newValue = !allFav;
    for (final r in selected) {
      if (r.isFavorite != newValue) {
        await dao.updateRecipeFields(r.id, RecipesCompanion(isFavorite: Value(newValue)));
      }
    }
    if (mounted) {
      AppSnackbar.success(context, newValue
          ? AppLocalizations.of(context)!.recipeFavorite
          : AppLocalizations.of(context)!.favoritesRemoved);
      _exitSelection();
    }
  }

  Future<void> _bulkCopyOrMove({required bool move}) async {
    final l10n = AppLocalizations.of(context)!;
    final cookbooks = ref.read(cookbooksProvider).valueOrNull ?? [];
    if (cookbooks.isEmpty) {
      AppSnackbar.info(context, l10n.recipeListCreateCookbookFirst);
      return;
    }

    // Pick target cookbook
    final targetId = await Responsive.showAdaptiveSheet<String>(
      context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetTitle(move ? l10n.moveToCookbook : l10n.copyToCookbook),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: cookbooks.map((c) => ListTile(
                    leading: const Icon(Icons.book),
                    title: Text(c.name),
                    onTap: () => Navigator.pop(ctx, c.id),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
    if (targetId == null || !mounted) return;

    final dao = ref.read(recipeDaoProvider);
    // Use the sub-recipe selection sheet for transparency about linked recipes
    final hasLinks = await _hasAnyLinks(dao, _selectedIds);
    Set<String> idsToProcess = Set.from(_selectedIds);
    if (hasLinks && mounted) {
      final selection = await showSubRecipeSelectionSheetMulti(
        context: context,
        ref: ref,
        parentRecipeIds: _selectedIds.toList(),
        action: move ? SubRecipeAction.move : SubRecipeAction.copy,
      );
      if (selection == null || !selection.confirmed) return;
      idsToProcess = selection.selectedIds;
    }

    final count = idsToProcess.length;
    if (move) {
      for (final id in idsToProcess) {
        await dao.updateRecipeFields(id, RecipesCompanion(cookbookId: Value(targetId)));
      }
    } else {
      for (final id in idsToProcess) {
        await dao.duplicateRecipe(id, targetCookbookId: targetId);
      }
    }
    if (mounted) {
      AppSnackbar.success(context, move
          ? l10n.recipeListRecipesMoved(count)
          : l10n.recipeListRecipesCopied(count));
      _exitSelection();
    }
  }

  Future<bool> _hasAnyLinks(RecipeDao dao, Set<String> ids) async {
    for (final id in ids) {
      final linked = await dao.getLinkedRecipes(id);
      if (linked.isNotEmpty) return true;
    }
    return false;
  }

  Future<void> _bulkDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(recipeDaoProvider);

    final hasLinks = await _hasAnyLinks(dao, _selectedIds);
    if (!mounted) return;
    Set<String> idsToDelete;

    if (hasLinks) {
      final selection = await showSubRecipeSelectionSheetMulti(
        context: context,
        ref: ref,
        parentRecipeIds: _selectedIds.toList(),
        action: SubRecipeAction.delete,
      );
      if (selection == null || !selection.confirmed) return;
      idsToDelete = selection.selectedIds;
    } else {
      final count = _selectedIds.length;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: Icon(Icons.delete_outline, size: 32, color: ctx.appColors.destructive),
          title: Text(l10n.deleteCountRecipes(count)),
          content: Text(l10n.deleteRecipesTrashMessage),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.actionCancel)),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: ctx.appColors.destructive),
              child: Text(l10n.actionDelete),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      idsToDelete = Set.from(_selectedIds);
    }

    for (final id in idsToDelete) {
      await dao.moveToTrash(id);
    }
    if (mounted) {
      AppSnackbar.successWithAction(
        context,
        l10n.countRecipesMovedToTrash(idsToDelete.length),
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

  /// The results the chosen chip leaves.
  List<Recipe> get _visible => switch (_filter) {
        _Filter.all => widget.results,
        _Filter.quick => [
            for (final r in widget.results)
              if ((recipeMinutes(r) ?? 31) <= 30) r,
          ],
        _Filter.favorites => [
            for (final r in widget.results)
              if (r.isFavorite) r,
          ],
        _Filter.pantry => _inPantry(ref.read(pantryMatchesProvider).valueOrNull),
      };

  /// The results the pantry covers completely.
  List<Recipe> _inPantry(List<PantryRecipeMatch>? matches) {
    final ready = {
      for (final m in matches ?? const <PantryRecipeMatch>[])
        if (m.counted > 0 && m.missing.isEmpty) m.recipe.id,
    };
    return [
      for (final r in widget.results)
        if (ready.contains(r.id)) r,
    ];
  }

  Widget _wrapDraggableSearchRecipe(
    BuildContext context,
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final pantry = ref.watch(pantryProvider).valueOrNull;
    final pairs =
        ref.watch(recipePairsProvider).valueOrNull ?? const <String, ResolvedRecipePair>{};
    // The match is worked out only once its chip is chosen.
    if (_filter == _Filter.pantry) ref.watch(pantryMatchesProvider);
    final entries = collapsePairedRecipes(
      recipes: _visible,
      pairs: pairs,
      idOf: (r) => r.id,
      titleOf: (r) => r.title,
    );
    final shownRecipes = [for (final e in entries) e.recipe];
    final side = widget.desktop ? Space.lg : Space.xl;
    void choose(_Filter f) {
      _exitSelection();
      setState(() => _filter = f);
    }

    final chips = [
      TouchChip(
        label: l10n.pantryCookFilterAll,
        selected: _filter == _Filter.all,
        onTap: () => choose(_Filter.all),
      ),
      TouchChip(
        label: l10n.cravingCatUnder30,
        selected: _filter == _Filter.quick,
        onTap: () => choose(_Filter.quick),
      ),
      TouchChip(
        label: l10n.favoritesTitle,
        selected: _filter == _Filter.favorites,
        onTap: () => choose(_Filter.favorites),
      ),
      if (pantry != null && !pantry.isEmpty)
        TouchChip(
          label: l10n.searchInPantry,
          selected: _filter == _Filter.pantry,
          onTap: () => choose(_Filter.pantry),
        ),
    ];

    return Stack(
      children: [
        Column(
          children: [
            // Selection bar
            if (_isSelecting)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Container(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: AppLocalizations.of(context)!.selectionClear,
                        onPressed: _exitSelection,
                      ),
                      Expanded(
                        child: Text(
                          l10n.selectAllBar(_selectedIds.length, entries.length),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: _selectedIds.length == entries.length
                            ? _exitSelection
                            : () => _selectAll(entries),
                        child: Text(_selectedIds.length == entries.length
                            ? l10n.communityDeselectAllRecipes
                            : l10n.communitySelectAllRecipes),
                      ),
                    ],
                  ),
                ),
              ),
            if (!_isSelecting)
              Responsive.constrainWidth(
                context,
                maxWidth: 720,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  // A mouse has no way to drag a row: there the chips wrap.
                  child: widget.desktop
                      ? Padding(
                          padding: EdgeInsets.fromLTRB(side, Space.xs, side, Space.xs),
                          child: Wrap(spacing: Space.sm, runSpacing: Space.sm, children: chips),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.fromLTRB(side, Space.xs, side, Space.xs),
                          child: Row(spacing: Space.sm, children: chips),
                        ),
                ),
              ),
            Expanded(
              child: Responsive.constrainWidth(
                context,
                maxWidth: 720,
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(0, 4, 0, _isSelecting ? 80 : Space.xxxl),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: entries.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: EdgeInsets.fromLTRB(side, Space.sm, side, Space.xs),
                        child: Text(
                          l10n.countRecipes(entries.length),
                          style: TextStyle(fontSize: 14, color: context.appColors.textTertiary),
                        ),
                      );
                    }
                    final entry = entries[index - 1];
                    final recipe = entry.recipe;
                    final selected = _selectedIds.contains(recipe.id);
                    if (widget.desktop) {
                      return _wrapDraggableSearchRecipe(
                        context,
                        recipe,
                        RecipeListRow(
                          key: ValueKey(recipe.id),
                          recipe: recipe,
                          active: entry.containsId(widget.activeId) && !_isSelecting,
                          selecting: _isSelecting,
                          selected: selected,
                          isCollapsedPair: entry.isCollapsedPair,
                          displayTitleOverride: entry.displayTitleOverride,
                          contextItems: [
                            ...?widget.contextItems?.call(recipe),
                            ContextMenuItem(
                              icon: Icons.check_circle_outline,
                              label: selected ? l10n.selectionClear : l10n.selectAction,
                              onTap: () {
                                _anchorId = recipe.id;
                                selected ? _toggleSelection(recipe.id) : _enterSelection(recipe.id);
                              },
                            ),
                          ],
                          onTap: () => _tap(recipe, shownRecipes),
                          onLongPress: () => _enterSelection(recipe.id),
                        ),
                        displayTitleOverride: entry.displayTitleOverride,
                      );
                    }
                    return _SearchResultCard(
                      key: ValueKey(recipe.id),
                      recipe: recipe,
                      isSelecting: _isSelecting,
                      isSelected: selected,
                      isCollapsedPair: entry.isCollapsedPair,
                      displayTitleOverride: entry.displayTitleOverride,
                      onTap: () => _tap(recipe, shownRecipes),
                      onLongPress: () => _enterSelection(recipe.id),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        // Bulk action bar
        if (_isSelecting && _selectedIds.isNotEmpty)
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Responsive.constrainWidth(
              context,
              maxWidth: 720,
              child: Container(
                padding: EdgeInsets.fromLTRB(4, 8, 4, 8 + MediaQuery.of(context).padding.bottom),
                decoration: BoxDecoration(
                  color: widget.desktop
                      ? context.appColors.desktopWell
                      : theme.colorScheme.surfaceContainerHighest,
                  border: Border(
                    top: BorderSide(
                      color: widget.desktop
                          ? context.appColors.hairline
                          : theme.colorScheme.outline.withValues(alpha: 0.2),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _SearchBulkAction(icon: Icons.star_outline, label: l10n.bulkFavorite, onTap: _bulkFavorite),
                    _SearchBulkAction(icon: Icons.copy_rounded, label: l10n.bulkCopyLabel, onTap: () => _bulkCopyOrMove(move: false)),
                    _SearchBulkAction(icon: Icons.drive_file_move_outlined, label: l10n.bulkMoveLabel, onTap: () => _bulkCopyOrMove(move: true)),
                    Container(width: 1, height: 36, color: theme.colorScheme.outline.withValues(alpha: 0.2)),
                    _SearchBulkAction(icon: Icons.delete_outline, label: l10n.bulkDeleteLabel, onTap: _bulkDelete, color: theme.colorScheme.error),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SearchBulkAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _SearchBulkAction({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: c),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10, color: c)),
          ],
        ),
      ),
    );
  }
}

class _SearchResultCard extends ConsumerWidget {
  final Recipe recipe;
  final bool isSelecting;
  final bool isSelected;
  final bool isCollapsedPair;
  final String? displayTitleOverride;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const _SearchResultCard({
    super.key,
    required this.recipe,
    this.isSelecting = false,
    this.isSelected = false,
    this.isCollapsedPair = false,
    this.displayTitleOverride,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final pair = ref.watch(recipePairsProvider).valueOrNull?[recipe.id];
    // Results come from every cookbook: say which one, once there is a choice.
    final cookbooks = ref.watch(cookbooksProvider).valueOrNull ?? const <Cookbook>[];
    final cookbookName = cookbooks.length > 1
        ? cookbooks.where((cb) => cb.id == recipe.cookbookId).firstOrNull?.name
        : null;
    final meta = [
      if (cookbookName != null) cookbookName,
      if (recipeMetaLine(l10n, recipe).isNotEmpty) recipeMetaLine(l10n, recipe),
    ].join(', ');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 1),
      child: Material(
        color: isSelected ? c.selectedFill : Colors.transparent,
        borderRadius: Radii.lgAll,
        child: InkWell(
          onTap: onTap ?? () => context.pushNamed('recipe', pathParameters: {'id': recipe.id}),
          onLongPress: onLongPress ?? () => _showRecipeActions(context, ref, recipe),
          borderRadius: Radii.lgAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.sm),
            child: Row(
              children: [
                if (isSelecting) ...[
                  Icon(
                    isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? c.accentText : c.textTertiary,
                    size: 22,
                  ),
                  const SizedBox(width: Space.md),
                ],
                _SearchResultImage(recipe: recipe, size: 64),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        normalizeTitle(displayTitleOverride ?? recipe.title).title,
                        style: TextStyle(fontSize: 16, height: 1.25, fontWeight: FontWeight.w600, color: c.textPrimary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (recipe.description != null && recipe.description!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          recipe.description!,
                          style: TextStyle(fontSize: 14, color: c.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (isCollapsedPair || pair != null || meta.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        VersionMetaLine(
                          role: pair?.role,
                          isCollapsedPair: isCollapsedPair,
                          meta: meta,
                          style: TextStyle(fontSize: 14, color: c.textTertiary),
                        ),
                      ],
                    ],
                  ),
                ),
                AllergyMark(recipeId: recipe.id, size: 18, padding: const EdgeInsets.only(left: Space.sm)),
                if (recipe.isFavorite)
                  Padding(
                    padding: const EdgeInsets.only(left: Space.sm),
                    child: Icon(Icons.favorite_rounded, color: c.favorite, size: 18),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRecipeActions(BuildContext context, WidgetRef ref, Recipe recipe) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetTitle(recipe.title),
            ListTile(
              leading: Icon(recipe.isFavorite ? Icons.favorite_border : Icons.favorite, color: context.appColors.favorite),
              title: Text(recipe.isFavorite ? l10n.recipeUnfavorite : l10n.recipeFavorite),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(recipeDaoProvider).updateRecipeFields(
                  recipe.id,
                  RecipesCompanion(isFavorite: Value(!recipe.isFavorite)),
                );
                            if (context.mounted) {
                  AppSnackbar.success(context, recipe.isFavorite ? l10n.favoritesRemoved : l10n.recipeFavorite);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: Text(l10n.copyToCookbook),
              onTap: () {
                Navigator.pop(ctx);
                _showCookbookPicker(context, ref, recipe, move: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.drive_file_move_outlined),
              title: Text(l10n.moveToCookbook),
              onTap: () {
                Navigator.pop(ctx);
                _showCookbookPicker(context, ref, recipe, move: true);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              title: Text(l10n.deleteRecipeTitle, style: TextStyle(color: theme.colorScheme.error)),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(recipeDaoProvider).softDeleteRecipe(recipe.id);
                            if (context.mounted) {
                  AppSnackbar.info(context, l10n.recipeDeleted);
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showCookbookPicker(BuildContext context, WidgetRef ref, Recipe recipe, {required bool move}) {
    final l10n = AppLocalizations.of(context)!;
    final cookbooks = ref.read(cookbooksProvider);

    cookbooks.whenData((list) {
      final others = list.where((c) => c.id != recipe.cookbookId).toList();

      Responsive.showAdaptiveSheet(
        context,
        builder: (ctx) {
          final newNameCtrl = TextEditingController();

          createAndAction(String name) async {
            final dao = ref.read(cookbookDaoProvider);
            final newId = 'cb_${DateTime.now().millisecondsSinceEpoch}';
            await dao.insertCookbook(CookbooksCompanion.insert(id: newId, name: name));
            ref.invalidate(cookbooksProvider);
            final cb = Cookbook(id: newId, name: name, createdAt: DateTime.now());
            if (context.mounted) {
              Navigator.pop(ctx);
              await _performCookbookAction(context, ref, recipe, cb, move: move);
            }
          }

          return StatefulBuilder(
            builder: (ctx, setSheetState) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SheetTitle(move ? l10n.moveToCookbook : l10n.copyToCookbook),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: newNameCtrl,
                            decoration: InputDecoration(
                              hintText: l10n.newCookbook,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            textInputAction: TextInputAction.done,
                            onSubmitted: (val) { if (val.trim().isNotEmpty) createAndAction(val.trim()); },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          icon: const Icon(Icons.add),
                          tooltip: l10n.newCookbook,
                          onPressed: () { final n = newNameCtrl.text.trim(); if (n.isNotEmpty) createAndAction(n); },
                        ),
                      ],
                    ),
                  ),
                  if (others.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Divider(height: 1),
                    ...others.map((cookbook) => ListTile(
                      leading: const Icon(Icons.book_outlined),
                      title: Text(cookbook.name),
                      onTap: () async {
                        Navigator.pop(ctx);
                        await _performCookbookAction(context, ref, recipe, cookbook, move: move);
                      },
                    )),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Future<void> _performCookbookAction(BuildContext context, WidgetRef ref, Recipe recipe, Cookbook target, {required bool move}) async {
    final l10n = AppLocalizations.of(context)!;
    final recipeDao = ref.read(recipeDaoProvider);
    try {
      if (move) {
        await recipeDao.updateRecipeFields(recipe.id, RecipesCompanion(cookbookId: Value(target.id)));
            if (context.mounted) AppSnackbar.success(context, '${l10n.moveToCookbook}: "${target.name}"');
      } else {
        await recipeDao.duplicateRecipe(recipe.id, targetCookbookId: target.id);
        if (context.mounted) AppSnackbar.success(context, '${l10n.copyToCookbook}: "${target.name}"');
      }
    } catch (e) {
      if (context.mounted) AppSnackbar.error(context, friendlyError(l10n, e));
    }
  }
}

class _SearchResultImage extends StatelessWidget {
  final Recipe recipe;
  final double size;

  const _SearchResultImage({required this.recipe, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.appColors.surfaceHigh,
        borderRadius: Radii.mdAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: RecipeImage.thumbnail(
        imagePath: recipe.imagePath,
        recipeId: recipe.id,
        recipeName: recipe.title,
        course: recipe.courseId,
        category: recipe.categoryId,
        width: size,
        height: size,
      ),
    );
  }
}