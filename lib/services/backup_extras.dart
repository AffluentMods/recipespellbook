import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database.dart';
import '../database/seeded_defaults.dart';
import '../models/user_doc_items.dart';
import 'cook_history_service.dart';

/// What a full backup holds besides recipes, lists, meals, tags and custom
/// categories: shopping aisles, changes to the built-in categories, which
/// ingredient goes where, when recipes were cooked, menus and other personal
/// documents, and the settings. Older versions of the app skip these keys.
abstract final class BackupExtras {
  /// The settings a backup carries. Nothing about the account, the sync or
  /// this very device, and no other preference is ever written by a restore.
  static const settings = {
    'app_theme', 'theme_mode', 'kitchen_buddy_enabled', 'kitchen_buddy_state', 'measurement_system',
    'language_code', 'quick_access_show_history', 'quick_access_history_count', 'quick_access_show_meal_plan',
    'quick_access_show_pinned', 'recipe_placeholder_mode', 'cookbook_placeholder_mode', 'allergens',
    'recipe_edit_layout', 'text_scale_factor', 'week_start_day', 'household_servings', 'ingredient_layout',
    'show_surprise_me', 'auto_convert_units', 'home_hidden_sections', 'custom_theme_bg', 'custom_theme_primary',
    'custom_theme_accent', 'custom_theme_dark_linked', 'custom_theme_dark_bg', 'custom_theme_dark_primary',
    'custom_theme_dark_accent', 'enabledNutrients', 'nutritionPalette', 'nutritionChartStyle', 'community_view_mode',
    'plannerViewMode', 'shoppingGroupMode', 'recipe_font_scale', 'dismissed_allergy_warnings', 'rpg_profile',
    'rpg_companion', 'notif_prep_reminders', 'notif_prep_reminder_minutes',
  };

  static Future<Map<String, dynamic>> collect(AppDatabase db) async {
    return {
      'shoppingCategories': [
        for (final c in await db.select(db.shoppingCategories).get())
          if (c.deletedAt == null)
            {
              'id': c.id, 'name': c.name, 'iconName': c.iconName, 'sortOrder': c.sortOrder,
              'isDefault': c.isDefault, 'isHidden': c.isHidden,
            },
      ],
      'categories': [
        for (final c in await db.select(db.categories).get())
          if (c.deletedAt == null)
            {'id': c.id, 'name': c.name, 'sortOrder': c.sortOrder, 'isDefault': c.isDefault, 'isHidden': c.isHidden},
      ],
      'ingredientAisles': {
        for (final m in await db.select(db.userIngredientMappings).get()) m.ingredient: m.shoppingCategoryId,
      },
      'ingredientFoods': [
        for (final m in await db.select(db.ingredientUsdaMappings).get())
          {'name': m.ingredientName, 'fdcId': m.fdcId, 'gramsPer': m.gramsPer, 'portion': m.portionDescription},
      ],
      'userDocs': [for (final d in await db.select(db.userDocs).get()) {'key': d.key, 'json': d.json}],
      ...await _preferences(),
    };
  }

  /// Preferences that cannot be read never cost anyone their backup.
  static Future<Map<String, dynamic>> _preferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {
        'cookHistory': {
          for (final e in (await CookHistoryService.lastCooked()).entries) e.key: e.value.millisecondsSinceEpoch,
        },
        'settings': {
          for (final key in settings)
            if (prefs.get(key) case final value?) key: value,
        },
      };
    } catch (e) {
      debugPrint('[Export] Left out settings: $e');
      return const {};
    }
  }

  /// Puts back what the tables hold. In the transaction of the restore.
  /// What the user changed here stays; [recipes] and [aisles] are the ids the
  /// restored rows have now.
  static Future<void> restoreAisles(AppDatabase db, Map<String, dynamic> data, Map<String, String> aisles) async {
    final here = {for (final c in await db.select(db.shoppingCategories).get()) c.id: c};
    final byName = {
      for (final c in here.values)
        if (c.deletedAt == null) c.name.trim().toLowerCase(): c.id,
    };
    for (final c in _maps(data['shoppingCategories'])) {
      final (id, name) = (c['id'], _name(c['name']));
      if (id is! String || name == null) continue;
      final row = ShoppingCategoriesCompanion(
        name: Value(name),
        iconName: Value(c['iconName'] is String ? c['iconName'] as String : null),
        sortOrder: Value(_int(c['sortOrder'])),
        isHidden: Value(c['isHidden'] == true),
      );
      final local = here[id];
      if (local != null) {
        // The same aisle. The one here gives way while nobody has changed it.
        if (local.deletedAt == null &&
            !SeededDefaults.untouched(SeededDefaults.shoppingCategoryRows, id, row) &&
            SeededDefaults.untouched(SeededDefaults.shoppingCategoryRows, id, local)) {
          await (db.update(db.shoppingCategories)..where((t) => t.id.equals(id))).write(row);
        }
        continue;
      }
      if (byName[name.toLowerCase()] case final same?) {
        aisles[id] = same;
        continue;
      }
      if (SeededDefaults.untouched(SeededDefaults.shoppingCategoryRows, id, row)) continue; // deleted here
      await db.into(db.shoppingCategories).insert(row.copyWith(id: Value(id)));
    }
    final known = {for (final m in await db.select(db.userIngredientMappings).get()) m.ingredient};
    final mapped = data['ingredientAisles'];
    if (mapped is Map) {
      for (final e in mapped.entries) {
        if (e.key is! String || e.value is! String || known.contains(e.key)) continue;
        await db.into(db.userIngredientMappings).insert(UserIngredientMappingsCompanion.insert(
            ingredient: e.key as String, shoppingCategoryId: aisles[e.value] ?? e.value as String));
      }
    }
  }

  static Future<void> restoreCategories(AppDatabase db, Map<String, dynamic> data) async {
    final here = {for (final c in await db.select(db.categories).get()) c.id: c};
    for (final c in _maps(data['categories'])) {
      final (id, name) = (c['id'], _name(c['name']));
      if (id is! String || name == null) continue;
      final row = CategoriesCompanion(
          name: Value(name), sortOrder: Value(_int(c['sortOrder'])), isHidden: Value(c['isHidden'] == true));
      final local = here[id];
      if (local == null) {
        if (SeededDefaults.untouched(SeededDefaults.categoryRows, id, row)) continue;
        await db.into(db.categories).insert(row.copyWith(id: Value(id)));
      } else if (local.deletedAt == null &&
          !SeededDefaults.untouched(SeededDefaults.categoryRows, id, row) &&
          SeededDefaults.untouched(SeededDefaults.categoryRows, id, local)) {
        await (db.update(db.categories)..where((t) => t.id.equals(id))).write(row);
      }
    }
    final known = {for (final m in await db.select(db.ingredientUsdaMappings).get()) m.ingredientName};
    for (final m in _maps(data['ingredientFoods'])) {
      final (name, fdcId) = (m['name'], m['fdcId']);
      if (name is! String || fdcId is! int || known.contains(name)) continue;
      await db.into(db.ingredientUsdaMappings).insert(IngredientUsdaMappingsCompanion.insert(
            ingredientName: name,
            fdcId: fdcId,
            gramsPer: Value((m['gramsPer'] as num?)?.toDouble()),
            portionDescription: Value(m['portion'] is String ? m['portion'] as String : null),
          ));
    }
  }

  /// Menus and the like name recipes by id, wherever in the document.
  static Future<void> restoreDocs(AppDatabase db, Map<String, dynamic> data, Map<String, String> recipes) async {
    Object? renamed(Object? value) => switch (value) {
          final String s => recipes[s] ?? s,
          final List l => [for (final v in l) renamed(v)],
          final Map m => {for (final e in m.entries) '${recipes[e.key] ?? e.key}': renamed(e.value)},
          _ => value,
        };
    for (final d in _maps(data['userDocs'])) {
      final (key, json) = (d['key'], d['json']);
      if (key is! String || json is! String || key.length > 50) continue;
      final items = [
        for (final i in UserDocItems.decode(json))
          UserDocItem(
              id: i.id, updatedAt: i.updatedAt, deleted: i.deleted, data: (renamed(i.data) as Map).cast<String, dynamic>()),
      ];
      if (items.isNotEmpty) await db.userDocsDao.mergeItems(key, items);
    }
  }

  /// What is kept in preferences, once the rows are in. A setting that was
  /// chosen here already stays.
  static Future<void> restorePreferences(Map<String, dynamic> data, Map<String, String> recipes) async {
    try {
      final history = data['cookHistory'];
      if (history is Map) {
        final known = await CookHistoryService.lastCooked();
        for (final e in history.entries) {
          if (e.value is! int) continue;
          final id = recipes[e.key] ?? '${e.key}';
          final at = DateTime.fromMillisecondsSinceEpoch(e.value as int);
          if (known[id]?.isBefore(at) ?? true) await CookHistoryService.recordCooked(id, at: at);
        }
      }
      final saved = data['settings'];
      if (saved is! Map) return;
      final prefs = await SharedPreferences.getInstance();
      for (final key in settings) {
        if (prefs.containsKey(key)) continue;
        switch (saved[key]) {
          case final String v when v.length < 100000:
            await prefs.setString(key, v);
          case final bool v:
            await prefs.setBool(key, v);
          case final int v:
            await prefs.setInt(key, v);
          case final double v:
            await prefs.setDouble(key, v);
          case final List v when v.every((e) => e is String):
            await prefs.setStringList(key, v.cast<String>());
        }
      }
    } catch (e) {
      debugPrint('[Import] Left out settings: $e');
    }
  }

  static Iterable<Map<String, dynamic>> _maps(Object? rows) =>
      rows is List ? rows.whereType<Map<String, dynamic>>() : const [];
  static int _int(Object? value) => value is num ? value.round() : 0;

  /// A name as the tables take it, 1 to 50 characters.
  static String? _name(Object? value) {
    final name = value is String ? value.trim() : '';
    return name.isEmpty ? null : (name.length > 50 ? name.substring(0, 50) : name);
  }
}
