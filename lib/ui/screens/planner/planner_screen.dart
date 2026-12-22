import 'dart:math' as math;

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart' hide Step;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/prep_reminder_provider.dart';
import '../../../providers/recipe_search_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/today_provider.dart';
import '../../../utils/meal_times.dart';
import '../../../utils/planned_servings.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/recipe_title.dart';
import '../../../utils/text_scale.dart';
import '../../../utils/week_start.dart';
import '../../../utils/friendly_error.dart';
import '../../../services/recipe_search.dart';
import '../../../services/shopping_list_generator.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/meal_color_palette.dart';
import '../../../theme/tokens.dart';
import '../../widgets/app_context_menu.dart';
import '../../widgets/allergy_banner.dart' show AllergyMark;
import '../../widgets/app_controls.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/color_picker_dialog.dart';
import '../../widgets/planned_servings_stepper.dart';
import '../../widgets/recipe_cards.dart' show servingsLabel;
import '../../widgets/recipe_image.dart';
import '../../widgets/selection_action_bar.dart';
import '../../widgets/sheet_chrome.dart';
import '../pantry_cooking/pantry_cooking_widgets.dart' show DinnerSuggestionsSection;
import 'planner_calendar_sheet.dart';
import 'planner_nutrition_sheet.dart';
import 'planner_tools.dart';
import '../../widgets/tap_area.dart';

// ============ PROVIDERS ============

final selectedPlannerDateProvider = StateProvider<DateTime>((ref) {
  // Today stays today when the day changes; a day the user chose stays put.
  ref.listen(todayProvider, (before, now) {
    if (ref.controller.state == before) ref.controller.state = now;
  });
  return ref.read(todayProvider);
});

/// Meals (recipe-joined) for a [start, end) range — powers the Month grid in one
/// stream instead of a watch per day. autoDispose so months no longer on screen
/// tear down their Drift subscription instead of accumulating for the session.
final mealPlansForRangeProvider = StreamProvider.autoDispose
    .family<List<MealPlanWithRecipe>, ({DateTime start, DateTime end})>((ref, r) {
  final dao = ref.watch(mealPlanDaoProvider);
  return dao.watchMealPlansWithRecipesForRange(r.start, r.end);
});

/// Planner zoom level, toggled by the wide-viewport view switcher and
/// remembered across launches.
enum PlannerViewMode { month, week, day }

/// Session-only multi-select for the planner (long-press to enter). Holds the
/// selected meal-plan ids; "active" whenever non-empty. Forgotten on app close.
class _PlannerSelectionNotifier extends StateNotifier<Set<String>> {
  _PlannerSelectionNotifier() : super(const {});

  void add(String id) {
    if (!state.contains(id)) state = {...state, id};
  }

  void toggle(String id) {
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    state = next;
  }

  void clear() {
    if (state.isNotEmpty) state = const {};
  }
}

final _plannerSelectionProvider =
    StateNotifierProvider<_PlannerSelectionNotifier, Set<String>>(
        (ref) => _PlannerSelectionNotifier());

/// The canonical meal types (value stored in the DB → emoji), in display order.
const _plannerMealTypes = <(String, String)>[
  ('Breakfast', '🌅'),
  ('Lunch', '☀️'),
  ('Dinner', '🌙'),
  ('Appetizer', '🥗'),
  ('Dessert', '🍰'),
  ('Snack', '🍪'),
];

String mealTypeLabel(AppLocalizations l10n, String type) {
  switch (type.toLowerCase()) {
    case 'breakfast': return l10n.mealTypeBreakfast;
    case 'lunch': return l10n.mealTypeLunch;
    case 'dinner': return l10n.mealTypeDinner;
    case 'appetizer': return l10n.mealTypeAppetizer;
    case 'dessert': return l10n.mealTypeDessert;
    case 'snack': return l10n.mealTypeSnack;
    default: return type;
  }
}

/// A fitting meal type for a given hour of day — used when the user taps the
/// "+" on a specific hour row so the new meal gets a sensible colour/label.
String _mealTypeForHour(int hour) {
  if (hour < 11) return 'Breakfast';
  if (hour < 15) return 'Lunch';
  if (hour < 17) return 'Snack';
  if (hour < 21) return 'Dinner';
  return 'Dessert';
}

final mealCountsForWeekProvider = StreamProvider.family<Map<DateTime, int>, DateTime>((ref, weekStart) {
  final dao = ref.watch(mealPlanDaoProvider);
  final weekEnd = addDays(weekStart, 7);
  return dao.watchMealCountsForDateRangeAlt(weekStart, weekEnd);
});

/// "Nov 10 to Nov 16": the seven days from [weekStart], in the app's language.
String plannerWeekRange(AppLocalizations l10n, String locale, DateTime weekStart) =>
    l10n.plannerDateRange(
      DateFormat.MMMd(locale).format(weekStart),
      DateFormat.MMMd(locale).format(addDays(weekStart, 6)),
    );

// ============ MAIN SCREEN ============

/// The day of a planner link's "day" parameter ("2026-11-25"), at midnight,
/// or null when there is none or it is not a date.
DateTime? parsePlannerDay(String? param) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(param?.trim() ?? '');
  if (match == null) return null;
  final day = DateTime(int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
  return day.month == int.parse(match[2]!) ? day : null;
}

class PlannerScreen extends ConsumerStatefulWidget {
  /// The day to show on opening (a prep reminder's day), else the one
  /// selected before.
  final DateTime? initialDay;

  const PlannerScreen({super.key, this.initialDay});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  /// The selected day. The week and the month on screen are always the ones
  /// it falls in, never kept apart from it: Day and Month view moved only the
  /// day or the month, and "Clear this week" then cleared a week that was
  /// not showing.
  DateTime get _selectedDay => ref.read(selectedPlannerDateProvider);

  /// First day of the week the selected day is in.
  DateTime get _weekStart => _getWeekStart(_selectedDay);

  /// First day of the month shown in Month view.
  DateTime get _monthAnchor => DateTime(_selectedDay.year, _selectedDay.month, 1);

  /// Chosen zoom level; null until restored / first pick, at which point width
  /// picks the default (Month on desktop, Week elsewhere) via [_effectiveMode].
  PlannerViewMode? _viewMode;
  static const _viewModeKey = 'plannerViewMode';
  /// Current day's meals — kept live so the shared selection bar's delete
  /// callback (published once on entering select mode) always sees them.
  List<MealPlanWithRecipe> _visiblePlans = const [];

  @override
  void initState() {
    super.initState();
    _restoreViewMode();
    _showInitialDay();
  }

  @override
  void didUpdateWidget(PlannerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDay != oldWidget.initialDay) _showInitialDay();
  }

  /// Select [PlannerScreen.initialDay], after this build: providers cannot
  /// change while the tree builds.
  void _showInitialDay() {
    final day = widget.initialDay;
    if (day == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _select(DateTime(day.year, day.month, day.day));
    });
  }

  Future<void> _restoreViewMode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_viewModeKey);
    if (saved == null || !mounted) return;
    PlannerViewMode? mode;
    try {
      mode = PlannerViewMode.values.byName(saved);
    } catch (_) {
      mode = null;
    }
    if (mode != null) setState(() => _viewMode = mode);
  }

  /// Resolved zoom level: the saved/picked mode, else Month on desktop and Week
  /// on narrower widths. Below the nav rail there is no view switcher, and the
  /// week strip with its day timeline is the Week view, whatever was picked
  /// on a wider window: prev/next must not move a month or a day there.
  PlannerViewMode get _effectiveMode {
    if (!Responsive.useNavRail(context)) return PlannerViewMode.week;
    return _viewMode ??
        (Responsive.isDesktopLayout(context)
            ? PlannerViewMode.month
            : PlannerViewMode.week);
  }

  /// The week and the month follow the selected day, so zooming out always
  /// lands on the span that holds it (drill into Aug from a July grid, then
  /// tap Month: August, not July).
  void _setViewMode(PlannerViewMode mode) {
    setState(() => _viewMode = mode);
    SharedPreferences.getInstance()
        .then((p) => p.setString(_viewModeKey, mode.name));
  }

  void _select(DateTime day) =>
      ref.read(selectedPlannerDateProvider.notifier).state = day;

  /// Header prev/next shift by the active zoom level, by moving the selected
  /// day: a week or a day, or into the next month (its first day).
  void _goPrev() => _shift(-1);

  void _goNext() => _shift(1);

  void _shift(int direction) {
    final d = _selectedDay;
    switch (_effectiveMode) {
      case PlannerViewMode.month:
        _select(DateTime(d.year, d.month + direction, 1));
      case PlannerViewMode.week:
        _select(addDays(d, 7 * direction));
      case PlannerViewMode.day:
        _select(addDays(d, direction));
    }
  }

  /// Drill into a specific day (from a month cell / week header): Day view.
  void _openDay(DateTime date) {
    _select(DateTime(date.year, date.month, date.day));
    setState(() => _viewMode = PlannerViewMode.day);
    SharedPreferences.getInstance()
        .then((p) => p.setString(_viewModeKey, PlannerViewMode.day.name));
  }

  /// Weeks start on the day chosen in Settings > Week starts on.
  DateTime _getWeekStart(DateTime date) =>
      startOfWeek(date, ref.read(settingsProvider).weekStartDay);

  /// The week strip's swipe: the same weekday a week earlier or later.
  void _goToPreviousWeek() => _select(addDays(_selectedDay, -7));

  void _goToNextWeek() => _select(addDays(_selectedDay, 7));

  void _goToToday() {
    ref.read(todayProvider.notifier).refresh();
    _select(ref.read(todayProvider));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    // The week start can change in Settings while the planner is open.
    ref.watch(settingsProvider.select((s) => s.weekStartDay));
    final selectedDate = ref.watch(selectedPlannerDateProvider);
    final mealPlansAsync = ref.watch(mealPlansForDateProvider(selectedDate));
    final mealCountsAsync = ref.watch(mealCountsForWeekProvider(_weekStart));
    final isDesktop = Responsive.isDesktopLayout(context);
    final isTablet = Responsive.isMedium(context);
    // The Month/Week/Day switcher + Month & Day modes are a wide-viewport
    // feature; compact keeps its strip + timeline (Week, see _effectiveMode).
    final wide = Responsive.useNavRail(context);
    final mode = _effectiveMode;

    // Only the current day's meals are visible/selectable, so clear the
    // selection whenever the day changes to avoid acting on hidden meals.
    ref.listen(selectedPlannerDateProvider, (_, __) {
      ref.read(_plannerSelectionProvider.notifier).clear();
    });
    final selectedIds = ref.watch(_plannerSelectionProvider);
    final selecting = selectedIds.isNotEmpty;
    final visiblePlans = mealPlansAsync.valueOrNull ?? const <MealPlanWithRecipe>[];
    _visiblePlans = visiblePlans;

    // Publish/withdraw the shared selection action bar (the shell renders it in
    // place of the bottom nav). Post-frame so we never mutate a provider
    // mid-build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final hasBar = ref.read(selectionBarProvider) != null;
      if (selecting && !hasBar) {
        ref.read(selectionBarProvider.notifier).state = _buildSelectionBar();
      } else if (!selecting && hasBar) {
        ref.read(selectionBarProvider.notifier).state = null;
      }
    });

    final weekDates = List.generate(7, (i) => addDays(_weekStart, i));

    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && selecting) ref.read(_plannerSelectionProvider.notifier).clear();
      },
      child: Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header: a selection header while multi-selecting, otherwise the
            // normal back · month · more header.
            if (selecting)
              _plannerSelectionHeader(theme, l10n, selectedIds.length)
            else
              _PlannerHeader(
                date: selectedDate,
                weekStart: _weekStart,
                monthAnchor: _monthAnchor,
                viewMode: mode,
                showViewSwitcher: wide,
                onViewModeChanged: _setViewMode,
                // The planner is a tab: only offer back when it was pushed
                // (e.g. from a deep link) and there is somewhere to return.
                showBack: Responsive.isCompact(context) && context.canPop(),
                onBack: () {
                  // Pop if this planner was pushed (e.g. deep link); otherwise
                  // fall back to the home tab.
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
                  }
                },
                onPickDate: () => _showFullCalendar(context),
                onPrev: _goPrev,
                onNext: _goNext,
                onToday: _goToToday,
                onMoreOptions: () => _showMoreOptions(context),
              ),

            if (wide && mode == PlannerViewMode.month) ...[
              // MONTH: full-month grid with per-day meal chips; click a day to
              // drill into Day view.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1500),
                      child: _PlannerCard(
                        padding: EdgeInsets.zero,
                        child: _MonthView(
                          monthAnchor: _monthAnchor,
                          selectedDate: selectedDate,
                          onOpenDay: _openDay,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ] else if (wide && mode == PlannerViewMode.day) ...[
              // DAY: the hour timeline across the whole pane (no capped column
              // with dead side margins — the wheel scrolls anywhere).
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1500),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                      child: _PlannerCard(
                        padding: EdgeInsets.zero,
                        child: mealPlansAsync.when(
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Center(
                              child: Text(friendlyError(l10n, e, what: l10n.errorLoadingMeals))),
                          data: (plans) => _DayTimeline(
                            plans: plans,
                            date: selectedDate,
                            onAddAt: (t) => _showAddMealSheet(context, selectedDate,
                                initialTime: t),
                            onEditMeal: (p) =>
                                _showEditMealSheet(context, p, selectedDate),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ] else if (isTablet) ...[
              // Tablet two-pane: a vertical week rail beside the day timeline.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 248,
                        child: _PlannerCard(
                          padding: EdgeInsets.zero,
                          child: _WeekRail(
                            weekStart: _weekStart,
                            selectedDate: selectedDate,
                            mealCounts: mealCountsAsync.valueOrNull ?? const {},
                            onDateSelected: (d) => ref
                                .read(selectedPlannerDateProvider.notifier)
                                .state = d,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _PlannerCard(
                          padding: EdgeInsets.zero,
                          child: mealPlansAsync.when(
                            loading: () =>
                                const Center(child: CircularProgressIndicator()),
                            error: (e, _) => Center(
                                child: Text(friendlyError(l10n, e, what: l10n.errorLoadingMeals))),
                            data: (plans) => _DayTimeline(
                              plans: plans,
                              date: selectedDate,
                              revealFirstMeal: true,
                              onAddAt: (t) => _showAddMealSheet(
                                  context, selectedDate,
                                  initialTime: t),
                              onEditMeal: (p) =>
                                  _showEditMealSheet(context, p, selectedDate),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (!isDesktop) ...[
              // Week-at-a-glance strip in a hairline card (swipe to change weeks).
              Responsive.constrainWidth(context, child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, 0),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragEnd: (details) {
                    final velocity = details.primaryVelocity ?? 0;
                    if (velocity < -300) {
                      _goToNextWeek();      // swipe left → next
                    } else if (velocity > 300) {
                      _goToPreviousWeek();  // swipe right → prev
                    }
                  },
                  child: _PlannerCard(
                    padding: const EdgeInsets.all(Space.xs),
                    // Seven days share the width: the numbers grow only so far.
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.3,
                      child: _WeekStrip(
                        weekStart: _weekStart,
                        selectedDate: selectedDate,
                        mealCounts: mealCountsAsync.when(
                          data: (counts) => counts,
                          loading: () => {},
                          error: (_, __) => {},
                        ),
                        onDateSelected: (date) {
                          ref.read(selectedPlannerDateProvider.notifier).state = date;
                        },
                      ),
                    ),
                  ),
                ),
              )),

              // The chosen day, spelled out, with its shopping shortcut.
              Responsive.constrainWidth(context, child: _DayHeading(
                date: selectedDate,
                plans: mealPlansAsync.valueOrNull ?? const [],
              )),

              // Hour-by-hour day timeline on the page. Always shown so every
              // hour offers a "+" to add a meal at that slot, even on empty days.
              Expanded(
                child: Responsive.constrainWidth(context, child: Padding(
                  padding: const EdgeInsets.fromLTRB(Space.sm, 0, Space.sm, 0),
                  child: Material(
                    type: MaterialType.transparency,
                    child: mealPlansAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text(friendlyError(l10n, e, what: l10n.errorLoadingMeals))),
                      data: (plans) => _DayTimeline(
                        plans: plans,
                        date: selectedDate,
                        showShoppingButton: false,
                        revealFirstMeal: true,
                        onAddAt: (time) => _showAddMealSheet(context, selectedDate, initialTime: time),
                        onEditMeal: (plan) => _showEditMealSheet(context, plan, selectedDate),
                      ),
                    ),
                  ),
                )),
              ),
            ] else ...[
              // Desktop 7-column week grid, boxed in a centered card.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1500),
                      child: _PlannerCard(
                        padding: EdgeInsets.zero,
                        child: _WeekGridView(
                          weekDates: weekDates,
                          onAddMeal: (date) => _showAddMealSheet(context, date),
                          onOpenDay: _openDay,
                          onEditMeal: (p) => _showEditMealSheet(context, p, p.mealPlan.date),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: (isDesktop || isTablet || selecting)
          ? null
          : AccentFab(
              icon: Icons.add_rounded,
              label: l10n.addMeal,
              onPressed: () => _showAddMealSheet(context, selectedDate),
            ),
      ),
    );
  }

  /// Selection header shown in place of the planner header while multi-selecting.
  Widget _plannerSelectionHeader(
      ThemeData theme, AppLocalizations l10n, int count) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.actionCancel,
              onPressed: _clearPlannerSelection,
            ),
            const SizedBox(width: 4),
            Text(
              l10n.selectedCount(count),
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  /// The shared multi-select bar for the planner: Move to date / Change meal
  /// type, Delete pinned. Callbacks read the live selection at tap time.
  SelectionActionBar _buildSelectionBar() {
    final l10n = AppLocalizations.of(context)!;
    Set<String> sel() => ref.read(_plannerSelectionProvider);
    return SelectionActionBar(
      actions: [
        SelectionAction(
            icon: Icons.calendar_today,
            label: l10n.plannerMoveToDate,
            onTap: () => _bulkMoveMealsToDate(sel())),
        SelectionAction(
            icon: Icons.restaurant,
            label: l10n.plannerChangeMealType,
            onTap: () => _bulkChangeMealType(sel())),
      ],
      destructive: SelectionAction(
        icon: Icons.delete_outline,
        label: l10n.actionDelete,
        destructive: true,
        onTap: () => _bulkDeleteMeals(_visiblePlans, sel()),
      ),
    );
  }

  // ────────────────────────────────────
  //  PLANNER BULK ACTIONS (multi-select)
  // ────────────────────────────────────

  void _clearPlannerSelection() =>
      ref.read(_plannerSelectionProvider.notifier).clear();

  Future<void> _bulkDeleteMeals(
      List<MealPlanWithRecipe> visible, Set<String> ids) async {
    final dao = ref.read(mealPlanDaoProvider);
    final l10n = AppLocalizations.of(context)!;
    final snapshot =
        visible.where((p) => ids.contains(p.mealPlan.id)).map((p) => p.mealPlan).toList();
    for (final m in snapshot) {
      await dao.deleteMealPlan(m.id);
    }
    _clearPlannerSelection();
    if (!mounted || snapshot.isEmpty) return;
    AppSnackbar.successWithAction(
      context,
      l10n.plannerMealsRemoved(snapshot.length),
      actionLabel: l10n.actionUndo,
      onAction: () => dao.restoreMealPlans(snapshot),
    );
  }

  Future<void> _bulkMoveMealsToDate(Set<String> ids) async {
    final dao = ref.read(mealPlanDaoProvider);
    final l10n = AppLocalizations.of(context)!;
    final target = await pickPlannerDay(context, ref.read(selectedPlannerDateProvider));
    if (target == null) return;
    for (final id in ids) {
      await dao.updateMealPlanDate(id, target);
    }
    _clearPlannerSelection();
    if (mounted) {
      AppSnackbar.success(
          context, l10n.plannerMealsMoved(DateFormat.MMMd(Localizations.localeOf(context).toString()).format(target)));
    }
  }

  Future<void> _bulkChangeMealType(Set<String> ids) async {
    final l10n = AppLocalizations.of(context)!;
    final type = await Responsive.showAdaptiveSheet<String>(
      context,
      isScrollControlled: false,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.plannerChangeMealType,
                  style: Theme.of(ctx)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ),
            for (final (mt, emoji) in _plannerMealTypes)
              ListTile(
                leading: Text(emoji, style: const TextStyle(fontSize: 22)),
                title: Text(mealTypeLabel(l10n, mt)),
                onTap: () => Navigator.pop(ctx, mt),
              ),
          ],
        ),
      ),
    );
    if (type == null) return;
    final dao = ref.read(mealPlanDaoProvider);
    for (final id in ids) {
      await dao.updateMealPlanType(id, type);
    }
    _clearPlannerSelection();
  }

  void _showFullCalendar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedDate = ref.read(selectedPlannerDateProvider);

    Responsive.showAdaptiveSheet(
      context,
      desktopMaxWidth: 400,
      desktopMaxHeight: 500,
      builder: (ctx) => Container(
        height: Responsive.isDesktopLayout(context)
            ? null
            : MediaQuery.of(context).size.height * 0.65,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: Responsive.isDesktopLayout(context)
              ? BorderRadius.circular(16)
              : const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            if (!Responsive.isDesktopLayout(context)) ...[
              const SizedBox(height: 12),
              const SheetHandle(top: 0),
            ],
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(l10n.calendar, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _goToToday();
                    },
                    child: Text(l10n.today),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CalendarDatePicker(
                initialDate: selectedDate,
                firstDate: DateTime(selectedDate.year < 2020 ? selectedDate.year : 2020),
                lastDate: DateTime((selectedDate.year > DateTime.now().year ? selectedDate.year : DateTime.now().year) + 4),
                onDateChanged: (date) {
                  // The week and the month (Month view) follow the day.
                  _select(DateTime(date.year, date.month, date.day));
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMoreOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mealPlanDao = ref.read(mealPlanDaoProvider);
    // These act on the selected day or the week it is in: the two that need
    // care say which.
    final day = _selectedDay;
    final weekStart = _weekStart;
    final tools = PlannerTools(context, ref, show: _select);
    final range = plannerWeekRange(
        l10n, Localizations.localeOf(context).toString(), weekStart);

    Responsive.showAdaptiveSheet(
      context,
      desktopMaxWidth: 360,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: Responsive.isDesktopLayout(context)
              ? BorderRadius.circular(16)
              : const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        // The list tiles draw on a Material, not on the decorated box.
        child: Material(type: MaterialType.transparency, child: SafeArea(
          child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!Responsive.isDesktopLayout(context)) ...[
                const SizedBox(height: 8),
                const SheetHandle(top: 0),
              ],
              const SizedBox(height: 16),
              // "Share meal plan" was a "coming soon" dead-end — hidden until
              // the feature exists. Restore the ListTile when it's built.
              ListTile(
                leading: const Icon(Icons.add_shopping_cart),
                title: Text(l10n.addWeekToShoppingList),
                subtitle: Text(range),
                onTap: () async {
                  Navigator.pop(ctx);
                  // This week's meals with their recipes: each recipe goes on
                  // the list scaled to the people its meals are planned for.
                  final weekEnd = addDays(weekStart, 7);
                  final meals = await mealPlanDao.getMealPlansWithRecipesInRange(weekStart, weekEnd);

                  if (!meals.any((m) => m.recipe != null)) {
                    if (context.mounted) {
                      AppSnackbar.info(context, l10n.noRecipesPlannedThisWeek);
                    }
                    return;
                  }

                  if (context.mounted) {
                    launchShoppingListGeneratorFromMealPlan(
                      context,
                      ref,
                      meals: meals,
                    );
                  }
                },
              ),
              for (final (icon, label, run) in <(IconData, String, VoidCallback)>[
                (
                  Icons.monitor_heart_outlined,
                  l10n.plannerNutrition,
                  () => showPlannerNutrition(context,
                      day: day, weekStart: weekStart, startWithWeek: _effectiveMode != PlannerViewMode.day),
                ),
                (Icons.content_copy_rounded, l10n.plannerCopyDay, () => tools.copyDay(day)),
                (Icons.copy_all_rounded, l10n.plannerCopyWeek, () => tools.copyWeek(weekStart)),
                (Icons.bookmark_add_outlined, l10n.plannerSaveMenu, () => tools.saveMenu(weekStart)),
                (Icons.menu_book_rounded, l10n.plannerMenus, () => tools.openMenus(weekStart)),
                (
                  Icons.event_available_rounded,
                  l10n.plannerSendToCalendar,
                  () => sendPlanToCalendar(context, ref, day: day, weekStart: weekStart),
                ),
              ])
                ListTile(
                  leading: Icon(icon),
                  title: Text(label),
                  onTap: () {
                    Navigator.pop(ctx);
                    run();
                  },
                ),
              ListTile(
                leading: Icon(Icons.delete_sweep, color: context.appColors.destructive),
                title: Text(l10n.clearThisWeek, style: TextStyle(color: context.appColors.destructive)),
                subtitle: Text(range),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmClearWeek(context, weekStart);
                },
              ),
              const SizedBox(height: 16),
            ],
          )),
        )),
      ),
    );
  }

  /// Clear the week starting [weekStart], the one the sheet named.
  void _confirmClearWeek(BuildContext context, DateTime weekStart) {
    final l10n = AppLocalizations.of(context)!;
    final mealPlanDao = ref.read(mealPlanDaoProvider);
    final day = DateFormat.MMMd(Localizations.localeOf(context).toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearThisWeek),
        content: Text(l10n.clearWeekRangeWarning(
            day.format(weekStart), day.format(addDays(weekStart, 6)))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final weekEnd = addDays(weekStart, 7);
              final meals = await mealPlanDao.getMealPlansInRange('', weekStart, weekEnd);
              for (final meal in meals) {
                await mealPlanDao.deleteMealPlan(meal.id);
              }
              if (context.mounted) {
                AppSnackbar.info(context, l10n.plannerWeekCleared);
              }
            },
            style: FilledButton.styleFrom(backgroundColor: context.appColors.destructive),
            child: Text(l10n.actionClear),
          ),
        ],
      ),
    );
  }

  void _showAddMealSheet(BuildContext context, DateTime date, {TimeOfDay? initialTime}) {
    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => _AddMealSheet(date: date, initialTime: initialTime),
    );
  }

  void _showEditMealSheet(BuildContext context, MealPlanWithRecipe plan, DateTime date) {
    Responsive.showAdaptiveSheet(
      context,
      builder: (ctx) => _EditMealSheet(plan: plan, date: date),
    );
  }
}

// ============ WEEK GRID VIEW (DESKTOP) ============

class _WeekGridView extends ConsumerWidget {
  final List<DateTime> weekDates;
  final ValueChanged<DateTime> onAddMeal;
  final ValueChanged<DateTime> onOpenDay;
  final void Function(MealPlanWithRecipe plan) onEditMeal;

  const _WeekGridView({
    required this.weekDates,
    required this.onAddMeal,
    required this.onOpenDay,
    required this.onEditMeal,
  });

  static const double _minColumnWidth = 120.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayNormalized = ref.watch(todayProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalMinWidth = weekDates.length * _minColumnWidth;
        final needsScroll = constraints.maxWidth < totalMinWidth;

        Widget buildColumns({required bool useFixedWidth}) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < weekDates.length; i++) ...[
                if (i > 0)
                  VerticalDivider(width: 1, thickness: 1, color: context.appColors.hairline),
                if (useFixedWidth)
                  SizedBox(
                    width: _minColumnWidth,
                    child: _DayColumn(
                      date: weekDates[i],
                      isToday: DateTime(weekDates[i].year, weekDates[i].month, weekDates[i].day) == todayNormalized,
                      onAddMeal: () => onAddMeal(weekDates[i]),
                      onOpenDay: () => onOpenDay(weekDates[i]),
                      onEditMeal: onEditMeal,
                    ),
                  )
                else
                  Expanded(
                    child: _DayColumn(
                      date: weekDates[i],
                      isToday: DateTime(weekDates[i].year, weekDates[i].month, weekDates[i].day) == todayNormalized,
                      onAddMeal: () => onAddMeal(weekDates[i]),
                      onOpenDay: () => onOpenDay(weekDates[i]),
                      onEditMeal: onEditMeal,
                    ),
                  ),
              ],
            ],
          );
        }

        if (needsScroll) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: totalMinWidth + (weekDates.length - 1), // account for dividers
              height: constraints.maxHeight,
              child: buildColumns(useFixedWidth: true),
            ),
          );
        }

        return buildColumns(useFixedWidth: false);
      },
    );
  }
}

// ============ DAY COLUMN (DESKTOP) ============

class _DayColumn extends ConsumerWidget {
  final DateTime date;
  final bool isToday;
  final VoidCallback onAddMeal;
  final VoidCallback onOpenDay;
  final void Function(MealPlanWithRecipe plan) onEditMeal;

  const _DayColumn({
    required this.date,
    required this.isToday,
    required this.onAddMeal,
    required this.onOpenDay,
    required this.onEditMeal,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final mealsAsync = ref.watch(mealPlansForDateProvider(date));

    // A quiet "+ Add meal" row that always sits directly under the day's
    // meals, so every column reads the same whether it's empty or full.
    final addButton = _AddMealRow(label: l10n.plannerAddMeal, onTap: onAddMeal);

    return Container(
      color: isToday
          ? context.appColors.accent.withValues(alpha: 0.08)
          : null,
      child: Column(
        children: [
          // Day header — tap to drill into Day view for this date.
          InkWell(
            onTap: onOpenDay,
            child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: context.appColors.hairline),
              ),
              color: isToday
                  ? context.appColors.accent.withValues(alpha: 0.15)
                  : null,
            ),
            child: Column(
              children: [
                Text(
                  DateFormat.EEEE(locale).format(date),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isToday
                        ? context.appColors.accentText
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: isToday
                          ? BoxDecoration(
                              color: context.appColors.accent,
                              shape: BoxShape.circle,
                            )
                          : null,
                      alignment: Alignment.center,
                      child: Text(
                        '${date.day}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isToday
                              ? context.appColors.onAccent
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat.MMM(locale).format(date),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isToday
                            ? context.appColors.accentText
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )),

          // Meal list — empty days centre an inline Add Meal (no stranded
          // button in a tall void); non-empty days list meals with Add Meal
          // pinned below.
          Expanded(
            child: mealsAsync.when(
              loading: () => const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              error: (_, __) => const Center(child: Icon(Icons.error_outline, size: 18)),
              data: (plans) {
                // Group by meal type and sort
                final grouped = <String, List<MealPlanWithRecipe>>{};
                for (final plan in plans) {
                  grouped.putIfAbsent(plan.mealPlan.mealType, () => []).add(plan);
                }
                final orderedTypes = ['Breakfast', 'Lunch', 'Dinner', 'Appetizer', 'Dessert', 'Snack'];
                final sortedKeys = grouped.keys.toList()
                  ..sort((a, b) {
                    final aIdx = orderedTypes.indexOf(a);
                    final bIdx = orderedTypes.indexOf(b);
                    return (aIdx == -1 ? 999 : aIdx).compareTo(bIdx == -1 ? 999 : bIdx);
                  });

                return ListView(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                  children: [
                    for (final mealType in sortedKeys)
                      for (final plan in grouped[mealType]!)
                        _CompactMealCard(plan: plan, onEdit: () => onEditMeal(plan)),
                    addButton,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Ghost "+ Add meal" row for the week grid: muted until hovered.
class _AddMealRow extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _AddMealRow({required this.label, required this.onTap});

  @override
  State<_AddMealRow> createState() => _AddMealRowState();
}

class _AddMealRowState extends State<_AddMealRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final fg = _hover ? c.accentText : c.textTertiary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(6),
          hoverColor: c.accent.withValues(alpha: 0.08),
          child: SizedBox(
            height: 34,
            child: Row(
              children: [
                const SizedBox(width: 8),
                Icon(Icons.add_rounded, size: 16, color: fg),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: fg),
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

// ============ COMPACT MEAL CARD (DESKTOP) ============

class _CompactMealCard extends ConsumerWidget {
  final MealPlanWithRecipe plan;

  final VoidCallback onEdit;

  const _CompactMealCard({required this.plan, required this.onEdit});

  String _mealTypeEmoji(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast': return '🌅';
      case 'lunch': return '☀️';
      case 'dinner': return '🌙';
      case 'appetizer': return '🥗';
      case 'dessert': return '🍰';
      case 'snack': return '🍪';
      default: return '🍽️';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final recipe = plan.recipe;
    final mealPlanDao = ref.read(mealPlanDaoProvider);
    final title = recipe?.title ?? plan.mealPlan.name ?? plan.mealPlan.customMeal ?? l10n.meal;
    final barColor = resolveMealCardColor(plan.mealPlan.cardColor, c, _mealBlockColor(plan.mealPlan.mealType));
    final people = plannedServingsToShow(plan.mealPlan, recipe);
    final mealDay = plan.mealPlan.date;
    final prep = _needsPrep(ref, recipe, DateTime(mealDay.year, mealDay.month, mealDay.day));

    void open() => context.push(plannedRecipeLocation(recipe!.id, plan.mealPlan));
    void remove() {
      final removed = plan.mealPlan;
      mealPlanDao.deleteMealPlan(removed.id);
      AppSnackbar.successWithAction(
        context,
        l10n.plannerMealRemoved,
        actionLabel: l10n.actionUndo,
        onAction: () => mealPlanDao.restoreMealPlans([removed]),
      );
    }

    final photo = recipe?.imagePath?.isNotEmpty ?? false;
    final name = Expanded(
      // No Tooltip: its long-press recognizer competes with the
      // card's selection long-press. Title stays ellipsized.
      child: Text(
        normalizeTitle(title).title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
      ),
    );
    final lead = [
      if (photo) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            width: 24,
            height: 24,
            child: RecipeImage.thumbnail(
              imagePath: recipe!.imagePath,
              recipeId: recipe.id,
              recipeName: recipe.title,
              course: recipe.courseId,
              category: recipe.categoryId,
              width: 24,
              height: 24,
            ),
          ),
        ),
        const SizedBox(width: 4),
      ],
      Text(_mealTypeEmoji(plan.mealPlan.mealType), style: const TextStyle(fontSize: 12)),
      const SizedBox(width: 4),
      name,
      AllergyMark(
        recipeId: recipe?.id,
        size: 14,
        padding: const EdgeInsets.only(left: 4),
        tooltip: false,
      ),
    ];
    final marks = [
      if (people != null) ...[
        const SizedBox(width: 4),
        PlannedServingsBadge(people: people, color: c.accent),
      ],
      if (prep) ...[
        const SizedBox(width: 4),
        // No Tooltip (it would take the long-press); the label is
        // for screen readers.
        Semantics(
          label: l10n.plannerPrepAhead,
          child: Icon(Icons.schedule, size: 14, color: c.accentText),
        ),
      ],
    ];
    final edit = Semantics(
      container: true,
      label: l10n.actionEdit,
      button: true,
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Icon(Icons.edit_outlined, size: 14, color: c.textTertiary),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ContextMenuRegion(
        items: [
          if (recipe != null) ContextMenuItem(icon: Icons.open_in_new, label: l10n.actionView, onTap: open),
          ContextMenuItem(icon: Icons.edit_outlined, label: l10n.actionEdit, onTap: onEdit),
          ContextMenuItem(icon: Icons.delete_outline, label: l10n.removeMeal, isDestructive: true, onTap: remove),
        ],
        child: Material(
          color: c.surfaceHigh,
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: recipe == null ? onEdit : open,
            onLongPress: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.removeMeal),
                  content: Text(l10n.removeMealConfirm(title)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionCancel)),
                    FilledButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        remove();
                      },
                      style: FilledButton.styleFrom(backgroundColor: c.destructive),
                      child: Text(l10n.actionRemove),
                    ),
                  ],
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: barColor, width: 3)),
              ),
              padding: const EdgeInsets.fromLTRB(6, 4, 2, 4),
              // The marks go under the name where a column is narrow.
              child: LayoutBuilder(
                builder: (context, box) => box.maxWidth < 150
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(children: [...lead, if (marks.isEmpty) edit]),
                          if (marks.isNotEmpty) Row(children: [...marks, const Spacer(), edit]),
                        ],
                      )
                    : Row(children: [...lead, ...marks, edit]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============ HEADER ============

class _PlannerHeader extends ConsumerWidget {
  final DateTime date;
  final DateTime weekStart;
  final DateTime monthAnchor;
  final PlannerViewMode viewMode;
  final bool showViewSwitcher;
  final ValueChanged<PlannerViewMode> onViewModeChanged;
  final bool showBack;
  final VoidCallback onBack;
  final VoidCallback onPickDate;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final VoidCallback onMoreOptions;

  const _PlannerHeader({
    required this.date,
    required this.weekStart,
    required this.monthAnchor,
    required this.viewMode,
    required this.showViewSwitcher,
    required this.onViewModeChanged,
    required this.showBack,
    required this.onBack,
    required this.onPickDate,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
    required this.onMoreOptions,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final locale = Localizations.localeOf(context).toString();

    // Big "Month Year" title + an optional secondary label, per zoom level.
    late final String title;
    String subtitle = '';
    switch (viewMode) {
      case PlannerViewMode.month:
        title = '${DateFormat.MMMM(locale).format(monthAnchor)} ${monthAnchor.year}';
      case PlannerViewMode.week:
        title = '${DateFormat.MMMM(locale).format(weekStart)} ${weekStart.year}';
        subtitle = plannerWeekRange(l10n, locale, weekStart);
      case PlannerViewMode.day:
        title = '${DateFormat.MMMM(locale).format(date)} ${date.year}';
        subtitle = DateFormat.MMMMEEEEd(locale).format(date);
    }

    // Prev/next tooltips track the zoom level (they shift a month/week/day).
    final String prevTip;
    final String nextTip;
    switch (viewMode) {
      case PlannerViewMode.month:
        prevTip = l10n.plannerPrevMonth;
        nextTip = l10n.plannerNextMonth;
      case PlannerViewMode.week:
        prevTip = l10n.plannerPrevWeek;
        nextTip = l10n.plannerNextWeek;
      case PlannerViewMode.day:
        prevTip = l10n.plannerPrevDay;
        nextTip = l10n.plannerNextDay;
    }

    // Wide layouts (tablet + desktop): editorial title + subtitle, the
    // Month/Week/Day switcher, and zoom-aware prev/next.
    if (Responsive.useNavRail(context)) {
      // The month title keeps its natural width; the range label is
      // dropped first when the pane gets narrow.
      final heading = LayoutBuilder(
        builder: (context, box) {
          final showSubtitle = subtitle.isNotEmpty && box.maxWidth >= 380;
          return Row(
            children: [
              Flexible(
                child: InkWell(
                  onTap: onPickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.3,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            size: 22, color: colors.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
              if (showSubtitle) ...[
                const SizedBox(width: 10),
                Text(
                  subtitle,
                  maxLines: 1,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          );
        },
      );
      final controls = [
        if (showViewSwitcher) ...[
          _PlannerViewSwitcher(mode: viewMode, onChanged: onViewModeChanged),
          const SizedBox(width: 8),
        ],
        IconButton(
          icon: const Icon(Icons.chevron_left_rounded),
          tooltip: prevTip,
          onPressed: onPrev,
        ),
        TextButton(
          onPressed: onToday,
          child: Text(l10n.today),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right_rounded),
          tooltip: nextTip,
          onPressed: onNext,
        ),
        IconButton(
          icon: const Icon(Icons.more_horiz_rounded),
          tooltip: l10n.plannerMoreOptions,
          onPressed: onMoreOptions,
        ),
      ];
      // Large text: the controls get a line of their own.
      final stacked = textGrowth(context) > 1.2 && MediaQuery.sizeOf(context).width < 1100;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  heading,
                  Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: controls,
                  ),
                ],
              )
            : Row(children: [Expanded(child: heading), const SizedBox(width: 12), ...controls]),
      );
    }

    // Compact header: the month in Fraunces (tap for the calendar), week
    // arrows, and Today when the week on screen isn't this one.
    final compactLabel = DateFormat.MMMM(locale).format(date);
    final today = ref.watch(todayProvider);
    final thisWeek = !today.isBefore(weekStart) && today.isBefore(addDays(weekStart, 7));
    return Padding(
      padding: EdgeInsets.fromLTRB(showBack ? Space.xs : Space.md, Space.md, Space.xs, Space.sm),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: onBack,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            ),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TapArea(
                child: InkWell(
                  onTap: onPickDate,
                  borderRadius: Radii.mdAll,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: Space.xs),
                    // Shrinks on a narrow phone: the month is never cut off.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            compactLabel,
                            maxLines: 1,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 28,
                              height: 1.15,
                              letterSpacing: -0.4,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: Space.sm),
                          Text(
                            '${date.year}',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: colors.textTertiary),
                          ),
                          Icon(Icons.expand_more_rounded, size: 20, color: colors.accentText),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!thisWeek)
            TextButton(onPressed: onToday, child: Text(l10n.today)),
          IconButton(
            icon: Icon(Icons.chevron_left_rounded, color: colors.textSecondary),
            tooltip: prevTip,
            onPressed: onPrev,
          ),
          IconButton(
            icon: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
            tooltip: nextTip,
            onPressed: onNext,
          ),
          IconButton(
            icon: Icon(Icons.more_horiz_rounded, color: colors.textSecondary),
            onPressed: onMoreOptions,
            tooltip: l10n.plannerMoreOptions,
          ),
        ],
      ),
    );
  }
}

// ============ VIEW SWITCHER ============

/// Segmented Month / Week / Day control shown in the wide planner header.
class _PlannerViewSwitcher extends StatelessWidget {
  final PlannerViewMode mode;
  final ValueChanged<PlannerViewMode> onChanged;
  const _PlannerViewSwitcher({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final items = <(PlannerViewMode, String)>[
      (PlannerViewMode.month, l10n.plannerMonth),
      (PlannerViewMode.week, l10n.plannerWeek),
      (PlannerViewMode.day, l10n.plannerDay),
    ];
    // A real segmented control: keyboard-focusable, pointer cursor, hover.
    return SegmentedButton<PlannerViewMode>(
      showSelectedIcon: false,
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
        minimumSize: const WidgetStatePropertyAll(Size(0, 32)),
        shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8)))),
        side: WidgetStatePropertyAll(BorderSide(color: c.textPrimary.withValues(alpha: 0.12))),
        textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.accent.withValues(alpha: 0.14) : Colors.transparent),
        foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.accentText : c.textSecondary),
      ),
      segments: [
        for (final (m, label) in items) ButtonSegment(value: m, label: Text(label)),
      ],
      selected: {mode},
      onSelectionChanged: (v) => onChanged(v.first),
    );
  }
}

// ============ MONTH VIEW ============

/// Full-month grid (6 rows × 7 days). Each cell shows the date, up to a few
/// meal chips (then "+N"), highlights today, dims other-month days, and drills
/// into Day view on tap.
class _MonthView extends ConsumerWidget {
  final DateTime monthAnchor; // first of the displayed month
  final DateTime selectedDate;
  final void Function(DateTime day) onOpenDay;
  const _MonthView({
    required this.monthAnchor,
    required this.selectedDate,
    required this.onOpenDay,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final locale = Localizations.localeOf(context).toString();

    // Grid starts on the week-start day (Settings) on/before the 1st and spans
    // 6 weeks (42 days). Uses calendar arithmetic (DateTime(y,m,d+n))
    // throughout, not Durations, so a DST transition inside the span can't
    // shift or drop a day.
    final first = DateTime(monthAnchor.year, monthAnchor.month, 1);
    final gridStart = startOfWeek(
        first, ref.watch(settingsProvider.select((s) => s.weekStartDay)));
    final gridEnd =
        DateTime(gridStart.year, gridStart.month, gridStart.day + 42);
    final todayKey = ref.watch(todayProvider);
    final selectedKey =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

    final plansAsync = ref.watch(
        mealPlansForRangeProvider((start: gridStart, end: gridEnd)));
    final byDay = <DateTime, List<MealPlanWithRecipe>>{};
    for (final p in plansAsync.valueOrNull ?? const <MealPlanWithRecipe>[]) {
      final d = p.mealPlan.date;
      (byDay[DateTime(d.year, d.month, d.day)] ??= []).add(p);
    }

    final weekdayLabels = List.generate(
        7,
        (i) => DateFormat.E(locale).format(
            DateTime(gridStart.year, gridStart.month, gridStart.day + i)));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
          child: Row(
            children: [
              for (final w in weekdayLabels)
                Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: TextStyle(
                        color: c.textTertiary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Column(
              children: [
                for (int week = 0; week < 6; week++)
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int dow = 0; dow < 7; dow++)
                          Builder(builder: (context) {
                            final day = DateTime(gridStart.year,
                                gridStart.month, gridStart.day + week * 7 + dow);
                            final dayKey =
                                DateTime(day.year, day.month, day.day);
                            return Expanded(
                              child: _MonthCell(
                                date: day,
                                inMonth: day.month == monthAnchor.month,
                                isToday: dayKey == todayKey,
                                isSelected: dayKey == selectedKey,
                                meals: byDay[dayKey] ?? const [],
                                onTap: onOpenDay,
                              ),
                            );
                          }),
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
}

class _MonthCell extends StatelessWidget {
  final DateTime date;
  final bool inMonth;
  final bool isToday;
  final bool isSelected;
  final List<MealPlanWithRecipe> meals;
  final void Function(DateTime) onTap;
  const _MonthCell({
    required this.date,
    required this.inMonth,
    required this.isToday,
    required this.isSelected,
    required this.meals,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final numColor =
        inMonth ? c.textPrimary : c.textTertiary.withValues(alpha: 0.55);

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: isSelected ? c.accent.withValues(alpha: 0.10) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onTap(date),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: c.outline.withValues(alpha: inMonth ? 0.25 : 0.12)),
            ),
            padding: const EdgeInsets.all(5),
            child: LayoutBuilder(builder: (context, constraints) {
              // Row heights track the live text scale (raised OS/app scale must
              // not overflow); the ClipRect + OverflowBox below is the ultimate
              // safety net so the cell can NEVER throw a RenderFlex overflow.
              final ts = MediaQuery.textScalerOf(context);
              final chipH = ts.scale(10.5) * 1.4 + 6; // ≈ 21 at scale 1.0
              final dateRowH = ts.scale(12) * 1.4 + 9; // ≈ 26 at scale 1.0
              final capacity =
                  ((constraints.maxHeight - dateRowH) / chipH).floor().clamp(0, 4);
              List<MealPlanWithRecipe> shown;
              int extra;
              if (capacity <= 0) {
                // Too short for even a "+N" row — show only the date number.
                shown = const [];
                extra = 0;
              } else if (meals.length <= capacity) {
                shown = meals;
                extra = 0;
              } else {
                final keep = capacity - 1; // reserve one row for "+N"
                shown = meals.take(keep).toList();
                extra = meals.length - shown.length;
              }
              return ClipRect(
                child: OverflowBox(
                  minHeight: 0,
                  maxHeight: double.infinity,
                  alignment: Alignment.topLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 22,
                        child: Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: isToday
                              ? BoxDecoration(
                                  color: c.accent, shape: BoxShape.circle)
                              : null,
                          child: Text(
                            '${date.day}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isToday ? c.onAccent : numColor,
                            ),
                          ),
                        ),
                      ),
                      for (final p in shown) _MonthChip(plan: p),
                      if (extra > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 1, left: 2),
                          child: Text(
                            '+$extra',
                            style: TextStyle(
                              fontSize: 10,
                              color: c.textTertiary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _MonthChip extends StatelessWidget {
  final MealPlanWithRecipe plan;
  const _MonthChip({required this.plan});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final color = resolveMealCardColor(
      plan.mealPlan.cardColor,
      c,
      _mealBlockColor(plan.mealPlan.mealType),
    );
    final title = plan.recipe != null
        ? normalizeTitle(plan.recipe!.title).title
        : (plan.mealPlan.customMeal?.isNotEmpty == true
            ? plan.mealPlan.customMeal!
            : _mealBlockEmoji(plan.mealPlan.mealType));
    final people = plannedServingsToShow(plan.mealPlan, plan.recipe);
    return Container(
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: c.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          AllergyMark(
            recipeId: plan.recipe?.id,
            size: 10,
            padding: const EdgeInsets.only(left: 2),
            tooltip: false,
          ),
          if (people != null) ...[
            const SizedBox(width: 2),
            PlannedServingsBadge(people: people, color: c.accent, fontSize: 9.5),
          ],
        ],
      ),
    );
  }
}

// ============ WEEK STRIP ============

class _WeekStrip extends ConsumerWidget {
  final DateTime weekStart;
  final DateTime selectedDate;
  final Map<DateTime, int> mealCounts;
  final ValueChanged<DateTime> onDateSelected;

  const _WeekStrip({
    required this.weekStart,
    required this.selectedDate,
    required this.mealCounts,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final todayNormalized = ref.watch(todayProvider);
    final selectedNormalized = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
    final locale = Localizations.localeOf(context).toString();

    return Row(
      children: List.generate(7, (index) {
        final date = addDays(weekStart, index);
        final dateNormalized = DateTime(date.year, date.month, date.day);
        final isSelected = dateNormalized == selectedNormalized;
        final isToday = dateNormalized == todayNormalized;
        final mealCount = mealCounts[dateNormalized] ?? 0;
        final weekday = DateFormat.E(locale).format(date);

        return Expanded(
          child: Semantics(
            button: true,
            selected: isSelected,
            label: DateFormat.MMMMEEEEd(locale).format(date),
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onDateSelected(date);
              },
              child: AnimatedContainer(
                duration: Motion.fast,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                padding: const EdgeInsets.symmetric(vertical: Space.sm),
                decoration: BoxDecoration(
                  color: isSelected ? c.selectedFill : Colors.transparent,
                  borderRadius: Radii.mdAll,
                ),
                child: Column(
                  children: [
                    Text(
                      weekday.length > 3 ? weekday.substring(0, 3) : weekday,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        color: isSelected ? c.accentText : c.textTertiary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontFamily: 'Fraunces',
                        fontSize: 20,
                        height: 1.2,
                        fontWeight: isToday || isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? c.accentText : (isToday ? c.textPrimary : c.textSecondary),
                      ),
                    ),
                    const SizedBox(height: 3),
                    SizedBox(
                      height: 5,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < mealCount.clamp(0, 3); i++)
                            Container(
                              width: 5,
                              height: 5,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected ? c.accent : c.textTertiary.withValues(alpha: 0.6),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// The selected day spelled out ("Wednesday, September 30") with the
/// "add this day to the shopping list" shortcut when it has recipes.
class _DayHeading extends ConsumerWidget {
  final DateTime date;
  final List<MealPlanWithRecipe> plans;
  const _DayHeading({required this.date, required this.plans});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final isToday = calendarDaysBetween(ref.watch(todayProvider), date) == 0;
    final hasRecipes = plans.any((p) => p.recipe != null);
    // Large text: the shopping list button goes under the day, not beside it.
    final large = textGrowth(context) > 1.2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.sm, Space.xs),
      child: Flex(
        direction: large ? Axis.vertical : Axis.horizontal,
        mainAxisSize: large ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: large ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Flexible(
            fit: large ? FlexFit.loose : FlexFit.tight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isToday)
                  Text(
                    l10n.today,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.accentText),
                  ),
                Text(
                  DateFormat.MMMMEEEEd(locale).format(date),
                  maxLines: large ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                ),
              ],
            ),
          ),
          if (hasRecipes)
            TextButton.icon(
              onPressed: () => launchShoppingListGeneratorFromMealPlan(context, ref, meals: plans),
              icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
              label: Text(l10n.groceriesButton),
              style: TextButton.styleFrom(
                foregroundColor: c.accentText,
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }
}

// ============ WEEK RAIL (TABLET) ============

/// A vertical seven-day rail for the tablet two-pane layout. Each row shows the
/// weekday, the day number, and up to three meal-count dots. The selected day
/// fills with the accent; today gets a soft accent tint.
class _WeekRail extends ConsumerWidget {
  final DateTime weekStart;
  final DateTime selectedDate;
  final Map<DateTime, int> mealCounts;
  final ValueChanged<DateTime> onDateSelected;

  const _WeekRail({
    required this.weekStart,
    required this.selectedDate,
    required this.mealCounts,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final locale = Localizations.localeOf(context).toString();
    final todayNormalized = ref.watch(todayProvider);
    final selectedNormalized =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      children: List.generate(7, (index) {
        final date = addDays(weekStart, index);
        final dateNormalized = DateTime(date.year, date.month, date.day);
        final isSelected = dateNormalized == selectedNormalized;
        final isToday = dateNormalized == todayNormalized;
        final mealCount = mealCounts[dateNormalized] ?? 0;

        final labelColor = isSelected ? colors.accent : colors.textTertiary;
        final dayColor = isSelected ? colors.accent : colors.textPrimary;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onDateSelected(date),
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? colors.selectedFill : Colors.transparent,
                  borderRadius: Radii.mdAll,
                  border: isToday && !isSelected ? Border.all(color: colors.hairline) : null,
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          DateFormat.E(locale).format(date),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: labelColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontFamily: 'Fraunces',
                            fontSize: 20,
                            height: 1.2,
                            color: dayColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (mealCount > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          mealCount.clamp(0, 3),
                          (i) => Container(
                            width: 6,
                            height: 6,
                            margin:
                                const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colors.accent
                                  : colors.textTertiary.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ============ PLANNER CARD ============

/// A soft, elevated surface used to box the week strip and the day timeline,
/// giving the planner the layered "cards on a tinted page" look.
class _PlannerCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const _PlannerCard({required this.child, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    // A flat hairline-framed surface on the page at every size — the design
    // language's panel, not a floating card.
    final c = context.appColors;
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: padding,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: Radii.lgAll,
        border: Border.all(color: c.hairline),
      ),
      child: child,
    );
  }
}

// ============ DAY TIMELINE ============

/// The agenda of a single day by the hour. A meal shows as a coloured block
/// beside its time, and a stretch of hours with nothing in it folds into one
/// line ("9:00 AM ... 11:00 AM"). Tapping the line opens it, and every open
/// hour offers a "+" to add a meal at that slot. The day runs from morning to
/// night, widened to include any meals outside that.
class _DayTimeline extends ConsumerStatefulWidget {
  final List<MealPlanWithRecipe> plans;
  final DateTime date;
  final void Function(TimeOfDay time) onAddAt;
  final void Function(MealPlanWithRecipe plan) onEditMeal;

  /// The "add day to shopping list" button at the top (phones show it in the
  /// day heading instead).
  final bool showShoppingButton;

  /// Touch layouts open each day scrolled to its first meal and start every
  /// day from its own scroll position.
  final bool revealFirstMeal;

  const _DayTimeline({
    required this.plans,
    required this.date,
    required this.onAddAt,
    required this.onEditMeal,
    this.showShoppingButton = true,
    this.revealFirstMeal = false,
  });

  @override
  ConsumerState<_DayTimeline> createState() => _DayTimelineState();
}

class _DayTimelineState extends ConsumerState<_DayTimeline> {
  /// Hours the user opened by tapping a folded stretch. Kept by hour, not by
  /// stretch, so adding a meal in the middle leaves the rest open.
  final _openHours = <int>{};

  @override
  void didUpdateWidget(covariant _DayTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (calendarDaysBetween(oldWidget.date, widget.date) != 0) _openHours.clear();
  }

  int _startMinutes(MealPlanWithRecipe p) {
    final t = p.mealPlan.time ?? _defaultMealTime(p.mealPlan.mealType);
    return switch (t) {
      final DateTime d => d.hour * 60 + d.minute,
      final TimeOfDay d => d.hour * 60 + d.minute,
      _ => 12 * 60,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plans = widget.plans;
    final date = widget.date;

    // Bucket meals by their start hour, sorted within the hour.
    final byHour = <int, List<MealPlanWithRecipe>>{};
    for (final p in plans) {
      final hour = (_startMinutes(p) ~/ 60).clamp(0, 23);
      byHour.putIfAbsent(hour, () => []).add(p);
    }
    for (final list in byHour.values) {
      list.sort((a, b) => _startMinutes(a).compareTo(_startMinutes(b)));
    }

    // Default window 6 AM to 10 PM, widened to include out-of-range meals.
    final hours = byHour.keys;
    final minMeal = hours.isEmpty ? 6 : hours.reduce((a, b) => a < b ? a : b);
    final maxMeal = hours.isEmpty ? 22 : hours.reduce((a, b) => a > b ? a : b);
    final startHour = minMeal < 6 ? minMeal : 6;
    final endHour = maxMeal > 22 ? maxMeal : 22;
    final revealId = widget.revealFirstMeal && byHour.isNotEmpty
        ? byHour[minMeal]!.first.mealPlan.id
        : null;

    final hasRecipes = plans.any((p) => p.recipe != null);
    final base = DateTime(date.year, date.month, date.day);

    // An empty day still offers its usual meal times.
    final alwaysShown = byHour.isEmpty ? const {8, 12, 18} : const <int>{};
    bool folds(int h) =>
        !byHour.containsKey(h) && !_openHours.contains(h) && !alwaysShown.contains(h);

    Widget meal(MealPlanWithRecipe p) {
      final block = _TimedMeal(
        time: _clock(base, _startMinutes(p)),
        onAdd: () => widget.onAddAt(TimeOfDay(hour: _startMinutes(p) ~/ 60, minute: 0)),
        child: _MealBlock(
          key: ValueKey(p.mealPlan.id),
          plan: p,
          date: date,
          onEdit: () => widget.onEditMeal(p),
        ),
      );
      return p.mealPlan.id == revealId
          ? _RevealOnce(key: ValueKey('reveal-${p.mealPlan.id}'), child: block)
          : KeyedSubtree(key: ValueKey('timed-${p.mealPlan.id}'), child: block);
    }

    final rows = <Widget>[];
    for (var h = startHour; h <= endHour; h++) {
      if (byHour[h] case final meals?) {
        rows.addAll(meals.map(meal));
        continue;
      }
      var last = h;
      if (folds(h)) {
        while (last < endHour && folds(last + 1)) {
          last++;
        }
      }
      if (last > h) {
        final first = h;
        final end = last;
        rows.add(_FoldedHours(
          key: ValueKey('fold-$first'),
          label: '${_clock(base, first * 60)} ... ${_clock(base, end * 60)}',
          onOpen: () => setState(() {
            for (var x = first; x <= end; x++) {
              _openHours.add(x);
            }
          }),
        ));
        h = last;
      } else {
        final hour = h;
        rows.add(_HourRow(
          base: base,
          hour: hour,
          onAdd: () => widget.onAddAt(TimeOfDay(hour: hour, minute: 0)),
        ));
      }
    }

    return ListView(
      key: widget.revealFirstMeal ? ValueKey(base) : null,
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 100),
      children: [
        if (hasRecipes && widget.showShoppingButton)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () => launchShoppingListGeneratorFromMealPlan(context, ref, meals: plans),
                icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                label: Text(l10n.addDayToShoppingList),
              ),
            ),
          ),
        ...rows,
      ],
    );
  }
}

/// A meal block with its time in the hour column. Tapping the time adds
/// another meal at that hour.
class _TimedMeal extends StatelessWidget {
  final String time;
  final VoidCallback onAdd;
  final Widget child;
  const _TimedMeal({required this.time, required this.onAdd, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Stack(
      children: [
        child,
        Positioned(
          left: 0,
          top: 3,
          width: 76,
          child: Tooltip(
            message: AppLocalizations.of(context)!.plannerAddAnother,
            child: InkWell(
              onTap: onAdd,
              borderRadius: Radii.mdAll,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 0, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        time,
                        style: TextStyle(
                          fontSize: 13,
                          color: c.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Icon(Icons.add_rounded, size: 18, color: c.textTertiary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A stretch of hours with nothing planned, as one line. Tap to open it.
class _FoldedHours extends StatelessWidget {
  final String label;
  final VoidCallback onOpen;
  const _FoldedHours({super.key, required this.label, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return TapArea(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onOpen,
          borderRadius: Radii.mdAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SizedBox(
              height: 44,
              child: LayoutBuilder(
                builder: (context, constraints) => Row(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: (constraints.maxWidth - 60).clamp(0, double.infinity)),
                    child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: c.textTertiary,
                      fontWeight: FontWeight.w500,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(child: Divider(color: c.hairline, height: 1)),
                  const SizedBox(width: 6),
                  Icon(Icons.unfold_more_rounded, size: 18, color: c.textTertiary),
                ],
              ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Scrolls its child into view once, after its first frame.
class _RevealOnce extends StatefulWidget {
  final Widget child;
  const _RevealOnce({super.key, required this.child});

  @override
  State<_RevealOnce> createState() => _RevealOnceState();
}

class _RevealOnceState extends State<_RevealOnce> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context, alignment: 0.25);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A single hour marker: the clock label on the left, a hairline, and a "+" on
/// the right that adds a meal defaulting to this hour. The whole row is tappable.
class _HourRow extends StatelessWidget {
  final DateTime base;
  final int hour;
  final VoidCallback onAdd;
  const _HourRow({required this.base, required this.hour, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    if (Responsive.isDesktopLayout(context)) return _desktop(context);
    return TapArea(
      child: InkWell(
        onTap: onAdd,
        borderRadius: Radii.mdAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: Text(
                  _clock(base, hour * 60),
                  style: TextStyle(
                    fontSize: 13,
                    color: c.textTertiary,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Expanded(child: Divider(color: c.hairline, height: 34)),
              const SizedBox(width: 6),
              Icon(Icons.add_rounded, size: 18, color: c.textTertiary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _desktop(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onAdd,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              child: Text(
                _clock(base, hour * 60),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.outline,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                height: 30,
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.add, size: 18, color: theme.colorScheme.primary.withValues(alpha: 0.85)),
          ],
        ),
      ),
    );
  }
}

Color _mealBlockColor(String type) {
  switch (type.toLowerCase()) {
    case 'breakfast':
      return const Color(0xFFC98A12);
    case 'lunch':
      return const Color(0xFF12938C);
    case 'dinner':
      return const Color(0xFFB8532C);
    case 'snack':
      return const Color(0xFF2F6FB0);
    case 'appetizer':
      return const Color(0xFF4C8A3F);
    case 'dessert':
      return const Color(0xFFB0477E);
    default:
      return const Color(0xFF8A6D3B);
  }
}

String _mealBlockEmoji(String type) {
  switch (type.toLowerCase()) {
    case 'breakfast':
      return '🌅';
    case 'lunch':
      return '☀️';
    case 'dinner':
      return '🌙';
    case 'appetizer':
      return '🥗';
    case 'dessert':
      return '🍰';
    case 'snack':
      return '🍪';
    default:
      return '🍽️';
  }
}

/// [minutes] after midnight of [base]'s day, as a time of day. Built from
/// the calendar fields: adding a Duration counts real hours, and on the day
/// the clocks change "7 PM" came out as 6 or 8 PM.
String _clock(DateTime base, int minutes) =>
    DateFormat.jm().format(DateTime(base.year, base.month, base.day, 0, minutes));

/// Whether a meal on [day] of [recipe] needs prep the day before (something
/// to thaw, soak or marinate, or hours ahead). Days that have passed say
/// nothing.
bool _needsPrep(WidgetRef ref, Recipe? recipe, DateTime day) {
  if (recipe == null) return false;
  if (day.isBefore(ref.watch(todayProvider))) return false;
  return ref.watch(recipePrepProvider(recipe.id)).valueOrNull?.isNotEmpty ?? false;
}

/// A planned meal, rendered under the hour it starts. Tap to edit, long-press
/// to multi-select, swipe to delete.
class _MealBlock extends ConsumerWidget {
  final MealPlanWithRecipe plan;
  final DateTime date;
  final VoidCallback onEdit;

  const _MealBlock({
    super.key,
    required this.plan,
    required this.date,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final r = plan.recipe;
    final title = r?.title ?? plan.mealPlan.name ?? plan.mealPlan.customMeal ?? l10n.meal;
    final color = resolveMealCardColor(
      plan.mealPlan.cardColor,
      context.appColors,
      _mealBlockColor(plan.mealPlan.mealType),
    );
    const onColor = Colors.white;

    final selectedIds = ref.watch(_plannerSelectionProvider);
    final selecting = selectedIds.isNotEmpty;
    final isSelected = selectedIds.contains(plan.mealPlan.id);
    final sel = ref.read(_plannerSelectionProvider.notifier);

    final base = DateTime(date.year, date.month, date.day);
    // Planned for a number other than the recipe's: say so instead of the
    // recipe's own servings.
    final people = plannedServingsToShow(plan.mealPlan, r);
    // The time stands beside the block, in the hour column.
    final subtitle = <String>[
      if (people != null) l10n.plannedServingsBadge(people) else ?servingsLabel(l10n, r?.servings),
    ].join(', ');
    final prep = _needsPrep(ref, r, base);

    return Padding(
      // Left inset aligns the card with the hour divider (8 ListView + 72 label).
      padding: const EdgeInsets.fromLTRB(80, 3, 4, 3),
      child: Dismissible(
        key: Key('tl_${plan.mealPlan.id}'),
        direction: selecting ? DismissDirection.none : DismissDirection.endToStart,
        onDismissed: (_) {
          // A swipe is easy to make by accident: offer it back. The snackbar
          // is shown first, while this card's context is still mounted.
          final dao = ref.read(mealPlanDaoProvider);
          final removed = plan.mealPlan;
          AppSnackbar.successWithAction(
            context,
            l10n.plannerMealRemoved,
            actionLabel: l10n.actionUndo,
            onAction: () => dao.restoreMealPlans([removed]),
          );
          dao.deleteMealPlan(removed.id);
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(color: theme.colorScheme.error, borderRadius: BorderRadius.circular(16)),
          child: Icon(Icons.delete, color: theme.colorScheme.onError),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (selecting) {
              sel.toggle(plan.mealPlan.id);
              return;
            }
            onEdit();
          },
          onLongPress: () {
            HapticFeedback.selectionClick();
            sel.add(plan.mealPlan.id);
          },
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
              border: isSelected ? Border.all(color: Colors.white, width: 2.5) : null,
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mealTypeLabel(l10n, plan.mealPlan.mealType),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: onColor,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 3),
                            // No Tooltip here: its long-press recognizer would
                            // win the gesture arena over the card's InkWell and
                            // swallow the long-press-to-select. The full title is
                            // reachable via the tile's open-recipe button / sheet.
                            Text(
                              normalizeTitle(title).title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: onColor,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                              ),
                            ),
                            if (subtitle.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Text(
                                subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 13,
                                  color: onColor,
                                ),
                              ),
                            ],
                            if (prep) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.schedule, size: 13, color: onColor.withValues(alpha: 0.9)),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      l10n.plannerPrepAhead,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: onColor.withValues(alpha: 0.9),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      AllergyMark(
                        recipeId: r?.id,
                        size: 18,
                        color: onColor,
                        padding: const EdgeInsets.only(left: 8),
                        tooltip: false,
                      ),
                      const SizedBox(width: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: r != null
                            ? SizedBox(
                                width: 58,
                                height: 58,
                                child: RecipeImage.thumbnail(
                                  imagePath: r.imagePath,
                                  recipeId: r.id,
                                  recipeName: r.title,
                                  course: r.courseId,
                                  category: r.categoryId,
                                  width: 58,
                                  height: 58,
                                ),
                              )
                            : Container(
                                width: 58,
                                height: 58,
                                color: Colors.white.withValues(alpha: 0.16),
                                alignment: Alignment.center,
                                child: Text(_mealBlockEmoji(plan.mealPlan.mealType),
                                    style: const TextStyle(fontSize: 24)),
                              ),
                      ),
                    ],
                  ),
                ),
                if (selecting)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black26),
                      child: Semantics(
                        selected: isSelected,
                        child: Icon(
                          isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                // Expanded quick-open zone: the right strip (the recipe image's
                // left edge to the card's right edge, ~1/4 of the card) jumps
                // straight to the recipe, so the whole image area is tappable,
                // not just the corner icon. The remaining ~3/4 still opens the
                // meal editor via the outer InkWell. During multi-select this
                // strip toggles/starts selection like the rest of the card.
                // Sits under the visible corner button below.
                if (r != null)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: 0,
                    // image (58) + card right padding (12).
                    width: 70,
                    // The corner button does the same and has a name.
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTap: () {
                        if (selecting) {
                          sel.toggle(plan.mealPlan.id);
                        } else {
                          context.push(plannedRecipeLocation(r.id, plan.mealPlan));
                        }
                      },
                      onLongPress: () {
                        HapticFeedback.selectionClick();
                        sel.add(plan.mealPlan.id);
                      },
                    ),
                  ),

                // Visible quick-open affordance (kept from the desktop makeover):
                // a corner icon so the tap target is discoverable. Rendered on
                // top of the strip zone; hidden during multi-select.
                if (!selecting && r != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: TapArea(
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.22),
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.push(plannedRecipeLocation(r.id, plan.mealPlan)),
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: Icon(Icons.open_in_new, color: onColor, size: 16, semanticLabel: l10n.shortcutOpenRecipe),
                          ),
                        ),
                      ),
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

// ============ EDIT MEAL SHEET ============

/// Default clock time for a meal type (used when a meal has no explicit time).
TimeOfDay _defaultMealTime(String type) {
  final minutes = usualMealMinutes(type);
  return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
}

/// Tapping a planned meal opens this. Leads with the recipe (tap the header to
/// open it), groups the actions under Schedule / Meal, shows each row's current
/// value, and lets the user recolour the card inline. Remove sits alone below a
/// divider. All colours resolve through [AppColors]; all labels are localised.
class _EditMealSheet extends ConsumerStatefulWidget {
  final MealPlanWithRecipe plan;
  final DateTime date;
  const _EditMealSheet({required this.plan, required this.date});

  @override
  ConsumerState<_EditMealSheet> createState() => _EditMealSheetState();
}

class _EditMealSheetState extends ConsumerState<_EditMealSheet> {
  /// Local mirror of the meal's card-colour key so the swatch selection and
  /// header tint update live (the planner card updates via the DB stream).
  String? _cardColorKey;

  /// Local mirror of how many people the meal is for (null = the recipe's own
  /// servings), so the stepper and header update as it changes.
  int? _servings;

  @override
  void initState() {
    super.initState();
    _cardColorKey = widget.plan.mealPlan.cardColor;
    _servings = widget.plan.mealPlan.servings;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(mealPlanDaoProvider);
    final mp = widget.plan.mealPlan;
    final r = widget.plan.recipe;
    final date = widget.date;
    final title = r?.title ?? mp.name ?? mp.customMeal ?? l10n.meal;
    final base = DateTime(date.year, date.month, date.day);
    final currentTod = mp.time != null
        ? TimeOfDay(hour: mp.time!.hour, minute: mp.time!.minute)
        : _defaultMealTime(mp.mealType);

    final autoColor = _mealBlockColor(mp.mealType);
    final resolvedColor = resolveMealCardColor(_cardColorKey, colors, autoColor);

    final isToday = calendarDaysBetween(ref.watch(todayProvider), base) == 0;
    final dateLabel = isToday ? l10n.today : DateFormat.MMMd(Localizations.localeOf(context).toString()).format(base);

    final people = normalizePlannedServings(_servings, r?.servings);
    final subtitle = <String>[
      mealTypeLabel(l10n, mp.mealType),
      currentTod.format(context),
      if (people != null) l10n.plannedServingsBadge(people) else ?servingsLabel(l10n, r?.servings),
    ].join(', ');

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: SheetPresentation.surfaceRadius(context),
      ),
      child: Material(type: MaterialType.transparency, child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              // Drag handle (sheet dismisses via scrim tap / swipe down).
              const SheetHandle(top: 0),
              const SizedBox(height: 8),

              // ── Header: whole row opens the recipe ──
              InkWell(
                onTap: r == null
                    ? null
                    : () {
                        Navigator.pop(context);
                        context.push(plannedRecipeLocation(r.id, mp.copyWith(servings: drift.Value(people))));
                      },
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: resolvedColor, width: 2),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: r != null
                              ? RecipeImage(
                                  imagePath: r.imagePath,
                                  recipeId: r.id,
                                  recipeName: r.title,
                                  course: r.courseId,
                                  category: r.categoryId,
                                  width: 44,
                                  height: 44,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: resolvedColor,
                                  alignment: Alignment.center,
                                  child: Text(
                                    _mealBlockEmoji(mp.mealType),
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: colors.textTertiary),
                            ),
                          ],
                        ),
                      ),
                      if (r != null) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.chevron_right, color: colors.textTertiary),
                      ],
                    ],
                  ),
                ),
              ),
              Divider(height: 1, color: colors.outline.withValues(alpha: 0.5)),

              // ── Schedule ──
              _sectionLabel(theme, colors, l10n.sectionSchedule),
              _row(
                colors,
                icon: Icons.schedule,
                label: l10n.changeTime,
                trailing: currentTod.format(context),
                onTap: () async {
                  final picked = await showTimePicker(
                      context: context, initialTime: currentTod);
                  if (picked == null || !context.mounted) return;
                  await dao.updateMealPlanTime(
                      mp.id,
                      DateTime(base.year, base.month, base.day, picked.hour,
                          picked.minute));
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              _row(
                colors,
                icon: Icons.calendar_today,
                label: l10n.plannerMoveToDate,
                trailing: dateLabel,
                onTap: () async {
                  final target = await pickPlannerDay(context, base);
                  if (target == null || !context.mounted) return;
                  final newTime = mp.time != null
                      ? DateTime(target.year, target.month, target.day,
                          mp.time!.hour, mp.time!.minute)
                      : null;
                  await dao.updateMealPlanSchedule(mp.id, target, newTime);
                  if (!context.mounted) return;
                  AppSnackbar.success(context,
                      l10n.plannerMealsMoved(DateFormat.MMMd(Localizations.localeOf(context).toString()).format(target)));
                  Navigator.pop(context);
                },
              ),

              _row(
                colors,
                icon: Icons.repeat_rounded,
                label: l10n.plannerRepeatWeekly,
                onTap: () async {
                  final batch = await repeatMealWeekly(context, ref, mp.copyWith(servings: drift.Value(_servings)));
                  if (batch == null || !context.mounted) return;
                  showPlannedBatch(context, batch);
                  Navigator.pop(context);
                },
              ),

              // ── Meal ──
              _sectionLabel(theme, colors, l10n.sectionMeal),
              _row(
                colors,
                icon: Icons.restaurant,
                label: l10n.plannerChangeMealType,
                trailing: mealTypeLabel(l10n, mp.mealType),
                onTap: () async {
                  final type = await _pickMealTypeSheet(context);
                  if (type == null || !context.mounted) return;
                  await dao.updateMealPlanType(mp.id, type);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              if (r != null) _servingsRow(theme, colors, l10n, mp.id, r.servings),
              _row(
                colors,
                icon: Icons.swap_horiz,
                label: l10n.replaceMeal,
                onTap: () async {
                  final newId = await _pickRecipeSheet(context, ref);
                  if (newId == null || !context.mounted) return;
                  await dao.updateMealPlanRecipe(mp.id, newId);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
              _colorRow(theme, colors, l10n, mp.id, dao, autoColor),

              const SizedBox(height: 6),
              Divider(height: 1, color: colors.outline.withValues(alpha: 0.5)),

              // ── Destructive ──
              _row(
                colors,
                icon: Icons.delete_outline,
                label: l10n.removeMeal,
                destructive: true,
                onTap: () async {
                  await dao.deleteMealPlan(mp.id);
                  if (!context.mounted) return;
                  AppSnackbar.successWithAction(
                    context,
                    l10n.plannerMealRemoved,
                    actionLabel: l10n.actionUndo,
                    onAction: () => dao.restoreMealPlans([mp]),
                  );
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      )),
    );
  }

  /// Quiet group label.
  Widget _sectionLabel(ThemeData theme, AppColors colors, String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
        child: Text(
          text,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  /// A standard action row: leading icon (textTertiary), label (textPrimary),
  /// optional trailing current value (textTertiary). Destructive rows use the
  /// destructive role for both icon and label.
  Widget _row(
    AppColors colors, {
    required IconData icon,
    required String label,
    String? trailing,
    bool destructive = false,
    VoidCallback? onTap,
  }) {
    final fg = destructive ? colors.destructive : colors.textPrimary;
    return ListTile(
      leading: Icon(icon, color: destructive ? colors.destructive : colors.textTertiary),
      title: Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w500)),
      trailing: trailing == null
          ? null
          : ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(trailing,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(color: colors.textTertiary, fontSize: 14)),
            ),
      onTap: onTap,
    );
  }

  /// Inline "how many people" row: the label, what the recipe serves as
  /// written, and the stepper. Each step saves at once (the planner card
  /// updates through the database stream); the recipe itself never changes.
  Widget _servingsRow(ThemeData theme, AppColors colors, AppLocalizations l10n,
      String mealId, String? recipeServings) {
    final asWritten = servingsLabel(l10n, recipeServings);
    // Large text: the stepper goes under its label.
    final large = textGrowth(context) > 1.2;
    final stepper = PlannedServingsStepper(
      value: _servings,
      recipeServings: recipeServings,
      onChanged: (v) {
        setState(() => _servings = v);
        ref.read(mealPlanDaoProvider).updateMealPlanServings(
            mealId, normalizePlannedServings(v, recipeServings));
      },
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      child: Row(
        children: [
          Icon(Icons.people_alt_outlined, color: colors.textTertiary),
          const SizedBox(width: 32),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.plannedServingsHeading,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w500),
                ),
                if (asWritten != null)
                  Text(
                    l10n.plannedServingsAsWritten(asWritten),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.textTertiary, fontSize: 12.5),
                  ),
                if (large) FittedBox(fit: BoxFit.scaleDown, child: stepper),
              ],
            ),
          ),
          if (!large) ...[const SizedBox(width: 8), stepper],
        ],
      ),
    );
  }

  /// Inline card-colour row: label + a row of theme-derived preset swatches,
  /// plus a "+" that opens the custom picker. Tapping applies instantly,
  /// persists, and (via setState) updates the header tint live.
  Widget _colorRow(ThemeData theme, AppColors colors, AppLocalizations l10n,
      String mealId, dynamic dao, Color autoColor) {
    final presets = mealColorPresets(colors);
    final selKey = _cardColorKey;
    final isCustom = selKey != null && selKey.startsWith('custom:');
    final customColor =
        isCustom ? resolveMealCardColor(selKey, colors, autoColor) : null;

    void apply(String? key) {
      setState(() => _cardColorKey = key);
      dao.updateMealPlanCardColor(mealId, key);
    }

    Widget dot({required Color? fill, required bool selected, required String label, Widget? child, VoidCallback? onTap}) {
      return Clickable(
        onTap: onTap,
        semanticLabel: label,
        selected: selected,
        focusRadius: BorderRadius.circular(14),
        builder: (context, _) => Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: fill ?? Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? colors.textPrimary : colors.outline,
                width: selected ? 2 : (fill == null ? 1.5 : 0),
              ),
            ),
            child: child,
          ),
        ),
      );
    }

    final swatches = <Widget>[
      for (final s in presets)
        if (s.isAuto)
          Tooltip(
            message: l10n.mealColorAuto,
            child: dot(
              label: l10n.mealColorAuto,
              fill: autoColor,
              selected: selKey == null || selKey == 'auto',
              // Auto shows the meal-type colour with a reset glyph. White reads
              // on every meal-type hue (all mid-tone) — an on-fill exception.
              child: const Icon(Icons.refresh, size: 13, color: Colors.white),
              onTap: () => apply(null),
            ),
          )
        else
          dot(
            label: l10n.colorPosition(presets.indexOf(s) + 1, presets.length),
            fill: s.color,
            selected: selKey == s.key,
            onTap: () => apply(s.key),
          ),
      // "+" custom picker (shows the picked colour once chosen).
      dot(
        label: l10n.colorPickerTitle,
        fill: isCustom ? customColor : null,
        selected: isCustom,
        child: isCustom
            ? null
            : Icon(Icons.add, size: 14, color: colors.textTertiary),
        onTap: () async {
          final picked = await showColorPickerDialog(
            context,
            initialColor: resolveMealCardColor(_cardColorKey, colors, autoColor),
            title: l10n.cardColor,
          );
          if (picked == null) return;
          apply(customColorKey(picked));
        },
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      child: Row(
        children: [
          Icon(Icons.palette_outlined, color: colors.textTertiary),
          const SizedBox(width: 32),
          Expanded(
            child: Text(
              l10n.cardColor,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          ...swatches,
        ],
      ),
    );
  }
}

/// Bottom-sheet meal-type chooser used by the edit sheet.
Future<String?> _pickMealTypeSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return Responsive.showAdaptiveSheet<String>(
    context,
    isScrollControlled: false,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          const SheetHandle(top: 0),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.plannerChangeMealType, style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          ),
          for (final (mt, emoji) in _plannerMealTypes)
            ListTile(
              leading: Text(emoji, style: const TextStyle(fontSize: 22)),
              title: Text(mealTypeLabel(l10n, mt)),
              onTap: () => Navigator.pop(ctx, mt),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Every recipe that matches [query], best first; all of them A to Z while
/// nothing is typed. Null until they are read.
List<Recipe>? _recipesToPlan(WidgetRef ref, String query) {
  final docs = ref.watch(recipeSearchIndexProvider).valueOrNull;
  if (docs == null) return null;
  final ranked = RecipeQuery(query).rank(
    docs,
    tieBreak: (a, b) => a.recipe.title.toLowerCase().compareTo(b.recipe.title.toLowerCase()),
  );
  return [for (final d in ranked) d.recipe];
}

/// Bottom-sheet recipe picker used by "Replace meal"; returns the chosen id.
Future<String?> _pickRecipeSheet(BuildContext context, WidgetRef ref) {
  return Responsive.showAdaptiveSheet<String>(
    context,
    isScrollControlled: true,
    builder: (ctx) => const _RecipePickerSheet(),
  );
}

class _RecipePickerSheet extends ConsumerStatefulWidget {
  const _RecipePickerSheet();

  @override
  ConsumerState<_RecipePickerSheet> createState() => _RecipePickerSheetState();
}

class _RecipePickerSheetState extends ConsumerState<_RecipePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: SheetPresentation.surfaceRadius(context),
      ),
      child: Material(type: MaterialType.transparency, child: Column(
        children: [
          const SizedBox(height: 12),
          const SheetHandle(top: 0),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchRecipes,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Consumer(
              builder: (context, ref, _) {
                final recipes = _recipesToPlan(ref, _query);
                if (recipes == null) return const Center(child: CircularProgressIndicator());
                if (recipes.isEmpty) {
                  return Center(
                    child: Text(
                      _query.isEmpty ? l10n.noRecipesYet : l10n.noRecipesFound,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: recipes.length,
                  itemBuilder: (context, index) {
                    final recipe = recipes[index];
                    return _RecipeSelectTile(recipe: recipe, onTap: () => Navigator.pop(context, recipe.id));
                  },
                );
              },
            ),
          ),
        ],
      )),
    );
  }
}

// ============ ADD MEAL SHEET ============

class _AddMealSheet extends ConsumerStatefulWidget {
  final DateTime date;
  final TimeOfDay? initialTime;

  const _AddMealSheet({required this.date, this.initialTime});

  @override
  ConsumerState<_AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends ConsumerState<_AddMealSheet> {
  late String _selectedMealType;
  String _searchQuery = '';
  TimeOfDay? _selectedTime;

  /// How many people the meal is for; null = whichever recipe is picked's own
  /// servings. Starts at the household's usual number when one is set.
  int? _servings;

  @override
  void initState() {
    super.initState();
    // When launched from a specific hour's "+", default the time to that hour
    // and pick a fitting meal type; otherwise start on Dinner with no set time.
    if (widget.initialTime != null) {
      _selectedTime = widget.initialTime;
      _selectedMealType = _mealTypeForHour(widget.initialTime!.hour);
    } else {
      _selectedMealType = 'Dinner';
    }
    final household = ref.read(settingsProvider).householdServings;
    if (household > 0) _servings = household;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context)!;
    final dayName = DateFormat.EEEE(locale).format(widget.date);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: SheetPresentation.surfaceRadius(context),
      ),
      child: Material(type: MaterialType.transparency, child: LayoutBuilder(builder: (context, box) => Column(
        children: [
          const SizedBox(height: 12),
          const SheetHandle(top: 0),

          // Header. With large text it scrolls, so the recipes keep their room.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: math.max(120, box.maxHeight - 160)),
            child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.addToDay(dayName),
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Meal type chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MealTypeChip(emoji: '🌅', label: l10n.mealTypeBreakfast, isSelected: _selectedMealType == 'Breakfast', onTap: () => setState(() => _selectedMealType = 'Breakfast')),
                    _MealTypeChip(emoji: '☀️', label: l10n.mealTypeLunch, isSelected: _selectedMealType == 'Lunch', onTap: () => setState(() => _selectedMealType = 'Lunch')),
                    _MealTypeChip(emoji: '🌙', label: l10n.mealTypeDinner, isSelected: _selectedMealType == 'Dinner', onTap: () => setState(() => _selectedMealType = 'Dinner')),
                    _MealTypeChip(emoji: '🥗', label: l10n.mealTypeAppetizer, isSelected: _selectedMealType == 'Appetizer', onTap: () => setState(() => _selectedMealType = 'Appetizer')),
                    _MealTypeChip(emoji: '🍰', label: l10n.mealTypeDessert, isSelected: _selectedMealType == 'Dessert', onTap: () => setState(() => _selectedMealType = 'Dessert')),
                    _MealTypeChip(emoji: '🍪', label: l10n.mealTypeSnack, isSelected: _selectedMealType == 'Snack', onTap: () => setState(() => _selectedMealType = 'Snack')),
                  ],
                ),

                const SizedBox(height: 10),

                // Optional time — sets MealPlans.time so the day-view timeline
                // places this meal precisely (otherwise it uses a default slot).
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _selectedTime ?? _defaultMealTime(_selectedMealType),
                      );
                      if (picked != null && mounted) setState(() => _selectedTime = picked);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedTime != null ? context.appColors.accent : theme.colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.schedule, size: 16, color: _selectedTime != null ? context.appColors.onAccent : theme.colorScheme.onSurface),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _selectedTime != null ? _selectedTime!.format(context) : AppLocalizations.of(context)!.plannerSetTime,
                              style: TextStyle(
                                color: _selectedTime != null ? context.appColors.onAccent : theme.colorScheme.onSurface,
                                fontWeight: _selectedTime != null ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                          if (_selectedTime != null) ...[
                            const SizedBox(width: 8),
                            Clickable(
                              onTap: () => setState(() => _selectedTime = null),
                              tooltip: AppLocalizations.of(context)!.plannerClearTime,
                              builder: (context, _) => Icon(Icons.close, size: 15, color: context.appColors.onAccent),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // How many people: applies to whichever recipe is picked
                // below; left alone it follows that recipe's own servings.
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PlannedServingsStepper(
                      value: _servings,
                      recipeServings: null,
                      onChanged: (v) => setState(() => _servings = v),
                    ),
                    PlannedServingsUsualAction(
                      shown: _servings,
                      household: ref.watch(settingsProvider.select((s) => s.householdServings)),
                      onSave: (n) => ref.read(settingsProvider.notifier).setHouseholdServings(n),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Search
                TextField(
                  decoration: InputDecoration(
                    hintText: l10n.searchRecipes,
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ],
            ),
          )),

          const Divider(height: 1),

          // Recipe list
          Expanded(
            child: Consumer(
              builder: (context, ref, _) {
                final recipes = _recipesToPlan(ref, _searchQuery);
                if (recipes == null) return const Center(child: CircularProgressIndicator());

                if (recipes.isEmpty) {
                  return Center(
                    child: Text(
                      _searchQuery.isEmpty ? l10n.noRecipesYet : l10n.noRecipesFound,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                    ),
                  );
                }

                // Deciding dinner: a few suggestions for this day above the
                // full list, each with the reason it was picked.
                final suggest = _searchQuery.isEmpty && _selectedMealType == 'Dinner';
                final lead = suggest ? 1 : 0;
                return ListView.builder(
                  itemCount: recipes.length + lead,
                  itemBuilder: (context, index) {
                    if (index < lead) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 4),
                        child: DinnerSuggestionsSection(
                          day: DateTime(widget.date.year, widget.date.month, widget.date.day),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          tileWidth: 148,
                          headerBuilder: (context, onShuffle) => Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 8, 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.dinnerPlannerSuggestions,
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                TextButton(
                                  onPressed: onShuffle,
                                  style: TextButton.styleFrom(foregroundColor: context.appColors.accentText),
                                  child: Text(l10n.dinnerShowOthers),
                                ),
                              ],
                            ),
                          ),
                          onPick: (s) => _addRecipeToMealPlan(s.recipe.recipe),
                        ),
                      );
                    }
                    final recipe = recipes[index - lead];
                    return _RecipeSelectTile(
                      recipe: recipe,
                      onTap: () => _addRecipeToMealPlan(recipe),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ))),
    );
  }

  void _addRecipeToMealPlan(Recipe recipe) async {
    final mealPlanDao = ref.read(mealPlanDaoProvider);
    final id = 'meal_${DateTime.now().millisecondsSinceEpoch}';

    final DateTime? time = _selectedTime == null
        ? null
        : DateTime(widget.date.year, widget.date.month, widget.date.day,
            _selectedTime!.hour, _selectedTime!.minute);
    await mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
      id: id,
      date: widget.date,
      mealType: drift.Value(_selectedMealType),
      recipeId: drift.Value(recipe.id),
      time: drift.Value(time),
      servings: drift.Value(normalizePlannedServings(_servings, recipe.servings)),
    ));

    if (mounted) {
      Navigator.pop(context);
      AppSnackbar.success(context, AppLocalizations.of(context)!.plannerMealAdded(recipe.title, mealTypeLabel(AppLocalizations.of(context)!, _selectedMealType)));
    }
  }
}

// ============ MEAL TYPE CHIP ============

class _MealTypeChip extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MealTypeChip({
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Clickable(
      onTap: onTap,
      selected: isSelected,
      focusRadius: BorderRadius.circular(20),
      builder: (context, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? context.appColors.accent : theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? context.appColors.onAccent : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============ RECIPE SELECT TILE ============

class _RecipeSelectTile extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const _RecipeSelectTile({required this.recipe, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 56,
          height: 56,
          child: RecipeImage.thumbnail(
            imagePath: recipe.imagePath,
            recipeId: recipe.id,
            recipeName: recipe.title,
            course: recipe.courseId,
            category: recipe.categoryId,
            width: 56,
            height: 56,
          ),
        ),
      ),
      title: Tooltip(
        message: recipe.title,
        child: Text(normalizeTitle(recipe.title).title,
            maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
      subtitle: Text(
        [
          if (recipe.prepTimeMinutes != null) '${recipe.prepTimeMinutes}${l10n.minutesPrepSuffix}',
          if (recipe.cookTimeMinutes != null) '${recipe.cookTimeMinutes}${l10n.minutesCookSuffix}',
        ].join(' • '),
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
      ),
      trailing: Icon(Icons.add_circle_outline, color: context.appColors.accentText),
      onTap: onTap,
    );
  }
}
