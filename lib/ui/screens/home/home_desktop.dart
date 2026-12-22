import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/collab_provider.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/pantry_cooking_provider.dart' show dinnerDay;
import '../../../providers/quick_access_provider.dart';
import '../../../providers/recipe_taxonomy_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/today_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/native_file_image.dart';
import '../../../utils/recipe_taxonomy.dart';
import '../../../utils/taxonomy_translator.dart';
import '../../../utils/app_text.dart';
import '../../shell/shell_navigation.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/backup_reminder_banner.dart';
import '../../widgets/keycap.dart';
import '../../widgets/new_recipe_dialog.dart';
import '../../widgets/placeholder_image.dart';
import '../../widgets/recipe_cards.dart';
import '../../widgets/recipe_image.dart' show FileExistsCache;
import '../../widgets/taxonomy_picker_sheet.dart' show courseOptions;
import '../book_scan/book_scan_entry.dart';
import '../cookbooks/cookbook_update_sheet.dart';
import '../craving/craving_screen.dart';
import '../pantry_cooking/pantry_cooking_widgets.dart';
import '../../widgets/guides_tip_card.dart';
import 'home_edit_button.dart';
import 'home_week.dart';
import '../../../utils/text_scale.dart';
/// The desktop home: a dashboard that uses the width instead of stretching the
/// phone stack. The next meal beside the shopping list, the seven days ahead
/// in photos, then recipe rows (jump back in, favourites), quick browse chips and
/// the cookbook shelf. Tips and "what are you craving?" shrink to header
/// actions.
class DesktopHome extends ConsumerWidget {
  final Cookbook? cookbook;
  final String cookbookId;

  /// Shown instead of the dashboard when the cookbook has no recipes yet.
  final Widget emptyState;

  const DesktopHome({
    super.key,
    required this.cookbook,
    required this.cookbookId,
    required this.emptyState,
  });

  String _greeting(AppLocalizations l10n) {
    final h = DateTime.now().hour;
    if (h < 12) return l10n.homeGreetingMorning;
    if (h < 18) return l10n.homeGreetingAfternoon;
    return l10n.homeGreetingEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final recipesAsync = ref.watch(recipesInCookbookProvider(cookbookId));
    final recipes = recipesAsync.valueOrNull ?? const <Recipe>[];
    final showCraving = ref.watch(settingsProvider.select((s) => s.showSurpriseMe));
    final locale = Localizations.localeOf(context).toLanguageTag();
    // Follows sharing permissions: no scanning into a cookbook that is
    // shared with the user as view-only.
    ref.watch(collabRevisionProvider);
    final canScan = supportsBookScan && cookbook != null && canAddRecipesTo(cookbook!.id);
    // Settings > Home screen: a section turned off is not built at all, so
    // it leaves no gap behind. The library chips are a phone row; here the
    // sidebar has them.
    final hidden = ref.watch(settingsProvider.select((s) => s.hiddenHomeSections));
    bool shows(HomeSection section) => !hidden.contains(section);
    final showWeek = shows(HomeSection.nextSevenDays);
    final showShopping = shows(HomeSection.shoppingList);
    final allHidden = HomeSection.values.every((s) => s == HomeSection.libraryChips || hidden.contains(s));

    final subtitle = [
      cookbook?.name ?? l10n.appTitle,
      l10n.countRecipes(recipes.length),
      DateFormat.MMMMEEEEd(locale).format(ref.watch(todayProvider)),
    ].join(', ');

    return Scaffold(
      backgroundColor: c.surface,
      appBar: PageHeader(
        title: _greeting(l10n),
        subtitle: subtitle,
        actions: [
          if (showCraving && recipes.isNotEmpty)
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(fullscreenDialog: true, builder: (_) => const CravingScreen()),
              ),
              icon: Icon(Icons.auto_awesome_rounded, size: 17, color: c.accentText),
              label: Text(l10n.cravingCardTitle),
              style: TextButton.styleFrom(
                foregroundColor: c.textSecondary,
                textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          // A tablet held sideways gets this layout and still has a camera:
          // photograph this cookbook's printed pages into recipes.
          if (canScan)
            TextButton.icon(
              onPressed: () => startBookScan(context, cookbookId: cookbook!.id),
              icon: Icon(Icons.document_scanner_outlined, size: 17, color: c.accentText),
              label: Text(l10n.bookScanAction),
              style: TextButton.styleFrom(
                foregroundColor: c.textSecondary,
                textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          AddRecipeSplitButton(cookbookId: cookbookId),
        ],
      ),
      body: recipesAsync.isLoading && recipes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : recipes.isEmpty
              ? emptyState
              : LayoutBuilder(builder: (context, constraints) {
                  const side = Space.xxxl - 4;
                  final width = constraints.maxWidth - side * 2;
                  final stackGlance = width < 760;
                  // Built up front and kept while scrolling, as on the phone:
                  // a lazy list rebuilt the sections scrolled back into view
                  // at their loading height and the page jumped.
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(side, Space.xs, side, Space.huge),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (shows(HomeSection.cookbookUpdates))
                          CookbookUpdateBanner(
                            cookbook: cookbook,
                            padding: const EdgeInsets.only(bottom: Space.lg),
                          ),
                        if (shows(HomeSection.backupReminder)) const BackupReminderBanner(),
                        if (showWeek)
                          HomeWeek(
                            builder: (context, week) => _WeekAhead(
                              week: week,
                              stacked: stackGlance,
                              showShopping: showShopping,
                            ),
                          )
                        else if (showShopping)
                          const _ShoppingGlanceCard(),
                        // Deciding dinner: what the pantry covers, then a few
                        // suggestions with the reason for each.
                        if (shows(HomeSection.whatCanIMake)) ...[
                          const SizedBox(height: Space.lg),
                          const PantryCookingHomeCard(),
                        ],
                        if (shows(HomeSection.dinnerIdeas))
                          DinnerSuggestionsSection(
                            day: dinnerDay(),
                            fitWidth: width,
                            headerBuilder: (context, onShuffle) => _SectionTitle(
                              title: l10n.dinnerTitle,
                              onSeeAll: onShuffle,
                              actionLabel: l10n.dinnerShowOthers,
                            ),
                          ),
                        // New here? The how-to guides, until closed.
                        if (shows(HomeSection.guidesTip))
                          const GuidesTipCard(padding: EdgeInsets.only(top: Space.xxl)),
                        // Same Quick Access sources and settings as the phone.
                        if (shows(HomeSection.jumpBackIn))
                          _RecipeRowSection(
                            title: l10n.homeJumpBackIn,
                            recipes: [
                              for (final i in ref.watch(jumpBackInProvider).valueOrNull ??
                                  const <QuickAccessItem>[])
                                i.recipe,
                            ],
                            width: width,
                            onSeeAll: () => context.push('/recipes/quick-access'),
                          ),
                        if (shows(HomeSection.favorites))
                          _RecipeRowSection(
                            title: l10n.favoritesTitle,
                            recipes: ref.watch(favoriteRecipesProvider).valueOrNull ?? const [],
                            width: width,
                            onSeeAll: () => goToDestination(ref, ShellDestination.favorites),
                          ),
                        if (shows(HomeSection.browse)) _BrowseSection(recipes: recipes, cookbookId: cookbookId),
                        if (shows(HomeSection.cookbookShelf)) _CookbookShelf(width: width),
                        // "Edit Home screen", and with everything off a word
                        // that Home is clear on purpose.
                        HomeEditButton(
                          allHidden: allHidden,
                          padding: EdgeInsets.only(top: allHidden ? Space.huge : Space.xxl),
                        ),
                      ],
                    ),
                  );
                }),
    );
  }
}

// ── Header: primary "Add recipe" + a menu for the other ways in ──

/// "Add recipe" with a trailing menu for the other ways to get a recipe in
/// (import from link / photo / file, the import guides). Other entry points
/// (e.g. scanning a cookbook barcode) slot into [menuChildren].
class AddRecipeSplitButton extends StatelessWidget {
  final String cookbookId;
  const AddRecipeSplitButton({super.key, required this.cookbookId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final shape = WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: Radii.mdAll));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: withShortcut(l10n.shortcutNewRecipe, shortcutLabel(context, 'N')),
          waitDuration: const Duration(milliseconds: 600),
          child: FilledButton.icon(
            onPressed: () => showNewRecipeDialog(context, cookbookId),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n.recipeAdd),
            style: ButtonStyle(
              shape: const WidgetStatePropertyAll(RoundedRectangleBorder(
                borderRadius: BorderRadius.horizontal(left: Radius.circular(Radii.md)),
              )),
              padding: const WidgetStatePropertyAll(EdgeInsets.fromLTRB(14, 0, 12, 0)),
              minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
            ),
          ),
        ),
        const SizedBox(width: 1),
        MenuAnchor(
          alignmentOffset: const Offset(-160, 4),
          style: MenuStyle(
            shape: shape,
            backgroundColor: WidgetStatePropertyAll(c.surface),
            side: WidgetStatePropertyAll(BorderSide(color: c.hairline)),
            padding: const WidgetStatePropertyAll(EdgeInsets.all(Space.xs)),
          ),
          menuChildren: [
            MenuItemButton(
              leadingIcon: Icon(Icons.download_rounded, size: 18, color: c.textTertiary),
              onPressed: () => showImportDialog(context, cookbookId),
              child: Text(l10n.importRecipe),
            ),
            MenuItemButton(
              leadingIcon: Icon(Icons.qr_code_scanner_rounded, size: 18, color: c.textTertiary),
              onPressed: () => context.push('/cookbooks/add-book'),
              child: Text(l10n.isbnAddFromBarcode),
            ),
            MenuItemButton(
              leadingIcon: Icon(Icons.menu_book_outlined, size: 18, color: c.textTertiary),
              onPressed: () => context.go('/import-guides'),
              child: Text(l10n.importGuides),
            ),
          ],
          builder: (context, controller, _) => MergeSemantics(
            child: Tooltip(
              message: l10n.moreLabel,
              waitDuration: const Duration(milliseconds: 600),
              child: FilledButton(
                onPressed: () => controller.isOpen ? controller.close() : controller.open(),
                style: ButtonStyle(
                  shape: const WidgetStatePropertyAll(RoundedRectangleBorder(
                    borderRadius: BorderRadius.horizontal(right: Radius.circular(Radii.md)),
                  )),
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                  minimumSize: const WidgetStatePropertyAll(Size(34, 36)),
                ),
                child: const Icon(Icons.expand_more_rounded, size: 18),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Shared dashboard pieces ──

class _SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  /// Label of the [onSeeAll] button; "See all" when null.
  final String? actionLabel;
  const _SectionTitle({required this.title, this.onSeeAll, this.actionLabel});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: Space.xxxl, bottom: Space.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
            ),
          ),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                foregroundColor: c.accentText,
                visualDensity: VisualDensity.compact,
                textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              child: Text(actionLabel ?? l10n.seeAll),
            ),
        ],
      ),
    );
  }
}

// ── Next seven days ──

/// The next meal in a big photo beside what is left to buy, over the seven
/// days ahead.
class _WeekAhead extends StatelessWidget {
  final HomeWeekData week;
  final bool stacked;
  final bool showShopping;
  const _WeekAhead({required this.week, required this.stacked, required this.showShopping});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final next = week.next == null ? null : NextMealCard(week: week, photo: stacked ? 130 : 170);
    const shopping = _ShoppingGlanceCard();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (next != null && showShopping && !stacked)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: next),
                const SizedBox(width: Space.lg),
                const Expanded(flex: 2, child: shopping),
              ],
            ),
          )
        else ...[
          ?next,
          if (next != null && showShopping) const SizedBox(height: Space.lg),
          if (showShopping) shopping,
        ],
        _SectionTitle(
          title: l10n.homeNextSevenDays,
          onSeeAll: () => week.openPlanner(week.today),
          actionLabel: l10n.navPlanner,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 7; i++) ...[
              if (i > 0) const SizedBox(width: Space.md),
              Expanded(child: HomeDayTile(week: week, index: i, height: 88, showName: true)),
            ],
          ],
        ),
      ],
    );
  }
}

// ── Shopping at a glance ──

class _ShoppingGlanceCard extends ConsumerStatefulWidget {
  const _ShoppingGlanceCard();

  @override
  ConsumerState<_ShoppingGlanceCard> createState() => _ShoppingGlanceCardState();
}

class _ShoppingGlanceCardState extends ConsumerState<_ShoppingGlanceCard> {
  String? _listId;

  /// The list's items, one stream per list rather than a new one per build.
  Stream<List<ShoppingListItem>>? _items;
  String? _itemsListId;

  Stream<List<ShoppingListItem>> _itemsOf(String listId) {
    if (_items == null || _itemsListId != listId) {
      _itemsListId = listId;
      _items = ref.read(shoppingDaoProvider).watchItemsInList(listId);
    }
    return _items!;
  }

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
    if (mounted) setState(() => _listId = list?.id ?? 'list_default');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final lists = ref.watch(shoppingListsProvider).valueOrNull ?? const <ShoppingList>[];
    final listId = _listId;
    final list = lists.where((l) => l.id == listId).firstOrNull;
    final dao = ref.watch(shoppingDaoProvider);

    return Material(
      color: c.card,
      borderRadius: Radii.cardAll,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.md, Space.md),
        child: StreamBuilder<List<ShoppingListItem>>(
          stream: listId == null ? null : _itemsOf(listId),
          builder: (context, snapshot) {
            final unchecked = [
              for (final i in snapshot.data ?? const <ShoppingListItem>[])
                if (!i.isChecked) i,
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        unchecked.isEmpty ? (list == null ? l10n.navShopping : shownListName(l10n, list.id, list.name)) : l10n.homeToBuy(unchecked.length),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                      ),
                    ),
                    Flexible(
                      // Gives way only in large text.
                      flex: textGrowth(context) > 1.3 ? 1 : 0,
                      child: TextButton(
                        onPressed: () => goToDestination(ref, ShellDestination.shopping),
                        style: TextButton.styleFrom(
                          foregroundColor: c.accentText,
                          visualDensity: VisualDensity.compact,
                          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        child: Text(l10n.homeOpenList),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Space.xs),
                if (snapshot.hasData && unchecked.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.sm),
                    child: Text(l10n.homeAllCaughtUp, style: TextStyle(fontSize: 15, color: c.textTertiary)),
                  )
                else
                  for (final item in unchecked.take(5))
                    _GlanceItem(
                      item: item,
                      onCheck: () => dao.toggleItemChecked(item.id, true),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GlanceItem extends StatelessWidget {
  final ShoppingListItem item;
  final VoidCallback onCheck;
  const _GlanceItem({required this.item, required this.onCheck});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Material(
      color: Colors.transparent,
      borderRadius: Radii.smAll,
      child: InkWell(
        onTap: onCheck,
        borderRadius: Radii.smAll,
        hoverColor: c.hoverFill,
        child: SizedBox(
          height: 38,
          child: Row(
            children: [
              const SizedBox(width: Space.xxs),
              Icon(Icons.radio_button_unchecked_rounded, size: 20, color: c.textTertiary),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, color: c.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Recipe rows ──

class _RecipeRowSection extends ConsumerWidget {
  final String title;
  final List<Recipe> recipes;
  final double width;
  final VoidCallback? onSeeAll;

  const _RecipeRowSection({
    required this.title,
    required this.recipes,
    required this.width,
    this.onSeeAll,
  });

  static const double _maxTile = 230;
  static const double _gap = Space.lg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (recipes.isEmpty) return const SizedBox.shrink();
    final columns = ((width + _gap) / (_maxTile + _gap)).ceil().clamp(2, 10);
    final tileWidth = (width - _gap * (columns - 1)) / columns;
    final tileHeight = RecipeGridCard.heightFor(context, tileWidth);
    final shown = recipes.take(columns).toList();
    final dao = ref.read(recipeDaoProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(title: title, onSeeAll: recipes.length > columns ? onSeeAll : null),
        SizedBox(
          height: tileHeight + 4,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < shown.length; i++) ...[
                if (i > 0) const SizedBox(width: _gap),
                SizedBox(
                  width: tileWidth,
                  height: tileHeight,
                  child: RecipeGridCard(
                    recipe: shown[i],
                    onTap: () => context.push('/recipe/${shown[i].id}'),
                    onToggleFavorite: () => dao.toggleFavorite(shown[i].id, !shown[i].isFavorite),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ── Quick browse chips (courses) ──

class _BrowseSection extends ConsumerWidget {
  final List<Recipe> recipes;
  final String cookbookId;
  const _BrowseSection({required this.recipes, required this.cookbookId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final translator = TaxonomyTranslator(l10n);
    final own = ref.watch(customCoursesProvider(cookbookId)).valueOrNull ?? const <CustomCourse>[];
    final counts = RecipeTaxonomy(courses: own).count(recipes).courses;
    final courses = [
      for (final e in courseOptions(translator, own))
        if (counts.containsKey(e.$1)) e,
    ]..sort((a, b) => counts[b.$1]!.compareTo(counts[a.$1]!));
    if (courses.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(title: l10n.coursesTitle, onSeeAll: () => context.push('/courses')),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final (id, emoji, name) in courses)
              _BrowseChip(
                emoji: emoji,
                label: name,
                count: counts[id]!,
                onTap: () => context.push(Uri(path: '/recipes', queryParameters: {
                  'cookbook': cookbookId,
                  'course': id,
                  'title': name,
                }).toString()),
              ),
          ],
        ),
      ],
    );
  }
}

class _BrowseChip extends StatelessWidget {
  final String emoji;
  final String label;
  final int count;
  final VoidCallback onTap;
  const _BrowseChip({required this.emoji, required this.label, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Material(
      color: c.fill,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        hoverColor: c.hoverFill,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: Space.sm),
              Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: c.textPrimary)),
              const SizedBox(width: Space.sm),
              RowCount(count),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Cookbook shelf ──

class _CookbookShelf extends ConsumerWidget {
  final double width;
  const _CookbookShelf({required this.width});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final cookbooks = ref.watch(cookbooksProvider).valueOrNull ?? const <Cookbook>[];
    if (cookbooks.isEmpty) return const SizedBox.shrink();
    final selectedId = ref.watch(selectedCookbookIdProvider);
    const gap = Space.lg;
    const maxTile = 170.0;
    final columns = ((width + gap) / (maxTile + gap)).ceil().clamp(3, 12);
    final tileWidth = (width - gap * (columns - 1)) / columns;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
          title: l10n.navCookbooks,
          onSeeAll: () => goToDestination(ref, ShellDestination.cookbooks),
        ),
        Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final cb in cookbooks.take(columns))
              SizedBox(
                width: tileWidth,
                child: Clickable(
                  onTap: () {
                    ref.read(selectedCookbookIdProvider.notifier).state = cb.id;
                    ref.read(settingsProvider.notifier).setCurrentCookbook(cb.id);
                    goToDestination(ref, ShellDestination.allRecipes);
                  },
                  builder: (context, hovered) {
                    final path = cb.imagePath;
                    final hasImage = path != null && path.isNotEmpty && FileExistsCache.exists(path);
                    final active = cb.id == selectedId;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedContainer(
                          duration: Motion.fast,
                          transform: Matrix4.translationValues(0, hovered ? -2 : 0, 0),
                          decoration: BoxDecoration(
                            borderRadius: Radii.mdAll,
                            border: Border.all(
                              color: active ? c.accent : c.hairline,
                              width: active ? 2 : 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(Radii.md - 1),
                            child: AspectRatio(
                              aspectRatio: 3 / 4,
                              child: hasImage
                                  ? buildFileImage(path, fit: BoxFit.cover, cacheHeight: 360,
                                      errorWidget: const CookbookPlaceholderImage())
                                  : const CookbookPlaceholderImage(),
                            ),
                          ),
                        ),
                        const SizedBox(height: Space.sm),
                        Text(
                          cb.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.textPrimary),
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }
}
