// © 2026 Affluent Labs LLC. All rights reserved.

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/database_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/today_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/meal_color_palette.dart';
import '../../theme/tokens.dart';
import '../../utils/meal_times.dart';
import '../../utils/planned_servings.dart'
    show normalizePlannedServings, plannedRecipeLocation;
import '../../utils/recipe_title.dart';
import '../../utils/text_scale.dart';
import '../../utils/week_start.dart';
import '../screens/planner/planner_screen.dart'
    show mealPlansForRangeProvider, mealTypeLabel;
import 'app_snackbar.dart';
import 'keycap.dart' show shortcutLabel, usesCommandKey;
import 'recipe_image.dart';

/// SharedPreferences key persisting whether the desktop bottom week dock is
/// expanded (`true`) or collapsed (`false`).
const String kWeekDockVisiblePrefKey = 'desktop_week_dock_visible';

const Duration _kDockUndoDuration = Duration(seconds: 6);

/// Shared drag payload used by desktop recipe lists and [DesktopWeekDock] so
/// recipes can be dragged straight onto any day in the bottom week strip and
/// existing planned meals can be dragged between days.
class RecipeDragPayload {
  final Recipe? recipe;
  final MealPlanWithRecipe? existingMeal;

  const RecipeDragPayload.recipe(Recipe this.recipe) : existingMeal = null;
  const RecipeDragPayload.meal(MealPlanWithRecipe this.existingMeal)
      : recipe = null;
}

/// Persisted visibility notifier for [DesktopWeekDock]. Defaults to `true`
/// (expanded) and syncs with [SharedPreferences].
class WeekDockVisibleNotifier extends StateNotifier<bool> {
  bool _mutatedByUser = false;
  bool _loaded = false;

  WeekDockVisibleNotifier() : super(true) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getBool(kWeekDockVisiblePrefKey);
      _loaded = true;
      if (saved != null && mounted && !_mutatedByUser) {
        state = saved;
      }
    } catch (_) {
      _loaded = true;
    }
  }

  Future<void> set(bool visible) async {
    final wasLoaded = _loaded;
    _mutatedByUser = true;
    if (state == visible && wasLoaded) return;
    state = visible;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kWeekDockVisiblePrefKey, visible);
    } catch (_) {}
  }

  Future<void> toggle() => set(!state);
}

final weekDockVisibleProvider =
    StateNotifierProvider<WeekDockVisibleNotifier, bool>(
  (ref) => WeekDockVisibleNotifier(),
);

KeyEvent? _lastHandledWeekDockKeyEvent;

bool _isEditableTextFocused() {
  final ctx = FocusManager.instance.primaryFocus?.context;
  if (ctx == null) return false;
  return ctx.widget is EditableText ||
      ctx.findAncestorWidgetOfExactType<EditableText>() != null;
}

bool _isWeekDockToggleKey(KeyEvent event) {
  if (event is! KeyDownEvent) return false;
  if (event.logicalKey != LogicalKeyboardKey.keyJ) return false;
  final kb = HardwareKeyboard.instance;
  if (kb.isAltPressed || kb.isShiftPressed) return false;
  final primary = usesCommandKey ? kb.isMetaPressed : kb.isControlPressed;
  final opposite = usesCommandKey ? kb.isControlPressed : kb.isMetaPressed;
  return primary && !opposite;
}

bool _handleWeekDockToggleKey(
  BuildContext context,
  WidgetRef ref,
  KeyEvent event,
) {
  if (identical(event, _lastHandledWeekDockKeyEvent)) return false;
  if (!_isWeekDockToggleKey(event)) return false;
  if (!TickerMode.valuesOf(context).enabled) return false;
  if (ModalRoute.of(context)?.isCurrent == false) return false;
  if (_isEditableTextFocused()) return false;
  _lastHandledWeekDockKeyEvent = event;
  ref.read(weekDockVisibleProvider.notifier).toggle();
  return true;
}

int _dockMealMinutes(MealPlan plan) {
  final t = plan.time;
  if (t != null) return t.hour * 60 + t.minute;
  return usualMealMinutes(plan.mealType);
}

class _WeekDockShortcutScopeMarker extends InheritedWidget {
  const _WeekDockShortcutScopeMarker({required super.child});

  @override
  bool updateShouldNotify(_WeekDockShortcutScopeMarker oldWidget) => false;
}

/// Declarative shortcut wrapper that toggles [weekDockVisibleProvider] on
/// Ctrl+J (Windows/Linux) or Cmd+J (macOS). Coordinates with any descendant
/// [DesktopWeekDock] so the shortcut toggles exactly once and is ignored while
/// editing text or when the route/ticker is inactive.
class WeekDockShortcutScope extends ConsumerStatefulWidget {
  final Widget child;
  const WeekDockShortcutScope({super.key, required this.child});

  @override
  ConsumerState<WeekDockShortcutScope> createState() =>
      _WeekDockShortcutScopeState();
}

class _WeekDockShortcutScopeState extends ConsumerState<WeekDockShortcutScope> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleGlobalKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
    super.dispose();
  }

  bool _handleGlobalKey(KeyEvent event) {
    if (!mounted) return false;
    return _handleWeekDockToggleKey(context, ref, event);
  }

  @override
  Widget build(BuildContext context) {
    return _WeekDockShortcutScopeMarker(child: widget.child);
  }
}

/// Reusable Kitchen Table bottom week dock ("Your week").
///
/// Sits along the bottom of desktop list/browse views so users can drag recipes
/// onto any day of the current week or drag existing meals between days.
/// Toggles open/collapsed with Ctrl+J (Cmd+J on macOS) or the Hide/Show button.
class DesktopWeekDock extends ConsumerStatefulWidget {
  const DesktopWeekDock({super.key});

  @override
  ConsumerState<DesktopWeekDock> createState() => _DesktopWeekDockState();
}

class _DesktopWeekDockState extends ConsumerState<DesktopWeekDock> {
  bool _handlerRegistered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inScope = context
            .dependOnInheritedWidgetOfExactType<_WeekDockShortcutScopeMarker>() !=
        null;
    if (!inScope && !_handlerRegistered) {
      HardwareKeyboard.instance.addHandler(_handleGlobalKey);
      _handlerRegistered = true;
    } else if (inScope && _handlerRegistered) {
      HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
      _handlerRegistered = false;
    }
  }

  @override
  void dispose() {
    if (_handlerRegistered) {
      HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
      _handlerRegistered = false;
    }
    super.dispose();
  }

  bool _handleGlobalKey(KeyEvent event) {
    if (!mounted) return false;
    return _handleWeekDockToggleKey(context, ref, event);
  }

  Future<void> _scheduleDroppedRecipe(Recipe recipe, DateTime day) async {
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
      duration: _kDockUndoDuration,
      onAction: () => dao.deleteMealPlan(id),
    );
  }

  Future<void> _moveDroppedMeal(
    MealPlanWithRecipe plan,
    DateTime targetDay,
  ) async {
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
      duration: _kDockUndoDuration,
      onAction: () => dao.updateMealPlanSchedule(orig.id, origDay, orig.time),
    );
  }

  Future<void> _handleDrop(RecipeDragPayload payload, DateTime day) async {
    if (payload.recipe != null) {
      await _scheduleDroppedRecipe(payload.recipe!, day);
    } else if (payload.existingMeal != null) {
      await _moveDroppedMeal(payload.existingMeal!, day);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final visible = ref.watch(weekDockVisibleProvider);
    final weekStartDay =
        ref.watch(settingsProvider.select((s) => s.weekStartDay));
    final today = ref.watch(todayProvider);
    final weekStart = startOfWeek(today, weekStartDay);
    final weekDates = List.generate(7, (i) => addDays(weekStart, i));

    final mealsAsync = ref.watch(
      mealPlansForRangeProvider(
        (start: weekStart, end: addDays(weekStart, 7)),
      ),
    );
    final weekMeals = mealsAsync.valueOrNull ?? const <MealPlanWithRecipe>[];

    final mealsByDay = <DateTime, List<MealPlanWithRecipe>>{};
    for (final m in weekMeals) {
      final d = DateTime(
        m.mealPlan.date.year,
        m.mealPlan.date.month,
        m.mealPlan.date.day,
      );
      mealsByDay.putIfAbsent(d, () => []).add(m);
    }
    for (final dayMeals in mealsByDay.values) {
      dayMeals.sort((a, b) {
        final cmp = _dockMealMinutes(a.mealPlan)
            .compareTo(_dockMealMinutes(b.mealPlan));
        if (cmp != 0) return cmp;
        return a.mealPlan.id.compareTo(b.mealPlan.id);
      });
    }

    final windowWidth = MediaQuery.sizeOf(context).width;
    final isWide = windowWidth >= 1800;
    final growth = textGrowth(context);
    final shortcut = shortcutLabel(context, 'J');

    if (!visible) {
      return Semantics(
        container: true,
        label: l10n.homeYourWeek,
        child: Container(
          key: const ValueKey('week-dock-collapsed'),
          height: 36 + (growth - 1.0) * 20,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: c.desktopChrome,
            border: Border(top: BorderSide(color: c.hairline)),
          ),
          child: Row(
            children: [
              Text(
                l10n.homeYourWeek,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  l10n.plannerMealCount(weekMeals.length),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: c.textSecondary),
                ),
              ),
              const SizedBox(width: 12),
              Tooltip(
                message: shortcut,
                child: TextButton(
                  key: const ValueKey('week-dock-show'),
                  onPressed: () =>
                      ref.read(weekDockVisibleProvider.notifier).set(true),
                  style: TextButton.styleFrom(
                    foregroundColor: c.accentText,
                    visualDensity: VisualDensity.compact,
                    minimumSize: const Size(0, 28),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(l10n.weekDockShow),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: l10n.homeYourWeek,
      child: Container(
        key: const ValueKey('week-dock-open'),
        height: (isWide ? 116.0 : 92.0) + (growth - 1.0) * 72.0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: c.desktopChrome,
          border: Border(top: BorderSide(color: c.hairline)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: (isWide ? 120.0 : 94.0) + (growth - 1.0) * 44.0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.homeYourWeek,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: isWide ? 17 : 15,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Tooltip(
                    message: l10n.weekDockHideTooltip(shortcut),
                    child: InkWell(
                      key: const ValueKey('week-dock-hide'),
                      onTap: () =>
                          ref.read(weekDockVisibleProvider.notifier).set(false),
                      borderRadius: Radii.xsAll,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          l10n.weekDockHide,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: c.accentText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            for (var i = 0; i < weekDates.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _WeekDockDayCell(
                  key: ValueKey(
                    'week-dock-day-${weekDates[i].year}-${weekDates[i].month}-${weekDates[i].day}',
                  ),
                  date: weekDates[i],
                  isToday: weekDates[i] == today,
                  isWide: isWide,
                  meals: mealsByDay[weekDates[i]] ?? const [],
                  onDrop: (payload) => _handleDrop(payload, weekDates[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _WeekDockDayCell extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final bool isWide;
  final List<MealPlanWithRecipe> meals;
  final ValueChanged<RecipeDragPayload> onDrop;

  const _WeekDockDayCell({
    super.key,
    required this.date,
    required this.isToday,
    required this.isWide,
    required this.meals,
    required this.onDrop,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final brightness = Theme.of(context).brightness;
    final dayAbbrev = DateFormat.E(locale).format(date);

    return DragTarget<RecipeDragPayload>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidateData, _) {
        final hovering = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: Motion.fast,
          padding: const EdgeInsets.fromLTRB(7, 5, 7, 5),
          decoration: BoxDecoration(
            color: hovering ? c.selectedFill : c.desktopPage,
            borderRadius: Radii.mdAll,
            border: hovering
                ? Border.all(color: c.accent, width: 2)
                : (isToday
                    ? Border.all(color: c.accent.withValues(alpha: 0.45))
                    : null),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      dayAbbrev,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                        color: isToday ? c.accentText : c.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${date.day}',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                      color: isToday ? c.accentText : c.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Expanded(
                child: meals.isEmpty
                    ? Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l10n.weekDockNothingYet,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: c.textTertiary,
                          ),
                        ),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          for (var i = 0; i < meals.length && i < 4; i++) ...[
                            if (i > 0) const SizedBox(width: 4),
                            Flexible(
                              child: _WeekDockMealThumb(
                                key: ValueKey(
                                  'week-dock-meal-${meals[i].mealPlan.id}',
                                ),
                                plan: meals[i],
                                isWide: isWide,
                                brightness: brightness,
                              ),
                            ),
                          ],
                          if (meals.length > 4) ...[
                            const SizedBox(width: 4),
                            Container(
                              key: ValueKey(
                                'week-dock-overflow-${date.year}-${date.month}-${date.day}',
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: c.desktopWell,
                                borderRadius: Radii.xsAll,
                                border: Border.all(color: c.hairline),
                              ),
                              child: Text(
                                '+${meals.length - 4}',
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: c.textSecondary,
                                ),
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

class _WeekDockMealThumb extends StatelessWidget {
  final MealPlanWithRecipe plan;
  final bool isWide;
  final Brightness brightness;

  const _WeekDockMealThumb({
    super.key,
    required this.plan,
    required this.isWide,
    required this.brightness,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final recipe = plan.recipe;
    final title = normalizeTitle(
      recipe?.title ?? plan.mealPlan.name ?? plan.mealPlan.customMeal ?? l10n.meal,
    ).title;
    final mealColor = resolveMealCardColor(
      plan.mealPlan.cardColor,
      c,
      MealPalette.colorFor(plan.mealPlan.mealType, brightness),
    );
    final label = '${mealTypeLabel(l10n, plan.mealPlan.mealType)}: $title';
    final maxWidth = isWide ? 60.0 : 38.0;
    final thumbHeight = isWide ? 54.0 : 34.0;

    final thumb = Tooltip(
      message: label,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Material(
          color: c.surfaceHigh,
          borderRadius: BorderRadius.circular(7),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              if (recipe != null) {
                context.push(plannedRecipeLocation(recipe.id, plan.mealPlan));
              } else {
                context.go('/planner');
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: thumbHeight,
                  child: recipe != null
                      ? RecipeImage.thumbnail(
                          imagePath: recipe.imagePath,
                          recipeId: recipe.id,
                          recipeName: recipe.title,
                          course: recipe.courseId,
                          category: recipe.categoryId,
                          height: thumbHeight,
                        )
                      : Center(
                          child: Icon(
                            Icons.restaurant_rounded,
                            size: 16,
                            color: c.textTertiary,
                          ),
                        ),
                ),
                Container(height: 4, color: mealColor),
              ],
            ),
          ),
        ),
      ),
    );

    return Draggable<RecipeDragPayload>(
      data: RecipeDragPayload.meal(plan),
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        elevation: 6,
        borderRadius: Radii.mdAll,
        color: mealColor,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 180),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: MealPalette.onMealFor(mealColor, brightness),
              ),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: thumb),
      child: thumb,
    );
  }
}
