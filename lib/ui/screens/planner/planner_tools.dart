import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../services/meal_plan_actions.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../../utils/responsive_utils.dart';
import '../../../utils/week_start.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/name_dialog.dart';
import '../../widgets/sheet_chrome.dart';

final mealPlanActionsProvider = Provider((ref) => MealPlanActions(ref.watch(databaseProvider)));

final _savedMenusProvider = StreamProvider.autoDispose<List<SavedMenu>>(
    (ref) => ref.watch(mealPlanActionsProvider).watchMenus());

/// Asks for a day of the plan. Whatever day is on screen is in reach.
Future<DateTime?> pickPlannerDay(BuildContext context, DateTime initial, {String? helpText}) async {
  final now = DateTime.now();
  final first = initial.year < now.year ? initial.year : now.year;
  final last = initial.year > now.year ? initial.year : now.year;
  final day = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(first - 1),
    lastDate: DateTime(last + 3),
    helpText: helpText,
  );
  return day == null ? null : DateTime(day.year, day.month, day.day);
}

/// Says how many meals were added, with Undo for all of them at once.
void showPlannedBatch(BuildContext context, PlannedBatch batch) {
  final l10n = AppLocalizations.of(context)!;
  if (batch.ids.isEmpty) {
    AppSnackbar.info(context, l10n.plannerMealsAlreadyThere);
    return;
  }
  AppSnackbar.successWithAction(
    context,
    l10n.plannerMealsAdded(batch.ids.length),
    actionLabel: l10n.actionUndo,
    duration: const Duration(seconds: 6),
    onAction: batch.undo,
  );
}

/// What the planner's "More options" does to a day or a week at once.
/// [context] is the planner's own, which outlives the sheet; [show] moves
/// the planner to a day.
class PlannerTools {
  final BuildContext context;
  final WidgetRef ref;
  final ValueChanged<DateTime> show;
  const PlannerTools(this.context, this.ref, {required this.show});

  MealPlanActions get _actions => ref.read(mealPlanActionsProvider);

  Future<bool> _isEmpty(DateTime from, int days) async {
    final meals = await ref.read(mealPlanDaoProvider).getMealPlansForDateRange(from, addDays(from, days - 1));
    if (meals.isNotEmpty) return false;
    if (context.mounted) AppSnackbar.info(context, AppLocalizations.of(context)!.plannerNoMealsInDates);
    return true;
  }

  Future<void> copyDay(DateTime day) async {
    if (await _isEmpty(day, 1) || !context.mounted) return;
    final to = await pickPlannerDay(context, addDays(day, 1),
        helpText: AppLocalizations.of(context)!.plannerCopyTo);
    if (to == null) return;
    await _finish(await _actions.copyDays(from: day, to: to), to);
  }

  Future<void> copyWeek(DateTime weekStart) async {
    if (await _isEmpty(weekStart, 7) || !context.mounted) return;
    final picked = await pickPlannerDay(context, addDays(weekStart, 7),
        helpText: AppLocalizations.of(context)!.plannerCopyWeekTo);
    if (picked == null) return;
    final to = startOfWeek(picked, ref.read(settingsProvider).weekStartDay);
    await _finish(await _actions.copyDays(from: weekStart, to: to, length: 7), to);
  }

  Future<void> _finish(PlannedBatch batch, DateTime day) async {
    if (!context.mounted) return;
    show(day);
    showPlannedBatch(context, batch);
  }

  Future<void> saveMenu(DateTime weekStart) async {
    if (await _isEmpty(weekStart, 7) || !context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final name = await showNameDialog(context, title: l10n.plannerSaveMenu, label: l10n.plannerMenuName);
    if (name == null) return;
    final id = await _actions.saveWeekAsMenu(weekStart, name);
    if (id == null || !context.mounted) return;
    AppSnackbar.successWithAction(
      context,
      l10n.plannerMenuSaved(name),
      actionLabel: l10n.actionUndo,
      onAction: () => _actions.deleteMenu(id),
    );
  }

  Future<void> openMenus(DateTime weekStart) async {
    final menu = await Responsive.showAdaptiveSheet<SavedMenu>(
      context,
      builder: (_) => const _MenusSheet(),
    );
    if (menu == null || !context.mounted) return;
    final start = await pickPlannerDay(context, weekStart,
        helpText: AppLocalizations.of(context)!.plannerMenuStart);
    if (start == null) return;
    await _finish(await _actions.applyMenu(menu, start), start);
  }
}

/// The saved menus. Tapping one gives it back to the caller.
class _MenusSheet extends ConsumerWidget {
  const _MenusSheet();

  Future<void> _delete(BuildContext context, WidgetRef ref, SavedMenu menu) async {
    final l10n = AppLocalizations.of(context)!;
    final actions = ref.read(mealPlanActionsProvider);
    await actions.deleteMenu(menu.id);
    if (!context.mounted) return;
    AppSnackbar.successWithAction(
      context,
      l10n.plannerMenuDeleted(menu.name),
      actionLabel: l10n.actionUndo,
      onAction: () => actions.restoreMenu(menu),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final menus = ref.watch(_savedMenusProvider).valueOrNull;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(top: Space.md),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.md, Space.xl, Space.sm),
            child: Text(
              l10n.plannerMenus,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          if (menus != null && menus.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.xxxl),
              child: Text(
                l10n.plannerMenusEmpty,
                style: TextStyle(fontSize: 15, height: 1.4, color: c.textSecondary),
              ),
            ),
          if (menus != null && menus.isNotEmpty)
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: Space.lg),
                children: [
                  for (final menu in menus)
                    ListTile(
                      key: ValueKey(menu.id),
                      contentPadding: const EdgeInsets.only(left: Space.xl, right: Space.sm),
                      title: Text(menu.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text(l10n.plannerMealCount(menu.meals.length)),
                      trailing: IconButton(
                        icon: Icon(Icons.delete_outline, color: c.textTertiary),
                        tooltip: l10n.actionDelete,
                        onPressed: () => _delete(context, ref, menu),
                      ),
                      onTap: () => Navigator.pop(context, menu),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Asks for how many weeks to repeat [meal] and plans it. Null when it was
/// cancelled.
Future<PlannedBatch?> repeatMealWeekly(BuildContext context, WidgetRef ref, MealPlan meal) async {
  final actions = ref.read(mealPlanActionsProvider);
  final weeks = await showDialog<int>(context: context, builder: (_) => const _RepeatDialog());
  return weeks == null ? null : actions.repeatWeekly(meal, weeks: weeks);
}

class _RepeatDialog extends StatefulWidget {
  const _RepeatDialog();

  @override
  State<_RepeatDialog> createState() => _RepeatDialogState();
}

class _RepeatDialogState extends State<_RepeatDialog> {
  int _weeks = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.plannerRepeatWeekly),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.plannerRepeatHowLong),
          const SizedBox(height: Space.lg),
          Row(
            children: [
              IconButton.outlined(
                icon: const Icon(Icons.remove_rounded),
                tooltip: l10n.plannerWeeks(_weeks > 1 ? _weeks - 1 : 1),
                onPressed: _weeks > 1 ? () => setState(() => _weeks--) : null,
              ),
              Expanded(
                child: Text(
                  l10n.plannerWeeks(_weeks),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton.outlined(
                icon: const Icon(Icons.add_rounded),
                tooltip: l10n.plannerWeeks(_weeks < 52 ? _weeks + 1 : 52),
                onPressed: _weeks < 52 ? () => setState(() => _weeks++) : null,
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.actionCancel)),
        FilledButton(onPressed: () => Navigator.pop(context, _weeks), child: Text(l10n.actionAdd)),
      ],
    );
  }
}
