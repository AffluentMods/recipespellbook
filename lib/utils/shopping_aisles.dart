import '../data/localized_defaults.dart';
import '../database/database.dart';
import '../database/seeded_defaults.dart';
import '../l10n/app_localizations.dart';
import 'ingredient_utils.dart';

/// The aisles of the shopping list, in the order of the user's shopping
/// categories. An aisle the user deleted keeps its place from the usual
/// store layout, after the ones they kept.
class ShoppingAisles {
  ShoppingAisles(List<ShoppingCategory> saved) {
    for (final category in saved) {
      _names[category.id] = category.name;
      _ids.putIfAbsent(category.id, () => category.id);
      _ids.putIfAbsent(SeededDefaults.seedIdOf(category.id), () => category.id);
      _places.putIfAbsent(category.id, () => _places.length);
    }
    // Last in the user's order too, it stays behind what comes below.
    final last = saved.lastOrNull?.id;
    if (last != null && last == _ids['other']) _places[last] = 1 << 20;
    for (final usual in LocalizedDefaults.sortedShoppingCategories) {
      if (usual.id != 'other') _places.putIfAbsent(_ids[usual.id] ?? usual.id, () => _places.length);
    }
    _places.putIfAbsent(_ids['other'] ?? 'other', () => 1 << 20);
  }

  final _names = <String, String>{};
  final _ids = <String, String>{};
  final _places = <String, int>{};

  /// The aisle an item's category stands for: older names of an aisle, and
  /// the copy of it that this account has.
  String idOf(String category) => _ids[category] ?? _ids[canonicalCategoryId(category)] ?? canonicalCategoryId(category);

  /// Unknown aisles go in front of "Other".
  int _placeOf(String id) => _places[id] ?? (1 << 19);

  int compare(String a, String b) => _placeOf(a).compareTo(_placeOf(b));

  String nameOf(String id, AppLocalizations l10n) => labelOf(id, _names[id], l10n);

  /// What to call an aisle on screen. The built-in ones are stored in
  /// English, so they are translated here; one the user named keeps its name.
  static String labelOf(String id, String? name, AppLocalizations l10n) {
    final builtIn = canonicalCategoryId(SeededDefaults.seedIdOf(id));
    final english = getShoppingCategoryDisplayName(builtIn);
    if (name != null && name != english) return name;
    return l10n.localeName.startsWith('en') ? english : LocalizedDefaults(l10n).getShoppingCategoryDisplayName(builtIn);
  }

  static final _emojis = {for (final c in LocalizedDefaults.sortedShoppingCategories) c.id: c.emoji};

  static String emojiOf(String id) => _emojis[SeededDefaults.seedIdOf(id)] ?? _emojis[canonicalCategoryId(id)] ?? '📦';
}
