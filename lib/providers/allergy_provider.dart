import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/allergen_data.dart';
import '../l10n/app_localizations.dart';
import '../services/allergy_check_service.dart';
import 'database_provider.dart';
import 'settings_provider.dart';

/// Allergy warnings the user turned off: recipe id to the allergens that were
/// on the warning at that time. Other allergens still warn.
final dismissedAllergyWarningsProvider =
    StateNotifierProvider<DismissedAllergyWarningsNotifier, Map<String, Set<Allergen>>>((ref) {
  return DismissedAllergyWarningsNotifier();
});

class DismissedAllergyWarningsNotifier extends StateNotifier<Map<String, Set<Allergen>>> {
  static const _storageKey = 'dismissed_allergy_warnings';

  DismissedAllergyWarningsNotifier() : super({}) {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_storageKey) ?? [];

    final Map<String, Set<Allergen>> loaded = {};
    for (final entry in stored) {
      final parts = entry.split('|');
      if (parts.length == 2) {
        final recipeId = parts[0];
        final allergenNames = parts[1].split(',');
        // A name this version does not know is no reason to hide another one.
        final known = Allergen.values.where((a) => allergenNames.contains(a.name)).toSet();
        if (known.isNotEmpty) loaded[recipeId] = known;
      }
    }
    state = loaded;
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = state.entries.map((e) {
      final allergenNames = e.value.map((a) => a.name).join(',');
      return '${e.key}|$allergenNames';
    }).toList();
    await prefs.setStringList(_storageKey, entries);
  }

  void dismissForRecipe(String recipeId, Set<Allergen> allergens) {
    state = {
      ...state,
      recipeId: {...(state[recipeId] ?? {}), ...allergens},
    };
    _saveToStorage();
  }

  void restoreForRecipe(String recipeId) {
    final newState = Map<String, Set<Allergen>>.from(state);
    newState.remove(recipeId);
    state = newState;
    _saveToStorage();
  }

  void restoreAll() {
    state = {};
    _saveToStorage();
  }

  bool isDismissed(String recipeId, Allergen allergen) {
    return state[recipeId]?.contains(allergen) ?? false;
  }

  Set<Allergen> getDismissedForRecipe(String recipeId) {
    return state[recipeId] ?? {};
  }
}

/// Goes up a short while after recipes change, so an import counts once.
class _RecipesChanged extends Notifier<int> {
  static const _settle = Duration(milliseconds: 500);

  @override
  int build() {
    final db = ref.watch(databaseProvider);
    Timer? timer;
    final sub = db
        .tableUpdates(TableUpdateQuery.onAllTables([db.recipes, db.ingredients, db.recipeLinks]))
        .listen((_) {
      timer?.cancel();
      timer = Timer(_settle, () => state++);
    });
    ref.onDispose(() {
      timer?.cancel();
      sub.cancel();
    });
    return 0;
  }
}

final _recipesChangedProvider = NotifierProvider<_RecipesChanged, int>(_RecipesChanged.new);

/// The user's allergies as one value that only changes when they do.
class _Allergies {
  const _Allergies(this.list, this.language);
  final List<Allergen> list;
  final String language;

  @override
  bool operator ==(Object other) =>
      other is _Allergies && language == other.language && listEquals(list, other.list);

  @override
  int get hashCode => Object.hash(language, Object.hashAll(list));
}

/// "system" is the language of the device, English when the app has none.
String _languageOf(String code) {
  final wanted = code == 'system' ? PlatformDispatcher.instance.locale.languageCode : code;
  return AppLocalizations.supportedLocales.any((l) => l.languageCode == wanted) ? wanted : 'en';
}

final _allergyIndexProvider = Provider<RecipeAllergyIndex>((ref) {
  final wanted = ref.watch(settingsProvider.select((s) => _Allergies(s.allergens, _languageOf(s.languageCode))));
  return RecipeAllergyIndex(allergies: wanted.list, appLanguage: wanted.language);
});

/// The user's allergens in the whole library. Shared by every card, and the
/// database is left alone while no allergies are set.
final libraryAllergiesProvider = FutureProvider<LibraryAllergies>((ref) async {
  final index = ref.watch(_allergyIndexProvider);
  if (index.allergies.isEmpty) return (found: const <String, List<Allergen>>{}, clear: const <String>{});
  ref.watch(_recipesChangedProvider);
  return index.load(ref.watch(databaseProvider));
});

/// What the recipes linked in a recipe bring along, for its allergy warning.
final linkedAllergyLinesProvider =
    FutureProvider.autoDispose.family<List<List<AllergyLine>>, String>((ref, recipeId) {
  ref.watch(_recipesChangedProvider);
  return linkedAllergyLines(ref.watch(databaseProvider), recipeId);
});
