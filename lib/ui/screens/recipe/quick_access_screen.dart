import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/recipe_cards.dart';

/// Screen showing all quick access recipes (meal plan + pinned + recent)
/// with filtering, sorting, and view size options
class QuickAccessScreen extends ConsumerStatefulWidget {
  const QuickAccessScreen({super.key});

  @override
  ConsumerState<QuickAccessScreen> createState() => _QuickAccessScreenState();
}

class _QuickAccessScreenState extends ConsumerState<QuickAccessScreen> {
  _ViewSize _viewSize = _ViewSize.medium;
  _FilterMode _filter = _FilterMode.all;
  _SortMode _sort = _SortMode.priority;

  List<_QuickRecipeItem> _allItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final cookbookAsync = ref.read(selectedCookbookProvider);
    final cookbookId = cookbookAsync.valueOrNull?.id ?? 'starter';

    final recipeDao = ref.read(recipeDaoProvider);
    final mealPlanDao = ref.read(mealPlanDaoProvider);

    final items = <_QuickRecipeItem>[];
    final seenIds = <String>{};
    // Each source follows its switch in Settings > Quick Access.
    final settings = ref.read(settingsProvider);

    // 1. Today's meal plan
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = DateTime(today.year, today.month, today.day + 1);

    try {
      if (settings.quickAccessShowMealPlan) {
        final todaysMeals = await mealPlanDao.getMealPlansInRange(cookbookId, todayStart, todayEnd);
        for (final meal in todaysMeals) {
          if (meal.recipeId != null && meal.recipeId!.isNotEmpty && !seenIds.contains(meal.recipeId)) {
            final recipe = await recipeDao.getRecipeById(meal.recipeId!);
            if (recipe != null) {
              items.add(_QuickRecipeItem(recipe: recipe, source: _Source.mealPlan, addedAt: meal.date));
              seenIds.add(recipe.id);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading meals: $e');
    }

    // 2. Pinned recipes
    try {
      if (settings.quickAccessShowPinned) {
        final pinned = await recipeDao.watchPinnedRecipes().first;
        for (final recipe in pinned) {
          if (!seenIds.contains(recipe.id)) {
            items.add(_QuickRecipeItem(recipe: recipe, source: _Source.pinned, addedAt: recipe.updatedAt));
            seenIds.add(recipe.id);
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading pinned: $e');
    }

    // 3. Recently viewed
    try {
      if (settings.quickAccessShowHistory) {
        final recent = await recipeDao
            .watchRecentlyViewedRecipes(limit: settings.quickAccessHistoryCount)
            .first;
        for (final recipe in recent) {
          if (!seenIds.contains(recipe.id)) {
            items.add(_QuickRecipeItem(recipe: recipe, source: _Source.recent, addedAt: recipe.lastViewedAt));
            seenIds.add(recipe.id);
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading recent: $e');
    }

    if (!mounted) return;
    setState(() {
      _allItems = items;
      _isLoading = false;
    });
  }

  List<_QuickRecipeItem> get _filteredAndSortedItems {
    // Apply filter
    var items = _allItems.where((item) {
      switch (_filter) {
        case _FilterMode.all:
          return true;
        case _FilterMode.mealPlan:
          return item.source == _Source.mealPlan;
        case _FilterMode.pinned:
          return item.source == _Source.pinned;
        case _FilterMode.recent:
          return item.source == _Source.recent;
      }
    }).toList();

    // Apply sort
    switch (_sort) {
      case _SortMode.priority:
      // Default order: meal plan > pinned > recent
        items.sort((a, b) {
          final aPriority = a.source == _Source.mealPlan ? 0 : (a.source == _Source.pinned ? 1 : 2);
          final bPriority = b.source == _Source.mealPlan ? 0 : (b.source == _Source.pinned ? 1 : 2);
          return aPriority.compareTo(bPriority);
        });
        break;
      case _SortMode.aToZ:
        items.sort((a, b) => a.recipe.title.toLowerCase().compareTo(b.recipe.title.toLowerCase()));
        break;
      case _SortMode.zToA:
        items.sort((a, b) => b.recipe.title.toLowerCase().compareTo(a.recipe.title.toLowerCase()));
        break;
      case _SortMode.newest:
        items.sort((a, b) => (b.addedAt ?? DateTime(1970)).compareTo(a.addedAt ?? DateTime(1970)));
        break;
      case _SortMode.oldest:
        items.sort((a, b) => (a.addedAt ?? DateTime(1970)).compareTo(b.addedAt ?? DateTime(1970)));
        break;
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final items = _filteredAndSortedItems;

    // Reactively refresh when recently-viewed recipes change
    ref.listen(recentRecipesProvider, (_, __) {
      if (mounted) _loadItems();
    });

    final touch = !Responsive.isDesktopLayout(context);
    final c = context.appColors;
    final quiet = touch ? c.textSecondary : null;

    return Scaffold(
      backgroundColor: touch ? c.surface : null,
      appBar: AppBar(
        backgroundColor: touch ? c.surface : null,
        centerTitle: touch ? false : null,
        titleSpacing: touch && Navigator.of(context).canPop() ? 0 : null,
        title: touch ? TouchPageTitle(l10n.settingsQuickAccess) : Text(l10n.settingsQuickAccess),
        actions: [
          // View size
          PopupMenuButton<_ViewSize>(
            icon: Icon(_viewSize.icon, color: quiet),
            tooltip: l10n.tooltipViewSize,
            onSelected: (size) => setState(() => _viewSize = size),
            itemBuilder: (ctx) => _ViewSize.values.map((size) {
              return PopupMenuItem(
                value: size,
                child: Row(
                  children: [
                    Icon(size.icon, color: _viewSize == size ? theme.accentText : null),
                    const SizedBox(width: 12),
                    Text(size.label(l10n)),
                  ],
                ),
              );
            }).toList(),
          ),
          // Filter
          PopupMenuButton<_FilterMode>(
            icon: Icon(
              Icons.filter_list,
              color: _filter != _FilterMode.all ? (touch ? c.accent : theme.colorScheme.primary) : quiet,
            ),
            tooltip: l10n.searchFilters,
            onSelected: (filter) => setState(() => _filter = filter),
            itemBuilder: (ctx) => _FilterMode.values.map((filter) {
              return PopupMenuItem(
                value: filter,
                child: Row(
                  children: [
                    Icon(filter.icon, color: _filter == filter ? theme.accentText : null),
                    const SizedBox(width: 12),
                    Text(filter.label(l10n)),
                  ],
                ),
              );
            }).toList(),
          ),
          // Sort
          PopupMenuButton<_SortMode>(
            icon: Icon(Icons.sort, color: quiet),
            tooltip: l10n.sortOrder,
            onSelected: (sort) => setState(() => _sort = sort),
            itemBuilder: (ctx) => _SortMode.values.map((sort) {
              return PopupMenuItem(
                value: sort,
                child: Row(
                  children: [
                    Icon(sort.icon, color: _sort == sort ? theme.accentText : null),
                    const SizedBox(width: 12),
                    Text(sort.label(l10n)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
          ? _EmptyState(filter: _filter)
          : _viewSize == _ViewSize.medium && _sort == _SortMode.priority
          ? _buildSections(items)
          : _buildFlat(items),
    );
  }

  double _side(BuildContext context) => Responsive.isDesktopLayout(context)
      ? Space.xxxl - 4
      : Responsive.useNavRail(context)
      ? Space.xxl
      : Space.xl;

  void _open(Recipe r) => context.push('/recipe/${r.id}');

  Future<void> _toggleFavorite(Recipe r) async {
    await ref.read(recipeDaoProvider).toggleFavorite(r.id, !r.isFavorite);
    if (mounted) _loadItems();
  }

  /// The default view: why each recipe is here, said in a heading. Planned
  /// and pinned recipes as photos, then the recent ones as rows.
  Widget _buildSections(List<_QuickRecipeItem> items) {
    final l10n = AppLocalizations.of(context)!;
    final wide = Responsive.useNavRail(context) || Responsive.isDesktopLayout(context);
    final side = _side(context);
    List<Recipe> of(_Source source) => [
      for (final i in items)
        if (i.source == source) i.recipe,
    ];
    Widget heading(String text) => GroupLabel(
      text,
      large: true,
      padding: EdgeInsets.fromLTRB(side, Space.lg, side, Space.sm + 2),
    );
    Widget grid(List<Recipe> recipes) => RecipeCardGrid(
      recipes: recipes,
      shrinkWrap: true,
      maxTileWidth: wide ? 230 : 250,
      gap: wide ? Space.lg : Space.md,
      padding: EdgeInsets.symmetric(horizontal: side),
      onTap: _open,
      onToggleFavorite: _toggleFavorite,
    );

    final planned = of(_Source.mealPlan);
    final pinned = of(_Source.pinned);
    final recent = of(_Source.recent);
    return ListView(
      key: const PageStorageKey('quick_access_sections'),
      padding: const EdgeInsets.only(bottom: Space.xxxl),
      children: [
        if (planned.isNotEmpty) ...[heading(l10n.homeJumpBackInMeals), grid(planned)],
        if (pinned.isNotEmpty) ...[heading(l10n.homeJumpBackInPinned), grid(pinned)],
        if (recent.isNotEmpty) ...[
          heading(l10n.homeJumpBackInRecent),
          if (wide)
            grid(recent)
          else
            for (final r in recent)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: side - Space.lg),
                child: RecipeListRow(key: ValueKey(r.id), recipe: r, large: true, onTap: () => _open(r)),
              ),
        ],
      ],
    );
  }

  /// Rows, or cards in the chosen order; a small marker on the photo says why
  /// a recipe is here (planned today / pinned).
  Widget _buildFlat(List<_QuickRecipeItem> items) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final wide = Responsive.useNavRail(context) || Responsive.isDesktopLayout(context);
    final side = _side(context);
    final sources = {for (final i in items) i.recipe.id: i.source};
    final recipes = [for (final i in items) i.recipe];

    Widget? badge(Recipe r) => switch (sources[r.id]) {
          _Source.mealPlan => RecipeCardBadge(icon: Icons.calendar_today_rounded, color: c.accentText, tooltip: l10n.navPlanner),
          _Source.pinned => RecipeCardBadge(icon: Icons.push_pin_rounded, color: c.accentText, tooltip: l10n.recipeListPinned),
          _ => null,
        };

    if (_viewSize == _ViewSize.small) {
      return ListView.builder(
        key: const PageStorageKey('quick_access_rows'),
        padding: EdgeInsets.fromLTRB(side - Space.sm, Space.xs, side - Space.sm, Space.xxxl),
        itemCount: recipes.length,
        itemBuilder: (context, i) {
          final b = badge(recipes[i]);
          return RecipeListRow(
            key: ValueKey(recipes[i].id),
            recipe: recipes[i],
            large: true,
            onTap: () => _open(recipes[i]),
            trailing: b == null ? null : Padding(padding: const EdgeInsets.only(left: Space.sm), child: b),
          );
        },
      );
    }
    return RecipeCardGrid(
      storageKey: _viewSize == _ViewSize.large ? 'quick_access_large' : 'quick_access_grid',
      recipes: recipes,
      maxTileWidth: _viewSize == _ViewSize.large ? 440 : (wide ? 230 : 250),
      gap: wide ? Space.lg : Space.md,
      padding: EdgeInsets.fromLTRB(side, Space.xs, side, Space.xxxl),
      onTap: _open,
      badgeBuilder: badge,
      onToggleFavorite: _toggleFavorite,
    );
  }
}

// ============ ENUMS ============

enum _Source { mealPlan, pinned, recent }

enum _ViewSize {
  small(Icons.view_list),
  medium(Icons.grid_view),
  large(Icons.view_agenda);

  final IconData icon;

  const _ViewSize(this.icon);

  String label(AppLocalizations l10n) => switch (this) {
        small => l10n.viewSizeSmall,
        medium => l10n.viewSizeMedium,
        large => l10n.viewSizeLarge,
      };
}

enum _FilterMode {
  all(Icons.all_inclusive),
  mealPlan(Icons.calendar_today),
  pinned(Icons.push_pin),
  recent(Icons.history);

  final IconData icon;

  const _FilterMode(this.icon);

  String label(AppLocalizations l10n) => switch (this) {
        all => l10n.all,
        mealPlan => l10n.mealPlanButton,
        pinned => l10n.badgePinned,
        recent => l10n.communitySortRecent,
      };
}

enum _SortMode {
  priority(Icons.sort),
  aToZ(Icons.sort_by_alpha),
  zToA(Icons.sort_by_alpha),
  newest(Icons.arrow_downward),
  oldest(Icons.arrow_upward);

  final IconData icon;

  const _SortMode(this.icon);

  String label(AppLocalizations l10n) => switch (this) {
        priority => l10n.quickAccessSortPriority,
        aToZ => l10n.sortAToZ,
        zToA => l10n.sortZToA,
        newest => l10n.sortNewest,
        oldest => l10n.sortOldest,
      };
}

// ============ DATA MODEL ============

class _QuickRecipeItem {
  final Recipe recipe;
  final _Source source;
  final DateTime? addedAt;

  _QuickRecipeItem({required this.recipe, required this.source, this.addedAt});
}

class _EmptyState extends StatelessWidget {
  final _FilterMode filter;

  const _EmptyState({required this.filter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    String message;
    IconData icon;

    final l10n = AppLocalizations.of(context)!;

    switch (filter) {
      case _FilterMode.all:
        message = l10n.quickAccessEmptyAll;
        icon = Icons.restaurant_menu;
        break;
      case _FilterMode.mealPlan:
        message = l10n.quickAccessEmptyMealPlan;
        icon = Icons.calendar_today;
        break;
      case _FilterMode.pinned:
        message = l10n.quickAccessEmptyPinned;
        icon = Icons.push_pin;
        break;
      case _FilterMode.recent:
        message = l10n.quickAccessEmptyRecent;
        icon = Icons.history;
        break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.outline),
            ),
          ],
        ),
      ),
    );
  }
}