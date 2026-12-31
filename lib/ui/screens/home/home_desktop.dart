// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/ingredient_images.dart';
import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/recipe_pair.dart';
import '../../../providers/collab_provider.dart';
import '../../../providers/cookbook_provider.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/pantry_cooking_provider.dart' show dinnerDay;
import '../../../providers/quick_access_provider.dart';
import '../../../providers/recipe_pairs_provider.dart';
import '../../../providers/recipe_taxonomy_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/today_provider.dart';
import '../../../services/collab_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/meal_color_palette.dart';
import '../../../theme/tokens.dart';
import '../../../utils/duration_format.dart' show formatTotalDuration;
import '../../../utils/meal_times.dart';
import '../../../utils/native_file_image.dart';
import '../../../utils/planned_servings.dart'
    show normalizePlannedServings, plannedRecipeLocation;
import '../../../utils/recipe_taxonomy.dart';
import '../../../utils/recipe_title.dart';
import '../../../utils/taxonomy_translator.dart';
import '../../../utils/text_scale.dart';
import '../../../utils/week_start.dart';
import '../../shell/shell_navigation.dart';
import '../../widgets/app_context_menu.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/backup_reminder_banner.dart';
import '../../widgets/guides_tip_card.dart';
import '../../widgets/keycap.dart';
import '../../widgets/new_recipe_dialog.dart';
import '../../widgets/placeholder_image.dart';
import '../../widgets/recipe_cards.dart';
import '../../widgets/recipe_image.dart' show FileExistsCache, RecipeImage;
import '../../widgets/sheet_chrome.dart';
import '../../widgets/taxonomy_picker_sheet.dart' show courseOptions;
import '../../widgets/version_switch.dart';
import '../book_scan/book_scan_entry.dart';
import '../cookbooks/cookbook_update_sheet.dart';
import '../craving/craving_screen.dart';
import '../pantry_cooking/pantry_cooking_widgets.dart';
import '../planner/planner_screen.dart'
    show mealPlansForRangeProvider, mealTypeLabel, selectedPlannerDateProvider;
import '../planner/planner_tools.dart' show pickPlannerDay;
import 'home_edit_button.dart';

const Duration _kHomeUndoDuration = Duration(seconds: 6);

/// Drag payload carried on Kitchen Table Home when dragging an idea card onto
/// a day in "Your week" or dragging a planned meal chip to another day.
class _HomeDragPayload {
  final Recipe? recipe;
  final MealPlanWithRecipe? existing;

  const _HomeDragPayload.recipe(Recipe this.recipe) : existing = null;
  const _HomeDragPayload.meal(MealPlanWithRecipe this.existing) : recipe = null;
}

int _homeMealMinutes(MealPlan plan) {
  final time = plan.time;
  if (time != null) return time.hour * 60 + time.minute;
  return usualMealMinutes(plan.mealType);
}

String _cookRouteFor(MealPlanWithRecipe plan) {
  final recipe = plan.recipe!;
  return Uri.parse(plannedRecipeLocation(recipe.id, plan.mealPlan))
      .replace(
        queryParameters: {
          if (plan.mealPlan.servings != null)
            'servings': '${plan.mealPlan.servings}',
          'cook': '1',
        },
      )
      .toString();
}

/// Kitchen Table desktop Home (Step 7):
/// - Time-of-day Fraunces greeting + calm summary subtitle
/// - Four primary sections: Today, Your week (draggable + quick add),
///   Shopping list (inline add + check-off), and Ideas for the open days
///   (draggable onto Your week)
/// - 2-column grid at 1024-1799px; 3-column grid at >=1800px
/// - Preserves Settings > Home screen toggles and empty cookbook state.
class DesktopHome extends ConsumerStatefulWidget {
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

  @override
  ConsumerState<DesktopHome> createState() => _DesktopHomeState();
}

class _DesktopHomeState extends ConsumerState<DesktopHome> {
  String _greeting(AppLocalizations l10n, DateTime now) {
    final h = now.hour;
    if (h < 12) return l10n.homeGreetingMorning;
    if (h < 18) return l10n.homeGreetingAfternoon;
    return l10n.homeGreetingEvening;
  }

  Future<void> _scheduleIdeaOnDay(Recipe recipe, DateTime day) async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(mealPlanDaoProvider);
    final d = DateTime(day.year, day.month, day.day);
    final id = 'mp_${DateTime.now().microsecondsSinceEpoch}';
    final mins = usualMealMinutes('Dinner');
    final time = DateTime(d.year, d.month, d.day, mins ~/ 60, mins % 60);
    final household = ref.read(settingsProvider).householdServings;
    final plannedServings = household > 0
        ? normalizePlannedServings(household, recipe.servings)
        : null;

    await dao.insertMealPlan(
      MealPlansCompanion.insert(
        id: id,
        date: d,
        mealType: const drift.Value('Dinner'),
        recipeId: drift.Value(recipe.id),
        time: drift.Value(time),
        servings: drift.Value(plannedServings),
      ),
    );
    if (!mounted) return;
    AppSnackbar.successWithAction(
      context,
      l10n.plannerMealAdded(
        normalizeTitle(recipe.title).title,
        mealTypeLabel(l10n, 'Dinner'),
      ),
      actionLabel: l10n.actionUndo,
      duration: _kHomeUndoDuration,
      onAction: () => dao.deleteMealPlan(id),
    );
  }

  Future<void> _moveMealToDay(MealPlanWithRecipe plan, DateTime targetDay) async {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final dao = ref.read(mealPlanDaoProvider);
    final orig = plan.mealPlan;
    final origDay = DateTime(orig.date.year, orig.date.month, orig.date.day);
    final destDay = DateTime(targetDay.year, targetDay.month, targetDay.day);
    if (origDay == destDay) return;

    final destTime = orig.time == null
        ? null
        : DateTime(
            destDay.year,
            destDay.month,
            destDay.day,
            orig.time!.hour,
            orig.time!.minute,
          );
    await dao.updateMealPlanSchedule(orig.id, destDay, destTime);
    if (!mounted) return;
    AppSnackbar.successWithAction(
      context,
      l10n.plannerMealsMoved(DateFormat.MMMd(locale).format(destDay)),
      actionLabel: l10n.actionUndo,
      duration: _kHomeUndoDuration,
      onAction: () => dao.updateMealPlanSchedule(orig.id, origDay, orig.time),
    );
  }

  Future<void> _handleDayDrop(_HomeDragPayload payload, DateTime day) async {
    if (payload.recipe != null) {
      await _scheduleIdeaOnDay(payload.recipe!, day);
    } else if (payload.existing != null) {
      await _moveMealToDay(payload.existing!, day);
    }
  }

  Future<void> _removeMeal(MealPlanWithRecipe plan) async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(mealPlanDaoProvider);
    final removed = plan.mealPlan;
    await dao.deleteMealPlan(removed.id);
    if (!mounted) return;
    AppSnackbar.successWithAction(
      context,
      l10n.plannerMealRemoved,
      actionLabel: l10n.actionUndo,
      duration: _kHomeUndoDuration,
      onAction: () => dao.restoreMealPlans([removed]),
    );
  }

  Future<void> _moveMealViaDatePicker(MealPlanWithRecipe plan) async {
    final picked = await pickPlannerDay(
      context,
      plan.mealPlan.date,
      helpText: AppLocalizations.of(context)!.plannerMoveToDate,
    );
    if (picked == null || !mounted) return;
    await _moveMealToDay(plan, picked);
  }

  Future<void> _addIdeaViaDatePicker(Recipe recipe, DateTime today) async {
    final picked = await pickPlannerDay(
      context,
      today,
      helpText: AppLocalizations.of(context)!.plannerAddToDayMeal,
    );
    if (picked == null || !mounted) return;
    await _scheduleIdeaOnDay(recipe, picked);
  }

  Future<void> _quickAddMealForDay(DateTime day, List<Recipe> recipes) async {
    final picked = await showDialog<Recipe>(
      context: context,
      builder: (ctx) => _QuickPlanRecipeDialog(day: day, recipes: recipes),
    );
    if (picked == null || !mounted) return;
    await _scheduleIdeaOnDay(picked, day);
  }

  void _openPlannerAt(DateTime day) {
    ref.read(selectedPlannerDateProvider.notifier).state =
        DateTime(day.year, day.month, day.day);
    context.go('/planner');
  }

  List<Recipe> _buildIdeasList(
    List<Recipe> cookbookRecipes,
    List<Recipe> favorites,
    List<QuickAccessItem> jumpBackIn,
  ) {
    final seen = <String>{};
    final ordered = <Recipe>[];
    void addAll(Iterable<Recipe> source) {
      for (final r in source) {
        if (seen.add(r.id)) ordered.add(r);
      }
    }

    addAll(favorites);
    addAll(jumpBackIn.map((q) => q.recipe));
    addAll(cookbookRecipes);
    return ordered.take(12).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final locale = Localizations.localeOf(context).toLanguageTag();

    final recipesAsync = ref.watch(recipesInCookbookProvider(widget.cookbookId));
    final recipes = recipesAsync.valueOrNull ?? const <Recipe>[];
    final showCraving =
        ref.watch(settingsProvider.select((s) => s.showSurpriseMe));
    final weekStartDay =
        ref.watch(settingsProvider.select((s) => s.weekStartDay));
    final hidden =
        ref.watch(settingsProvider.select((s) => s.hiddenHomeSections));

    ref.watch(collabRevisionProvider);
    final canScan = supportsBookScan &&
        widget.cookbook != null &&
        canAddRecipesTo(widget.cookbook!.id);

    bool shows(HomeSection section) => !hidden.contains(section);
    final showWeek = shows(HomeSection.nextSevenDays);
    final showShopping = shows(HomeSection.shoppingList);
    final showIdeas = shows(HomeSection.dinnerIdeas) ||
        shows(HomeSection.jumpBackIn) ||
        shows(HomeSection.favorites);
    final allHidden = HomeSection.values
        .every((s) => s == HomeSection.libraryChips || hidden.contains(s));

    final today = ref.watch(todayProvider);
    final now = ref.read(clockProvider)();
    final weekStart = startOfWeek(today, weekStartDay);
    final weekDates = List.generate(7, (i) => addDays(weekStart, i));

    final weekMealsAsync = ref.watch(
      mealPlansForRangeProvider(
        (start: weekStart, end: addDays(weekStart, 7)),
      ),
    );
    final weekMeals = weekMealsAsync.valueOrNull ?? const <MealPlanWithRecipe>[];

    // Group week meals by calendar day and sort chronologically within each day.
    final mealsByDay = <DateTime, List<MealPlanWithRecipe>>{};
    for (final m in weekMeals) {
      final d = DateTime(
        m.mealPlan.date.year,
        m.mealPlan.date.month,
        m.mealPlan.date.day,
      );
      mealsByDay.putIfAbsent(d, () => []).add(m);
    }
    for (final list in mealsByDay.values) {
      list.sort(
        (a, b) => _homeMealMinutes(a.mealPlan).compareTo(_homeMealMinutes(b.mealPlan)),
      );
    }

    final todayMeals = mealsByDay[today] ?? const <MealPlanWithRecipe>[];
    final nowMinutes = now.hour * 60 + now.minute - 90;
    final featuredToday = todayMeals
            .where((m) => m.recipe != null && _homeMealMinutes(m.mealPlan) >= nowMinutes)
            .firstOrNull ??
        todayMeals.where((m) => m.recipe != null).lastOrNull ??
        todayMeals.firstOrNull;
    final otherTodayMeals = [
      for (final m in todayMeals)
        if (m.mealPlan.id != featuredToday?.mealPlan.id) m,
    ].take(2).toList();

    final pairs = ref.watch(recipePairsProvider).valueOrNull ?? const {};
    final favorites = ref.watch(favoriteRecipesProvider).valueOrNull ?? const <Recipe>[];
    final jumpBackIn =
        ref.watch(jumpBackInProvider).valueOrNull ?? const <QuickAccessItem>[];
    final ideas = _buildIdeasList(recipes, favorites, jumpBackIn);

    final uncheckedCounts =
        ref.watch(_homeUncheckedCountsProvider).valueOrNull ?? const <String, int>{};
    final totalUnchecked =
        uncheckedCounts.values.fold<int>(0, (sum, n) => sum + n);

    final summaryParts = <String>[];
    if (featuredToday?.recipe != null) {
      summaryParts.add(
        l10n.homeMealTonightSummary(
          mealTypeLabel(l10n, featuredToday!.mealPlan.mealType),
          normalizeTitle(featuredToday.recipe!.title).title,
        ),
      );
    } else {
      summaryParts.add(widget.cookbook?.name ?? l10n.appTitle);
      summaryParts.add(DateFormat.MMMMEEEEd(locale).format(today));
    }
    if (totalUnchecked > 0) {
      summaryParts.add(l10n.homeToBuy(totalUnchecked));
    }
    final subtitle = summaryParts.join(' ');

    final windowWidth = MediaQuery.sizeOf(context).width;
    final isWide = windowWidth >= 1800;
    final sidePad = isWide ? 32.0 : 24.0;
    final shoppingWidth = windowWidth >= 1800
        ? 400.0
        : (windowWidth < 1180 ? 264.0 : 312.0);

    return Scaffold(
      backgroundColor: c.desktopPage,
      body: recipesAsync.isLoading && recipes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : recipes.isEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: isWide ? 24 : 18),
                      child: _HomeKitchenHeader(
                        greeting: _greeting(l10n, now),
                        subtitle: subtitle,
                        isWide: isWide,
                        sidePad: sidePad,
                        cookbookId: widget.cookbookId,
                        showCraving: false,
                        canScan: canScan,
                      ),
                    ),
                    Expanded(child: widget.emptyState),
                  ],
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final innerWidth =
                        (constraints.maxWidth - sidePad * 2).clamp(320.0, 4000.0);

                    final todaySection = showWeek
                        ? _HomeTodaySection(
                            key: const ValueKey('home-section-today'),
                            featured: featuredToday,
                            others: otherTodayMeals,
                            isWide: isWide,
                            pairs: pairs,
                            onPlanToday: () => _quickAddMealForDay(today, recipes),
                            onOpenPlanner: () => _openPlannerAt(today),
                          )
                        : null;

                    final weekSection = showWeek
                        ? _HomeWeekStripSection(
                            key: const ValueKey('home-section-week'),
                            today: today,
                            weekDates: weekDates,
                            mealsByDay: mealsByDay,
                            isWide: isWide,
                            onOpenPlanner: () => _openPlannerAt(today),
                            onDropOnDay: _handleDayDrop,
                            onAddDay: (d) => _quickAddMealForDay(d, recipes),
                            onMoveMeal: _moveMealViaDatePicker,
                            onRemoveMeal: _removeMeal,
                          )
                        : null;

                    final shoppingSection = showShopping
                        ? const _HomeShoppingCard(
                            key: ValueKey('home-section-shopping'),
                          )
                        : null;

                    final ideasSection = (!allHidden && showIdeas && ideas.isNotEmpty)
                        ? _HomeIdeasSection(
                            key: const ValueKey('home-section-ideas'),
                            recipes: ideas,
                            pairs: pairs,
                            isWide: isWide,
                            onAddToDay: (r) => _addIdeaViaDatePicker(r, today),
                          )
                        : null;

                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        sidePad,
                        isWide ? 24 : 18,
                        sidePad,
                        Space.huge,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _HomeKitchenHeader(
                            greeting: _greeting(l10n, now),
                            subtitle: subtitle,
                            isWide: isWide,
                            sidePad: 0,
                            cookbookId: widget.cookbookId,
                            showCraving: showCraving && recipes.isNotEmpty,
                            canScan: canScan,
                          ),
                          const SizedBox(height: Space.lg),
                          if (shows(HomeSection.cookbookUpdates))
                            CookbookUpdateBanner(
                              cookbook: widget.cookbook,
                              padding: const EdgeInsets.only(bottom: Space.lg),
                            ),
                          if (shows(HomeSection.backupReminder))
                            const Padding(
                              padding: EdgeInsets.only(bottom: Space.md),
                              child: BackupReminderBanner(),
                            ),

                          // ── Primary Kitchen Table Grid ──
                          if (isWide)
                            _buildWideThreeColumn(
                              todaySection: todaySection,
                              weekSection: weekSection,
                              ideasSection: ideasSection,
                              shoppingSection: shoppingSection,
                              shoppingWidth: shoppingWidth,
                            )
                          else
                            _buildLaptopTwoColumn(
                              todaySection: todaySection,
                              weekSection: weekSection,
                              ideasSection: ideasSection,
                              shoppingSection: shoppingSection,
                              shoppingWidth: shoppingWidth,
                            ),

                          // ── Optional lower sections (Settings > Home screen) ──
                          if (shows(HomeSection.whatCanIMake)) ...[
                            const SizedBox(height: Space.xl),
                            const PantryCookingHomeCard(),
                          ],
                          if (shows(HomeSection.dinnerIdeas))
                            DinnerSuggestionsSection(
                              day: dinnerDay(),
                              fitWidth: innerWidth,
                              headerBuilder: (context, onShuffle) => _SectionTitle(
                                title: l10n.dinnerTitle,
                                onSeeAll: onShuffle,
                                actionLabel: l10n.dinnerShowOthers,
                              ),
                            ),
                          if (shows(HomeSection.guidesTip))
                            const GuidesTipCard(
                              padding: EdgeInsets.only(top: Space.xxl),
                            ),
                          if (shows(HomeSection.jumpBackIn))
                            _RecipeRowSection(
                              title: l10n.homeJumpBackIn,
                              recipes: [for (final i in jumpBackIn) i.recipe],
                              width: innerWidth,
                              onSeeAll: () => context.push('/recipes/quick-access'),
                            ),
                          if (shows(HomeSection.favorites))
                            _RecipeRowSection(
                              title: l10n.favoritesTitle,
                              recipes: favorites,
                              width: innerWidth,
                              onSeeAll: () =>
                                  goToDestination(ref, ShellDestination.favorites),
                            ),
                          if (shows(HomeSection.browse))
                            _BrowseSection(
                              recipes: recipes,
                              cookbookId: widget.cookbookId,
                            ),
                          if (shows(HomeSection.cookbookShelf))
                            _CookbookShelf(width: innerWidth),
                          HomeEditButton(
                            allHidden: allHidden,
                            padding: EdgeInsets.only(
                              top: allHidden ? Space.huge : Space.xxl,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildLaptopTwoColumn({
    required Widget? todaySection,
    required Widget? weekSection,
    required Widget? ideasSection,
    required Widget? shoppingSection,
    required double shoppingWidth,
  }) {
    final hasLeft = todaySection != null || weekSection != null;
    return Column(
      key: const ValueKey('home-layout-2col'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasLeft && shoppingSection != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (todaySection != null) todaySection,
                    if (todaySection != null && weekSection != null)
                      const SizedBox(height: Space.xl),
                    if (weekSection != null) weekSection,
                  ],
                ),
              ),
              const SizedBox(width: Space.xl),
              SizedBox(
                width: shoppingWidth,
                height: 492,
                child: shoppingSection,
              ),
            ],
          )
        else if (hasLeft) ...[
          if (todaySection != null) todaySection,
          if (todaySection != null && weekSection != null)
            const SizedBox(height: Space.xl),
          if (weekSection != null) weekSection,
        ] else if (shoppingSection != null)
          SizedBox(height: 360, child: shoppingSection),
        if (ideasSection != null) ...[
          const SizedBox(height: Space.xxl),
          ideasSection,
        ],
      ],
    );
  }

  Widget _buildWideThreeColumn({
    required Widget? todaySection,
    required Widget? weekSection,
    required Widget? ideasSection,
    required Widget? shoppingSection,
    required double shoppingWidth,
  }) {
    final onlyShopping =
        todaySection == null && weekSection == null && ideasSection == null;
    return Row(
      key: const ValueKey('home-layout-3col'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (todaySection != null) ...[
          SizedBox(width: 560, child: todaySection),
          const SizedBox(width: 28),
        ],
        if (weekSection != null || ideasSection != null)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (weekSection != null) weekSection,
                if (weekSection != null && ideasSection != null)
                  const SizedBox(height: 24),
                if (ideasSection != null) ideasSection,
              ],
            ),
          ),
        if (shoppingSection != null) ...[
          if (!onlyShopping) const SizedBox(width: 28),
          if (onlyShopping)
            Expanded(
              child: SizedBox(height: 620, child: shoppingSection),
            )
          else
            SizedBox(
              width: shoppingWidth,
              height: 620,
              child: shoppingSection,
            ),
        ],
      ],
    );
  }
}

final _homeUncheckedCountsProvider = StreamProvider.autoDispose<Map<String, int>>(
  (ref) => ref.watch(shoppingDaoProvider).watchUncheckedCountsByList(),
);

// ── Kitchen Table Header ──

class _HomeKitchenHeader extends StatelessWidget {
  final String greeting;
  final String subtitle;
  final bool isWide;
  final double sidePad;
  final String cookbookId;
  final bool showCraving;
  final bool canScan;

  const _HomeKitchenHeader({
    required this.greeting,
    required this.subtitle,
    required this.isWide,
    required this.sidePad,
    required this.cookbookId,
    required this.showCraving,
    required this.canScan,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sidePad),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: isWide ? 32 : 27,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isWide ? 15.5 : 14.5,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          if (showCraving)
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  fullscreenDialog: true,
                  builder: (_) => const CravingScreen(),
                ),
              ),
              icon: Icon(Icons.auto_awesome_rounded, size: 17, color: c.accentText),
              label: Text(l10n.cravingCardTitle),
              style: TextButton.styleFrom(
                foregroundColor: c.textSecondary,
                textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          if (canScan)
            TextButton.icon(
              onPressed: () => startBookScan(context, cookbookId: cookbookId),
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
    );
  }
}

// ── Section 1: Today ──

class _HomeTodaySection extends StatelessWidget {
  final MealPlanWithRecipe? featured;
  final List<MealPlanWithRecipe> others;
  final bool isWide;
  final Map<String, ResolvedRecipePair> pairs;
  final VoidCallback onPlanToday;
  final VoidCallback onOpenPlanner;

  const _HomeTodaySection({
    super.key,
    required this.featured,
    required this.others,
    required this.isWide,
    required this.pairs,
    required this.onPlanToday,
    required this.onOpenPlanner,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (featured == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: c.desktopWell,
          borderRadius: Radii.xlAll,
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: c.desktopPage,
                borderRadius: Radii.lgAll,
              ),
              child: Icon(Icons.calendar_today_rounded, color: c.accentText),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.today,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.homeNothingPlannedToday,
                    style: TextStyle(fontSize: 14, color: c.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.md),
            FilledButton.icon(
              onPressed: onPlanToday,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.addMeal),
              style: FilledButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: c.onAccent,
              ),
            ),
          ],
        ),
      );
    }

    final hero = _TodayHeroCard(
      plan: featured!,
      isWide: isWide,
      pairRole: featured!.recipe == null ? null : pairs[featured!.recipe!.id]?.role,
      onOpenPlanner: onOpenPlanner,
    );

    if (others.isEmpty) return hero;

    if (isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          hero,
          for (final m in others) ...[
            const SizedBox(height: 12),
            _TodayCompactCard(
              plan: m,
              isWide: true,
              pairRole: m.recipe == null ? null : pairs[m.recipe!.id]?.role,
              onOpenPlanner: onOpenPlanner,
            ),
          ],
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              hero,
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < others.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _TodayCompactCard(
                        plan: others[i],
                        isWide: false,
                        pairRole: others[i].recipe == null
                            ? null
                            : pairs[others[i].recipe!.id]?.role,
                        onOpenPlanner: onOpenPlanner,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          );
        }
        final growth = textGrowth(context);
        return SizedBox(
          height: 256 + (growth - 1.0) * 180,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 21, child: hero),
              const SizedBox(width: 12),
              Expanded(
                flex: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < others.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      Expanded(
                        child: _TodayCompactCard(
                          plan: others[i],
                          isWide: false,
                          pairRole: others[i].recipe == null
                              ? null
                              : pairs[others[i].recipe!.id]?.role,
                          onOpenPlanner: onOpenPlanner,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TodayHeroCard extends StatelessWidget {
  final MealPlanWithRecipe plan;
  final bool isWide;
  final PairRole? pairRole;
  final VoidCallback onOpenPlanner;

  const _TodayHeroCard({
    required this.plan,
    required this.isWide,
    required this.pairRole,
    required this.onOpenPlanner,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final brightness = theme.brightness;

    final recipe = plan.recipe;
    final title = normalizeTitle(
      recipe?.title ?? plan.mealPlan.name ?? plan.mealPlan.customMeal ?? l10n.meal,
    ).title;
    final autoColor = MealPalette.colorFor(plan.mealPlan.mealType, brightness);
    final pillBg = resolveMealCardColor(plan.mealPlan.cardColor, c, autoColor);
    final pillFg = MealPalette.onMealFor(pillBg, brightness);

    final mealLabel = [
      mealTypeLabel(l10n, plan.mealPlan.mealType),
      if (plan.mealPlan.time != null) DateFormat.jm(locale).format(plan.mealPlan.time!),
    ].join(', ');

    final meta = recipe == null
        ? ''
        : [
            if (formatTotalDuration(
                    l10n, recipe.prepTimeMinutes, recipe.cookTimeMinutes)
                case final d?)
              d,
            ?servingsLabel(l10n, recipe.servings),
          ].join(', ');

    final photoWidget = recipe != null
        ? RecipeImage.medium(
            imagePath: recipe.imagePath,
            recipeId: recipe.id,
            recipeName: recipe.title,
            course: recipe.courseId,
            category: recipe.categoryId,
          )
        : Container(
            color: c.surfaceHigh,
            child: Icon(Icons.restaurant_rounded, size: 40, color: c.textTertiary),
          );

    final details = Padding(
      padding: EdgeInsets.all(isWide ? 20 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  mealLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: pillFg,
                  ),
                ),
              ),
              if (pairRole != null) VersionBadge(role: pairRole!),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: isWide ? 28 : 22,
              height: 1.15,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          if (meta.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              meta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isWide ? 14.5 : 13.5,
                color: c.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (recipe != null) ...[
                FilledButton.icon(
                  key: const ValueKey('home-start-cooking'),
                  onPressed: () => context.push(_cookRouteFor(plan)),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(l10n.homeStartCooking),
                  style: FilledButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: c.onAccent,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
                OutlinedButton(
                  key: const ValueKey('home-open-recipe'),
                  onPressed: () => context.push(
                    plannedRecipeLocation(recipe.id, plan.mealPlan),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: c.desktopPage,
                    foregroundColor: c.textPrimary,
                    side: BorderSide(color: c.hairline),
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: Text(l10n.plannerOpenRecipe),
                ),
              ] else
                OutlinedButton(
                  onPressed: onOpenPlanner,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: c.desktopPage,
                    foregroundColor: c.textPrimary,
                    side: BorderSide(color: c.hairline),
                    minimumSize: const Size(0, 38),
                  ),
                  child: Text(l10n.homeOpenPlanner),
                ),
            ],
          ),
        ],
      ),
    );

    return Material(
      color: c.desktopWell,
      borderRadius: Radii.xlAll,
      clipBehavior: Clip.antiAlias,
      child: isWide
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 260, child: photoWidget),
                details,
              ],
            )
          : SizedBox(
              height: 256 + (textGrowth(context) - 1.0) * 180,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 44, child: photoWidget),
                  Expanded(
                    flex: 56,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SingleChildScrollView(child: details),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _TodayCompactCard extends StatelessWidget {
  final MealPlanWithRecipe plan;
  final bool isWide;
  final PairRole? pairRole;
  final VoidCallback onOpenPlanner;

  const _TodayCompactCard({
    required this.plan,
    required this.isWide,
    required this.pairRole,
    required this.onOpenPlanner,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final recipe = plan.recipe;
    final title = normalizeTitle(
      recipe?.title ?? plan.mealPlan.name ?? plan.mealPlan.customMeal ?? l10n.meal,
    ).title;
    final autoColor = MealPalette.colorFor(plan.mealPlan.mealType, brightness);
    final pillBg = resolveMealCardColor(plan.mealPlan.cardColor, c, autoColor);
    final pillFg = MealPalette.onMealFor(pillBg, brightness);
    final thumb = isWide ? 96.0 : 72.0;

    return Material(
      color: c.desktopWell,
      borderRadius: Radii.xlAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: recipe != null
            ? () => context.push(plannedRecipeLocation(recipe.id, plan.mealPlan))
            : onOpenPlanner,
        hoverColor: c.hoverFill,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: Radii.lgAll,
                child: SizedBox(
                  width: thumb,
                  height: thumb,
                  child: recipe != null
                      ? RecipeImage.thumbnail(
                          imagePath: recipe.imagePath,
                          recipeId: recipe.id,
                          recipeName: recipe.title,
                          course: recipe.courseId,
                          category: recipe.categoryId,
                          width: thumb,
                          height: thumb,
                        )
                      : Container(
                          color: c.surfaceHigh,
                          child: Icon(Icons.restaurant_rounded, color: c.textTertiary),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        mealTypeLabel(l10n, plan.mealPlan.mealType),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: pillFg,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isWide ? 16 : 14.5,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    if (pairRole != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        versionRoleLabel(l10n, pairRole!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: c.accentText,
                        ),
                      ),
                    ],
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

// ── Section 2: Your week ──

class _HomeWeekStripSection extends StatelessWidget {
  final DateTime today;
  final List<DateTime> weekDates;
  final Map<DateTime, List<MealPlanWithRecipe>> mealsByDay;
  final bool isWide;
  final VoidCallback onOpenPlanner;
  final Future<void> Function(_HomeDragPayload payload, DateTime day) onDropOnDay;
  final ValueChanged<DateTime> onAddDay;
  final ValueChanged<MealPlanWithRecipe> onMoveMeal;
  final ValueChanged<MealPlanWithRecipe> onRemoveMeal;

  const _HomeWeekStripSection({
    super.key,
    required this.today,
    required this.weekDates,
    required this.mealsByDay,
    required this.isWide,
    required this.onOpenPlanner,
    required this.onDropOnDay,
    required this.onAddDay,
    required this.onMoveMeal,
    required this.onRemoveMeal,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 2,
              children: [
                Text(
                  l10n.homeYourWeek,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                Text(
                  l10n.homeNextSevenDays,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: c.textTertiary),
                ),
              ],
            ),
            TextButton(
              key: const ValueKey('home-open-planner'),
              onPressed: onOpenPlanner,
              style: TextButton.styleFrom(
                foregroundColor: c.accentText,
                visualDensity: VisualDensity.compact,
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              child: Text(l10n.homeOpenPlanner),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: isWide ? 300 : 188,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < weekDates.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _HomeWeekDayColumn(
                    key: ValueKey(
                      'home-week-day-${weekDates[i].year}-${weekDates[i].month}-${weekDates[i].day}',
                    ),
                    date: weekDates[i],
                    isToday: weekDates[i] == today,
                    meals: mealsByDay[weekDates[i]] ?? const [],
                    isWide: isWide,
                    onDrop: (payload) => onDropOnDay(payload, weekDates[i]),
                    onAdd: () => onAddDay(weekDates[i]),
                    onMoveMeal: onMoveMeal,
                    onRemoveMeal: onRemoveMeal,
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

class _HomeWeekDayColumn extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final List<MealPlanWithRecipe> meals;
  final bool isWide;
  final ValueChanged<_HomeDragPayload> onDrop;
  final VoidCallback onAdd;
  final ValueChanged<MealPlanWithRecipe> onMoveMeal;
  final ValueChanged<MealPlanWithRecipe> onRemoveMeal;

  const _HomeWeekDayColumn({
    super.key,
    required this.date,
    required this.isToday,
    required this.meals,
    required this.isWide,
    required this.onDrop,
    required this.onAdd,
    required this.onMoveMeal,
    required this.onRemoveMeal,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final brightness = Theme.of(context).brightness;
    final dayLabel = isToday
        ? l10n.today
        : '${DateFormat.E(locale).format(date)} ${date.day}';

    return DragTarget<_HomeDragPayload>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidateData, _) {
        final hovering = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: Motion.fast,
          padding: const EdgeInsets.fromLTRB(5, 7, 5, 5),
          decoration: BoxDecoration(
            color: hovering ? c.selectedFill : c.desktopWell,
            borderRadius: Radii.lgAll,
            border: hovering
                ? Border.all(color: c.accent, width: 2)
                : (isToday ? Border.all(color: c.accent, width: 2) : null),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  dayLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isToday ? c.accentText : c.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: meals.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 5),
                  itemBuilder: (ctx, idx) {
                    final plan = meals[idx];
                    final recipe = plan.recipe;
                    final title = normalizeTitle(
                      recipe?.title ??
                          plan.mealPlan.name ??
                          plan.mealPlan.customMeal ??
                          l10n.meal,
                    ).title;
                    final autoColor = MealPalette.colorFor(
                      plan.mealPlan.mealType,
                      brightness,
                    );
                    final fill = resolveMealCardColor(
                      plan.mealPlan.cardColor,
                      c,
                      autoColor,
                    );
                    final onFill = MealPalette.onMealFor(fill, brightness);

                    final chip = Material(
                      color: fill,
                      borderRadius: Radii.mdAll,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: recipe != null
                            ? () => context.push(
                                  plannedRecipeLocation(recipe.id, plan.mealPlan),
                                )
                            : null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isWide && recipe != null)
                              SizedBox(
                                height: 56,
                                child: RecipeImage.thumbnail(
                                  imagePath: recipe.imagePath,
                                  recipeId: recipe.id,
                                  recipeName: recipe.title,
                                  course: recipe.courseId,
                                  category: recipe.categoryId,
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 5,
                              ),
                              child: Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: isWide ? 13 : 12,
                                  fontWeight: FontWeight.w600,
                                  color: onFill,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );

                    final menuItems = <ContextMenuItem>[
                      if (recipe != null)
                        ContextMenuItem(
                          icon: Icons.open_in_new_rounded,
                          label: l10n.plannerOpenRecipe,
                          onTap: () => context.push(
                            plannedRecipeLocation(recipe.id, plan.mealPlan),
                          ),
                        ),
                      ContextMenuItem(
                        icon: Icons.calendar_today_outlined,
                        label: l10n.plannerMoveToDate,
                        onTap: () => onMoveMeal(plan),
                      ),
                      ContextMenuItem(
                        icon: Icons.delete_outline_rounded,
                        label: l10n.removeMeal,
                        isDestructive: true,
                        onTap: () => onRemoveMeal(plan),
                      ),
                    ];

                    return ContextMenuRegion(
                      items: menuItems,
                      child: Draggable<_HomeDragPayload>(
                        key: ValueKey('home-meal-chip-${plan.mealPlan.id}'),
                        data: _HomeDragPayload.meal(plan),
                        dragAnchorStrategy: pointerDragAnchorStrategy,
                        feedback: Material(
                          elevation: 6,
                          borderRadius: Radii.mdAll,
                          color: fill,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 160),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: onFill,
                                ),
                              ),
                            ),
                          ),
                        ),
                        childWhenDragging: Opacity(opacity: 0.35, child: chip),
                        child: chip,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 4),
              Material(
                type: MaterialType.transparency,
                borderRadius: Radii.mdAll,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey(
                    'home-week-add-${date.year}-${date.month}-${date.day}',
                  ),
                  onTap: onAdd,
                  hoverColor: c.hoverFill,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_rounded, size: 15, color: c.textSecondary),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            l10n.actionAdd,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Section 3: Shopping list card (inline add + checkable items) ──

class _HomeShoppingCard extends ConsumerStatefulWidget {
  const _HomeShoppingCard({super.key});

  @override
  ConsumerState<_HomeShoppingCard> createState() => _HomeShoppingCardState();
}

class _HomeShoppingCardState extends ConsumerState<_HomeShoppingCard> {
  final TextEditingController _addController = TextEditingController();
  String? _listId;
  Stream<List<ShoppingListItem>>? _items;
  String? _itemsListId;

  @override
  void initState() {
    super.initState();
    _resolveList();
  }

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  Stream<List<ShoppingListItem>> _itemsOf(String listId) {
    if (_items == null || _itemsListId != listId) {
      _itemsListId = listId;
      _items = ref.read(shoppingDaoProvider).watchItemsInList(listId);
    }
    return _items!;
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

  Future<void> _submitNewItem() async {
    final text = _addController.text.trim();
    if (text.isEmpty) return;
    final listId = _listId;
    if (listId == null || !CollabService.instance.canEdit(listId)) return;
    _addController.clear();
    await ref.read(shoppingDaoProvider).addLines(
      listId: listId,
      lines: [ShoppingLine.typed(text)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final theme = Theme.of(context);
    final dao = ref.watch(shoppingDaoProvider);
    ref.watch(collabRevisionProvider);
    final listId = _listId;
    final canEdit = listId != null && CollabService.instance.canEdit(listId);
    final canCheck = listId != null && CollabService.instance.canCheck(listId);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.desktopWell,
        borderRadius: Radii.xlAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(
                l10n.homeSectionShoppingList,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
              TextButton(
                key: const ValueKey('home-open-shopping'),
                onPressed: () => context.go('/shopping'),
                style: TextButton.styleFrom(
                  foregroundColor: c.accentText,
                  visualDensity: VisualDensity.compact,
                  textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                child: Text(l10n.homeOpenList),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (canEdit) ...[
            SizedBox(
              height: 36 + (textGrowth(context) - 1.0) * 18,
              child: TextField(
                key: const ValueKey('home-shopping-add-field'),
                controller: _addController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submitNewItem(),
                style: TextStyle(fontSize: 13.5, color: c.textPrimary),
                decoration: InputDecoration(
                  hintText: l10n.shoppingAddItem,
                  hintStyle: TextStyle(fontSize: 13.5, color: c.textTertiary),
                  prefixIcon: Icon(Icons.add_rounded, size: 18, color: c.textTertiary),
                  prefixIconConstraints: const BoxConstraints(minWidth: 34),
                  filled: true,
                  fillColor: c.desktopPage,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: Radii.mdAll,
                    borderSide: BorderSide(color: c.hairline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: Radii.mdAll,
                    borderSide: BorderSide(color: c.hairline),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Expanded(
            child: StreamBuilder<List<ShoppingListItem>>(
              stream: listId == null ? null : _itemsOf(listId),
              builder: (context, snapshot) {
                final items = snapshot.data ?? const <ShoppingListItem>[];
                if (snapshot.hasData && items.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.homeAllCaughtUp,
                      style: TextStyle(fontSize: 14, color: c.textTertiary),
                    ),
                  );
                }
                return ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: items.length,
                  itemBuilder: (ctx, i) {
                    final item = items[i];
                    return _HomeShoppingRow(
                      item: item,
                      onToggle: canCheck
                          ? () => dao.toggleItemChecked(item.id, !item.isChecked)
                          : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeShoppingRow extends StatelessWidget {
  final ShoppingListItem item;
  final VoidCallback? onToggle;

  const _HomeShoppingRow({required this.item, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final emoji = IngredientImages.getEmoji(item.name);
    return Material(
      color: Colors.transparent,
      borderRadius: Radii.smAll,
      child: InkWell(
        key: ValueKey('home-shop-item-${item.id}'),
        onTap: onToggle,
        borderRadius: Radii.smAll,
        hoverColor: onToggle == null ? Colors.transparent : c.hoverFill,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            children: [
              Icon(
                item.isChecked
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 19,
                color: item.isChecked ? c.positive : c.textTertiary,
              ),
              const SizedBox(width: 8),
              if (emoji.isNotEmpty) ...[
                Text(emoji, style: const TextStyle(fontSize: 15)),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: item.isChecked ? c.textTertiary : c.textPrimary,
                    decoration: item.isChecked ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Section 4: Ideas for the open days (draggable onto Your week) ──

class _HomeIdeasSection extends StatelessWidget {
  final List<Recipe> recipes;
  final Map<String, ResolvedRecipePair> pairs;
  final bool isWide;
  final ValueChanged<Recipe> onAddToDay;

  const _HomeIdeasSection({
    super.key,
    required this.recipes,
    required this.pairs,
    required this.isWide,
    required this.onAddToDay,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Text(
              l10n.homeIdeasForOpenDays,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 19,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            Text(
              l10n.homeDragToDayHint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13.5, color: c.textTertiary),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 12.0;
            final minTile = isWide ? 210.0 : 190.0;
            final cols = ((constraints.maxWidth + gap) / (minTile + gap))
                .floor()
                .clamp(2, 6);
            final tileWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;
            final visible = recipes.take(cols * (isWide ? 2 : 1)).toList();

            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final r in visible)
                  SizedBox(
                    width: tileWidth,
                    child: _IdeaRecipeCard(
                      key: ValueKey('home-idea-${r.id}'),
                      recipe: r,
                      pairRole: pairs[r.id]?.role,
                      isWide: isWide,
                      onAddToDay: () => onAddToDay(r),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _IdeaRecipeCard extends StatelessWidget {
  final Recipe recipe;
  final PairRole? pairRole;
  final bool isWide;
  final VoidCallback onAddToDay;

  const _IdeaRecipeCard({
    super.key,
    required this.recipe,
    required this.pairRole,
    required this.isWide,
    required this.onAddToDay,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final cleanTitle = normalizeTitle(recipe.title).title;
    final duration = formatTotalDuration(
          l10n,
          recipe.prepTimeMinutes,
          recipe.cookTimeMinutes,
        ) ??
        '';

    final card = Material(
      color: c.desktopWell,
      borderRadius: Radii.lgAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/recipe/${recipe.id}'),
        hoverColor: c.hoverFill,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: isWide ? 132 : 108,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RecipeImage.medium(
                    imagePath: recipe.imagePath,
                    recipeId: recipe.id,
                    recipeName: recipe.title,
                    course: recipe.courseId,
                    category: recipe.categoryId,
                  ),
                  if (pairRole != null)
                    Positioned(
                      top: Space.sm,
                      left: Space.sm,
                      child: VersionBadge(role: pairRole!, onPhoto: true),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cleanTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isWide ? 15 : 14,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  if (duration.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      duration,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: c.textTertiary),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return ContextMenuRegion(
      items: [
        ContextMenuItem(
          icon: Icons.open_in_new_rounded,
          label: l10n.plannerOpenRecipe,
          onTap: () => context.push('/recipe/${recipe.id}'),
        ),
        ContextMenuItem(
          icon: Icons.calendar_today_outlined,
          label: l10n.plannerAddToDayMeal,
          onTap: onAddToDay,
        ),
      ],
      child: Draggable<_HomeDragPayload>(
        data: _HomeDragPayload.recipe(recipe),
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: Material(
          elevation: 6,
          borderRadius: Radii.lgAll,
          color: c.desktopRaised,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 210),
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
        childWhenDragging: Opacity(opacity: 0.4, child: card),
        child: card,
      ),
    );
  }
}

// ── Quick Add Meal Dialog (for non-drag "+ Add" on Your week) ──

class _QuickPlanRecipeDialog extends StatefulWidget {
  final DateTime day;
  final List<Recipe> recipes;

  const _QuickPlanRecipeDialog({required this.day, required this.recipes});

  @override
  State<_QuickPlanRecipeDialog> createState() => _QuickPlanRecipeDialogState();
}

class _QuickPlanRecipeDialogState extends State<_QuickPlanRecipeDialog> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final dayName = DateFormat.EEEE(locale).format(widget.day);
    final q = _query.trim().toLowerCase();
    final filtered = widget.recipes
        .where((r) => q.isEmpty || r.title.toLowerCase().contains(q))
        .toList();

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(l10n.addToDay(dayName)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: l10n.searchRecipes,
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: Radii.mdAll),
                ),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(child: Text(l10n.noRecipesFound)),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) {
                        final r = filtered[i];
                        return ListTile(
                          title: Text(
                            normalizeTitle(r.title).title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => Navigator.pop(ctx, r),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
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
    final shape = WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: Radii.mdAll),
    );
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
            style: const ButtonStyle(
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(Radii.md),
                  ),
                ),
              ),
              padding: WidgetStatePropertyAll(
                EdgeInsets.fromLTRB(14, 0, 12, 0),
              ),
              minimumSize: WidgetStatePropertyAll(Size(0, 36)),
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
                style: const ButtonStyle(
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(Radii.md),
                      ),
                    ),
                  ),
                  padding: WidgetStatePropertyAll(EdgeInsets.zero),
                  minimumSize: WidgetStatePropertyAll(Size(34, 36)),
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

// ── Shared dashboard pieces (lower optional sections) ──

class _SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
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
        _SectionTitle(
          title: title,
          onSeeAll: recipes.length > columns ? onSeeAll : null,
        ),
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
                    onToggleFavorite: () =>
                        dao.toggleFavorite(shown[i].id, !shown[i].isFavorite),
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

class _BrowseSection extends ConsumerWidget {
  final List<Recipe> recipes;
  final String cookbookId;

  const _BrowseSection({required this.recipes, required this.cookbookId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final translator = TaxonomyTranslator(l10n);
    final own =
        ref.watch(customCoursesProvider(cookbookId)).valueOrNull ?? const <CustomCourse>[];
    final counts = RecipeTaxonomy(courses: own).count(recipes).courses;
    final courses = [
      for (final e in courseOptions(translator, own))
        if (counts.containsKey(e.$1)) e,
    ]..sort((a, b) => counts[b.$1]!.compareTo(counts[a.$1]!));
    if (courses.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
          title: l10n.coursesTitle,
          onSeeAll: () => context.push('/courses'),
        ),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final (id, emoji, name) in courses)
              _BrowseChip(
                emoji: emoji,
                label: name,
                count: counts[id]!,
                onTap: () => context.push(
                  Uri(
                    path: '/recipes',
                    queryParameters: {
                      'cookbook': cookbookId,
                      'course': id,
                      'title': name,
                    },
                  ).toString(),
                ),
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

  const _BrowseChip({
    required this.emoji,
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
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(width: Space.sm),
              RowCount(count),
            ],
          ),
        ),
      ),
    );
  }
}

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
                    final hasImage =
                        path != null && path.isNotEmpty && FileExistsCache.exists(path);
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
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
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
