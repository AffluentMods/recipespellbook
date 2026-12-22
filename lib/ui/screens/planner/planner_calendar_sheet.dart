import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../services/meal_plan_calendar.dart';
import '../../../services/share_file.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import '../../../utils/meal_times.dart';
import '../../../utils/planned_servings.dart';
import '../../../utils/platform_utils.dart';
import '../../../utils/recipe_title.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/share_origin.dart';
import '../../../utils/week_start.dart';
import '../../../utils/friendly_error.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/sheet_chrome.dart';
import 'planner_screen.dart' show mealTypeLabel, plannerWeekRange;

/// [meals] as a calendar file in the app's language.
String plannerCalendarFile(AppLocalizations l10n, Iterable<MealPlanWithRecipe> meals, {DateTime? now}) =>
    buildMealCalendar(
      [
        for (final m in meals)
          MealEvent(
            id: m.mealPlan.id,
            title: '${mealTypeLabel(l10n, m.mealPlan.mealType)}: ${_titleOf(l10n, m)}',
            details: [
              if (plannedServingsToShow(m.mealPlan, m.recipe) case final people?) l10n.plannedServingsBadge(people),
              if (m.mealPlan.notes case final notes? when notes.trim().isNotEmpty) notes.trim(),
            ].join('\n'),
            start: mealStart(m.mealPlan, usualMealMinutes(m.mealPlan.mealType)),
            updatedAt: m.mealPlan.updatedAt,
          ),
      ],
      calendarName: l10n.plannerTitle,
      now: now,
    );

String _titleOf(AppLocalizations l10n, MealPlanWithRecipe m) =>
    normalizeTitle(m.recipe?.title ?? m.mealPlan.customMeal ?? m.mealPlan.name ?? l10n.meal).title;

/// Asks which days to send and makes a calendar file of their meals: the
/// share sheet on phones, a save dialog on a computer. [context] is the
/// planner's own.
Future<void> sendPlanToCalendar(
  BuildContext context,
  WidgetRef ref, {
  required DateTime day,
  required DateTime weekStart,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final locale = Localizations.localeOf(context).toString();
  final choice = await Responsive.showAdaptiveSheet<(DateTime, int)>(
    context,
    desktopMaxWidth: 400,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(top: Space.md),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.xs),
              child: Text(
                l10n.plannerSendToCalendar,
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
              child: Text(
                l10n.plannerSendToCalendarHint,
                style: TextStyle(fontSize: 14.5, height: 1.4, color: ctx.appColors.textSecondary),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.today_rounded),
              title: Text(l10n.plannerThisDay),
              subtitle: Text(DateFormat.MMMEd(locale).format(day)),
              onTap: () => Navigator.pop(ctx, (day, 1)),
            ),
            ListTile(
              leading: const Icon(Icons.date_range_rounded),
              title: Text(l10n.thisWeek),
              subtitle: Text(plannerWeekRange(l10n, locale, weekStart)),
              onTap: () => Navigator.pop(ctx, (weekStart, 7)),
            ),
            ListTile(
              leading: const Icon(Icons.edit_calendar_rounded),
              title: Text(l10n.plannerChooseDates),
              onTap: () async {
                final range = await showDateRangePicker(
                  context: ctx,
                  initialDateRange: DateTimeRange(start: weekStart, end: addDays(weekStart, 6)),
                  firstDate: DateTime(weekStart.year - 1),
                  lastDate: DateTime(weekStart.year + 3),
                );
                if (range != null && ctx.mounted) {
                  Navigator.pop(ctx, (range.start, calendarDaysBetween(range.start, range.end) + 1));
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  final (from, days) = choice;
  final origin = shareOrigin(context);
  try {
    final meals = await ref.read(mealPlanDaoProvider).getMealPlansWithRecipesInRange(from, addDays(from, days));
    if (!context.mounted) return;
    if (meals.isEmpty) {
      AppSnackbar.info(context, l10n.plannerNoMealsInDates);
      return;
    }
    final folder = await getTemporaryDirectory();
    final stamp = '${from.year}-${'${from.month}'.padLeft(2, '0')}-${'${from.day}'.padLeft(2, '0')}';
    final file = File(p.join(folder.path, 'meal-plan-$stamp.ics'));
    await file.writeAsString(plannerCalendarFile(l10n, meals));
    if (isMobile) {
      await shareOrSaveFile(file.path, subject: l10n.plannerTitle, sharePositionOrigin: origin);
    } else if (await saveFileAs(file.path) && context.mounted) {
      AppSnackbar.success(context, l10n.plannerCalendarSaved);
    }
  } catch (e) {
    if (context.mounted) AppSnackbar.error(context, friendlyError(l10n, e, what: l10n.errorExportFailed));
  }
}
