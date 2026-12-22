import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/meal_plan_nutrition.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/recipe_title.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/week_start.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/sheet_chrome.dart';
import 'planner_screen.dart' show mealPlansForRangeProvider, mealTypeLabel;

/// What one person eats on [day] and in the week from [weekStart], by the
/// nutrition stored with the planned recipes.
Future<void> showPlannerNutrition(
  BuildContext context, {
  required DateTime day,
  required DateTime weekStart,
  bool startWithWeek = false,
}) =>
    Responsive.showAdaptiveSheet<void>(
      context,
      builder: (_) => AdaptiveDraggableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.35,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scroll) => PlannerNutritionSheet(
          day: day,
          weekStart: weekStart,
          startWithWeek: startWithWeek,
          scrollController: scroll,
        ),
      ),
    );

class PlannerNutritionSheet extends ConsumerStatefulWidget {
  final DateTime day;
  final DateTime weekStart;
  final bool startWithWeek;
  final ScrollController? scrollController;
  const PlannerNutritionSheet({
    super.key,
    required this.day,
    required this.weekStart,
    this.startWithWeek = false,
    this.scrollController,
  });

  @override
  ConsumerState<PlannerNutritionSheet> createState() => _PlannerNutritionSheetState();
}

class _PlannerNutritionSheetState extends ConsumerState<PlannerNutritionSheet> {
  late bool _week = widget.startWithWeek;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final locale = Localizations.localeOf(context).toString();
    final start = widget.weekStart;
    final plans = ref.watch(mealPlansForRangeProvider((start: start, end: addDays(start, 7)))).valueOrNull;
    List<MealPlanWithRecipe> on(DateTime day) => [
          for (final p in plans ?? const <MealPlanWithRecipe>[])
            if (calendarDaysBetween(day, p.mealPlan.date) == 0) p,
        ];

    final dayMeals = on(widget.day);
    final shown = PlannedNutrition.of(_week ? (plans ?? const []) : dayMeals);

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xxxl),
      children: [
        const SheetHandle(top: Space.md),
        const SizedBox(height: Space.md),
        Text(
          l10n.plannerNutrition,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(l10n.plannerNutritionPerPerson, style: TextStyle(fontSize: 14.5, color: c.textSecondary)),
        const SizedBox(height: Space.lg),
        TouchSegmented<bool>(
          expand: true,
          segments: [
            TouchSegment(value: false, label: DateFormat.MMMEd(locale).format(widget.day)),
            TouchSegment(value: true, label: l10n.plannerNutritionWeekTotal),
          ],
          selected: _week,
          onChanged: (v) => setState(() => _week = v),
        ),
        const SizedBox(height: Space.lg),
        if (plans == null)
          const Padding(
            padding: EdgeInsets.all(Space.xxxl),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (shown.meals == 0)
          _Note(l10n.plannerNoMeals)
        else if (shown.counted == 0)
          _Note(l10n.plannerNutritionNone)
        else ...[
          _Totals(shown),
          if (shown.missing.isNotEmpty) ...[
            const SizedBox(height: Space.md),
            _Note(l10n.plannerNutritionMissing(shown.missing.length, shown.meals), icon: Icons.info_outline_rounded),
          ],
          const SizedBox(height: Space.lg),
          TouchGroup(
            margin: EdgeInsets.zero,
            children: _week
                ? [
                    for (var i = 0; i < 7; i++)
                      if (addDays(start, i) case final day)
                        if (on(day) case final meals when meals.isNotEmpty)
                          _DayRow(DateFormat.EEEE(locale).format(day), PlannedNutrition.of(meals)),
                  ]
                : [for (final meal in dayMeals) _MealRow(meal)],
          ),
        ],
      ],
    );
  }
}

String _number(BuildContext context, double value) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toString()).format(value.round());

class _Note extends StatelessWidget {
  final String text;
  final IconData? icon;
  const _Note(this.text, {this.icon});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: c.textTertiary),
          const SizedBox(width: Space.sm),
        ],
        Expanded(child: Text(text, style: TextStyle(fontSize: 14.5, height: 1.4, color: c.textSecondary))),
      ],
    );
  }
}

class _Totals extends StatelessWidget {
  final PlannedNutrition sum;
  const _Totals(this.sum);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    Widget macro(String label, double grams) => MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_number(context, grams)} g',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: c.textPrimary),
              ),
              Text(label, style: TextStyle(fontSize: 13.5, color: c.textTertiary)),
            ],
          ),
        );
    return Material(
      color: c.card,
      borderRadius: Radii.cardAll,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.nutritionCalCount(sum.calories.round()),
              style: TextStyle(
                fontFamily: 'Fraunces',
                fontSize: 30,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: Space.md),
            Wrap(
              spacing: Space.xxl,
              runSpacing: Space.md,
              children: [
                macro(l10n.nutritionProtein, sum.protein),
                macro(l10n.nutritionCarbs, sum.carbs),
                macro(l10n.nutritionFat, sum.fat),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  final String day;
  final PlannedNutrition sum;
  const _DayRow(this.day, this.sum);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TouchRow(
      title: day,
      subtitle: sum.missing.isEmpty || sum.counted == 0
          ? null
          : l10n.plannerNutritionMissing(sum.missing.length, sum.meals),
      value: sum.counted == 0 ? l10n.nutriSheetNoData : l10n.nutritionCalCount(sum.calories.round()),
    );
  }
}

class _MealRow extends StatelessWidget {
  final MealPlanWithRecipe meal;
  const _MealRow(this.meal);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plan = meal.mealPlan;
    final one = nutritionPerPerson(meal);
    return TouchRow(
      title: normalizeTitle(meal.recipe?.title ?? plan.customMeal ?? plan.name ?? l10n.meal).title,
      subtitle: mealTypeLabel(l10n, plan.mealType),
      value: one == null ? l10n.nutriSheetNoData : l10n.nutritionCalCount(one.calories!.round()),
    );
  }
}
