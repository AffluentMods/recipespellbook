import '../database/database.dart';
import '../models/user_doc_items.dart';
import '../utils/shopping_amounts.dart';
import 'collab_service.dart';

/// A shopping item the user buys often, and how often it goes on the list by
/// itself.
class FavoriteShoppingItem {
  const FavoriteShoppingItem({
    required this.id,
    required this.name,
    this.categoryId,
    this.listId,
    this.repeatDays,
    this.lastAdded,
  });

  factory FavoriteShoppingItem.of(UserDocItem item) {
    final data = item.data;
    final days = data['repeatDays'];
    return FavoriteShoppingItem(
      id: item.id,
      name: '${data['name'] ?? ''}',
      categoryId: data['categoryId'] as String?,
      listId: data['listId'] as String?,
      repeatDays: days is num && days > 0 ? days.toInt() : null,
      lastAdded: DateTime.tryParse('${data['lastAdded'] ?? ''}')?.toLocal(),
    );
  }

  final String id;

  /// As it goes on the list, with its amount: "2 l milk".
  final String name;
  final String? categoryId;
  final String? listId;
  final int? repeatDays;
  final DateTime? lastAdded;

  /// The first day it is due again. Days count, not hours: added on Monday
  /// evening and wanted every 7 days, it is there on Monday morning.
  DateTime? get nextDue {
    final (days, last) = (repeatDays, lastAdded);
    return days == null || last == null ? null : DateTime(last.year, last.month, last.day + days);
  }

  bool isDue(DateTime now) => repeatDays != null && !(nextDue?.isAfter(now) ?? false);

  Map<String, dynamic> toData() => {
        'name': name,
        'categoryId': ?categoryId,
        'listId': ?listId,
        'repeatDays': ?repeatDays,
        'lastAdded': ?lastAdded?.toUtc().toIso8601String(),
      };

  /// One favorite per food, on every device.
  static String idFor(String label) => ShoppingLine.typed(label).mergeKey;
}

class ShoppingFavorites {
  ShoppingFavorites(this._db);

  final AppDatabase _db;
  static const _key = UserDocKeys.favoriteItems;

  Stream<List<FavoriteShoppingItem>> watch() => _db.userDocsDao.watchItems(_key).map(_sorted);
  Future<List<FavoriteShoppingItem>> all() async => _sorted(await _db.userDocsDao.getItems(_key));

  static List<FavoriteShoppingItem> _sorted(List<UserDocItem> items) => [
        for (final item in items)
          if (FavoriteShoppingItem.of(item) case final favorite when favorite.name.trim().isNotEmpty) favorite,
      ]..sort((a, b) => _food(a).compareTo(_food(b)));

  static String _food(FavoriteShoppingItem item) => foodInTyped(item.name).toLowerCase();

  Future<void> add(ShoppingListItem item) => _save(FavoriteShoppingItem(
        id: FavoriteShoppingItem.idFor(item.name),
        name: item.name,
        categoryId: item.shoppingCategoryId,
        listId: item.listId,
        lastAdded: DateTime.now(),
      ));

  Future<void> remove(String id) => _db.userDocsDao.removeItem(_key, id);

  /// Null [days] stops repeating. Otherwise it counts from today.
  Future<void> setRepeat(FavoriteShoppingItem item, int? days) => _save(FavoriteShoppingItem(
        id: item.id,
        name: item.name,
        categoryId: item.categoryId,
        listId: item.listId,
        repeatDays: days,
        lastAdded: DateTime.now(),
      ));

  Future<void> _save(FavoriteShoppingItem item) => _db.userDocsDao.putItem(_key, item.id, item.toData());

  Future<ShoppingAdded> addToList(FavoriteShoppingItem item, String listId) async {
    final result = await _db.shoppingDao.addLines(
      listId: listId,
      lines: [ShoppingLine.typed(item.name).inAisle(item.categoryId)],
    );
    await _markAdded(item);
    return result;
  }

  Future<void> _markAdded(FavoriteShoppingItem item) => _save(FavoriteShoppingItem(
        id: item.id,
        name: item.name,
        categoryId: item.categoryId,
        listId: item.listId,
        repeatDays: item.repeatDays,
        lastAdded: DateTime.now(),
      ));

  static Future<int>? _adding;

  /// Puts every repeating item that is due back on its list, and says how
  /// many. One that is still on the list, not bought yet, is not added twice.
  Future<int> addDue({DateTime? now}) =>
      _adding ??= _addDue(now ?? DateTime.now()).whenComplete(() => _adding = null);

  Future<int> _addDue(DateTime now) async {
    var added = 0;
    for (final item in await all()) {
      if (!item.isDue(now)) continue;
      final listId = await _listFor(item);
      if (listId == null) continue;
      final open = (await _db.shoppingDao.getItemsForList(listId)).where((i) => !i.isChecked);
      if (open.any((i) => FavoriteShoppingItem.idFor(i.name) == item.id)) {
        await _markAdded(item);
        continue;
      }
      await addToList(item, listId);
      added++;
    }
    return added;
  }

  /// Its own list, or the default one when that is gone or not the user's to
  /// change.
  Future<String?> _listFor(FavoriteShoppingItem item) async {
    bool usable(String id) => CollabService.instance.canEdit(id);
    final own = item.listId;
    if (own != null && usable(own) && await _db.shoppingDao.getListById(own) != null) return own;
    final fallback = await _db.shoppingDao.defaultListId();
    return usable(fallback) && await _db.shoppingDao.getListById(fallback) != null ? fallback : null;
  }
}
