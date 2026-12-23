import 'dart:convert';
import 'package:drift/drift.dart';
import '../../utils/shopping_amounts.dart';
import '../database.dart';
import '../sync_journal.dart';
import '../tables/shopping_categories.dart';
import '../tables/shopping_list_items.dart';
import '../tables/shopping_lists.dart';
import '../tables/user_ingredient_mappings.dart';

part 'shopping_dao.g.dart';

@DriftAccessor(tables: [ShoppingLists, ShoppingListItems, ShoppingCategories, UserIngredientMappings])
class ShoppingDao extends DatabaseAccessor<AppDatabase> with _$ShoppingDaoMixin {
  ShoppingDao(super.db);

  // ============ SHOPPING LISTS ============

  Stream<List<ShoppingList>> watchAllLists() {
    return (select(shoppingLists)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .watch();
  }

  Future<List<ShoppingList>> getAllLists() {
    return (select(shoppingLists)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .get();
  }

  Future<ShoppingList?> getListById(String id) {
    return (select(shoppingLists)..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// The user's default shopping list, if one is marked.
  Future<ShoppingList?> getDefaultList() async {
    final rows = await (select(shoppingLists)
          ..where((t) => t.isDefault.equals(true) & t.deletedAt.isNull()))
        .get();
    return rows.isNotEmpty ? rows.first : null;
  }

  /// The list things go on when no list is chosen: the one marked default,
  /// else the built-in one, else the first. The built-in list can have moved
  /// to an id of the account's own (sharing it, or a clash in sync), so its
  /// id is looked up rather than assumed.
  Future<String> defaultListId() async =>
      (await getDefaultList())?.id ??
      (await getListById('list_default'))?.id ??
      (await getAllLists()).firstOrNull?.id ??
      'list_default';

  /// [defaultListId], as the lists change.
  Stream<String> watchDefaultListId() => watchAllLists().map((lists) =>
      (lists.where((l) => l.isDefault).firstOrNull ??
              lists.where((l) => l.id == 'list_default').firstOrNull ??
              lists.firstOrNull)
          ?.id ??
      'list_default').distinct();

  /// Mark [id] as the single default list, clearing the flag on every other.
  Future<void> setDefaultList(String id) async {
    await transaction(() async {
      final now = DateTime.now();
      await (update(shoppingLists)..where((t) => t.isDefault.equals(true)))
          .write(ShoppingListsCompanion(isDefault: const Value(false), updatedAt: Value(now)));
      await (update(shoppingLists)..where((t) => t.id.equals(id)))
          .write(ShoppingListsCompanion(isDefault: const Value(true), updatedAt: Value(now)));
    });
  }

  /// Adds a list, or puts back one that was deleted (Undo).
  Future<void> insertList(ShoppingListsCompanion list) => transaction(() async {
        final at = await SyncJournal.putBack(attachedDatabase, SyncJournal.shoppingLists, list.id.value,
            again: list.updatedAt.present);
        await into(shoppingLists).insert(at == null ? list : list.copyWith(updatedAt: Value(at)));
      });

  Future<void> updateList(String id, ShoppingListsCompanion list) {
    return (update(shoppingLists)..where((t) => t.id.equals(id)))
        .write(list.copyWith(updatedAt: Value(DateTime.now())));
  }

  Future<void> updateListName(String id, String name) {
    return (update(shoppingLists)..where((t) => t.id.equals(id)))
        .write(ShoppingListsCompanion(name: Value(name), updatedAt: Value(DateTime.now())));
  }

  /// Delete a shopping list and all its items.
  Future<void> deleteList(String id) async {
    await transaction(() async {
      final itemIds = await _itemIds(shoppingListItems.listId.equals(id));
      await (delete(shoppingListItems)..where((t) => t.listId.equals(id))).go();
      await (delete(shoppingLists)..where((t) => t.id.equals(id))).go();
      await SyncJournal.recordDeletions(attachedDatabase, SyncJournal.shoppingListItems, itemIds.keys,
          parents: itemIds);
      await SyncJournal.recordDeletion(attachedDatabase, SyncJournal.shoppingLists, id);
    });
  }

  /// Takes a list of someone else's off this device. Nothing is recorded as
  /// deleted: it stays theirs.
  Future<void> removeSharedListLocally(String id) => SyncJournal.applyingRemote(() => transaction(() async {
        await (delete(shoppingListItems)..where((t) => t.listId.equals(id))).go();
        await (delete(shoppingLists)..where((t) => t.id.equals(id))).go();
      }));

  /// Item id → list id for the items matching [where].
  Future<Map<String, String>> _itemIds(Expression<bool> where) async {
    final q = selectOnly(shoppingListItems)
      ..addColumns([shoppingListItems.id, shoppingListItems.listId])
      ..where(where);
    return {for (final r in await q.get()) r.read(shoppingListItems.id)!: r.read(shoppingListItems.listId)!};
  }

  // ============ SHOPPING LIST ITEMS ============

  /// Watch items in a specific list - this is what shopping_screen uses
  /// Stream of unchecked-item counts keyed by list id, across ALL lists.
  /// Powers the bottom-nav total badge, the per-list counts in the list
  /// dropdown, and the "items in other lists" indicator.
  Stream<Map<String, int>> watchUncheckedCountsByList() {
    final query = select(shoppingListItems)
      ..where((t) => t.isChecked.equals(false) & t.deletedAt.isNull());
    return query.watch().map((items) {
      final counts = <String, int>{};
      for (final it in items) {
        counts[it.listId] = (counts[it.listId] ?? 0) + 1;
      }
      return counts;
    });
  }

  Stream<List<ShoppingListItem>> watchItemsInList(String listId) {
    return (select(shoppingListItems)
      ..where((t) => t.listId.equals(listId) & t.deletedAt.isNull())
      ..orderBy([
            (t) => OrderingTerm(expression: t.isChecked),
            (t) => OrderingTerm(expression: t.sortOrder),
      ]))
        .watch();
  }

  Future<List<ShoppingListItem>> getItemsForList(String listId) {
    return (select(shoppingListItems)
      ..where((t) => t.listId.equals(listId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
  }

  /// Adds an item, or puts back one that was deleted (Undo).
  Future<void> insertItem(ShoppingListItemsCompanion item) => transaction(() async {
        final at = await SyncJournal.putBack(attachedDatabase, SyncJournal.shoppingListItems, item.id.value,
            again: item.updatedAt.present || item.createdAt.present);
        await into(shoppingListItems).insert(at == null ? item : item.copyWith(updatedAt: Value(at)));
      });

  /// Update item - supports named parameters for convenience
  Future<void> updateItem(String id, {String? name, String? quantity, String? unit, String? note, String? shoppingCategoryId}) {
    final companion = ShoppingListItemsCompanion(
      name: name != null ? Value(name) : const Value.absent(),
      quantity: quantity != null ? Value(quantity) : const Value.absent(),
      unit: unit != null ? Value(unit) : const Value.absent(),
      note: note != null ? Value(note) : const Value.absent(),
      shoppingCategoryId: shoppingCategoryId != null ? Value(shoppingCategoryId) : const Value.absent(),
      updatedAt: Value(DateTime.now()),
    );
    return (update(shoppingListItems)..where((t) => t.id.equals(id))).write(companion);
  }

  Future<void> deleteItem(String id) async {
    await transaction(() async {
      final ids = await _itemIds(shoppingListItems.id.equals(id));
      await (delete(shoppingListItems)..where((t) => t.id.equals(id))).go();
      await SyncJournal.recordDeletion(attachedDatabase, SyncJournal.shoppingListItems, id, parentId: ids[id]);
    });
  }

  /// Move an item to a different shopping list.
  ///
  /// It goes over as a new item, and the old one is recorded as deleted
  /// from the list it left. Moved under its own id, a shared list never
  /// heard that it left: the other members kept it, and the next shared
  /// pull put it back. The shared-list channel never moves an item from one
  /// list to another.
  Future<void> moveItemToList(String id, String targetListId) async {
    await transaction(() async {
      final item = await (select(shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (item == null || item.listId == targetListId) return;
      final now = DateTime.now();
      await into(shoppingListItems).insert(item.toCompanion(false).copyWith(
            id: Value('${id.replaceFirst(_movedSuffix, '')}_m${now.microsecondsSinceEpoch}'),
            listId: Value(targetListId),
            updatedAt: Value(now),
          ));
      await (delete(shoppingListItems)..where((t) => t.id.equals(id))).go();
      await SyncJournal.recordDeletion(attachedDatabase, SyncJournal.shoppingListItems, id, parentId: item.listId);
    });
  }

  static final _movedSuffix = RegExp(r'_m\d+$');

  Future<void> toggleItemChecked(String id, bool checked) {
    return (update(shoppingListItems)..where((t) => t.id.equals(id)))
        .write(ShoppingListItemsCompanion(isChecked: Value(checked), updatedAt: Value(DateTime.now())));
  }

  Future<void> checkAllItems(String listId) {
    return (update(shoppingListItems)..where((t) => t.listId.equals(listId)))
        .write(ShoppingListItemsCompanion(isChecked: const Value(true), updatedAt: Value(DateTime.now())));
  }

  Future<void> uncheckAllItems(String listId) {
    return (update(shoppingListItems)..where((t) => t.listId.equals(listId)))
        .write(ShoppingListItemsCompanion(isChecked: const Value(false), updatedAt: Value(DateTime.now())));
  }

  Future<void> deleteCheckedItems(String listId) async {
    await transaction(() async {
      final ids = await _itemIds(shoppingListItems.listId.equals(listId) & shoppingListItems.isChecked.equals(true));
      await (delete(shoppingListItems)
        ..where((t) => t.listId.equals(listId) & t.isChecked.equals(true)))
          .go();
      await SyncJournal.recordDeletions(attachedDatabase, SyncJournal.shoppingListItems, ids.keys, parents: ids);
    });
  }

  Future<void> deleteAllItemsInList(String listId) async {
    await transaction(() async {
      final ids = await _itemIds(shoppingListItems.listId.equals(listId));
      await (delete(shoppingListItems)..where((t) => t.listId.equals(listId))).go();
      await SyncJournal.recordDeletions(attachedDatabase, SyncJournal.shoppingListItems, ids.keys, parents: ids);
    });
  }

  // ============ ADDING ============

  /// Puts [lines] on a list. Every way to add goes through here: typing,
  /// suggestions, paste, photo, barcode, recipes, the generator, the pantry.
  ///
  /// A line joins an unchecked item that is the same thing to buy, and what
  /// was on that item stays: the amounts typed by hand, its note, its aisle
  /// and the shares of other recipes. With [recipeId], only the share of that
  /// recipe is replaced, so adding it again at another scale counts once.
  /// Lines without a recipe add up.
  Future<ShoppingAdded> addLines({
    required String listId,
    required List<ShoppingLine> lines,
    String? recipeId,
    String recipeName = '',
    Map<String, String>? userMappings,
  }) async {
    final wanted = <String, List<ShoppingLine>>{};
    for (final line in lines) {
      if (line.name.trim().isNotEmpty) (wanted[line.mergeKey] ??= []).add(line);
    }
    if (wanted.isEmpty) return const ShoppingAdded([]);
    final fromRecipe = recipeId != null && recipeId.isNotEmpty;

    return transaction(() async {
      final mappings = userMappings ?? await getUserIngredientMappings();
      final onList = await (select(shoppingListItems)
            ..where((t) => t.listId.equals(listId) & t.isChecked.equals(false) & t.deletedAt.isNull()))
          .get();
      final byKey = <String, ShoppingListItem>{};
      for (final item in onList) {
        byKey.putIfAbsent(ShoppingLine.typed(item.name).mergeKey, () => item);
      }

      final changes = <ShoppingChange>[];
      for (final MapEntry(:key, value: same) in wanted.entries) {
        final first = same.first;
        final amounts = [for (final line in same) ...line.amounts];
        final added = _sourcesFrom(amounts, first.name,
            recipeId: fromRecipe ? recipeId : '', recipeName: fromRecipe ? recipeName : '');
        final item = byKey[key];
        if (item == null) {
          final id = _newItemId();
          final name = same.length == 1 && first.typed != null ? first.typed! : shoppingLabel(amounts, first.name);
          await insertItem(ShoppingListItemsCompanion.insert(
            id: id,
            listId: listId,
            name: name,
            shoppingCategoryId: Value(first.categoryId ?? shoppingAisleFor(first.label, userMappings: mappings)),
            sortOrder: Value(changes.length),
            recipeId: Value(fromRecipe ? recipeId : null),
            note: Value(fromRecipe ? ShoppingSourceTracker.encodeSources(added) : null),
          ));
          changes.add(ShoppingChange(id: id, name: name));
          continue;
        }

        final before = _sourcesOf(item);
        final after = [...before];
        final own = fromRecipe ? after.indexWhere((s) => s['recipeId'] == recipeId) : -1;
        if (own >= 0) {
          after.removeWhere((s) => s['recipeId'] == recipeId);
          after.insertAll(own, added);
        } else {
          after.addAll(added);
        }
        final name = _sameTotal(before, after) ? item.name : _labelOf(after);
        final note = ShoppingSourceTracker.encodeNote(after, userNote: ShoppingSourceTracker.userNote(item.note));
        await (update(shoppingListItems)..where((t) => t.id.equals(item.id))).write(ShoppingListItemsCompanion(
          name: Value(name),
          note: Value(note),
          recipeId: Value(fromRecipe ? recipeId : item.recipeId),
          shoppingCategoryId: Value(item.shoppingCategoryId ??
              first.categoryId ??
              shoppingAisleFor(first.label, userMappings: mappings)),
          updatedAt: Value(DateTime.now()),
        ));
        changes.add(ShoppingChange(id: item.id, name: name, before: item));
      }
      return ShoppingAdded(changes);
    });
  }

  /// Takes back one change of [addLines]: a new item goes, an item that was
  /// on the list already gets back what it was.
  Future<void> undoAdd(ShoppingChange change) async {
    final before = change.before;
    if (before == null) return deleteItem(change.id);
    await (update(shoppingListItems)..where((t) => t.id.equals(change.id))).write(ShoppingListItemsCompanion(
      name: Value(before.name),
      note: Value(before.note),
      recipeId: Value(before.recipeId),
      shoppingCategoryId: Value(before.shoppingCategoryId),
      updatedAt: Value(DateTime.now()),
    ));
  }

  static int _itemCount = 0;

  /// Unique also for items made in the same instant.
  static String _newItemId() => 'item_${DateTime.now().microsecondsSinceEpoch}_${_itemCount++}';

  /// [addLines] for the ingredients of a recipe, as maps with name, amount,
  /// unit and categoryId.
  Future<({int added, int combined})> addItemsFromRecipeWithStacking({
    required String listId,
    required String recipeId,
    required String recipeName,
    required List<Map<String, String?>> ingredients,
  }) async {
    final result = await addLines(
      listId: listId,
      recipeId: recipeId,
      recipeName: recipeName,
      lines: [
        for (final ing in ingredients)
          ShoppingLine(
            name: ing['name'] ?? '',
            amounts: [(amount: ing['amount'] ?? '', unit: ing['unit'] ?? '')],
            categoryId: ing['categoryId'],
          ),
      ],
    );
    return (added: result.added, combined: result.combined);
  }

  static List<Map<String, String>> _sourcesFrom(
    List<AmountAndUnit> amounts,
    String name, {
    required String recipeId,
    required String recipeName,
  }) {
    // One entry for what adds up to one amount, which older versions can read.
    final total = parseShoppingLabel(shoppingLabel(amounts, name)).amounts;
    final written = amounts.where((a) => a.amount.isNotEmpty || a.unit.isNotEmpty).toList();
    final entries = written.length <= 1 ? written : (total.length < written.length ? total : written);
    return [
      for (final entry in entries.isEmpty ? const [(amount: '', unit: '')] : entries)
        {
          'recipeId': recipeId,
          'recipeName': recipeName,
          'amount': entry.amount,
          'unit': entry.unit,
          'ingredientName': name,
        },
    ];
  }

  /// What an item is made of. An item without sources was typed, or comes
  /// from a version that only kept the recipe.
  static List<Map<String, String>> _sourcesOf(ShoppingListItem item) {
    final sources = ShoppingSourceTracker.parseSources(item.note);
    if (sources.isNotEmpty) return sources;
    final label = parseShoppingLabel(item.name);
    return _sourcesFrom(label.amounts, label.name, recipeId: item.recipeId ?? '', recipeName: '');
  }

  static Iterable<AmountAndUnit> _amountsOf(List<Map<String, String>> sources) =>
      sources.map((s) => (amount: s['amount'] ?? '', unit: s['unit'] ?? ''));

  static String _labelOf(List<Map<String, String>> sources) =>
      shoppingLabel(_amountsOf(sources), sources.first['ingredientName'] ?? '');

  static bool _sameTotal(List<Map<String, String>> a, List<Map<String, String>> b) =>
      addAmounts(_amountsOf(a)) == addAmounts(_amountsOf(b));

  /// What an item becomes when the user rewrites it: the new text is what
  /// they want to buy, so the recipes stay named on it without their amounts.
  Future<void> renameItem(String id, String name) async {
    final item = await (select(shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (item == null || item.name == name) return;
    final sources = ShoppingSourceTracker.parseSources(item.note);
    if (sources.isEmpty) return updateItem(id, name: name).then((_) {});
    final label = parseShoppingLabel(name);
    final recipes = <String, Map<String, String>>{
      for (final s in sources)
        if (s['recipeId']?.isNotEmpty ?? false)
          s['recipeId']!: {...s, 'amount': '', 'unit': '', 'ingredientName': label.name},
    };
    await updateItem(
      id,
      name: name,
      note: ShoppingSourceTracker.encodeNote(
        [..._sourcesFrom(label.amounts, label.name, recipeId: '', recipeName: ''), ...recipes.values],
        userNote: ShoppingSourceTracker.userNote(item.note),
      ),
    );
  }

  /// Sets or clears the user's own note, next to the recipes of the item.
  Future<void> setUserNote(String id, String text) async {
    final item = await (select(shoppingListItems)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (item == null) return;
    final note = ShoppingSourceTracker.encodeNote(ShoppingSourceTracker.parseSources(item.note), userNote: text.trim());
    if (note == item.note) return;
    await (update(shoppingListItems)..where((t) => t.id.equals(id)))
        .write(ShoppingListItemsCompanion(note: Value(note), updatedAt: Value(DateTime.now())));
  }

  /// Remove all items contributed by a specific recipe from the list.
  /// If an item has multiple recipe sources, only that recipe's contribution
  /// is removed and the amounts are recalculated.
  Future<void> removeRecipeContributions(String listId, String recipeId) async {
    await transaction(() async {
      final items = await (select(shoppingListItems)
        ..where((t) => t.listId.equals(listId) & t.isChecked.equals(false) & t.deletedAt.isNull()))
          .get();

      for (final item in items) {
        final sources = ShoppingSourceTracker.parseSources(item.note);

        if (sources.isEmpty) {
          // No source tracking - check recipeId field
          if (item.recipeId == recipeId) {
            await deleteItem(item.id);
          }
          continue;
        }

        if (!sources.any((s) => s['recipeId'] == recipeId)) continue;
        final left = [
          for (final s in sources)
            if (s['recipeId'] != recipeId) s,
        ];

        if (left.isEmpty) {
          await deleteItem(item.id);
        } else {
          final primary = left.map((s) => s['recipeId'] ?? '').where((id) => id.isNotEmpty).firstOrNull;
          await (update(shoppingListItems)..where((t) => t.id.equals(item.id)))
              .write(ShoppingListItemsCompanion(
            name: Value(_sameTotal(sources, left) ? item.name : _labelOf(left)),
            note: Value(ShoppingSourceTracker.encodeNote(left, userNote: ShoppingSourceTracker.userNote(item.note))),
            recipeId: Value(primary),
            updatedAt: Value(DateTime.now()),
          ));
        }
      }
    });
  }

  // ============ SHOPPING CATEGORIES ============

  Future<List<ShoppingCategory>> getAllShoppingCategories() {
    return (select(shoppingCategories)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
  }

  Stream<List<ShoppingCategory>> watchAllShoppingCategories() {
    return (select(shoppingCategories)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .watch();
  }

  Future<ShoppingCategory?> getShoppingCategoryById(String id) {
    return (select(shoppingCategories)..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  Future<void> insertShoppingCategory(ShoppingCategoriesCompanion category) => transaction(() async {
        await into(shoppingCategories).insert(category);
        await SyncJournal.touchPutBack(attachedDatabase, SyncJournal.shoppingCategories, category.id.value,
            again: category.createdAt.present);
      });

  Future<void> updateShoppingCategoryName(String id, String name) async {
    await transaction(() async {
      await (update(shoppingCategories)..where((t) => t.id.equals(id)))
          .write(ShoppingCategoriesCompanion(name: Value(name)));
      await SyncJournal.touch(attachedDatabase, SyncJournal.shoppingCategories, id);
    });
  }

  Future<void> updateShoppingCategorySortOrder(String id, int sortOrder) async {
    await transaction(() async {
      await (update(shoppingCategories)..where((t) => t.id.equals(id)))
          .write(ShoppingCategoriesCompanion(sortOrder: Value(sortOrder)));
      await SyncJournal.touch(attachedDatabase, SyncJournal.shoppingCategories, id);
    });
  }

  Future<void> deleteShoppingCategory(String id) async {
    await transaction(() async {
      await (delete(shoppingCategories)..where((t) => t.id.equals(id))).go();
      await SyncJournal.recordDeletion(attachedDatabase, SyncJournal.shoppingCategories, id);
    });
  }

  // ============ USER INGREDIENT MAPPINGS ============

  Future<Map<String, String>> getUserIngredientMappings() async {
    final mappings = await select(userIngredientMappings).get();
    return {for (var m in mappings) m.ingredient: m.shoppingCategoryId};
  }

  Stream<Map<String, String>> watchUserIngredientMappings() {
    return select(userIngredientMappings).watch().map((mappings) {
      return {for (var m in mappings) m.ingredient: m.shoppingCategoryId};
    });
  }

  Future<void> setUserIngredientMapping(String ingredient, String categoryId) {
    final normalized = ingredient.toLowerCase().trim();
    return into(userIngredientMappings).insertOnConflictUpdate(
      UserIngredientMappingsCompanion.insert(
        ingredient: normalized,
        shoppingCategoryId: categoryId,
      ),
    );
  }

  Future<void> removeUserIngredientMapping(String ingredient) {
    final normalized = ingredient.toLowerCase().trim();
    return (delete(userIngredientMappings)
      ..where((t) => t.ingredient.equals(normalized)))
        .go();
  }

  Future<void> clearAllUserIngredientMappings() {
    return delete(userIngredientMappings).go();
  }

  // ============ BULK OPERATIONS ============

  Future<Map<String, List<ShoppingListItem>>> getItemsGroupedByCategory(String listId) async {
    final items = await getItemsForList(listId);
    final grouped = <String, List<ShoppingListItem>>{};

    for (final item in items) {
      final category = item.shoppingCategoryId ?? 'other';
      grouped.putIfAbsent(category, () => []).add(item);
    }

    return grouped;
  }

  Future<Map<String?, List<ShoppingListItem>>> getItemsGroupedByRecipe(String listId) async {
    final items = await getItemsForList(listId);
    final grouped = <String?, List<ShoppingListItem>>{};

    for (final item in items) {
      grouped.putIfAbsent(item.recipeId, () => []).add(item);
    }

    return grouped;
  }
}

// ============ ADDING HELPERS ============

/// One thing to put on a shopping list.
class ShoppingLine {
  const ShoppingLine({required this.name, this.amounts = const [], this.categoryId}) : typed = null;

  /// A line the way someone wrote it. A new item keeps exactly this text.
  factory ShoppingLine.typed(String text) {
    final label = parseShoppingLabel(text);
    return ShoppingLine._(name: label.name, amounts: label.amounts, typed: text.trim());
  }

  const ShoppingLine._({required this.name, required this.amounts, required this.typed, this.categoryId});

  ShoppingLine inAisle(String? categoryId) =>
      ShoppingLine._(name: name, amounts: amounts, typed: typed, categoryId: categoryId);

  final String name;
  final List<AmountAndUnit> amounts;
  final String? typed;

  /// The aisle when the caller knows it, else it is looked up.
  final String? categoryId;

  String get mergeKey => shoppingMergeKey(name, unit: amounts.firstOrNull?.unit ?? '');
  String get label => typed ?? shoppingLabel(amounts, name);
}

/// What [ShoppingDao.addLines] did to one item.
class ShoppingChange {
  const ShoppingChange({required this.id, required this.name, this.before});

  final String id;

  /// The name of the item now.
  final String name;

  /// The item as it was, or null when it is new.
  final ShoppingListItem? before;
}

class ShoppingAdded {
  const ShoppingAdded(this.changes);

  final List<ShoppingChange> changes;

  int get added => changes.where((c) => c.before == null).length;
  int get combined => changes.length - added;
}

// ============ SOURCE TRACKING HELPER ============

/// Parses and encodes what an item is made of, stored in the `note` field.
///
/// ```json
/// [{"recipeId":"abc","recipeName":"Pancakes","amount":"2","unit":"cups","ingredientName":"flour"}]
/// ```
///
/// An entry without a recipeId was typed by hand. The user's own note is
/// plain text, or the last entry, marked with "userNote", when there are
/// sources too. Older versions show it there like the name of a source.
class ShoppingSourceTracker {
  static const _userNote = 'userNote';

  /// Parse sources from the note field. Returns empty list if no sources.
  static List<Map<String, String>> parseSources(String? note) =>
      [for (final entry in _entries(note) ?? const <Map<String, String>>[]) if (entry[_userNote] == null) entry];

  /// Null when [note] is plain text.
  static List<Map<String, String>>? _entries(String? note) {
    if (note == null || !note.trimLeft().startsWith('[')) return null;
    try {
      return [
        for (final entry in jsonDecode(note) as List)
          (entry as Map<String, dynamic>).map((k, v) => MapEntry(k, v?.toString() ?? '')),
      ];
    } catch (_) {
      return null;
    }
  }

  /// What the user wrote about the item, or null.
  static String? userNote(String? note) {
    if (note == null || note.trim().isEmpty) return null;
    final entries = _entries(note);
    if (entries == null) return note.trim();
    return entries.where((e) => e[_userNote] != null).firstOrNull?['recipeName'];
  }

  /// Encode sources to JSON for storage in the note field.
  static String encodeSources(List<Map<String, String>> sources) => jsonEncode(sources);

  /// The note field for [sources] and the note of the user. Things typed by
  /// hand need no sources until a recipe joins them.
  static String? encodeNote(List<Map<String, String>> sources, {String? userNote}) {
    final text = userNote == null || userNote.isEmpty ? null : userNote;
    if (!sources.any((s) => s['recipeId']?.isNotEmpty ?? false)) return text;
    return encodeSources([
      ...sources,
      if (text != null)
        {
          'recipeId': '',
          'recipeName': text,
          'amount': '',
          'unit': '',
          'ingredientName': sources.first['ingredientName'] ?? '',
          _userNote: '1',
        },
    ]);
  }

  /// Check if a note field contains source tracking data.
  static bool hasSources(String? note) => parseSources(note).isNotEmpty;

  /// Get recipe IDs from sources.
  static List<String> getRecipeIds(String? note) =>
      {for (final s in parseSources(note)) s['recipeId'] ?? ''}.where((id) => id.isNotEmpty).toList();

  /// What each recipe adds to an item. A recipeName is empty for what was
  /// typed by hand.
  static List<({String recipeId, String recipeName, String detail})> getSourceBreakdown(String? note) {
    final sources = parseSources(note);
    return [
      for (final id in {for (final s in sources) s['recipeId'] ?? ''})
        (
          recipeId: id,
          recipeName: sources.firstWhere((s) => (s['recipeId'] ?? '') == id)['recipeName'] ?? '',
          detail: addAmounts([
            for (final s in sources)
              if ((s['recipeId'] ?? '') == id) (amount: s['amount'] ?? '', unit: s['unit'] ?? ''),
          ]),
        ),
    ];
  }
}
