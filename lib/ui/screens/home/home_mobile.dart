import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/course_category_data.dart';
import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/pantry_cooking_provider.dart' show dinnerDay;
import '../../../providers/quick_access_provider.dart';
import '../../../providers/recipe_taxonomy_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/native_file_image.dart';
import '../../../utils/recipe_taxonomy.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/taxonomy_translator.dart';
import '../../../utils/text_scale.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/backup_reminder_banner.dart';
import '../../widgets/new_cookbook_chooser.dart';
import '../../widgets/new_recipe_dialog.dart';
import '../../widgets/placeholder_image.dart';
import '../../widgets/recipe_cards.dart';
import '../../widgets/recipe_image.dart';
import '../../widgets/sheet_chrome.dart';
import '../cookbooks/cookbook_update_sheet.dart';
import '../craving/craving_screen.dart';
import '../pantry_cooking/pantry_cooking_widgets.dart';
import '../../widgets/guides_tip_card.dart';
import 'home_edit_button.dart';
import 'home_week.dart';
import '../../widgets/tap_area.dart';

/// The phone / tablet home in one scrolling column: a greeting with the
/// cookbook switcher and "Add", search and the library, then the next planned
/// meal one tap from cooking, the week, and shopping and pantry in short form,
/// followed by dinner ideas, recipe rows, quick browse and the cookbook shelf.
class MobileHome extends ConsumerStatefulWidget {
  final Cookbook? cookbook;
  final String cookbookId;

  /// Shown instead of the dashboard when the cookbook has no recipes yet.
  final Widget emptyState;

  const MobileHome({
    super.key,
    required this.cookbook,
    required this.cookbookId,
    required this.emptyState,
  });

  @override
  ConsumerState<MobileHome> createState() => _MobileHomeState();
}

class _MobileHomeState extends ConsumerState<MobileHome> {
  String _greeting(AppLocalizations l10n) {
    final h = DateTime.now().hour;
    if (h < 12) return l10n.homeGreetingMorning;
    if (h < 18) return l10n.homeGreetingAfternoon;
    return l10n.homeGreetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final cookbookId = widget.cookbookId;
    final recipesAsync = ref.watch(recipesInCookbookProvider(cookbookId));
    final recipes = recipesAsync.valueOrNull ?? const <Recipe>[];
    final wide = Responsive.useNavRail(context);
    final sideGutter = wide ? Space.xxl : Space.xl;
    // Settings > Home screen: a section turned off is not built at all, so
    // it leaves no gap behind.
    final hidden = ref.watch(settingsProvider.select((s) => s.hiddenHomeSections));
    bool shows(HomeSection section) => !hidden.contains(section);
    final showWeek = shows(HomeSection.nextSevenDays);
    final showShopping = shows(HomeSection.shoppingList);
    final showPantry = shows(HomeSection.whatCanIMake);
    final allHidden = HomeSection.values.every(hidden.contains);

    final body = LayoutBuilder(
      builder: (context, constraints) {
        // Tablets: a centred column that never sprawls.
        final maxW = wide ? 1040.0 : double.infinity;
        final side =
            ((constraints.maxWidth - maxW) / 2).clamp(0.0, double.infinity) +
            sideGutter;
        final contentWidth = constraints.maxWidth - side * 2;
        final pad = EdgeInsets.symmetric(horizontal: side);

        final children = <Widget>[
          _Header(
            greeting: _greeting(l10n),
            cookbook: widget.cookbook,
            recipeCount: recipes.length,
            onAdd: recipes.isEmpty
                ? null
                : () => showNewRecipeDialog(context, cookbookId),
            padding: pad,
          ),
          if (recipesAsync.isLoading && recipes.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 120),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (recipes.isEmpty)
            widget.emptyState
          else ...[
            if (shows(HomeSection.libraryChips))
              _LibraryChips(
                cookbookId: cookbookId,
                recipeCount: recipes.length,
                padding: pad,
              ),
            if (shows(HomeSection.cookbookUpdates))
              CookbookUpdateBanner(
                cookbook: widget.cookbook,
                padding: EdgeInsets.fromLTRB(side, Space.sm, side, 0),
              ),
            if (shows(HomeSection.backupReminder))
              Padding(
                padding: EdgeInsets.symmetric(horizontal: side - Space.lg),
                child: const BackupReminderBanner(),
              ),
            if (showWeek) _WeekSection(side: side, wide: wide),
            if (showShopping || showPantry)
              TouchGroup(
                margin: pad.copyWith(top: Space.lg),
                children: [
                  if (showShopping) const _ShoppingRow(),
                  if (showPantry) const PantryCookingHomeCard(row: true),
                ],
              ),
            // New here? The how-to guides, until closed.
            if (shows(HomeSection.guidesTip))
              GuidesTipCard(padding: pad.copyWith(top: Space.md)),
            // Deciding dinner: a few suggestions with the reason for each,
            // or describe what you feel like.
            if (shows(HomeSection.dinnerIdeas))
              DinnerSuggestionsSection(
                day: dinnerDay(),
                padding: EdgeInsets.symmetric(horizontal: side),
                tileWidth: wide ? 196 : 156,
                headerBuilder: (context, onShuffle) => _SectionTitle(
                  title: l10n.dinnerTitle,
                  side: side,
                  onSeeAll: onShuffle,
                  actionLabel: l10n.dinnerShowOthers,
                ),
              ),
            if (ref.watch(settingsProvider.select((s) => s.showSurpriseMe)))
              TouchGroup(
                margin: pad.copyWith(top: Space.lg),
                children: [
                  TouchRow(
                    icon: Icons.auto_awesome_rounded,
                    iconColor: c.accentText,
                    title: l10n.cravingCardTitle,
                    subtitle: l10n.cravingCardSubtitle,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        fullscreenDialog: true,
                        builder: (_) => const CravingScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            if (shows(HomeSection.jumpBackIn))
              _JumpBackInRow(cookbookId: cookbookId, side: side, wide: wide),
            if (shows(HomeSection.favorites))
              _RecipeCarousel(
                title: l10n.favoritesTitle,
                recipes:
                    ref.watch(favoriteRecipesProvider).valueOrNull ?? const [],
                side: side,
                wide: wide,
                onSeeAll: () => context.push('/recipes/favorites'),
              ),
            if (shows(HomeSection.browse))
              _BrowseSection(
                cookbookId: cookbookId,
                recipes: recipes,
                side: side,
              ),
            if (shows(HomeSection.cookbookShelf))
              _CookbookShelf(side: side, wide: wide, contentWidth: contentWidth),
            // "Edit Home screen", and with everything off a word that Home
            // is clear on purpose.
            HomeEditButton(
              allHidden: allHidden,
              padding: EdgeInsets.fromLTRB(
                side,
                allHidden ? Space.huge : Space.xxl,
                side,
                0,
              ),
            ),
            const SizedBox(height: Space.huge),
          ],
        ];

        // A short, fixed set of sections, all built up front and kept while
        // scrolling. A lazy list dropped the ones scrolled out of view and
        // rebuilt them on the way back at their loading height (zero, or a
        // placeholder), so they grew a frame later and pushed the scroll
        // position against the finger.
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        );
      },
    );

    return Scaffold(backgroundColor: c.surface, body: body);
  }
}

// ── Header: greeting, cookbook switcher, add, search ──

class _Header extends ConsumerWidget {
  final String greeting;
  final Cookbook? cookbook;
  final int recipeCount;

  /// Adds a recipe; null hides the button (the empty cookbook has its own).
  final VoidCallback? onAdd;
  final EdgeInsets padding;

  const _Header({
    required this.greeting,
    required this.cookbook,
    required this.recipeCount,
    required this.onAdd,
    required this.padding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final t = Theme.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final large = textGrowth(context) > 1.2;

    return Padding(
      padding: padding.copyWith(top: top + Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Large text: the button goes under the greeting.
          Flex(
            direction: large ? Axis.vertical : Axis.horizontal,
            mainAxisSize: large ? MainAxisSize.min : MainAxisSize.max,
            crossAxisAlignment: large ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Flexible(
                fit: large ? FlexFit.loose : FlexFit.tight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: Space.xxs),
                      // Beside the button a narrow phone has no room
                      // for "Good afternoon" at full size: shrink it to fit
                      // rather than cut it short.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          greeting,
                          maxLines: 1,
                          style: t.textTheme.headlineMedium?.copyWith(
                            fontSize: 30,
                            height: 1.1,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.6,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.xxs),
                    // Cookbook switcher: the current cookbook, tap to change.
                    Material(
                      color: Colors.transparent,
                      borderRadius: Radii.mdAll,
                      child: TapArea(
                        child: InkWell(
                          borderRadius: Radii.mdAll,
                          onTap: () => showCookbookPicker(context, ref),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              Space.xxs,
                              Space.xs,
                              Space.xs,
                              Space.xs,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        cookbook?.name ?? l10n.appTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: c.textSecondary,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.expand_more_rounded,
                                      size: 18,
                                      color: c.accentText,
                                    ),
                                    if (recipeCount > 0 && !large)
                                      Text(
                                        ', ${l10n.countRecipes(recipeCount)}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: c.textTertiary,
                                        ),
                                      ),
                                  ],
                                ),
                                // Large text: the count gets a line of its own.
                                if (recipeCount > 0 && large)
                                  Text(
                                    l10n.countRecipes(recipeCount),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: c.textTertiary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (onAdd != null) ...[
                const SizedBox(width: Space.md, height: Space.sm),
                HeaderPill(
                  icon: Icons.add_rounded,
                  label: l10n.actionAdd,
                  tooltip: l10n.recipeAdd,
                  onPressed: onAdd,
                ),
              ],
            ],
          ),
          const SizedBox(height: Space.lg),
          const SearchFieldButton(),
        ],
      ),
    );
  }
}

/// A search field look-alike that opens the search page — the page owns the
/// real field (with its history and filters).
class SearchFieldButton extends StatelessWidget {
  final String? hint;
  const SearchFieldButton({super.key, this.hint});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    return Semantics(
      button: true,
      label: hint ?? l10n.searchRecipes,
      excludeSemantics: true,
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: c.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/search'),
          child: SizedBox(
            height: 50,
            child: Row(
              children: [
                const SizedBox(width: Space.md + 2),
                Icon(Icons.search_rounded, size: 21, color: c.textTertiary),
                const SizedBox(width: Space.md - 2),
                Expanded(
                  child: Text(
                    hint ?? l10n.searchRecipes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, color: c.textTertiary),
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

// ── Library shortcuts ──

class _LibraryChips extends ConsumerWidget {
  final String cookbookId;
  final int recipeCount;
  final EdgeInsets padding;

  const _LibraryChips({
    required this.cookbookId,
    required this.recipeCount,
    required this.padding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final favorites =
        ref.watch(favoriteRecipesProvider).valueOrNull?.length ?? 0;
    final cookbooks = ref.watch(cookbooksProvider).valueOrNull?.length ?? 0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding.copyWith(top: Space.md),
      child: Row(
        children: [
          _PillChip(
            icon: Icons.restaurant_menu_rounded,
            label: l10n.sidebarAllRecipes,
            count: recipeCount,
            onTap: () => context.push('/recipes'),
          ),
          const SizedBox(width: Space.sm),
          _PillChip(
            icon: Icons.favorite_border_rounded,
            label: l10n.favoritesTitle,
            count: favorites,
            onTap: () => context.push('/recipes/favorites'),
          ),
          const SizedBox(width: Space.sm),
          _PillChip(
            icon: Icons.menu_book_outlined,
            label: l10n.navCookbooks,
            count: cookbooks,
            onTap: () => context.push('/cookbooks'),
          ),
        ],
      ),
    );
  }
}

/// Soft pill: leading icon or emoji, label, quiet count.
class _PillChip extends StatelessWidget {
  final IconData? icon;
  final String? emoji;
  final String label;
  final int count;
  final VoidCallback onTap;

  const _PillChip({
    this.icon,
    this.emoji,
    required this.label,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Material(
      color: c.fill,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        highlightColor: c.pressedFill,
        splashColor: c.pressedFill,
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (emoji != null)
                  Text(emoji!, style: const TextStyle(fontSize: 16))
                else if (icon != null)
                  Icon(icon, size: 18, color: c.textSecondary),
                const SizedBox(width: Space.sm),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
                if (count > 0) ...[
                  const SizedBox(width: Space.sm),
                  RowCount(count),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PanelAction extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _PanelAction({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: c.accentText,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        minimumSize: const Size(48, 44),
      ),
      child: Text(label),
    );
  }
}

// ── The next meal, then the week ──

/// The next planned recipe of today or tomorrow, big and one tap from the
/// recipe, over the seven days ahead with a photo for each day.
class _WeekSection extends StatelessWidget {
  final double side;
  final bool wide;
  const _WeekSection({required this.side, required this.wide});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return HomeWeek(
      builder: (context, week) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (week.next != null)
            Padding(
              padding: EdgeInsets.fromLTRB(side, Space.lg, side, 0),
              child: NextMealCard(week: week),
            ),
          _SectionTitle(
            title: l10n.homeNextSevenDays,
            side: side,
            onSeeAll: () => week.openPlanner(week.today),
            actionLabel: l10n.navPlanner,
          ),
          if (wide)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: side),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < 7; i++) ...[
                    if (i > 0) const SizedBox(width: Space.md),
                    Expanded(child: HomeDayTile(week: week, index: i)),
                  ],
                ],
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: side),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < 7; i++) ...[
                    if (i > 0) const SizedBox(width: Space.sm + 2),
                    SizedBox(width: 76, child: HomeDayTile(week: week, index: i)),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ── Shopping snapshot ──

/// "6 items to buy" with the first few named. Opens the list.
class _ShoppingRow extends ConsumerStatefulWidget {
  const _ShoppingRow();

  @override
  ConsumerState<_ShoppingRow> createState() => _ShoppingRowState();
}

class _ShoppingRowState extends ConsumerState<_ShoppingRow> {
  /// The list's items, one stream for the life of the row rather than a new
  /// one per build.
  Stream<List<ShoppingListItem>>? _items;

  @override
  void initState() {
    super.initState();
    _resolveList();
  }

  Future<void> _resolveList() async {
    final dao = ref.read(shoppingDaoProvider);
    String? id;
    try {
      final prefs = await SharedPreferences.getInstance();
      id = prefs.getString('shoppingLastListId');
    } catch (_) {}
    ShoppingList? list;
    if (id != null) list = await dao.getListById(id);
    list ??= await dao.getDefaultList();
    list ??= await dao.getListById('list_default');
    if (mounted) {
      setState(() => _items = dao.watchItemsInList(list?.id ?? 'list_default'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<List<ShoppingListItem>>(
      stream: _items,
      builder: (context, snapshot) {
        final left = [
          for (final i in snapshot.data ?? const <ShoppingListItem>[])
            if (!i.isChecked) i.name,
        ];
        return TouchRow(
          icon: Icons.shopping_basket_outlined,
          title: left.isEmpty ? l10n.homeSectionShoppingList : l10n.homeToBuy(left.length),
          subtitle: left.isEmpty ? l10n.homeAllCaughtUp : left.take(3).join(', '),
          onTap: () => context.go('/shopping'),
        );
      },
    );
  }
}

// ── Recipe rows ──

class _SectionTitle extends StatelessWidget {
  final String title;
  final double side;
  final VoidCallback? onSeeAll;

  /// Label of the [onSeeAll] button; "See all" when null.
  final String? actionLabel;
  const _SectionTitle({
    required this.title,
    required this.side,
    this.onSeeAll,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final large = textGrowth(context) > 1.2;
    final heading = Text(
      title,
      maxLines: large ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: c.textPrimary,
      ),
    );
    final action = onSeeAll == null
        ? null
        : _PanelAction(label: actionLabel ?? l10n.seeAll, onPressed: onSeeAll!);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        side,
        Space.xxl,
        side - Space.sm,
        Space.xs,
      ),
      // Large text: "See all" goes under a title it has no room beside.
      child: large
          ? Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [heading, ?action],
            )
          : Row(children: [Expanded(child: heading), ?action]),
    );
  }
}

class _JumpBackInRow extends ConsumerWidget {
  final String cookbookId;
  final double side;
  final bool wide;
  const _JumpBackInRow({
    required this.cookbookId,
    required this.side,
    required this.wide,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final items =
        ref.watch(jumpBackInProvider).valueOrNull ??
        const <QuickAccessItem>[];
    if (items.isEmpty) return const SizedBox.shrink();
    return _RecipeCarousel(
      title: l10n.homeJumpBackIn,
      recipes: [for (final i in items) i.recipe],
      pinnedIds: {
        for (final i in items)
          if (i.source == QuickAccessSource.pinned) i.recipe.id,
      },
      side: side,
      wide: wide,
      onSeeAll: () => context.push('/recipes/quick-access'),
    );
  }
}

class _RecipeCarousel extends ConsumerWidget {
  final String title;
  final List<Recipe> recipes;
  final Set<String> pinnedIds;
  final double side;
  final bool wide;
  final VoidCallback? onSeeAll;

  const _RecipeCarousel({
    required this.title,
    required this.recipes,
    required this.side,
    required this.wide,
    this.pinnedIds = const {},
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (recipes.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final dao = ref.read(recipeDaoProvider);
    final tileWidth = wide ? 196.0 : 156.0;
    final tileHeight = RecipeGridCard.heightFor(context, tileWidth);
    final shown = recipes.take(12).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(title: title, side: side, onSeeAll: onSeeAll),
        SizedBox(
          height: tileHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: side),
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(width: Space.md),
            itemBuilder: (context, i) {
              final r = shown[i];
              return SizedBox(
                width: tileWidth,
                child: RecipeGridCard(
                  recipe: r,
                  badge: pinnedIds.contains(r.id)
                      ? RecipeCardBadge(
                          icon: Icons.push_pin_rounded,
                          color: c.accent,
                          tooltip: l10n.recipeListPinned,
                        )
                      : null,
                  onTap: () => context.push('/recipe/${r.id}'),
                  onToggleFavorite: () =>
                      dao.toggleFavorite(r.id, !r.isFavorite),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Browse: courses and categories (built-in and custom) ──

typedef _BrowseEntry = ({String id, String name, String emoji, int count});

class _BrowseSection extends ConsumerWidget {
  final String cookbookId;
  final List<Recipe> recipes;
  final double side;

  const _BrowseSection({
    required this.cookbookId,
    required this.recipes,
    required this.side,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final translator = TaxonomyTranslator(l10n);
    final customCourses = ref.watch(customCoursesProvider(cookbookId)).valueOrNull ?? const <CustomCourse>[];
    final customCategories =
        ref.watch(customCategoriesProvider(cookbookId)).valueOrNull ?? const <CustomCategory>[];
    final counts = RecipeTaxonomy(courses: customCourses, categories: customCategories).count(recipes);

    List<_BrowseEntry> entries(
      Map<String, int> counts,
      Iterable<({String id, String name, String emoji})> all,
    ) => [
      for (final e in all)
        if ((counts[e.id] ?? 0) > 0)
          (id: e.id, name: e.name, emoji: e.emoji, count: counts[e.id]!),
    ]..sort((a, b) => b.count.compareTo(a.count));

    final courses = entries(counts.courses, [
      for (final e in CourseData.courses)
        (id: e.id, name: translator.translateCourse(e.name), emoji: e.emoji),
      for (final e in customCourses) (id: e.id, name: e.name, emoji: e.emoji),
    ]);
    final categories = entries(counts.categories, [
      for (final e in CategoryData.categories)
        (id: e.id, name: translator.translateCategory(e.name), emoji: e.emoji),
      for (final e in customCategories)
        (id: e.id, name: e.name, emoji: e.emoji),
    ]);
    if (courses.isEmpty && categories.isEmpty) return const SizedBox.shrink();

    String link(String key, _BrowseEntry e) => Uri(
      path: '/recipes',
      queryParameters: {'cookbook': cookbookId, key: e.id, 'title': e.name},
    ).toString();

    Widget row(String key, List<_BrowseEntry> list) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: side),
      child: Row(
        children: [
          for (var i = 0; i < list.length; i++) ...[
            if (i > 0) const SizedBox(width: Space.sm),
            _PillChip(
              emoji: list[i].emoji,
              label: list[i].name,
              count: list[i].count,
              onTap: () => context.push(link(key, list[i])),
            ),
          ],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (courses.isNotEmpty) ...[
          _SectionTitle(
            title: l10n.coursesTitle,
            side: side,
            onSeeAll: () => context.push('/courses'),
          ),
          row('course', courses),
        ],
        if (categories.isNotEmpty) ...[
          _SectionTitle(
            title: l10n.categoriesTitle,
            side: side,
            onSeeAll: () => context.push('/categories'),
          ),
          row('category', categories),
        ],
      ],
    );
  }
}

// ── Cookbook shelf ──

class _CookbookShelf extends ConsumerWidget {
  final double side;
  final bool wide;
  final double contentWidth;
  const _CookbookShelf({
    required this.side,
    required this.wide,
    required this.contentWidth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final cookbooks =
        ref.watch(cookbooksProvider).valueOrNull ?? const <Cookbook>[];
    if (cookbooks.isEmpty) return const SizedBox.shrink();
    final selectedId = ref.watch(selectedCookbookIdProvider);
    final tileWidth = wide ? 132.0 : 112.0;
    final coverHeight = tileWidth * 4 / 3;

    Widget cover(Cookbook cb) {
      final path = cb.imagePath;
      final hasImage =
          path != null && path.isNotEmpty && FileExistsCache.exists(path);
      final active = cb.id == selectedId;
      return SizedBox(
        width: tileWidth,
        child: Clickable(
          semanticLabel: cb.name,
          onTap: () {
            ref.read(selectedCookbookIdProvider.notifier).state = cb.id;
            ref.read(settingsProvider.notifier).setCurrentCookbook(cb.id);
            context.push('/recipes');
          },
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: coverHeight,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(14)),
                  border: active ? Border.all(color: c.accent, width: 3) : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(active ? 11 : 14),
                  child: SizedBox.expand(
                    child: hasImage
                        ? buildFileImage(
                            path,
                            fit: BoxFit.cover,
                            cacheHeight: 360,
                            errorWidget: const CookbookPlaceholderImage(),
                          )
                        : const CookbookPlaceholderImage(),
                  ),
                ),
              ),
              const SizedBox(height: Space.sm),
              Text(
                cb.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final newTile = SizedBox(
      width: tileWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: coverHeight,
            child: Material(
              color: c.fill,
              borderRadius: const BorderRadius.all(Radius.circular(14)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => showNewCookbookChooser(context),
                child: Center(
                  child: Icon(
                    Icons.add_rounded,
                    semanticLabel: l10n.newCookbook,
                    size: 28,
                    color: c.textTertiary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: Space.sm),
          Text(
            l10n.cookbookAdd,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: c.textTertiary,
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
          title: l10n.navCookbooks,
          side: side,
          onSeeAll: () => context.push('/cookbooks'),
        ),
        SizedBox(
          height: coverHeight + Space.sm + MediaQuery.textScalerOf(context).scale(22),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: side),
            itemCount: cookbooks.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: Space.md),
            itemBuilder: (context, i) =>
                i < cookbooks.length ? cover(cookbooks[i]) : newTile,
          ),
        ),
      ],
    );
  }
}

// ── Cookbook picker ──

/// Switch cookbook (tap), edit one (pencil), or start a new one — blank or
/// from a printed book's barcode.
void showCookbookPicker(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context)!;
  final cookbooks =
      ref.read(cookbooksProvider).valueOrNull ?? const <Cookbook>[];
  final selectedId = ref.read(selectedCookbookIdProvider);

  Responsive.showAdaptiveSheet(
    context,
    builder: (ctx) {
      final c = ctx.appColors;
      final t = Theme.of(ctx);
      Widget thumb(Cookbook cb) {
        final path = cb.imagePath;
        final hasImage =
            path != null && path.isNotEmpty && FileExistsCache.exists(path);
        return ClipRRect(
          borderRadius: Radii.smAll,
          child: SizedBox(
            width: 36,
            height: 48,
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

      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(top: Space.md),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.xl,
                  Space.md,
                  Space.sm,
                  Space.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.sidebarSwitchCookbook,
                        style: t.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.push('/cookbooks');
                      },
                      child: Text(l10n.manage),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: Space.sm),
                  children: [
                    for (final cb in cookbooks)
                      InkWell(
                        onTap: () {
                          ref.read(selectedCookbookIdProvider.notifier).state =
                              cb.id;
                          ref
                              .read(settingsProvider.notifier)
                              .setCurrentCookbook(cb.id);
                          Navigator.pop(ctx);
                        },
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Space.xl,
                            Space.sm,
                            Space.sm,
                            Space.sm,
                          ),
                          child: Row(
                            children: [
                              thumb(cb),
                              const SizedBox(width: Space.lg),
                              Expanded(
                                child: Text(
                                  cb.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: cb.id == selectedId
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              if (cb.id == selectedId)
                                Icon(
                                  Icons.check_rounded,
                                  color: c.accentText,
                                  size: 22,
                                ),
                              IconButton(
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: c.textTertiary,
                                ),
                                tooltip: l10n.actionEdit,
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  context.push('/cookbook/${cb.id}/edit');
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: c.hairline),
              _SheetAction(
                icon: Icons.add_rounded,
                label: l10n.cookbookAdd,
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/cookbook/new/edit');
                },
              ),
              _SheetAction(
                icon: Icons.qr_code_scanner_rounded,
                label: l10n.isbnAddFromBarcode,
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/cookbooks/add-book');
                },
              ),
              const SizedBox(height: Space.sm),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            const SizedBox(width: Space.xl + 6),
            Icon(icon, size: 22, color: c.accentText),
            const SizedBox(width: Space.lg + 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: c.accentText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
