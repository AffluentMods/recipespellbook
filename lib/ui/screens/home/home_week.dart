import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../database/daos/meal_plan_dao.dart';
import '../../../database/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/today_provider.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/meal_color_palette.dart';
import '../../../theme/tokens.dart';
import '../../../utils/meal_times.dart';
import '../../../utils/planned_servings.dart' show plannedRecipeLocation;
import '../../../utils/recipe_title.dart';
import '../../../utils/week_start.dart';
import '../../widgets/app_controls.dart';
import '../../widgets/recipe_image.dart';
import '../planner/planner_screen.dart' show selectedPlannerDateProvider, mealTypeLabel;

/// Minutes after midnight a meal is planned for; the usual hour of its kind
/// when it has no time.
int _mealMinutes(MealPlan plan) {
  final time = plan.time;
  if (time != null) return time.hour * 60 + time.minute;
  return usualMealMinutes(plan.mealType);
}

/// What Home knows about the seven days ahead.
class HomeWeekData {
  final DateTime today;

  /// Meals by day, 0 being today, each day in the order they are eaten.
  final Map<int, List<MealPlanWithRecipe>> byDay;

  /// The planned recipe of today or tomorrow that comes next, if any.
  final MealPlanWithRecipe? next;

  /// Opens the planner on a day.
  final void Function(DateTime date) openPlanner;

  const HomeWeekData({
    required this.today,
    required this.byDay,
    required this.next,
    required this.openPlanner,
  });
}

/// Watches the next seven days of the planner for Home, phone and desktop.
class HomeWeek extends ConsumerStatefulWidget {
  final Widget Function(BuildContext context, HomeWeekData week) builder;
  const HomeWeek({super.key, required this.builder});

  @override
  ConsumerState<HomeWeek> createState() => _HomeWeekState();
}

class _HomeWeekState extends ConsumerState<HomeWeek> {
  /// The week's meals, watched from one stream for the life of the section.
  /// Made in build, every rebuild started a new stream that answered empty
  /// first, so the page shrank and grew again.
  late DateTime _today;
  late Stream<List<MealPlanWithRecipe>> _week;

  @override
  void initState() {
    super.initState();
    _watchWeek(ref.read(todayProvider));
  }

  void _watchWeek(DateTime today) {
    _today = today;
    _week = ref
        .read(mealPlanDaoProvider)
        .watchMealPlansWithRecipesForRange(_today, addDays(_today, 7));
  }

  void _openPlanner(DateTime date) {
    ref.read(selectedPlannerDateProvider.notifier).state = date;
    context.go('/planner');
  }

  @override
  Widget build(BuildContext context) {
    // Left open past midnight: follow the new day.
    final today = ref.watch(todayProvider);
    if (today != _today) _watchWeek(today);
    return StreamBuilder<List<MealPlanWithRecipe>>(
      stream: _week,
      builder: (context, snapshot) {
        final byDay = <int, List<MealPlanWithRecipe>>{};
        for (final p in snapshot.data ?? const <MealPlanWithRecipe>[]) {
          // Calendar days: `add(Duration(days: n))` adds 24 hour periods,
          // which put a meal on the wrong day around a clock change.
          final idx = calendarDaysBetween(_today, p.mealPlan.date);
          if (idx >= 0 && idx < 7) byDay.putIfAbsent(idx, () => []).add(p);
        }
        for (final meals in byDay.values) {
          meals.sort(
            (a, b) => _mealMinutes(a.mealPlan).compareTo(_mealMinutes(b.mealPlan)),
          );
        }

        // A meal leads until an hour and a half after its time: late enough
        // to still be cooking it.
        final now = ref.read(clockProvider)();
        final soon = now.hour * 60 + now.minute - 90;
        final next =
            (byDay[0] ?? const [])
                .where((m) => m.recipe != null && _mealMinutes(m.mealPlan) >= soon)
                .firstOrNull ??
            (byDay[1] ?? const []).where((m) => m.recipe != null).firstOrNull;

        return widget.builder(
          context,
          HomeWeekData(today: _today, byDay: byDay, next: next, openPlanner: _openPlanner),
        );
      },
    );
  }
}

/// The meal to cook next: its photo, when it is, and the way into it.
class NextMealCard extends StatelessWidget {
  /// Its [HomeWeekData.next] must be set.
  final HomeWeekData week;

  /// Room for the photo above the words.
  final double photo;
  const NextMealCard({super.key, required this.week, this.photo = 96});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final recipe = week.next!.recipe!;
    final plan = week.next!.mealPlan;
    final isToday = calendarDaysBetween(week.today, plan.date) == 0;
    final when = [
      if (!isToday) DateFormat.EEEE(locale).format(plan.date),
      mealTypeLabel(l10n, plan.mealType),
      if (plan.time != null) DateFormat.jm(locale).format(plan.time!),
    ].join(', ');
    void open() => context.push(plannedRecipeLocation(recipe.id, plan));
    void cook() => context.push(
      Uri.parse(plannedRecipeLocation(recipe.id, plan)).replace(
        queryParameters: {
          if (plan.servings != null) 'servings': '${plan.servings}',
          'cook': '1',
        },
      ).toString(),
    );

    return Semantics(
      container: true,
      child: Material(
        color: c.surfaceHigh,
        borderRadius: Radii.cardAll,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          // Taller than its words beside a long shopping list: they stay at
          // the foot of the photo.
          alignment: AlignmentDirectional.bottomStart,
          children: [
            Positioned.fill(
              child: RecipeImage.medium(
                imagePath: recipe.imagePath,
                recipeId: recipe.id,
                recipeName: recipe.title,
                course: recipe.courseId,
                category: recipe.categoryId,
              ),
            ),
            // Dark enough under the words for white text on any photo.
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x001A0F06), Color(0xB81A0F06), Color(0xF01A0F06)],
                    stops: [0.1, 0.5, 1],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                // The words above it are read as this button's name.
                child: Semantics(
                  button: true,
                  label: [normalizeTitle(recipe.title).title, when].join(', '),
                  child: InkWell(onTap: open),
                ),
              ),
            ),
            // The words set the height, so large text never gets cut off.
            Padding(
              padding: EdgeInsets.fromLTRB(Space.lg, photo, Space.lg, Space.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IgnorePointer(
                    child: ExcludeSemantics(child: Text(
                      when,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    )),
                  ),
                  const SizedBox(height: 2),
                  IgnorePointer(
                    child: ExcludeSemantics(child: Text(
                      normalizeTitle(recipe.title).title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Fraunces',
                        fontSize: 25,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    )),
                  ),
                  const SizedBox(height: Space.md),
                  Wrap(
                    spacing: Space.sm + 2,
                    runSpacing: Space.sm,
                    children: [
                      HeaderPill(label: l10n.homeStartCooking, onPressed: cook),
                      FilledButton(
                        onPressed: () => week.openPlanner(plan.date),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                          shape: const StadiumBorder(),
                          visualDensity: VisualDensity.standard,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          foregroundColor: Colors.white,
                        ),
                        child: Text(l10n.homeChangeMeal),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One day of the week ahead: its main meal's photo and how many more there
/// are, or a "+" when nothing is planned. Opens the planner on that day.
class HomeDayTile extends StatelessWidget {
  final HomeWeekData week;

  /// Days from today.
  final int index;
  final double height;

  /// Names the meal under its photo, where a tile is wide enough to read it.
  final bool showName;
  const HomeDayTile({
    super.key,
    required this.week,
    required this.index,
    this.height = 68,
    this.showName = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = addDays(week.today, index);
    final meals = week.byDay[index] ?? const <MealPlanWithRecipe>[];
    // Dinner stands for the day, else the first meal with a recipe.
    final shown =
        meals
            .where((m) => m.recipe != null && m.mealPlan.mealType.toLowerCase() == 'dinner')
            .firstOrNull ??
        meals.where((m) => m.recipe != null).firstOrNull ??
        meals.firstOrNull;
    final recipe = shown?.recipe;
    final names = [
      for (final m in meals)
        m.recipe?.title ?? m.mealPlan.customMeal ?? m.mealPlan.name ?? mealTypeLabel(l10n, m.mealPlan.mealType),
    ];
    final tone = shown == null
        ? c.textTertiary
        : resolveMealCardColor(shown.mealPlan.cardColor, c, c.accent);

    return Semantics(
      button: true,
      label: [
        DateFormat.MMMMEEEEd(locale).format(date),
        if (names.isEmpty) l10n.homeNothingPlanned else ...names,
      ].join(', '),
      excludeSemantics: true,
      onTap: () => week.openPlanner(date),
      child: Column(
        children: [
          Text(
            index == 0 ? l10n.today : DateFormat.E(locale).format(date),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: c.textTertiary,
            ),
          ),
          const SizedBox(height: Space.xs + 1),
          SizedBox(
            height: height,
            width: double.infinity,
            child: Material(
              color: c.fill,
              borderRadius: const BorderRadius.all(Radius.circular(14)),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (recipe != null)
                    RecipeImage.thumbnail(
                      imagePath: recipe.imagePath,
                      recipeId: recipe.id,
                      recipeName: recipe.title,
                      course: recipe.courseId,
                      category: recipe.categoryId,
                      height: height,
                    )
                  else if (shown != null)
                    Icon(Icons.restaurant_rounded, size: 24, color: tone)
                  else
                    Icon(Icons.add_rounded, size: 24, color: c.textTertiary),
                  if (meals.length > 1)
                    Positioned(
                      right: 5,
                      bottom: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: const ShapeDecoration(
                          color: Color(0xD91A0F06),
                          shape: StadiumBorder(),
                        ),
                        child: Text(
                          '+${meals.length - 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(onTap: () => week.openPlanner(date)),
                  ),
                ],
              ),
            ),
          ),
          if (showName && shown != null) ...[
            const SizedBox(height: Space.xs + 1),
            Text(
              recipe != null ? normalizeTitle(recipe.title).title : names[meals.indexOf(shown)],
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, height: 1.3, color: c.textPrimary),
            ),
          ],
        ],
      ),
    );
  }
}
