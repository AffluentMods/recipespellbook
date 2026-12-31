// © 2026 Affluent Labs LLC. All rights reserved.

part of 'planner_screen.dart';

// ═══════════════════════════════════════════════════════════════════
// DESKTOP PLANNER - Kitchen Table layout (Step 5)
// Left recipe shelf, By meal (default), By time, Month views,
// drag-and-drop with full right-click / keyboard equivalents,
// and week summary + Print + Add week to shopping list footer.
// ═══════════════════════════════════════════════════════════════════

/// Desktop planner views. [byMeal] is the default first view on desktop.
enum DesktopPlannerView { byMeal, byTime, month, day }

/// Optional test hook to intercept the desktop planner Print action without
/// opening a native OS print dialog in widget tests.
@visibleForTesting
Future<void> Function(DateTime weekStart, List<MealPlanWithRecipe> meals)?
    debugPlannerPrintHook;

const Duration _kPlannerUndoDuration = Duration(seconds: 6);

/// The three primary rows shown in the "By meal" grid.
const List<String> _kPrimaryMealSlots = ['Breakfast', 'Lunch', 'Dinner'];

/// Maps any stored meal type into one of the three primary "By meal" rows so
/// Snacks, Appetizers, and Desserts are always visible on the grid.
String _primarySlotFor(String mealType) {
  switch (mealType.toLowerCase()) {
    case 'breakfast':
      return 'Breakfast';
    case 'lunch':
    case 'snack':
    case 'appetizer':
      return 'Lunch';
    default:
      return 'Dinner';
  }
}

/// Payload carried while dragging either a recipe from the left shelf or an
/// existing planned meal on the board.
class _PlannerDragPayload {
  final Recipe? recipe;
  final MealPlanWithRecipe? existing;

  const _PlannerDragPayload.recipe(Recipe this.recipe) : existing = null;
  const _PlannerDragPayload.meal(MealPlanWithRecipe this.existing)
      : recipe = null;
}

/// Builds a clean printable PDF of the week's meal plan, grouped day by day.
@visibleForTesting
Future<pw.Document> buildPlannerWeekPdf({
  required DateTime weekStart,
  required List<MealPlanWithRecipe> meals,
  required AppLocalizations l10n,
  required String locale,
}) async {
  final range = plannerWeekRange(l10n, locale, weekStart);
  final days = List.generate(7, (i) => addDays(weekStart, i));
  final byDay = <DateTime, List<MealPlanWithRecipe>>{};
  for (final m in meals) {
    final key = DateTime(m.mealPlan.date.year, m.mealPlan.date.month, m.mealPlan.date.day);
    byDay.putIfAbsent(key, () => []).add(m);
  }

  final buf = StringBuffer()
    ..writeln(l10n.plannerTitle)
    ..writeln(range)
    ..writeln(l10n.plannerNoMeals);
  for (final d in days) {
    buf.writeln(DateFormat.MMMMEEEEd(locale).format(d));
    for (final m in byDay[d] ?? const <MealPlanWithRecipe>[]) {
      buf.writeln(mealTypeLabel(l10n, m.mealPlan.mealType));
      buf.writeln(m.recipe?.title ?? m.mealPlan.name ?? m.mealPlan.customMeal ?? l10n.meal);
    }
  }

  final theme = await PdfFonts.themeFor(
    buf.toString(),
    languageCode: l10n.localeName,
  );
  final pdf = pw.Document(theme: theme);

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.letter,
      margin: const pw.EdgeInsets.all(36),
      header: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Expanded(
                child: pw.Text(
                  stripPdfEmoji(range),
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Text(
                stripPdfEmoji(l10n.plannerMealCount(meals.length)),
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Divider(thickness: 0.8, color: PdfColors.grey400),
          pw.SizedBox(height: 8),
        ],
      ),
      build: (ctx) => [
        for (final day in days) ...[
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 8, bottom: 4),
            child: pw.Text(
              stripPdfEmoji(DateFormat.MMMMEEEEd(locale).format(day)),
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
          ),
          if ((byDay[day] ?? const []).isEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 8, bottom: 4),
              child: pw.Text(
                stripPdfEmoji(l10n.plannerNoMeals),
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              ),
            )
          else
            for (final m in byDay[day]!)
              pw.Padding(
                padding: const pw.EdgeInsets.only(left: 8, bottom: 3),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.SizedBox(
                      width: 84,
                      child: pw.Text(
                        stripPdfEmoji(mealTypeLabel(l10n, m.mealPlan.mealType)),
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Text(
                        stripPdfEmoji(
                          normalizeTitle(
                            m.recipe?.title ??
                                m.mealPlan.name ??
                                m.mealPlan.customMeal ??
                                l10n.meal,
                          ).title,
                        ),
                        style: const pw.TextStyle(fontSize: 10.5),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ],
    ),
  );
  return pdf;
}

class _DesktopPlannerView extends ConsumerStatefulWidget {
  final DateTime selectedDate;
  final DateTime weekStart;
  final DateTime monthAnchor;
  final DesktopPlannerView view;
  final ValueChanged<DesktopPlannerView> onViewChanged;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final VoidCallback onPickDate;
  final VoidCallback onMoreOptions;
  final void Function(DateTime date, {String? mealType, TimeOfDay? initialTime}) onAddMeal;
  final void Function(MealPlanWithRecipe plan, DateTime date) onEditMeal;

  const _DesktopPlannerView({
    required this.selectedDate,
    required this.weekStart,
    required this.monthAnchor,
    required this.view,
    required this.onViewChanged,
    required this.onSelectDate,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
    required this.onPickDate,
    required this.onMoreOptions,
    required this.onAddMeal,
    required this.onEditMeal,
  });

  @override
  ConsumerState<_DesktopPlannerView> createState() => _DesktopPlannerViewState();
}

class _DesktopPlannerViewState extends ConsumerState<_DesktopPlannerView> {
  final TextEditingController _shelfSearchController = TextEditingController();
  String _shelfQuery = '';
  bool _printing = false;

  @override
  void dispose() {
    _shelfSearchController.dispose();
    super.dispose();
  }

  double _shelfWidthFor(double windowWidth) {
    if (windowWidth >= 1800) return 340;
    if (windowWidth >= 1180) return 232;
    return 200;
  }

  /// Drops a recipe from the shelf onto [day] / [mealType], creating a new
  /// meal plan with a 6-second Undo snackbar.
  Future<void> _scheduleDroppedRecipe(
    Recipe recipe,
    DateTime day, {
    required String mealType,
    int? hour,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(mealPlanDaoProvider);
    final normalizedDay = DateTime(day.year, day.month, day.day);
    final id = 'mp_${DateTime.now().microsecondsSinceEpoch}';
    final defaultMinutes = hour != null ? hour * 60 : usualMealMinutes(mealType);
    final time = DateTime(
      normalizedDay.year,
      normalizedDay.month,
      normalizedDay.day,
      defaultMinutes ~/ 60,
      defaultMinutes % 60,
    );
    final household = ref.read(settingsProvider).householdServings;
    final plannedServings = household > 0
        ? normalizePlannedServings(household, recipe.servings)
        : null;

    await dao.insertMealPlan(
      MealPlansCompanion.insert(
        id: id,
        date: normalizedDay,
        mealType: drift.Value(mealType),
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
        mealTypeLabel(l10n, mealType),
      ),
      actionLabel: l10n.actionUndo,
      duration: _kPlannerUndoDuration,
      onAction: () => dao.deleteMealPlan(id),
    );
  }

  /// Moves an existing planned meal to [targetDay] and optional [targetMealType]
  /// / [targetHour], offering a 6-second Undo snackbar.
  Future<void> _moveMeal(
    MealPlanWithRecipe plan,
    DateTime targetDay, {
    String? targetMealType,
    int? targetHour,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final dao = ref.read(mealPlanDaoProvider);
    final orig = plan.mealPlan;
    final origDay = DateTime(orig.date.year, orig.date.month, orig.date.day);
    final destDay = DateTime(targetDay.year, targetDay.month, targetDay.day);
    final destMealType = targetMealType ?? orig.mealType;

    DateTime? destTime;
    if (targetHour != null) {
      destTime = DateTime(destDay.year, destDay.month, destDay.day, targetHour, 0);
    } else if (targetMealType != null &&
        targetMealType.toLowerCase() != orig.mealType.toLowerCase()) {
      final mins = usualMealMinutes(destMealType);
      destTime = DateTime(destDay.year, destDay.month, destDay.day, mins ~/ 60, mins % 60);
    } else if (orig.time != null) {
      destTime = DateTime(
        destDay.year,
        destDay.month,
        destDay.day,
        orig.time!.hour,
        orig.time!.minute,
      );
    }

    if (origDay == destDay &&
        orig.mealType.toLowerCase() == destMealType.toLowerCase() &&
        orig.time == destTime) {
      return;
    }

    await dao.updateMealPlanSchedule(orig.id, destDay, destTime);
    if (orig.mealType != destMealType) {
      await dao.updateMealPlanType(orig.id, destMealType);
    }
    if (!mounted) return;
    AppSnackbar.successWithAction(
      context,
      l10n.plannerMealsMoved(DateFormat.MMMd(locale).format(destDay)),
      actionLabel: l10n.actionUndo,
      duration: _kPlannerUndoDuration,
      onAction: () async {
        await dao.updateMealPlanSchedule(orig.id, origDay, orig.time);
        if (orig.mealType != destMealType) {
          await dao.updateMealPlanType(orig.id, orig.mealType);
        }
      },
    );
  }

  /// Removes a planned meal immediately with a 6-second Undo snackbar.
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
      duration: _kPlannerUndoDuration,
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
    await _moveMeal(plan, picked);
  }

  Future<void> _handleDrop(
    _PlannerDragPayload payload,
    DateTime day, {
    String? mealType,
    int? hour,
  }) async {
    if (payload.recipe != null) {
      final resolvedType = mealType ??
          (hour != null ? _mealTypeForHour(hour) : 'Dinner');
      await _scheduleDroppedRecipe(
        payload.recipe!,
        day,
        mealType: resolvedType,
        hour: hour,
      );
    } else if (payload.existing != null) {
      // Dropping an existing meal horizontally onto a By meal row that owns
      // the same primary slot (e.g. Snack or Appetizer onto Lunch, Dessert
      // onto Dinner) keeps its exact mealType and clock time.
      final origType = payload.existing!.mealPlan.mealType;
      final resolvedTargetMealType = (mealType != null &&
              _primarySlotFor(origType) == _primarySlotFor(mealType))
          ? null
          : mealType;
      await _moveMeal(
        payload.existing!,
        day,
        targetMealType: resolvedTargetMealType,
        targetHour: hour,
      );
    }
  }

  Future<void> _addWeekToShoppingList() async {
    final l10n = AppLocalizations.of(context)!;
    final dao = ref.read(mealPlanDaoProvider);
    final weekEnd = addDays(widget.weekStart, 7);
    final meals = await dao.getMealPlansWithRecipesInRange(widget.weekStart, weekEnd);
    if (!mounted) return;
    if (!meals.any((m) => m.recipe != null)) {
      AppSnackbar.info(context, l10n.noRecipesPlannedThisWeek);
      return;
    }
    launchShoppingListGeneratorFromMealPlan(
      context,
      ref,
      meals: meals,
    );
  }

  Future<void> _printWeek(List<MealPlanWithRecipe> meals) async {
    if (_printing) return;
    setState(() => _printing = true);
    try {
      final hook = debugPlannerPrintHook;
      if (hook != null) {
        await hook(widget.weekStart, meals);
        return;
      }
      final l10n = AppLocalizations.of(context)!;
      final locale = Localizations.localeOf(context).toString();
      final pdf = await buildPlannerWeekPdf(
        weekStart: widget.weekStart,
        meals: meals,
        l10n: l10n,
        locale: locale,
      );
      if (!mounted) return;
      final bytes = await pdf.save();
      await Printing.layoutPdf(
        name: plannerWeekRange(l10n, locale, widget.weekStart),
        onLayout: (_) async => bytes,
      );
    } catch (e) {
      if (mounted) {
        AppSnackbar.error(
          context,
          friendlyError(AppLocalizations.of(context)!, e),
        );
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  List<ContextMenuItem> _mealContextItems(
    BuildContext context,
    MealPlanWithRecipe plan,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final recipe = plan.recipe;
    final currentSlot = _primarySlotFor(plan.mealPlan.mealType);

    return [
      if (recipe != null)
        ContextMenuItem(
          icon: Icons.open_in_new_rounded,
          label: l10n.plannerOpenRecipe,
          onTap: () => context.push(plannedRecipeLocation(recipe.id, plan.mealPlan)),
        ),
      ContextMenuItem(
        icon: Icons.people_outline_rounded,
        label: l10n.plannerChangeServings,
        onTap: () => widget.onEditMeal(plan, plan.mealPlan.date),
      ),
      ContextMenuItem(
        icon: Icons.calendar_today_outlined,
        label: l10n.plannerMoveToDate,
        onTap: () => _moveMealViaDatePicker(plan),
      ),
      for (final slot in _kPrimaryMealSlots)
        if (slot != currentSlot)
          ContextMenuItem(
            icon: Icons.swap_vert_rounded,
            label: l10n.plannerMoveToMeal(mealTypeLabel(l10n, slot)),
            onTap: () => _moveMeal(plan, plan.mealPlan.date, targetMealType: slot),
          ),
      ContextMenuItem(
        icon: Icons.edit_outlined,
        label: l10n.actionEdit,
        onTap: () => widget.onEditMeal(plan, plan.mealPlan.date),
      ),
      ContextMenuItem(
        icon: Icons.delete_outline_rounded,
        label: l10n.removeMeal,
        isDestructive: true,
        onTap: () => _removeMeal(plan),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final shelfWidth = _shelfWidthFor(windowWidth);
    final isWide = windowWidth >= 1800;

    final weekStart = widget.weekStart;
    final weekEnd = addDays(weekStart, 7);
    final weekMealsAsync = ref.watch(
      mealPlansForRangeProvider((start: weekStart, end: weekEnd)),
    );
    final weekMeals = weekMealsAsync.valueOrNull ?? const <MealPlanWithRecipe>[];

    return ColoredBox(
      color: c.desktopPage,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: shelfWidth,
            child: _DesktopRecipeShelf(
              controller: _shelfSearchController,
              query: _shelfQuery,
              isWide: isWide,
              onQueryChanged: (v) => setState(() => _shelfQuery = v),
              onQuickSchedule: (recipe) => showAddToMealPlanSheet(
                context,
                ref,
                recipe.id,
                recipe.title,
                courseId: recipe.courseId,
                recipeServings: recipe.servings,
              ),
            ),
          ),
          VerticalDivider(width: 1, thickness: 1, color: c.hairline),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DesktopPlannerHeader(
                  selectedDate: widget.selectedDate,
                  weekStart: widget.weekStart,
                  monthAnchor: widget.monthAnchor,
                  view: widget.view,
                  isWide: isWide,
                  onViewChanged: widget.onViewChanged,
                  onPickDate: widget.onPickDate,
                  onPrev: widget.onPrev,
                  onNext: widget.onNext,
                  onToday: widget.onToday,
                  onMoreOptions: widget.onMoreOptions,
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 28 : 20),
                    child: _buildBoardBody(
                      context,
                      l10n,
                      weekMealsAsync: weekMealsAsync,
                      isWide: isWide,
                      windowWidth: windowWidth,
                    ),
                  ),
                ),
                _DesktopPlannerFooter(
                  weekMealCount: weekMeals.length,
                  isWide: isWide,
                  printing: _printing,
                  onPrint: () => _printWeek(weekMeals),
                  onAddWeekToShopping: _addWeekToShoppingList,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoardBody(
    BuildContext context,
    AppLocalizations l10n, {
    required AsyncValue<List<MealPlanWithRecipe>> weekMealsAsync,
    required bool isWide,
    required double windowWidth,
  }) {
    final weekDates = List.generate(7, (i) => addDays(widget.weekStart, i));

    switch (widget.view) {
      case DesktopPlannerView.byMeal:
        return weekMealsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Text(friendlyError(l10n, e, what: l10n.errorLoadingMeals)),
          ),
          data: (meals) => _DesktopByMealGrid(
            weekDates: weekDates,
            meals: meals,
            isWide: isWide,
            showFullWeekday: windowWidth >= 1700,
            onDrop: _handleDrop,
            onAddSlot: (date, mealType) =>
                widget.onAddMeal(date, mealType: mealType),
            onEditMeal: (plan) => widget.onEditMeal(plan, plan.mealPlan.date),
            onSelectDay: widget.onSelectDate,
            contextItemsFor: (plan) => _mealContextItems(context, plan),
          ),
        );

      case DesktopPlannerView.byTime:
        return weekMealsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Text(friendlyError(l10n, e, what: l10n.errorLoadingMeals)),
          ),
          data: (meals) => _DesktopByTimeGrid(
            weekDates: weekDates,
            meals: meals,
            isWide: isWide,
            showFullWeekday: windowWidth >= 1700,
            onDrop: _handleDrop,
            onAddAt: (date, hour) => widget.onAddMeal(
              date,
              initialTime: TimeOfDay(hour: hour, minute: 0),
            ),
            onEditMeal: (plan) => widget.onEditMeal(plan, plan.mealPlan.date),
            onSelectDay: widget.onSelectDate,
            contextItemsFor: (plan) => _mealContextItems(context, plan),
          ),
        );

      case DesktopPlannerView.month:
        return _DesktopMonthGrid(
          monthAnchor: widget.monthAnchor,
          selectedDate: widget.selectedDate,
          isWide: isWide,
          onDrop: _handleDrop,
          onAddMeal: (date) => widget.onAddMeal(date),
          onSelectDay: widget.onSelectDate,
          onEditMeal: (plan) => widget.onEditMeal(plan, plan.mealPlan.date),
          contextItemsFor: (plan) => _mealContextItems(context, plan),
        );

      case DesktopPlannerView.day:
        final dayMealsAsync =
            ref.watch(mealPlansForDateProvider(widget.selectedDate));
        return Container(
          decoration: BoxDecoration(
            color: context.appColors.desktopWell,
            borderRadius: Radii.xlAll,
          ),
          clipBehavior: Clip.antiAlias,
          child: dayMealsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Text(friendlyError(l10n, e, what: l10n.errorLoadingMeals)),
            ),
            data: (plans) => _DayTimeline(
              plans: plans,
              date: widget.selectedDate,
              onAddAt: (t) => widget.onAddMeal(widget.selectedDate, initialTime: t),
              onEditMeal: (p) => widget.onEditMeal(p, widget.selectedDate),
            ),
          ),
        );
    }
  }
}

// ============ LEFT RECIPE SHELF ============

class _DesktopRecipeShelf extends ConsumerWidget {
  final TextEditingController controller;
  final String query;
  final bool isWide;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<Recipe> onQuickSchedule;

  const _DesktopRecipeShelf({
    required this.controller,
    required this.query,
    required this.isWide,
    required this.onQueryChanged,
    required this.onQuickSchedule,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final docs = ref.watch(recipeSearchIndexProvider).valueOrNull;
    final pairs = ref.watch(recipePairsProvider).valueOrNull ?? const {};

    List<Recipe>? recipes;
    if (docs != null) {
      final ranked = RecipeQuery(query).rank(
        docs,
        tieBreak: (a, b) {
          if (a.recipe.isFavorite != b.recipe.isFavorite) {
            return a.recipe.isFavorite ? -1 : 1;
          }
          return a.recipe.title
              .toLowerCase()
              .compareTo(b.recipe.title.toLowerCase());
        },
      );
      recipes = [for (final d in ranked) d.recipe];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
          child: Text(
            l10n.recipesTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: isWide ? 21 : 19,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: SizedBox(
            height: 36 + (textGrowth(context) - 1.0) * 18,
            child: TextField(
              key: const ValueKey('planner-shelf-search'),
              controller: controller,
              onChanged: onQueryChanged,
              style: TextStyle(fontSize: 13.5, color: c.textPrimary),
              decoration: InputDecoration(
                hintText: l10n.plannerFindRecipe,
                hintStyle: TextStyle(fontSize: 13.5, color: c.textTertiary),
                prefixIcon: Icon(Icons.search_rounded, size: 18, color: c.textTertiary),
                prefixIconConstraints: const BoxConstraints(minWidth: 34),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 16),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                        onPressed: () {
                          controller.clear();
                          onQueryChanged('');
                        },
                      ),
                filled: true,
                fillColor: c.desktopWell,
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
        ),
        Expanded(
          child: recipes == null
              ? const Center(child: CircularProgressIndicator())
              : recipes.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        query.isEmpty ? l10n.noRecipesYet : l10n.noRecipesFound,
                        style: TextStyle(fontSize: 13, color: c.textTertiary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                      itemCount: recipes.length,
                      itemBuilder: (context, index) {
                        final recipe = recipes![index];
                        final pair = pairs[recipe.id];
                        return _ShelfRecipeRow(
                          key: ValueKey('shelf-recipe-${recipe.id}'),
                          recipe: recipe,
                          pairRole: pair?.role,
                          isWide: isWide,
                          onOpenRecipe: () => context.push('/recipe/${recipe.id}'),
                          onAddToDay: () => onQuickSchedule(recipe),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _ShelfRecipeRow extends StatelessWidget {
  final Recipe recipe;
  final PairRole? pairRole;
  final bool isWide;
  final VoidCallback onOpenRecipe;
  final VoidCallback onAddToDay;

  const _ShelfRecipeRow({
    super.key,
    required this.recipe,
    required this.pairRole,
    required this.isWide,
    required this.onOpenRecipe,
    required this.onAddToDay,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final thumbSize = isWide ? 50.0 : 40.0;
    final duration = formatTotalDuration(
      l10n,
      recipe.prepTimeMinutes,
      recipe.cookTimeMinutes,
    ) ?? '';
    final cleanTitle = normalizeTitle(recipe.title).title;

    final rowContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: Radii.mdAll,
            child: SizedBox(
              width: thumbSize,
              height: thumbSize,
              child: RecipeImage.thumbnail(
                imagePath: recipe.imagePath,
                recipeId: recipe.id,
                recipeName: recipe.title,
                course: recipe.courseId,
                category: recipe.categoryId,
                width: thumbSize,
                height: thumbSize,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  cleanTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isWide ? 14.5 : 13.5,
                    height: 1.22,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                if (pairRole != null || duration.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  VersionMetaLine(
                    role: pairRole,
                    meta: duration,
                    style: TextStyle(fontSize: 12, color: c.textTertiary),
                  ),
                ],
              ],
            ),
          ),
          if (recipe.isFavorite) ...[
            const SizedBox(width: 4),
            Icon(Icons.favorite_rounded, size: 15, color: c.favorite),
          ],
        ],
      ),
    );

    final tile = Material(
      color: Colors.transparent,
      borderRadius: Radii.mdAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAddToDay,
        hoverColor: c.hoverFill,
        child: rowContent,
      ),
    );

    return ContextMenuRegion(
      items: [
        ContextMenuItem(
          icon: Icons.calendar_today_outlined,
          label: l10n.plannerAddToDayMeal,
          onTap: onAddToDay,
        ),
        ContextMenuItem(
          icon: Icons.open_in_new_rounded,
          label: l10n.plannerOpenRecipe,
          onTap: onOpenRecipe,
        ),
      ],
      child: Draggable<_PlannerDragPayload>(
        data: _PlannerDragPayload.recipe(recipe),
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
        childWhenDragging: Opacity(opacity: 0.4, child: tile),
        child: tile,
      ),
    );
  }
}

// ============ BOARD HEADER ============

class _DesktopPlannerHeader extends StatelessWidget {
  final DateTime selectedDate;
  final DateTime weekStart;
  final DateTime monthAnchor;
  final DesktopPlannerView view;
  final bool isWide;
  final ValueChanged<DesktopPlannerView> onViewChanged;
  final VoidCallback onPickDate;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final VoidCallback onMoreOptions;

  const _DesktopPlannerHeader({
    required this.selectedDate,
    required this.weekStart,
    required this.monthAnchor,
    required this.view,
    required this.isWide,
    required this.onViewChanged,
    required this.onPickDate,
    required this.onPrev,
    required this.onNext,
    required this.onToday,
    required this.onMoreOptions,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();

    final String title;
    final String prevTip;
    final String nextTip;
    switch (view) {
      case DesktopPlannerView.month:
        title = '${DateFormat.MMMM(locale).format(monthAnchor)} ${monthAnchor.year}';
        prevTip = l10n.plannerPrevMonth;
        nextTip = l10n.plannerNextMonth;
      case DesktopPlannerView.day:
        title = DateFormat.MMMMEEEEd(locale).format(selectedDate);
        prevTip = l10n.plannerPrevDay;
        nextTip = l10n.plannerNextDay;
      case DesktopPlannerView.byMeal:
      case DesktopPlannerView.byTime:
        title = plannerWeekRange(l10n, locale, weekStart);
        prevTip = l10n.plannerPrevWeek;
        nextTip = l10n.plannerNextWeek;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final growth = textGrowth(context);
        final compactBoard = constraints.maxWidth < 760 * growth;
        final stackedHeader = constraints.maxWidth < 520 * growth;

        final titleBtn = InkWell(
          onTap: onPickDate,
          borderRadius: Radii.mdAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: isWide ? 30 : (compactBoard ? 21 : 25),
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: c.textPrimary,
              ),
            ),
          ),
        );

        final navControls = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left_rounded, size: 20),
              tooltip: prevTip,
              visualDensity: VisualDensity.compact,
              onPressed: onPrev,
            ),
            TextButton(
              onPressed: onToday,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
              child: Text(l10n.today),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right_rounded, size: 20),
              tooltip: nextTip,
              visualDensity: VisualDensity.compact,
              onPressed: onNext,
            ),
          ],
        );

        final switcher = _DesktopPlannerViewSwitcher(
          view: view,
          compact: compactBoard,
          onChanged: onViewChanged,
        );

        final moreBtn = IconButton(
          icon: const Icon(Icons.more_horiz_rounded, size: 20),
          tooltip: l10n.plannerMoreOptions,
          visualDensity: VisualDensity.compact,
          onPressed: onMoreOptions,
        );

        final pad = EdgeInsets.fromLTRB(
          isWide ? 28 : 20,
          isWide ? 18 : 14,
          isWide ? 24 : 16,
          10,
        );

        if (compactBoard) {
          final scrollableSwitcher = SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: switcher,
          );
          return Padding(
            padding: pad,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: titleBtn),
                    if (!stackedHeader) navControls,
                    moreBtn,
                  ],
                ),
                const SizedBox(height: 8),
                if (stackedHeader)
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      navControls,
                      scrollableSwitcher,
                    ],
                  )
                else
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: scrollableSwitcher,
                  ),
              ],
            ),
          );
        }

        return Padding(
          padding: pad,
          child: Row(
            children: [
              Flexible(child: titleBtn),
              const SizedBox(width: 8),
              navControls,
              const Spacer(),
              switcher,
              const SizedBox(width: 4),
              moreBtn,
            ],
          ),
        );
      },
    );
  }
}

class _DesktopPlannerViewSwitcher extends StatelessWidget {
  final DesktopPlannerView view;
  final bool compact;
  final ValueChanged<DesktopPlannerView> onChanged;

  const _DesktopPlannerViewSwitcher({
    required this.view,
    required this.compact,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final items = <(DesktopPlannerView, String)>[
      (DesktopPlannerView.byMeal, l10n.plannerByMeal),
      (DesktopPlannerView.byTime, l10n.plannerByTime),
      (DesktopPlannerView.month, l10n.plannerMonth),
    ];

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.desktopWell,
        borderRadius: Radii.mdAll,
        border: Border.all(color: c.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (mode, label) in items)
            _ViewSegmentButton(
              key: ValueKey('planner-view-${mode.name}'),
              label: label,
              selected: view == mode,
              compact: compact,
              onTap: () => onChanged(mode),
            ),
        ],
      ),
    );
  }
}

class _ViewSegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _ViewSegmentButton({
    super.key,
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.desktopRaised : Colors.transparent,
        borderRadius: Radii.smAll,
        elevation: selected ? 0.5 : 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: Radii.smAll,
          hoverColor: c.hoverFill,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: 6,
            ),
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? c.textPrimary : c.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============ DAY HEADER CELL ============

class _DesktopDayHeader extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final bool showFullWeekday;
  final VoidCallback onTap;

  const _DesktopDayHeader({
    required this.date,
    required this.isToday,
    required this.showFullWeekday,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final weekday = showFullWeekday
        ? DateFormat.EEEE(locale).format(date)
        : DateFormat.E(locale).format(date);

    return InkWell(
      onTap: onTap,
      borderRadius: Radii.mdAll,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '${date.day}',
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isToday ? c.accentText : c.textPrimary,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                weekday,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                  color: isToday ? c.accentText : c.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============ BY MEAL VIEW (DEFAULT) ============

class _DesktopByMealGrid extends ConsumerWidget {
  final List<DateTime> weekDates;
  final List<MealPlanWithRecipe> meals;
  final bool isWide;
  final bool showFullWeekday;
  final Future<void> Function(
    _PlannerDragPayload payload,
    DateTime day, {
    String? mealType,
    int? hour,
  }) onDrop;
  final void Function(DateTime date, String mealType) onAddSlot;
  final ValueChanged<MealPlanWithRecipe> onEditMeal;
  final ValueChanged<DateTime> onSelectDay;
  final List<ContextMenuItem> Function(MealPlanWithRecipe plan) contextItemsFor;

  const _DesktopByMealGrid({
    required this.weekDates,
    required this.meals,
    required this.isWide,
    required this.showFullWeekday,
    required this.onDrop,
    required this.onAddSlot,
    required this.onEditMeal,
    required this.onSelectDay,
    required this.contextItemsFor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final pairs = ref.watch(recipePairsProvider).valueOrNull ?? const {};

    // Index meals by (day, primarySlot).
    final grid = <(DateTime, String), List<MealPlanWithRecipe>>{};
    for (final m in meals) {
      final d = DateTime(m.mealPlan.date.year, m.mealPlan.date.month, m.mealPlan.date.day);
      final slot = _primarySlotFor(m.mealPlan.mealType);
      grid.putIfAbsent((d, slot), () => []).add(m);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 7-day header row
        Row(
          children: [
            for (var i = 0; i < weekDates.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _DesktopDayHeader(
                  date: weekDates[i],
                  isToday: weekDates[i] == today,
                  showFullWeekday: showFullWeekday,
                  onTap: () => onSelectDay(weekDates[i]),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        // 3 meal rows: Breakfast, Lunch, Dinner
        for (var r = 0; r < _kPrimaryMealSlots.length; r++) ...[
          if (r > 0) const SizedBox(height: 6),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < weekDates.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _ByMealSlotCell(
                      key: ValueKey(
                        'meal-cell-${weekDates[i].year}-${weekDates[i].month}-${weekDates[i].day}-${_kPrimaryMealSlots[r]}',
                      ),
                      date: weekDates[i],
                      slotMealType: _kPrimaryMealSlots[r],
                      isToday: weekDates[i] == today,
                      meals: grid[(weekDates[i], _kPrimaryMealSlots[r])] ?? const [],
                      pairs: pairs,
                      isWide: isWide,
                      onDrop: (payload) => onDrop(
                        payload,
                        weekDates[i],
                        mealType: _kPrimaryMealSlots[r],
                      ),
                      onAdd: () => onAddSlot(weekDates[i], _kPrimaryMealSlots[r]),
                      onEditMeal: onEditMeal,
                      contextItemsFor: contextItemsFor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ByMealSlotCell extends StatelessWidget {
  final DateTime date;
  final String slotMealType;
  final bool isToday;
  final List<MealPlanWithRecipe> meals;
  final Map<String, ResolvedRecipePair> pairs;
  final bool isWide;
  final ValueChanged<_PlannerDragPayload> onDrop;
  final VoidCallback onAdd;
  final ValueChanged<MealPlanWithRecipe> onEditMeal;
  final List<ContextMenuItem> Function(MealPlanWithRecipe plan) contextItemsFor;

  const _ByMealSlotCell({
    super.key,
    required this.date,
    required this.slotMealType,
    required this.isToday,
    required this.meals,
    required this.pairs,
    required this.isWide,
    required this.onDrop,
    required this.onAdd,
    required this.onEditMeal,
    required this.contextItemsFor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return DragTarget<_PlannerDragPayload>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidateData, _) {
        final hovering = candidateData.isNotEmpty;
        final bg = isToday ? c.selectedFill : c.desktopWell;
        return AnimatedContainer(
          duration: Motion.fast,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: Radii.lgAll,
            border: hovering
                ? Border.all(color: c.accent, width: 2)
                : (isToday
                    ? Border.all(color: c.accent.withValues(alpha: 0.35))
                    : null),
          ),
          clipBehavior: Clip.antiAlias,
          child: meals.isEmpty
              ? _EmptySlotAddButton(
                  label: mealTypeLabel(l10n, slotMealType),
                  onTap: onAdd,
                )
              : meals.length == 1
                  ? _ByMealCard(
                      plan: meals.first,
                      pairRole: meals.first.recipe == null
                          ? null
                          : pairs[meals.first.recipe!.id]?.role,
                      isWide: isWide,
                      compact: false,
                      onEdit: () => onEditMeal(meals.first),
                      contextItems: contextItemsFor(meals.first),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(4),
                      itemCount: meals.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 4),
                      itemBuilder: (ctx, idx) {
                        final plan = meals[idx];
                        return _ByMealCard(
                          plan: plan,
                          pairRole: plan.recipe == null
                              ? null
                              : pairs[plan.recipe!.id]?.role,
                          isWide: isWide,
                          compact: true,
                          onEdit: () => onEditMeal(plan),
                          contextItems: contextItemsFor(plan),
                        );
                      },
                    ),
        );
      },
    );
  }
}

class _EmptySlotAddButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _EmptySlotAddButton({required this.label, required this.onTap});

  @override
  State<_EmptySlotAddButton> createState() => _EmptySlotAddButtonState();
}

class _EmptySlotAddButtonState extends State<_EmptySlotAddButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final fg = _hovered ? c.textPrimary : c.textTertiary;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          hoverColor: c.hoverFill,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, size: 18, color: fg),
                  const SizedBox(height: 2),
                  Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ByMealCard extends ConsumerWidget {
  final MealPlanWithRecipe plan;
  final PairRole? pairRole;
  final bool isWide;
  final bool compact;
  final VoidCallback onEdit;
  final List<ContextMenuItem> contextItems;

  const _ByMealCard({
    required this.plan,
    required this.pairRole,
    required this.isWide,
    required this.compact,
    required this.onEdit,
    required this.contextItems,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final recipe = plan.recipe;
    final title = normalizeTitle(
      recipe?.title ?? plan.mealPlan.name ?? plan.mealPlan.customMeal ?? l10n.meal,
    ).title;
    final autoColor = MealPalette.colorFor(plan.mealPlan.mealType, brightness);
    final fill = resolveMealCardColor(plan.mealPlan.cardColor, c, autoColor);
    final onFill = MealPalette.onMealFor(fill, brightness);
    final people = plannedServingsToShow(plan.mealPlan, recipe);
    final mealDay = DateTime(
      plan.mealPlan.date.year,
      plan.mealPlan.date.month,
      plan.mealPlan.date.day,
    );
    final prep = _needsPrep(ref, recipe, mealDay);

    void openOrEdit() {
      if (recipe != null) {
        context.push(plannedRecipeLocation(recipe.id, plan.mealPlan));
      } else {
        onEdit();
      }
    }

    final mealLabel = mealTypeLabel(l10n, plan.mealPlan.mealType);

    final cardContent = LayoutBuilder(
      builder: (context, constraints) {
        final showPhoto = !compact &&
            recipe != null &&
            constraints.maxHeight >= 110;
        return Material(
          color: fill,
          borderRadius: compact ? Radii.mdAll : Radii.lgAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: openOrEdit,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
              children: [
                if (showPhoto)
                  Expanded(
                    child: RecipeImage.medium(
                      imagePath: recipe.imagePath,
                      recipeId: recipe.id,
                      recipeName: recipe.title,
                      course: recipe.courseId,
                      category: recipe.categoryId,
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isWide ? 10 : 8,
                    compact ? 6 : 7,
                    6,
                    compact ? 6 : 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              pairRole != null
                                  ? '$mealLabel, ${versionRoleLabel(l10n, pairRole!)}'
                                  : mealLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isWide ? 12.5 : 11.5,
                                fontWeight: FontWeight.w500,
                                color: onFill.withValues(alpha: 0.88),
                                height: 1.2,
                              ),
                            ),
                          ),
                          if (people != null) ...[
                            const SizedBox(width: 4),
                            PlannedServingsBadge(people: people, color: onFill),
                          ],
                          if (prep) ...[
                            const SizedBox(width: 3),
                            Semantics(
                              label: l10n.plannerPrepAhead,
                              child: Icon(Icons.schedule, size: 13, color: onFill),
                            ),
                          ],
                          Semantics(
                            container: true,
                            label: l10n.actionEdit,
                            button: true,
                            child: InkWell(
                              onTap: onEdit,
                              borderRadius: Radii.xsAll,
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: Icon(
                                  Icons.edit_outlined,
                                  size: 13,
                                  color: onFill.withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        maxLines: compact ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isWide ? 15.5 : 13.5,
                          fontWeight: FontWeight.w700,
                          color: onFill,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    return ContextMenuRegion(
      items: contextItems,
      child: Draggable<_PlannerDragPayload>(
        key: ValueKey('meal-card-${plan.mealPlan.id}'),
        data: _PlannerDragPayload.meal(plan),
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: Material(
          elevation: 6,
          borderRadius: Radii.mdAll,
          color: fill,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: onFill,
                ),
              ),
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.35, child: cardContent),
        child: cardContent,
      ),
    );
  }
}

// ============ BY TIME VIEW (7-DAY HOURLY TIMELINE) ============

class _DesktopByTimeGrid extends ConsumerWidget {
  final List<DateTime> weekDates;
  final List<MealPlanWithRecipe> meals;
  final bool isWide;
  final bool showFullWeekday;
  final Future<void> Function(
    _PlannerDragPayload payload,
    DateTime day, {
    String? mealType,
    int? hour,
  }) onDrop;
  final void Function(DateTime date, int hour) onAddAt;
  final ValueChanged<MealPlanWithRecipe> onEditMeal;
  final ValueChanged<DateTime> onSelectDay;
  final List<ContextMenuItem> Function(MealPlanWithRecipe plan) contextItemsFor;

  const _DesktopByTimeGrid({
    required this.weekDates,
    required this.meals,
    required this.isWide,
    required this.showFullWeekday,
    required this.onDrop,
    required this.onAddAt,
    required this.onEditMeal,
    required this.onSelectDay,
    required this.contextItemsFor,
  });

  static const int _startHour = 7;
  static const int _totalHours = 15; // 7:00 -> 22:00
  static const List<int> _labelHours = [8, 10, 12, 14, 16, 18, 20];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final today = ref.watch(todayProvider);
    final pairs = ref.watch(recipePairsProvider).valueOrNull ?? const {};
    final locale = Localizations.localeOf(context).toString();

    final byDay = <DateTime, List<MealPlanWithRecipe>>{};
    for (final m in meals) {
      final d = DateTime(m.mealPlan.date.year, m.mealPlan.date.month, m.mealPlan.date.day);
      byDay.putIfAbsent(d, () => []).add(m);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header row with 52px hour-gutter spacer
        Row(
          children: [
            const SizedBox(width: 52),
            for (var i = 0; i < weekDates.length; i++) ...[
              const SizedBox(width: 6),
              Expanded(
                child: _DesktopDayHeader(
                  date: weekDates[i],
                  isToday: weekDates[i] == today,
                  showFullWeekday: showFullWeekday,
                  onTap: () => onSelectDay(weekDates[i]),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final height = math.max(constraints.maxHeight, 420.0);
              final rowHeight = height / _totalHours;

              final timeline = SizedBox(
                height: height,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left hour labels column
                    SizedBox(
                      width: 52,
                      child: Stack(
                        children: [
                          for (final h in _labelHours)
                            Positioned(
                              top: ((h - _startHour) * rowHeight - 8)
                                  .clamp(0.0, height - 16),
                              right: 6,
                              child: Text(
                                DateFormat.j(locale).format(DateTime(2026, 1, 1, h)),
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: c.textTertiary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // 7 day columns
                    for (var i = 0; i < weekDates.length; i++) ...[
                      const SizedBox(width: 6),
                      Expanded(
                        child: _ByTimeDayColumn(
                          key: ValueKey(
                            'time-col-${weekDates[i].year}-${weekDates[i].month}-${weekDates[i].day}',
                          ),
                          date: weekDates[i],
                          isToday: weekDates[i] == today,
                          meals: byDay[weekDates[i]] ?? const [],
                          pairs: pairs,
                          isWide: isWide,
                          height: height,
                          rowHeight: rowHeight,
                          startHour: _startHour,
                          totalHours: _totalHours,
                          onDrop: (payload, hour) =>
                              onDrop(payload, weekDates[i], hour: hour),
                          onTapHour: (hour) => onAddAt(weekDates[i], hour),
                          onEditMeal: onEditMeal,
                          contextItemsFor: contextItemsFor,
                        ),
                      ),
                    ],
                  ],
                ),
              );

              if (height > constraints.maxHeight) {
                return SingleChildScrollView(child: timeline);
              }
              return timeline;
            },
          ),
        ),
      ],
    );
  }
}

class _ByTimeDayColumn extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final List<MealPlanWithRecipe> meals;
  final Map<String, ResolvedRecipePair> pairs;
  final bool isWide;
  final double height;
  final double rowHeight;
  final int startHour;
  final int totalHours;
  final void Function(_PlannerDragPayload payload, int? hour) onDrop;
  final ValueChanged<int> onTapHour;
  final ValueChanged<MealPlanWithRecipe> onEditMeal;
  final List<ContextMenuItem> Function(MealPlanWithRecipe plan) contextItemsFor;

  const _ByTimeDayColumn({
    super.key,
    required this.date,
    required this.isToday,
    required this.meals,
    required this.pairs,
    required this.isWide,
    required this.height,
    required this.rowHeight,
    required this.startHour,
    required this.totalHours,
    required this.onDrop,
    required this.onTapHour,
    required this.onEditMeal,
    required this.contextItemsFor,
  });

  double _mealHour(MealPlan m) {
    if (m.time != null) {
      return m.time!.hour + m.time!.minute / 60.0;
    }
    return usualMealMinutes(m.mealType) / 60.0;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final brightness = Theme.of(context).brightness;

    // Sort by time so overlapping meals split cleanly side-by-side.
    final sorted = [...meals]
      ..sort((a, b) => _mealHour(a.mealPlan).compareTo(_mealHour(b.mealPlan)));

    return DragTarget<_PlannerDragPayload>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        final box = context.findRenderObject() as RenderBox?;
        int? droppedHour;
        if (box != null) {
          final local = box.globalToLocal(details.offset);
          droppedHour = (startHour + (local.dy / rowHeight).floor())
              .clamp(startHour, startHour + totalHours - 1);
        }
        onDrop(details.data, droppedHour);
      },
      builder: (context, candidateData, _) {
        final hovering = candidateData.isNotEmpty;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTapUp: (details) {
            final hour = (startHour + (details.localPosition.dy / rowHeight).floor())
                .clamp(startHour, startHour + totalHours - 1);
            onTapHour(hour);
          },
          child: AnimatedContainer(
            duration: Motion.fast,
            decoration: BoxDecoration(
              color: isToday ? c.selectedFill : c.desktopWell,
              borderRadius: Radii.lgAll,
              border: hovering
                  ? Border.all(color: c.accent, width: 2)
                  : (isToday
                      ? Border.all(color: c.accent.withValues(alpha: 0.35))
                      : null),
            ),
            clipBehavior: Clip.antiAlias,
            child: LayoutBuilder(
              builder: (context, box) {
                final placements = _layoutTimeBlocks(sorted);
                return Stack(
                  children: [
                    // Subtle hour hairlines
                    for (var h = 1; h < totalHours; h++)
                      Positioned(
                        top: h * rowHeight,
                        left: 0,
                        right: 0,
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: c.hairline.withValues(alpha: 0.65),
                        ),
                      ),
                    // Colored meal blocks
                    for (final placement in placements)
                      _buildTimeBlock(
                        context,
                        placement: placement,
                        colWidth: box.maxWidth,
                        c: c,
                        l10n: l10n,
                        locale: locale,
                        brightness: brightness,
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  /// Groups time-overlapping meals into collision groups and assigns each
  /// meal a non-overlapping column index and group column count so 1, 2, 3+
  /// concurrent meals always receive positive, non-overlapping widths.
  List<_TimeBlockPlacement> _layoutTimeBlocks(List<MealPlanWithRecipe> sorted) {
    if (sorted.isEmpty) return const [];

    final raw = <({
      MealPlanWithRecipe plan,
      double hour,
      double top,
      double blockHeight,
      double bottom,
    })>[];
    for (final plan in sorted) {
      final hour = _mealHour(plan.mealPlan)
          .clamp(startHour.toDouble(), (startHour + totalHours - 2).toDouble());
      final top = (hour - startHour) * rowHeight;
      final blockHeight = math.max(rowHeight * 2.2, 46.0).clamp(46.0, height - top);
      raw.add((
        plan: plan,
        hour: hour,
        top: top,
        blockHeight: blockHeight,
        bottom: top + blockHeight,
      ));
    }

    final result = <_TimeBlockPlacement>[];
    var groupStart = 0;
    while (groupStart < raw.length) {
      var groupMaxBottom = raw[groupStart].bottom;
      var groupEnd = groupStart + 1;
      while (groupEnd < raw.length && raw[groupEnd].top < groupMaxBottom) {
        if (raw[groupEnd].bottom > groupMaxBottom) {
          groupMaxBottom = raw[groupEnd].bottom;
        }
        groupEnd++;
      }

      final colEnds = <double>[];
      final assignedCols = <int>[];
      for (var i = groupStart; i < groupEnd; i++) {
        final item = raw[i];
        var chosen = -1;
        for (var col = 0; col < colEnds.length; col++) {
          if (colEnds[col] <= item.top) {
            chosen = col;
            colEnds[col] = item.bottom;
            break;
          }
        }
        if (chosen < 0) {
          chosen = colEnds.length;
          colEnds.add(item.bottom);
        }
        assignedCols.add(chosen);
      }

      final columnCount = colEnds.length;
      for (var i = groupStart; i < groupEnd; i++) {
        final item = raw[i];
        result.add(_TimeBlockPlacement(
          plan: item.plan,
          hour: item.hour,
          top: item.top,
          blockHeight: item.blockHeight,
          column: assignedCols[i - groupStart],
          columnCount: columnCount,
        ));
      }

      groupStart = groupEnd;
    }

    return result;
  }

  Widget _buildTimeBlock(
    BuildContext context, {
    required _TimeBlockPlacement placement,
    required double colWidth,
    required AppColors c,
    required AppLocalizations l10n,
    required String locale,
    required Brightness brightness,
  }) {
    final plan = placement.plan;
    final hour = placement.hour;
    final top = placement.top;
    final blockHeight = placement.blockHeight;

    const pad = 4.0;
    const gap = 3.0;
    final avail = math.max(1.0, colWidth - pad * 2);
    final totalGap = gap * (placement.columnCount - 1);
    final effectiveGap = avail > totalGap + placement.columnCount ? gap : 0.0;
    final itemWidth = math.max(
      1.0,
      (avail - effectiveGap * (placement.columnCount - 1)) /
          placement.columnCount,
    );
    final itemLeft = pad + placement.column * (itemWidth + effectiveGap);

    final recipe = plan.recipe;
    final title = normalizeTitle(
      recipe?.title ?? plan.mealPlan.name ?? plan.mealPlan.customMeal ?? l10n.meal,
    ).title;
    final autoColor = MealPalette.colorFor(plan.mealPlan.mealType, brightness);
    final fill = resolveMealCardColor(plan.mealPlan.cardColor, c, autoColor);
    final onFill = MealPalette.onMealFor(fill, brightness);
    final people = plannedServingsToShow(plan.mealPlan, recipe);
    final pairRole = recipe == null ? null : pairs[recipe.id]?.role;
    final timeDt = plan.mealPlan.time ??
        DateTime(date.year, date.month, date.day, hour.floor(), ((hour % 1) * 60).round());
    final timeLabel = DateFormat.jm(locale).format(timeDt);
    final compactBlock = itemWidth < 72;

    final blockCard = Material(
      color: fill,
      borderRadius: Radii.mdAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: recipe != null
            ? () => context.push(plannedRecipeLocation(recipe.id, plan.mealPlan))
            : () => onEditMeal(plan),
        child: Padding(
          padding: EdgeInsets.all(compactBlock ? 3 : (isWide ? 9 : 6)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            pairRole != null
                                ? '$timeLabel, ${versionRoleLabel(l10n, pairRole)}'
                                : timeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: isWide ? 12 : 11,
                              color: onFill.withValues(alpha: 0.88),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (people != null && !compactBlock) ...[
                          const SizedBox(width: 4),
                          PlannedServingsBadge(people: people, color: onFill),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isWide ? 15 : 13,
                          fontWeight: FontWeight.w700,
                          color: onFill,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isWide && recipe != null && itemWidth > 140) ...[
                const SizedBox(width: 8),
                ClipRRect(
                  borderRadius: Radii.smAll,
                  child: SizedBox(
                    width: math.min(64.0, blockHeight - 18).clamp(36.0, 64.0).toDouble(),
                    height: math.min(64.0, blockHeight - 18).clamp(36.0, 64.0).toDouble(),
                    child: RecipeImage.thumbnail(
                      imagePath: recipe.imagePath,
                      recipeId: recipe.id,
                      recipeName: recipe.title,
                      course: recipe.courseId,
                      category: recipe.categoryId,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    return Positioned(
      top: top + 2,
      left: itemLeft,
      width: itemWidth,
      height: blockHeight - 4,
      child: ContextMenuRegion(
        items: contextItemsFor(plan),
        child: Draggable<_PlannerDragPayload>(
          key: ValueKey('time-block-${plan.mealPlan.id}'),
          data: _PlannerDragPayload.meal(plan),
          dragAnchorStrategy: pointerDragAnchorStrategy,
          feedback: Material(
            elevation: 6,
            borderRadius: Radii.mdAll,
            color: fill,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 190),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: onFill,
                  ),
                ),
              ),
            ),
          ),
          childWhenDragging: Opacity(opacity: 0.35, child: blockCard),
          child: blockCard,
        ),
      ),
    );
  }
}

class _TimeBlockPlacement {
  final MealPlanWithRecipe plan;
  final double hour;
  final double top;
  final double blockHeight;
  final int column;
  final int columnCount;

  const _TimeBlockPlacement({
    required this.plan,
    required this.hour,
    required this.top,
    required this.blockHeight,
    required this.column,
    required this.columnCount,
  });
}

// ============ MONTH VIEW (7-COLUMN CALENDAR GRID) ============

class _DesktopMonthGrid extends ConsumerWidget {
  final DateTime monthAnchor;
  final DateTime selectedDate;
  final bool isWide;
  final Future<void> Function(
    _PlannerDragPayload payload,
    DateTime day, {
    String? mealType,
    int? hour,
  }) onDrop;
  final ValueChanged<DateTime> onAddMeal;
  final ValueChanged<DateTime> onSelectDay;
  final ValueChanged<MealPlanWithRecipe> onEditMeal;
  final List<ContextMenuItem> Function(MealPlanWithRecipe plan) contextItemsFor;

  const _DesktopMonthGrid({
    required this.monthAnchor,
    required this.selectedDate,
    required this.isWide,
    required this.onDrop,
    required this.onAddMeal,
    required this.onSelectDay,
    required this.onEditMeal,
    required this.contextItemsFor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final weekStartDay = ref.watch(settingsProvider.select((s) => s.weekStartDay));
    final today = ref.watch(todayProvider);
    final pairs = ref.watch(recipePairsProvider).valueOrNull ?? const {};

    final firstOfMonth = DateTime(monthAnchor.year, monthAnchor.month, 1);
    final gridStart = startOfWeek(firstOfMonth, weekStartDay);
    final lastOfMonth = DateTime(monthAnchor.year, monthAnchor.month + 1, 0);
    final totalDays = calendarDaysBetween(gridStart, lastOfMonth) + 1;
    final rowCount = ((totalDays + 6) ~/ 7).clamp(5, 6);
    final gridEnd = addDays(gridStart, rowCount * 7);

    final mealsAsync = ref.watch(
      mealPlansForRangeProvider((start: gridStart, end: gridEnd)),
    );

    return mealsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(friendlyError(l10n, e, what: l10n.errorLoadingMeals)),
      ),
      data: (meals) {
        final byDay = <DateTime, List<MealPlanWithRecipe>>{};
        for (final m in meals) {
          final d = DateTime(m.mealPlan.date.year, m.mealPlan.date.month, m.mealPlan.date.day);
          byDay.putIfAbsent(d, () => []).add(m);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Weekday headers
            Row(
              children: [
                for (var col = 0; col < 7; col++) ...[
                  if (col > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 2, 6, 6),
                      child: Text(
                        DateFormat.E(locale).format(addDays(gridStart, col)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            // Calendar rows
            for (var row = 0; row < rowCount; row++) ...[
              if (row > 0) const SizedBox(height: 6),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var col = 0; col < 7; col++) ...[
                      if (col > 0) const SizedBox(width: 6),
                      Expanded(
                        child: _DesktopMonthCell(
                          date: addDays(gridStart, row * 7 + col),
                          inMonth:
                              addDays(gridStart, row * 7 + col).month == monthAnchor.month,
                          isToday: addDays(gridStart, row * 7 + col) == today,
                          meals: byDay[addDays(gridStart, row * 7 + col)] ?? const [],
                          pairs: pairs,
                          onDrop: (payload) =>
                              onDrop(payload, addDays(gridStart, row * 7 + col)),
                          onAdd: () => onAddMeal(addDays(gridStart, row * 7 + col)),
                          onSelectDay: () =>
                              onSelectDay(addDays(gridStart, row * 7 + col)),
                          onEditMeal: onEditMeal,
                          contextItemsFor: contextItemsFor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _DesktopMonthCell extends StatelessWidget {
  final DateTime date;
  final bool inMonth;
  final bool isToday;
  final List<MealPlanWithRecipe> meals;
  final Map<String, ResolvedRecipePair> pairs;
  final ValueChanged<_PlannerDragPayload> onDrop;
  final VoidCallback onAdd;
  final VoidCallback onSelectDay;
  final ValueChanged<MealPlanWithRecipe> onEditMeal;
  final List<ContextMenuItem> Function(MealPlanWithRecipe plan) contextItemsFor;

  const _DesktopMonthCell({
    required this.date,
    required this.inMonth,
    required this.isToday,
    required this.meals,
    required this.pairs,
    required this.onDrop,
    required this.onAdd,
    required this.onSelectDay,
    required this.onEditMeal,
    required this.contextItemsFor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;

    return DragTarget<_PlannerDragPayload>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidateData, _) {
        final hovering = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: Motion.fast,
          decoration: BoxDecoration(
            color: isToday
                ? c.selectedFill
                : (inMonth
                    ? c.desktopWell
                    : c.desktopWell.withValues(alpha: 0.45)),
            borderRadius: Radii.lgAll,
            border: hovering
                ? Border.all(color: c.accent, width: 2)
                : (isToday ? Border.all(color: c.accent, width: 1.5) : null),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: onSelectDay,
                      borderRadius: Radii.xsAll,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                            color: isToday
                                ? c.accentText
                                : (inMonth ? c.textSecondary : c.textTertiary),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: onAdd,
                      borderRadius: Radii.xsAll,
                      child: Icon(
                        Icons.add_rounded,
                        size: 14,
                        color: c.textTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: meals.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 3),
                    itemBuilder: (ctx, i) {
                      final plan = meals[i];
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
                      final people = plannedServingsToShow(plan.mealPlan, recipe);
                      final pairRole = recipe == null ? null : pairs[recipe.id]?.role;
                      final chipText = pairRole != null
                          ? '${versionRoleLabel(l10n, pairRole)}: $title'
                          : title;

                      final chip = ContextMenuRegion(
                        items: contextItemsFor(plan),
                        child: Material(
                          color: fill,
                          borderRadius: Radii.smAll,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: recipe != null
                                ? () => context.push(
                                      plannedRecipeLocation(recipe.id, plan.mealPlan),
                                    )
                                : () => onEditMeal(plan),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      chipText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: onFill,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                  if (people != null) ...[
                                    const SizedBox(width: 4),
                                    PlannedServingsBadge(people: people, color: onFill),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );

                      return Draggable<_PlannerDragPayload>(
                        data: _PlannerDragPayload.meal(plan),
                        dragAnchorStrategy: pointerDragAnchorStrategy,
                        feedback: Material(
                          elevation: 5,
                          borderRadius: Radii.smAll,
                          color: fill,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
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
                        childWhenDragging: Opacity(opacity: 0.35, child: chip),
                        child: chip,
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
  }
}

// ============ BOARD FOOTER ============

class _DesktopPlannerFooter extends StatelessWidget {
  final int weekMealCount;
  final bool isWide;
  final bool printing;
  final VoidCallback onPrint;
  final VoidCallback onAddWeekToShopping;

  const _DesktopPlannerFooter({
    required this.weekMealCount,
    required this.isWide,
    required this.printing,
    required this.onPrint,
    required this.onAddWeekToShopping,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final growth = textGrowth(context);

    final summaryText = Text(
      l10n.plannerWeekSummary(weekMealCount),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: isWide ? 14 : 13,
        color: c.textSecondary,
      ),
    );
    final printBtn = OutlinedButton.icon(
      key: const ValueKey('planner-print-button'),
      onPressed: printing ? null : onPrint,
      icon: const Icon(Icons.print_outlined, size: 17),
      label: Text(l10n.sharePrint),
      style: OutlinedButton.styleFrom(
        foregroundColor: c.textPrimary,
        side: BorderSide(color: c.hairline),
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
    );
    final addWeekBtn = FilledButton.icon(
      key: const ValueKey('planner-add-week-shopping'),
      onPressed: onAddWeekToShopping,
      icon: const Icon(Icons.shopping_basket_outlined, size: 17),
      label: Text(
        l10n.addWeekToShoppingList,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isWide ? 28 : 20,
        10,
        isWide ? 28 : 20,
        12,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 680 * growth) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                summaryText,
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    printBtn,
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                      child: addWeekBtn,
                    ),
                  ],
                ),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: summaryText),
              const SizedBox(width: 12),
              printBtn,
              const SizedBox(width: 8),
              Flexible(fit: FlexFit.loose, child: addWeekBtn),
            ],
          );
        },
      ),
    );
  }
}
