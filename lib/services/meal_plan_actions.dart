import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:uuid/uuid.dart';

import '../database/database.dart';
import '../models/user_doc_items.dart';
import '../utils/week_start.dart';

DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Meals an action put into the plan, for its Undo.
class PlannedBatch {
  final MealPlanDao _dao;
  final List<String> ids;

  /// Meals left out because the very same one was on that day already.
  final int alreadyThere;
  const PlannedBatch(this._dao, this.ids, this.alreadyThere);

  Future<void> undo() => _dao.deleteMealPlans(ids);
}

/// One meal of a saved menu.
class MenuMeal {
  /// Days after the first day of the menu, 0 to 6.
  final int day;
  final String mealType;
  final String? recipeId;

  /// What it is called: the recipe's title when it was saved, or the name
  /// the meal was given. Kept so that the meal still says something when the
  /// recipe is gone.
  final String title;

  /// Minutes after midnight, when a time was set.
  final int? minutes;
  final int? servings;
  final String? notes;
  final String? cardColor;

  const MenuMeal({
    required this.day,
    required this.mealType,
    required this.title,
    this.recipeId,
    this.minutes,
    this.servings,
    this.notes,
    this.cardColor,
  });

  Map<String, dynamic> toJson() => {
        'day': day,
        'mealType': mealType,
        'title': title,
        'recipeId': ?recipeId,
        'minutes': ?minutes,
        'servings': ?servings,
        'notes': ?notes,
        'cardColor': ?cardColor,
      };

  static MenuMeal? fromJson(Object? json) {
    if (json is! Map) return null;
    final day = json['day'];
    if (day is! int || day < 0 || day > 6) return null;
    int? within(Object? v, int low, int high) => v is int && v >= low && v <= high ? v : null;
    String? text(Object? v) => v is String && v.isNotEmpty ? v : null;
    return MenuMeal(
      day: day,
      mealType: text(json['mealType']) ?? 'Dinner',
      title: text(json['title']) ?? '',
      recipeId: text(json['recipeId']),
      minutes: within(json['minutes'], 0, 24 * 60 - 1),
      servings: within(json['servings'], 1, 99),
      notes: text(json['notes']),
      cardColor: text(json['cardColor']),
    );
  }
}

/// A week the user kept under a name.
class SavedMenu {
  final String id;
  final String name;
  final List<MenuMeal> meals;
  const SavedMenu({required this.id, required this.name, required this.meals});

  static SavedMenu? fromItem(UserDocItem item) {
    final name = item.data['name'];
    final meals = item.data['meals'];
    if (name is! String || meals is! List) return null;
    return SavedMenu(id: item.id, name: name, meals: meals.map(MenuMeal.fromJson).nonNulls.toList());
  }
}

/// Plans several meals at once: copies of a day or a week, a saved menu, a
/// meal every week. Meals are added to what is planned already; one that is
/// there already (same day, kind and dish) is not added twice. Every action
/// can be undone as a whole.
class MealPlanActions {
  final AppDatabase db;
  final MealPlanDao dao;
  MealPlanActions(this.db) : dao = db.mealPlanDao;

  static String _dish(String? recipeId, String? name) =>
      recipeId ?? 'name:${(name ?? '').trim().toLowerCase()}';

  static String _key(DateTime day, String mealType, String dish) =>
      '${day.year}-${day.month}-${day.day}|${mealType.toLowerCase()}|$dish';

  static String _keyOf(MealPlan m) =>
      _key(m.date, m.mealType, _dish(m.recipeId, m.customMeal ?? m.name));

  /// Inserts [meals], leaving out those whose key is planned already.
  Future<PlannedBatch> _add(List<(String key, MealPlansCompanion)> meals) => db.transaction(() async {
        if (meals.isEmpty) return PlannedBatch(dao, const [], 0);
        final days = [for (final (_, m) in meals) m.date.value]..sort();
        final there = {
          for (final m in await dao.getMealPlansForDateRange(days.first, days.last)) _keyOf(m),
        };
        final added = [
          for (final (key, m) in meals)
            if (!there.contains(key)) m,
        ];
        await dao.insertMealPlans(added);
        return PlannedBatch(dao, [for (final m in added) m.id.value], meals.length - added.length);
      });

  /// [meal] planned again on [day], as it is: same time, people, notes.
  static (String, MealPlansCompanion) _copy(MealPlan meal, DateTime day) {
    final now = DateTime.now();
    final time = meal.time;
    return (
      _key(day, meal.mealType, _dish(meal.recipeId, meal.customMeal ?? meal.name)),
      meal.toCompanion(false).copyWith(
            id: Value('meal_${const Uuid().v4()}'),
            date: Value(day),
            time: Value(time == null ? null : DateTime(day.year, day.month, day.day, time.hour, time.minute)),
            alertSent: const Value(false),
            createdAt: Value(now),
            updatedAt: Value(now),
            deletedAt: const Value(null),
          ),
    );
  }

  /// Copies [length] days from [from] so that they start on [to].
  Future<PlannedBatch> copyDays({required DateTime from, required DateTime to, int length = 1}) async {
    final start = _dayOf(from);
    final target = _dayOf(to);
    final meals = await dao.getMealPlansForDateRange(start, addDays(start, length - 1));
    return _add([
      for (final m in meals) _copy(m, addDays(target, calendarDaysBetween(start, m.date))),
    ]);
  }

  /// Plans [meal] again on the same weekday of each of the next [weeks]
  /// weeks.
  Future<PlannedBatch> repeatWeekly(MealPlan meal, {required int weeks}) => _add([
        for (var i = 1; i <= weeks; i++) _copy(meal, addDays(_dayOf(meal.date), 7 * i)),
      ]);

  // ── Menus ──

  Stream<List<SavedMenu>> watchMenus() => db.userDocsDao.watchItems(UserDocKeys.menus).map((items) =>
      items.map(SavedMenu.fromItem).nonNulls.toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())));

  /// Keeps the seven days from [weekStart] as a menu. Returns its id, or
  /// null when nothing is planned in them.
  Future<String?> saveWeekAsMenu(DateTime weekStart, String name) async {
    final start = _dayOf(weekStart);
    final planned = await dao.getMealPlansWithRecipesInRange(start, addDays(start, 7));
    if (planned.isEmpty) return null;
    final meals = [
      for (final p in planned)
        MenuMeal(
          day: calendarDaysBetween(start, p.mealPlan.date),
          mealType: p.mealPlan.mealType,
          title: p.recipe?.title ?? p.mealPlan.customMeal ?? p.mealPlan.name ?? '',
          recipeId: p.mealPlan.recipeId,
          minutes: switch (p.mealPlan.time) {
            final t? => t.hour * 60 + t.minute,
            null => null,
          },
          servings: p.mealPlan.servings,
          notes: p.mealPlan.notes,
          cardColor: p.mealPlan.cardColor,
        ),
    ];
    final id = 'menu_${const Uuid().v4()}';
    await db.userDocsDao.putItem(UserDocKeys.menus, id, {
      'name': name.trim(),
      'meals': [for (final m in meals) m.toJson()],
    });
    return id;
  }

  Future<void> deleteMenu(String id) => db.userDocsDao.removeItem(UserDocKeys.menus, id);

  /// Puts a removed menu back.
  Future<void> restoreMenu(SavedMenu menu) => db.userDocsDao.putItem(UserDocKeys.menus, menu.id, {
        'name': menu.name,
        'meals': [for (final m in menu.meals) m.toJson()],
      });

  /// Plans [menu] with its first day on [start]. A recipe that is gone is
  /// planned by name.
  Future<PlannedBatch> applyMenu(SavedMenu menu, DateTime start) async {
    final first = _dayOf(start);
    final wanted = {for (final m in menu.meals) ?m.recipeId};
    final here = {
      for (final r in await (db.select(db.recipes)
            ..where((r) => r.id.isIn(wanted) & r.deletedAt.isNull()))
          .get())
        r.id,
    };
    return _add([
      for (final m in menu.meals) _planMenuMeal(m, addDays(first, m.day), here.contains(m.recipeId)),
    ]);
  }

  static (String, MealPlansCompanion) _planMenuMeal(MenuMeal m, DateTime day, bool hasRecipe) {
    final recipeId = hasRecipe ? m.recipeId : null;
    final name = hasRecipe || m.title.isEmpty ? null : m.title;
    return (
      _key(day, m.mealType, _dish(recipeId, name)),
      MealPlansCompanion.insert(
        id: 'meal_${const Uuid().v4()}',
        date: day,
        mealType: Value(m.mealType),
        recipeId: Value(recipeId),
        customMeal: Value(name),
        time: Value(switch (m.minutes) {
          final t? => DateTime(day.year, day.month, day.day, t ~/ 60, t % 60),
          null => null,
        }),
        servings: Value(m.servings),
        notes: Value(m.notes),
        cardColor: Value(m.cardColor),
      ),
    );
  }
}
