import 'dart:async';
import 'dart:math' show max;

import 'package:drift/drift.dart';

/// Local record of changes that the row data alone can't express to sync:
///
///  * **tombstones** — rows the user hard-deleted. Without these a delete never
///    leaves the device, and the next pull (or another device's full push)
///    brings the row straight back.
///  * **touched** — edits to tables that have no `updatedAt` column locally
///    (tags, categories, custom courses/categories, shopping categories), so
///    a rename or reorder can still be pushed.
///
/// Plain SQL tables created idempotently on open, so no generated-code or
/// schema-version change is needed. Entity names match the sync payload keys.
class SyncJournal {
  SyncJournal._();

  static const cookbooks = 'cookbooks';
  static const recipes = 'recipes';
  static const categories = 'categories';
  static const customCategories = 'customCategories';
  static const customCourses = 'customCourses';
  static const tags = 'tags';
  static const mealPlans = 'mealPlans';
  static const shoppingLists = 'shoppingLists';
  static const shoppingListItems = 'shoppingListItems';
  static const shoppingCategories = 'shoppingCategories';

  /// The tags of a recipe in a cookbook someone else shares with this
  /// account were changed here. Read and cleared by the collab cookbook
  /// push only, which sends a recipe's tags only then: a member's edit
  /// sent bare local ids that replaced the owner's tags.
  static const recipeTags = 'recipeTags';

  static const _applyingKey = #syncJournalApplying;

  /// Runs [body] with journaling off — used while applying server data, whose
  /// deletes/edits must not be echoed back to the server as local changes.
  static Future<T> applyingRemote<T>(Future<T> Function() body) =>
      runZoned(body, zoneValues: {_applyingKey: true});

  static bool get _suppressed => Zone.current[_applyingKey] == true;

  static Future<void> ensureTables(DatabaseConnectionUser db) async {
    await db.customStatement(
      'CREATE TABLE IF NOT EXISTS sync_tombstones ('
      'entity TEXT NOT NULL, entity_id TEXT NOT NULL, deleted_at INTEGER NOT NULL, parent_id TEXT, '
      'PRIMARY KEY (entity, entity_id))',
    );
    await db.customStatement(
      'CREATE TABLE IF NOT EXISTS sync_touched ('
      'entity TEXT NOT NULL, entity_id TEXT NOT NULL, touched_at INTEGER NOT NULL, '
      'PRIMARY KEY (entity, entity_id))',
    );
    // Tombstones for a device that never syncs would otherwise grow forever.
    final cutoff = DateTime.now().subtract(const Duration(days: 180)).millisecondsSinceEpoch;
    await db.customStatement('DELETE FROM sync_tombstones WHERE deleted_at < ?', [cutoff]);
  }

  static Future<void> recordDeletion(DatabaseConnectionUser db, String entity, String id, {String? parentId}) =>
      recordDeletions(db, entity, [id], parents: parentId == null ? null : {id: parentId});

  /// [parents] maps a row id to its parent (a shopping item's list), which the
  /// shared-list channel needs to route the delete.
  static Future<void> recordDeletions(DatabaseConnectionUser db, String entity, Iterable<String> ids,
      {Map<String, String>? parents}) async {
    if (_suppressed) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final id in ids) {
      await db.customStatement(
        'INSERT OR REPLACE INTO sync_tombstones (entity, entity_id, deleted_at, parent_id) VALUES (?, ?, ?, ?)',
        [entity, id, now, parents?[id]],
      );
      await db.customStatement(
        'DELETE FROM sync_touched WHERE entity = ? AND entity_id = ?', [entity, id]);
    }
  }

  static Future<void> touch(DatabaseConnectionUser db, String entity, String id, {DateTime? at}) async {
    if (_suppressed) return;
    await db.customStatement(
      'INSERT OR REPLACE INTO sync_touched (entity, entity_id, touched_at) VALUES (?, ?, ?)',
      [entity, id, (at ?? DateTime.now()).millisecondsSinceEpoch],
    );
  }

  /// A row that comes back (re-created, restored) is no longer deleted.
  static Future<void> forgetDeletion(DatabaseConnectionUser db, String entity, String id) =>
      db.customStatement('DELETE FROM sync_tombstones WHERE entity = ? AND entity_id = ?', [entity, id]);

  /// Call before inserting a row under an id it may have had before (Undo,
  /// a restore). Forgets the recorded deletion and returns when the row must
  /// count as edited, or null for a row that is simply new. [again] says the
  /// caller knows the row existed: its deletion may have reached the server
  /// already, and only an edit later than the deletion brings it back there.
  /// Rows are stored in whole seconds and the server takes edits less than two
  /// seconds apart for the same moment, hence [_afterDeletion].
  static Future<DateTime?> putBack(DatabaseConnectionUser db, String entity, String id, {bool again = false}) async {
    if (_suppressed) return null;
    final deleted = await db.customSelect(
      'SELECT deleted_at FROM sync_tombstones WHERE entity = ? AND entity_id = ?',
      variables: [Variable.withString(entity), Variable.withString(id)],
    ).get();
    if (deleted.isEmpty && !again) return null;
    await forgetDeletion(db, entity, id);
    final now = DateTime.now().millisecondsSinceEpoch;
    final at = deleted.isEmpty ? now : max(now, deleted.first.read<int>('deleted_at'));
    return DateTime.fromMillisecondsSinceEpoch(at).add(_afterDeletion);
  }

  static const _afterDeletion = Duration(seconds: 3);

  /// [putBack] for the tables without an updatedAt: the edit goes in the
  /// journal instead of the row.
  static Future<void> touchPutBack(DatabaseConnectionUser db, String entity, String id, {bool again = false}) async {
    final at = await putBack(db, entity, id, again: again);
    if (at != null) await touch(db, entity, id, at: at);
  }

  /// The table of each entity.
  static const tables = {
    cookbooks: 'cookbooks',
    recipes: 'recipes',
    categories: 'categories',
    customCategories: 'custom_categories',
    customCourses: 'custom_courses',
    tags: 'tags',
    mealPlans: 'meal_plans',
    shoppingLists: 'shopping_lists',
    shoppingListItems: 'shopping_list_items',
    shoppingCategories: 'shopping_categories',
  };
  /// Those without an updatedAt of their own.
  static const undated = {categories, customCategories, customCourses, tags, shoppingCategories};

  /// Rows that are here again although their deletion is still recorded
  /// (written back by an import or a transfer): the row wins and counts as
  /// edited now, so the deletion does not take it away again.
  static Future<void> reviveLiving(DatabaseConnectionUser db) async {
    final deleted = await db.customSelect('SELECT DISTINCT entity FROM sync_tombstones').get();
    final now = DateTime.now().add(_afterDeletion).millisecondsSinceEpoch;
    for (final row in deleted) {
      final entity = row.read<String>('entity');
      final table = tables[entity];
      if (table == null) continue;
      final living = 'SELECT t.id FROM $table t JOIN sync_tombstones s ON s.entity_id = t.id AND s.entity = ?';
      if (undated.contains(entity)) {
        await db.customStatement(
            'INSERT OR REPLACE INTO sync_touched (entity, entity_id, touched_at) '
            'SELECT ?, t.id, ? FROM $table t JOIN sync_tombstones s ON s.entity_id = t.id AND s.entity = ?',
            [entity, now, entity]);
      } else {
        await db.customStatement('UPDATE $table SET updated_at = ? WHERE id IN ($living)', [now ~/ 1000, entity]);
      }
      await db.customStatement(
          'DELETE FROM sync_tombstones WHERE entity = ? AND entity_id IN (SELECT id FROM $table)', [entity]);
    }
  }

  /// Writes of "last opened" that are on their way through the table update
  /// stream. Opening a recipe is not an edit and must not start a sync (see
  /// SyncService.setDatabase).
  static int viewWrites = 0;

  static Future<List<JournalEntry>> pendingDeletions(DatabaseConnectionUser db) async {
    final rows =
        await db.customSelect('SELECT entity, entity_id, deleted_at, parent_id FROM sync_tombstones').get();
    return rows
        .map((r) => JournalEntry(r.read<String>('entity'), r.read<String>('entity_id'),
            DateTime.fromMillisecondsSinceEpoch(r.read<int>('deleted_at')), r.readNullable<String>('parent_id')))
        .toList();
  }

  /// Ids of [entity] rows edited since they were last pushed, with the edit time.
  static Future<Map<String, DateTime>> touched(DatabaseConnectionUser db, String entity) async {
    final rows = await db.customSelect(
      'SELECT entity_id, touched_at FROM sync_touched WHERE entity = ?',
      variables: [Variable.withString(entity)],
    ).get();
    return {
      for (final r in rows)
        r.read<String>('entity_id'): DateTime.fromMillisecondsSinceEpoch(r.read<int>('touched_at')),
    };
  }

  /// Drop entries the server has acknowledged. Entries written after
  /// [pushedAt] (edits made while the push was in flight) are kept.
  ///
  /// Deleted items of the shared lists [sharedLists] also go out through the
  /// shared-list push, which reads them from here. Those deleted after
  /// [sharedSentUntil] (when that push last ran, null for never) have not
  /// gone that way yet and are kept for it.
  static Future<void> acknowledge(
    DatabaseConnectionUser db,
    DateTime pushedAt, {
    Set<String> sharedLists = const {},
    DateTime? sharedSentUntil,
  }) async {
    final ms = pushedAt.millisecondsSinceEpoch;
    if (sharedLists.isEmpty) {
      await db.customStatement('DELETE FROM sync_tombstones WHERE deleted_at <= ?', [ms]);
    } else {
      final lists = List.filled(sharedLists.length, '?').join(', ');
      await db.customStatement(
        'DELETE FROM sync_tombstones WHERE deleted_at <= ? '
        'AND NOT (entity = ? AND parent_id IN ($lists) AND deleted_at > ?)',
        [ms, shoppingListItems, ...sharedLists, sharedSentUntil?.millisecondsSinceEpoch ?? -1],
      );
    }
    // Shared-cookbook tag changes are the collab push's, which runs after.
    await db.customStatement('DELETE FROM sync_touched WHERE touched_at <= ? AND entity <> ?', [ms, recipeTags]);
  }

  /// Drop [entity] edits of [ids] made up to [upTo] (a later edit stays).
  static Future<void> untouch(DatabaseConnectionUser db, String entity, Iterable<String> ids, {DateTime? upTo}) async {
    for (final id in ids) {
      await db.customStatement(
        'DELETE FROM sync_touched WHERE entity = ? AND entity_id = ? AND touched_at <= ?',
        [entity, id, (upTo ?? DateTime.now()).millisecondsSinceEpoch],
      );
    }
  }

  static Future<void> clear(DatabaseConnectionUser db) async {
    await db.customStatement('DELETE FROM sync_tombstones');
    await db.customStatement('DELETE FROM sync_touched');
  }

  /// Rewrite journal entries when a row moves to a new id (see SyncService re-keying).
  static Future<void> rekey(DatabaseConnectionUser db, String entity, String from, String to) async {
    await db.customStatement(
        'UPDATE OR REPLACE sync_tombstones SET entity_id = ? WHERE entity = ? AND entity_id = ?', [to, entity, from]);
    await db.customStatement(
        'UPDATE OR REPLACE sync_touched SET entity_id = ? WHERE entity = ? AND entity_id = ?', [to, entity, from]);
  }
}

class JournalEntry {
  final String entity;
  final String id;
  final DateTime at;
  final String? parentId;
  const JournalEntry(this.entity, this.id, this.at, [this.parentId]);
}
