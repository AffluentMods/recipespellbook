import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/database_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/meal_plan_quick_dates.dart';
import '../../utils/planned_servings.dart';
import '../../utils/responsive_utils.dart';
import '../../utils/friendly_error.dart';
import '../../utils/recipe_title.dart';
import 'app_controls.dart';
import 'app_snackbar.dart';
import 'planned_servings_stepper.dart';
import 'recipe_cards.dart' show servingsLabel;
import 'sheet_chrome.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
// TODO: Kitchen Buddy hidden for now
// import 'kitchen_buddy/kitchen_buddy_integration.dart';

/// Shows a bottom sheet to add a recipe to meal plan
/// Call this from recipe_screen.dart like:
/// showAddToMealPlanSheet(context, ref, recipe.id, recipe.title, courseId: recipe.courseId);
///
/// [courseId] (the recipe's course, e.g. 'main', 'breakfast', 'dessert') is used
/// to pre-select the most likely meal type and its default time.
/// [recipeServings] (the recipe's servings as written) is where the "how many
/// people" stepper starts, unless the household has a usual number.
void showAddToMealPlanSheet(
    BuildContext context,
    WidgetRef ref,
    String recipeId,
    String recipeTitle, {
    String? courseId,
    String? recipeServings,
    }) {
  Responsive.showAdaptiveSheet(
    context,
    desktopMaxHeight: 720,
    builder: (sheetContext) => _AddToMealPlanSheet(
      recipeId: recipeId,
      recipeTitle: recipeTitle,
      courseId: courseId,
      recipeServings: recipeServings,
      ref: ref,
    ),
  );
}

/// Maps a recipe's course id to the meal-type bucket it most naturally belongs
/// to. Falls back to Dinner for mains/sides/sauces and anything unknown.
String mealTypeForCourse(String? courseId) {
  switch (courseId) {
    case 'breakfast':
      return 'Breakfast';
    case 'brunch':
      return 'Lunch';
    case 'appetizer':
      return 'Appetizer';
    case 'dessert':
      return 'Dessert';
    case 'snack':
    case 'beverage':
      return 'Snack';
    case 'main':
    case 'side':
    case 'sauce':
    default:
      return 'Dinner';
  }
}

/// Default clock time for each meal type — used to place the meal on the day
/// timeline and to pre-fill the time chip.
TimeOfDay defaultTimeForMealType(String type) {
  switch (type.toLowerCase()) {
    case 'breakfast':
      return const TimeOfDay(hour: 8, minute: 0);
    case 'lunch':
      return const TimeOfDay(hour: 12, minute: 0);
    case 'dinner':
      return const TimeOfDay(hour: 18, minute: 0);
    case 'snack':
      return const TimeOfDay(hour: 15, minute: 0);
    case 'appetizer':
      return const TimeOfDay(hour: 17, minute: 0);
    case 'dessert':
      return const TimeOfDay(hour: 19, minute: 30);
    default:
      return const TimeOfDay(hour: 12, minute: 0);
  }
}

class _AddToMealPlanSheet extends StatefulWidget {
  final String recipeId;
  final String recipeTitle;
  final String? courseId;
  final String? recipeServings;
  final WidgetRef ref;

  const _AddToMealPlanSheet({
    required this.recipeId,
    required this.recipeTitle,
    required this.courseId,
    required this.recipeServings,
    required this.ref,
  });

  @override
  State<_AddToMealPlanSheet> createState() => _AddToMealPlanSheetState();
}

class _AddToMealPlanSheetState extends State<_AddToMealPlanSheet> {
  DateTime _selectedDate = DateTime.now();
  late String _selectedMealType;
  late TimeOfDay _selectedTime;
  bool _timeEdited = false;
  bool _isSaving = false;

  /// How many people the meal is for; null = the recipe's own servings.
  int? _servings;

  /// The household's usual number of people (0 = none set).
  int _household = 0;

  static const _mealTypeKeys = ['Breakfast', 'Lunch', 'Dinner', 'Snack', 'Appetizer', 'Dessert'];

  @override
  void initState() {
    super.initState();
    // Detect the meal type from the recipe's course and pre-fill its default time.
    _selectedMealType = mealTypeForCourse(widget.courseId);
    _selectedTime = defaultTimeForMealType(_selectedMealType);
    // Start at the household's usual number, else the recipe's own servings.
    _household = widget.ref.read(settingsProvider).householdServings;
    if (_household > 0) _servings = _household;
  }

  Future<void> _saveUsual(int people) async {
    await widget.ref.read(settingsProvider.notifier).setHouseholdServings(people);
    if (mounted) setState(() => _household = people);
  }

  void _selectMealType(String type) {
    setState(() {
      _selectedMealType = type;
      // Keep the time in sync with the meal type until the user overrides it.
      if (!_timeEdited) _selectedTime = defaultTimeForMealType(type);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _selectedTime);
    if (picked != null && mounted) {
      setState(() {
        _selectedTime = picked;
        _timeEdited = true;
      });
    }
  }

  String _localizedMealType(BuildContext context, String type) {
    final l10n = AppLocalizations.of(context)!;
    switch (type) {
      case 'Breakfast': return l10n.mealTypeBreakfast;
      case 'Lunch': return l10n.mealTypeLunch;
      case 'Dinner': return l10n.mealTypeDinner;
      case 'Snack': return l10n.mealTypeSnack;
      case 'Appetizer': return l10n.mealTypeAppetizer;
      case 'Dessert': return l10n.mealTypeDessert;
      default: return type;
    }
  }

  /// The third quick pick's label: "This weekend", "Next weekend", or on a
  /// Friday the name of the day it lands on (Sunday).
  String _weekendLabel(AppLocalizations l10n, QuickPlanDates picks) {
    switch (picks.weekendPick) {
      case WeekendPick.thisWeekend:
        return l10n.mealPlanThisWeekend;
      case WeekendPick.nextWeekend:
        return l10n.mealPlanNextWeekend;
      case WeekendPick.weekdayName:
        final locale = Localizations.localeOf(context).toString();
        return toBeginningOfSentenceCase(DateFormat.EEEE(locale).format(picks.weekend), locale);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final picks = QuickPlanDates.forDay(DateTime.now());
    final selectedDay = DateUtils.dateOnly(_selectedDate);
    final otherDay = selectedDay != picks.today && selectedDay != picks.tomorrow && selectedDay != picks.weekend;
    final heading = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: context.appColors.textSecondary);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: SheetPresentation.surfaceRadius(context),
        ),
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xl),
        child: Material(type: MaterialType.transparency, child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: Space.xxl),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetTitle(
              l10n.mealPlanAddTitle,
              subtitle: normalizeTitle(widget.recipeTitle).title,
              inset: false,
            ),
            const SizedBox(height: Space.md),

            // Three different days, each lit only when it is the chosen one,
            // and the calendar for any other.
            Text(l10n.mealPlanDate, style: heading),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final (label, day) in [
                  (l10n.today, picks.today),
                  (l10n.dateTomorrow, picks.tomorrow),
                  (_weekendLabel(l10n, picks), picks.weekend),
                ])
                  TouchChip(
                    label: label,
                    selected: selectedDay == day,
                    onTap: () => setState(() => _selectedDate = day),
                  ),
                TouchChip(
                  icon: Icons.calendar_today_outlined,
                  label: otherDay ? _formatDate(_selectedDate) : l10n.mealPlanOtherDay,
                  selected: otherDay,
                  onTap: _pickDate,
                ),
              ],
            ),
            const SizedBox(height: Space.xl),

            // Meal type, and its usual time: tap to change it.
            Text(l10n.mealPlanMealLabel, style: heading),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final type in _mealTypeKeys)
                  TouchChip(
                    label: _localizedMealType(context, type),
                    emoji: _mealEmoji(type),
                    selected: type == _selectedMealType,
                    onTap: () => _selectMealType(type),
                  ),
              ],
            ),
            const SizedBox(height: Space.md),
            TouchChip(
              icon: Icons.schedule_rounded,
              label: _selectedTime.format(context),
              selected: false,
              onTap: _pickTime,
            ),
            const SizedBox(height: Space.xl),

            // How many people: starts at the household's usual number or the
            // recipe's own servings; the recipe itself never changes.
            Text(l10n.plannedServingsHeading, style: heading),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PlannedServingsStepper(
                  value: _servings,
                  recipeServings: widget.recipeServings,
                  onChanged: (v) => setState(() => _servings = v),
                ),
                PlannedServingsUsualAction(
                  shown: _servings ?? recipeServingsDefault(widget.recipeServings),
                  household: _household,
                  onSave: _saveUsual,
                ),
              ],
            ),
            if (servingsLabel(l10n, widget.recipeServings) case final asWritten?) ...[
              const SizedBox(height: 6),
              Text(
                l10n.plannedServingsAsWritten(asWritten),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
              ),
            ],
            const SizedBox(height: 24),

            // Add button
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _addToMealPlan,
                child: Text(_isSaving ? l10n.mealPlanAdding : l10n.mealPlanAddTitle),
              ),
            ),
            const SizedBox(height: 8),
          ],
          ),
        )),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _addToMealPlan() async {
    setState(() => _isSaving = true);

    try {
      final mealPlanDao = widget.ref.read(mealPlanDaoProvider);
      final id = 'meal_${DateTime.now().millisecondsSinceEpoch}';

      // Normalize date to midnight
      final date = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
      // Combine the chosen date + time so the day timeline places it precisely.
      final time = DateTime(date.year, date.month, date.day, _selectedTime.hour, _selectedTime.minute);

      await mealPlanDao.insertMealPlan(MealPlansCompanion.insert(
        id: id,
        date: date,
        mealType: drift.Value(_selectedMealType),
        recipeId: drift.Value(widget.recipeId),
        time: drift.Value(time),
        servings: drift.Value(normalizePlannedServings(_servings, widget.recipeServings)),
      ));

      // TODO: Kitchen Buddy hidden for now
      // KitchenBuddyIntegration.onMealPlanCompleted(widget.ref);

      if (mounted) {
        Navigator.of(context).pop();
        AppSnackbar.success(context, AppLocalizations.of(context)!.addedToMealPlan(_localizedMealType(context, _selectedMealType), _formatDate(_selectedDate)));
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.error(context, friendlyError(AppLocalizations.of(context)!, e));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return l10n.today;
    } else if (dateOnly == tomorrow) {
      return l10n.dateTomorrow;
    } else {
      final weekday = DateFormat('EEEE', locale).format(date);
      final month = DateFormat('MMM', locale).format(date);
      return l10n.mealPlanDateFormat(weekday, month, date.day);
    }
  }

  String _mealEmoji(String mealType) => switch (mealType) {
        'Breakfast' => '🌅',
        'Lunch' => '☀️',
        'Dinner' => '🌙',
        'Snack' => '🍪',
        'Appetizer' => '🥗',
        'Dessert' => '🍰',
        _ => '🍽️',
      };
}
