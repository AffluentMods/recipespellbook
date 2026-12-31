import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../models/user_doc_items.dart';
import 'connection.dart' as connection;
import 'database.dart';
import 'sync_journal.dart';

/// The ids of cookbooks and recipes that were added since a safety copy.
typedef Added = ({Set<String> cookbooks, Set<String> recipes});

/// Makes going back to a safety copy hold with Cloud Sync.
///
/// To the server the rows of a copy are old, and the next sync would replace
/// them with what the user just went back from. So each row that is different
/// now is dated right after the version it takes the place of, and one that
/// was deleted since right after its deletion. That is later than all this
/// device knew of, and earlier than what another device changed meanwhile:
/// that wins and is not lost.
///
/// What was added since the copy is not deleted anywhere: with Cloud Sync on
/// it comes back. Who does not want that has the cookbooks and recipes among
/// it put in the trash instead (removeAdded), on every device and for as long
/// as anything stays there. Lists, planned meals, tags and the like have no
/// trash and come back either way. Cookbooks and lists of others stay as they
/// are there.
abstract final class GoingBack {
  /// Later than the version that is replaced, whose date can be some seconds
  /// off after a pull (see SyncService), and by more than the two seconds the
  /// server takes for the same moment.
  static const _after = Duration(seconds: 10);

  /// Bookkeeping, not something the user went back to.
  static const _ignored = {
    'id', 'created_at', 'updated_at', 'last_viewed_at', 'alert_sent', 'community_update_version', //
    'image_path', 'image_server_path',
  };

  /// The cookbooks and recipes of the user's own that [db] has, outside the
  /// trash, and the database file [copy] does not know: what can go to the
  /// trash. Changes nothing. Null when the copy cannot be read.
  static Future<Added?> addedSince(AppDatabase db, String copy) async {
    try {
      // Only the ids: the copy can be of an older version of the app.
      final ids = await connection.readTexts(copy, const [
        'SELECT json_group_array(id) FROM cookbooks',
        'SELECT json_group_array(id) FROM recipes',
      ]);
      if (ids.length != 2) return null;
      final [cookbooks, recipes] = [for (final list in ids) (jsonDecode(list) as List).cast<String>()];
      final added = await _added(db, 'main', cookbooks, recipes, live: true);
      return (cookbooks: added.cookbooks.toSet(), recipes: added.recipes.toSet());
    } catch (e) {
      debugPrint('[GoingBack] Could not compare with a safety copy: $e');
      return null;
    }
  }

  /// [db] has just been put back. [before] is the copy of how it was until
  /// then, [syncedUntil] when that was last synced (null for never).
  /// [toTrash]: the ones added since that the user was shown ([addedSince])
  /// and wants in the trash. Anything else that was added comes back.
  static Future<void> settle(
    AppDatabase db,
    String before, {
    DateTime? syncedUntil,
    Set<String> sharedLists = const {},
    Added? toTrash,
  }) async {
    await db.customStatement('ATTACH DATABASE ? AS before', [before]);
    try {
      await db.transaction(() async {
        // First, so that below they are rows that are different now.
        if (toTrash != null) await _trashAdded(db, toTrash);
        final dates = {
          for (final entity in SyncJournal.tables.keys)
            entity: await _dates(db, entity, syncedUntil, sharedLists),
        };
        await _settleJournal(db);
        for (final MapEntry(key: entity, value: rows) in dates.entries) {
          for (final MapEntry(key: id, value: at) in rows.entries) {
            if (SyncJournal.undated.contains(entity)) {
              await SyncJournal.touch(db, entity, id, at: at);
            } else {
              await db.customStatement(
                  'UPDATE main.${SyncJournal.tables[entity]} SET updated_at = ? WHERE id = ?',
                  [at.millisecondsSinceEpoch ~/ 1000, id]);
            }
          }
        }
        await _keepUploads(db);
        await _settleDocs(db);
      });
    } finally {
      await db.customStatement('DETACH DATABASE before');
    }
    db.markTablesUpdated(db.allTables);
  }

  /// The sync gives a row another id when another account has one with the
  /// same (SyncService, re-keying), as every install starts with the same
  /// cookbook. It is still the same row.
  static final _rekeyed = RegExp(r'(~[0-9a-f]{10})+$');
  static String _firstId(String id) => id.replaceFirst(_rekeyed, '');

  /// The user's own cookbooks and recipes in the database [schema] that are
  /// not among [cookbooks] and [recipes]; with [live] only those outside the
  /// trash.
  static Future<({List<String> cookbooks, List<String> recipes})> _added(
      AppDatabase db, String schema, Iterable<String> cookbooks, Iterable<String> recipes,
      {bool live = false}) async {
    Future<List<String>> without(Iterable<String> known, String query) async {
      final then = {for (final id in known) _firstId(id)};
      return [
        for (final row in await db.customSelect(query).get())
          if (!then.contains(_firstId(row.read<String>('id')))) row.read<String>('id'),
      ];
    }

    const mine = 'c.shared_owner_id IS NULL '
        'AND c.id NOT IN (SELECT id FROM main.cookbooks WHERE shared_owner_id IS NOT NULL)';
    return (
      cookbooks: await without(cookbooks,
          "SELECT c.id FROM $schema.cookbooks c WHERE $mine${live ? ' AND c.deleted_at IS NULL' : ''}"),
      recipes: await without(recipes,
          'SELECT r.id FROM $schema.recipes r JOIN $schema.cookbooks c ON c.id = r.cookbook_id '
          "WHERE $mine${live ? ' AND r.deleted_at IS NULL' : ''}"),
    );
  }

  /// Puts what was added since in the trash of the library that is back, whole,
  /// so that it can be restored from there. All of it at one moment, which is
  /// how a cookbook finds its recipes again (CookbookDao.restoreCookbook).
  /// What was in the trash already keeps its own date, and what is not in
  /// [confirmed] is left out: nobody was asked about it. The own categories and
  /// courses of a cookbook have no trash: they are there while it is, and lists
  /// leave them out while it is in the trash. The rows come with the
  /// dates they had; [_dates] then finds them different and moves them on.
  static Future<void> _trashAdded(AppDatabase db, Added confirmed) async {
    Future<List<String>> texts(String query, [List<String>? among]) async => [
          for (final row in await db.customSelect(query, variables: [
            if (among != null) Variable.withString(jsonEncode(among)),
          ]).get())
            row.read<String>('id'),
        ];
    final cookbooksHere = await texts('SELECT id FROM main.cookbooks');
    final recipesHere = await texts('SELECT id FROM main.recipes');
    final added = await _added(db, 'before', cookbooksHere, recipesHere);
    final live = await _added(db, 'before', cookbooksHere, recipesHere, live: true);
    final unseenCookbooks = live.cookbooks.toSet().difference(confirmed.cookbooks);
    final unseenRecipes = live.recipes.toSet().difference(confirmed.recipes);
    final cookbooks = [for (final id in added.cookbooks) if (!unseenCookbooks.contains(id)) id];

    // Cookbooks that are here under the id they had before the sync gave them
    // another: the recipes added to one go there.
    final byFirst = {for (final id in cookbooksHere) _firstId(id): id};
    final moved = {
      for (final id in await texts('SELECT id FROM before.cookbooks'))
        if (!cookbooksHere.contains(id))
          if (byFirst[_firstId(id)] case final here?) id: here,
    };
    // Not those in a cookbook that is left out.
    final inside = (await texts('SELECT id FROM before.recipes WHERE cookbook_id IN (SELECT value FROM json_each(?))',
            [...cookbooksHere, ...cookbooks, ...moved.keys]))
        .toSet();
    final recipes = [
      for (final id in added.recipes)
        if (inside.contains(id) && !unseenRecipes.contains(id)) id,
    ];
    final tags = await texts(
        'SELECT DISTINCT tag_id AS id FROM before.recipe_tags WHERE recipe_id IN (SELECT value FROM json_each(?))',
        recipes);
    // Custom categories, custom courses and global categories referenced by
    // added recipes (including recipes added to cookbooks that existed before
    // the copy) must come along so restoring those recipes never leaves bare
    // ids pointing at missing rows.
    final referencedCategories = <String>{};
    final referencedCourses = <String>{};
    if (recipes.isNotEmpty) {
      final taxRows = await db.customSelect(
        'SELECT category_id, course_id FROM before.recipes WHERE id IN (SELECT value FROM json_each(?))',
        variables: [Variable.withString(jsonEncode(recipes))],
      ).get();
      for (final row in taxRows) {
        final cat = row.readNullable<String>('category_id');
        if (cat != null && cat.isNotEmpty) {
          for (final part in cat.split(',')) {
            final trimmed = part.trim().toLowerCase();
            if (trimmed.isNotEmpty) referencedCategories.add(trimmed);
          }
        }
        final course = row.readNullable<String>('course_id')?.trim().toLowerCase();
        if (course != null && course.isNotEmpty) referencedCourses.add(course);
      }
    }
    final ownCookbooksHere = await texts('SELECT id FROM main.cookbooks WHERE shared_owner_id IS NULL');
    final allowedTaxCookbooks = [...ownCookbooksHere, ...cookbooks, ...moved.keys];
    final customCategoryIds = await db.customSelect(
      'SELECT id FROM before.custom_categories '
      'WHERE cookbook_id IN (SELECT value FROM json_each(?1)) '
      'OR (LOWER(id) IN (SELECT value FROM json_each(?2)) AND cookbook_id IN (SELECT value FROM json_each(?3)))',
      variables: [
        Variable.withString(jsonEncode(cookbooks)),
        Variable.withString(jsonEncode(referencedCategories.toList())),
        Variable.withString(jsonEncode(allowedTaxCookbooks)),
      ],
    ).map((r) => r.read<String>('id')).get();
    final customCourseIds = await db.customSelect(
      'SELECT id FROM before.custom_courses '
      'WHERE cookbook_id IN (SELECT value FROM json_each(?1)) '
      'OR (LOWER(id) IN (SELECT value FROM json_each(?2)) AND cookbook_id IN (SELECT value FROM json_each(?3)))',
      variables: [
        Variable.withString(jsonEncode(cookbooks)),
        Variable.withString(jsonEncode(referencedCourses.toList())),
        Variable.withString(jsonEncode(allowedTaxCookbooks)),
      ],
    ).map((r) => r.read<String>('id')).get();
    final categoryIds = referencedCategories.isEmpty
        ? const <String>[]
        : await texts(
            'SELECT id FROM before.categories WHERE LOWER(id) IN (SELECT value FROM json_each(?))',
            referencedCategories.toList(),
          );
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final (table, key, ids) in [
      ('cookbooks', 'id', cookbooks),
      ('categories', 'id', categoryIds),
      ('custom_categories', 'id', customCategoryIds),
      ('custom_courses', 'id', customCourseIds),
      ('recipes', 'id', recipes),
      ('ingredients', 'recipe_id', recipes),
      ('steps', 'recipe_id', recipes),
      ('tags', 'id', tags),
      ('recipe_tags', 'recipe_id', recipes),
      ('recipe_links', 'source_recipe_id', recipes),
    ]) {
      if (ids.isEmpty) continue;
      // By name: a database that was upgraded has them in another order.
      final columns = [for (final c in db.allTables.firstWhere((t) => t.actualTableName == table).$columns) c.name];
      final trashed = table == 'cookbooks' || table == 'recipes';
      final remapCookbook = table == 'recipes' || table == 'custom_categories' || table == 'custom_courses';
      final values = [
        for (final c in columns)
          if (trashed && c == 'deleted_at')
            'COALESCE(deleted_at, $now)'
          else if (remapCookbook && c == 'cookbook_id')
            'COALESCE((SELECT j.value FROM json_each(?) j WHERE j.key = cookbook_id), cookbook_id)'
          else
            c,
      ];
      await db.customStatement(
          'INSERT OR IGNORE INTO main.$table (${columns.join(', ')}) SELECT ${values.join(', ')} '
          'FROM before.$table WHERE $key IN (SELECT value FROM json_each(?))',
          [if (remapCookbook) jsonEncode(moved), jsonEncode(ids)]);
    }
  }

  /// Whether two rows have the same photo: the file, or its place in the
  /// cloud when this device had not fetched it yet at the time.
  static String _samePhoto(String a, String b) => '($a.image_path IS $b.image_path OR '
      'COALESCE($a.image_server_path, $a.image_path) IS COALESCE($b.image_server_path, $b.image_path))';

  /// The rows of [entity] that count as edited, and when.
  static Future<Map<String, DateTime>> _dates(
      AppDatabase db, String entity, DateTime? syncedUntil, Set<String> sharedLists) async {
    final name = SyncJournal.tables[entity]!;
    final columns = {for (final c in db.allTables.firstWhere((t) => t.actualTableName == name).$columns) c.name};
    final undated = SyncJournal.undated.contains(entity);
    final different = [
      for (final c in columns.difference(_ignored)) 'm.$c IS NOT b.$c',
      if (columns.contains('image_path')) 'NOT ${_samePhoto('m', 'b')}',
      if (entity == SyncJournal.recipes) ...[
        for (final (child, cols) in const [
          ('ingredients', 'sort_order, amount, unit, name, notes'),
          ('steps', 'sort_order, instruction, duration_minutes, notes'),
          ('recipe_tags', 'tag_id'),
        ])
          for (final (one, other) in const [('main', 'before'), ('before', 'main')])
            'm.id IN (SELECT recipe_id FROM (SELECT recipe_id, $cols FROM $one.$child '
                'EXCEPT SELECT recipe_id, $cols FROM $other.$child))',
        for (final (one, other) in const [('main', 'before'), ('before', 'main')])
          'm.id IN (SELECT source_recipe_id FROM ('
              'SELECT source_recipe_id, linked_recipe_id, scale, sort_order FROM $one.recipe_links '
              'EXCEPT SELECT source_recipe_id, linked_recipe_id, scale, sort_order FROM $other.recipe_links))',
        'm.id IN (SELECT s.recipe_id FROM main.steps s JOIN before.steps o '
            'ON o.recipe_id = s.recipe_id AND o.sort_order = s.sort_order WHERE NOT ${_samePhoto('s', 'o')})',
      ],
    ];
    const othersCookbooks = '(SELECT id FROM main.cookbooks WHERE shared_owner_id IS NOT NULL '
        'UNION SELECT id FROM before.cookbooks WHERE shared_owner_id IS NOT NULL)';
    final lists = List.filled(sharedLists.length, '?').join(', ');
    final (mine, args) = switch (entity) {
      SyncJournal.cookbooks => ('m.id NOT IN $othersCookbooks', const <String>{}),
      SyncJournal.recipes ||
      SyncJournal.customCategories ||
      SyncJournal.customCourses => ('m.cookbook_id NOT IN $othersCookbooks', const <String>{}),
      SyncJournal.shoppingLists => ('m.id NOT IN ($lists)', sharedLists),
      SyncJournal.shoppingListItems => ('m.list_id NOT IN ($lists)', sharedLists),
      _ => ('1', const <String>{}),
    };
    // Dates of rows are in seconds, those of the journal in milliseconds.
    String at(String row) => undated ? 'NULL' : 'COALESCE($row.updated_at, $row.created_at) * 1000';
    final rows = await db.customSelect(
      'SELECT m.id AS id, b.id IS NULL AS gone, ${at('m')} AS here, ${at('b')} AS there, '
      't.touched_at AS touched, d.deleted_at AS deleted '
      'FROM main.$name m LEFT JOIN before.$name b ON b.id = m.id '
      'LEFT JOIN before.sync_touched t ON t.entity = ?1 AND t.entity_id = m.id '
      'LEFT JOIN before.sync_tombstones d ON d.entity = ?1 AND d.entity_id = m.id '
      'WHERE (b.id IS NULL OR ${different.join(' OR ')}) AND $mine',
      variables: [Variable.withString(entity), for (final a in args) Variable.withString(a)],
    ).get();
    final synced = syncedUntil?.millisecondsSinceEpoch;
    final dates = <String, DateTime>{};
    for (final row in rows) {
      final known = row.read<bool>('gone')
          ? row.readNullable<int>('deleted') ?? synced
          : undated
              ? row.readNullable<int>('touched') ?? synced
              : row.read<int>('there');
      // Never synced: there is nothing newer to win over.
      if (known == null) continue;
      final here = row.readNullable<int>('here') ?? 0;
      dates[row.read<String>('id')] = DateTime.fromMillisecondsSinceEpoch(known > here ? known : here).add(_after);
    }
    return dates;
  }

  /// Deletions and edits of small rows that were not sent yet. What is here
  /// again is not deleted; what was still to be sent goes on being so.
  static Future<void> _settleJournal(AppDatabase db) async {
    for (final MapEntry(key: entity, value: name) in SyncJournal.tables.entries) {
      await db.customStatement(
          'DELETE FROM main.sync_tombstones WHERE entity = ? AND '
          '(entity_id IN (SELECT id FROM main.$name) OR entity_id IN (SELECT id FROM before.$name))',
          [entity]);
      await db.customStatement(
          'INSERT OR REPLACE INTO main.sync_tombstones (entity, entity_id, deleted_at, parent_id) '
          'SELECT entity, entity_id, deleted_at, parent_id FROM before.sync_tombstones '
          'WHERE entity = ? AND entity_id NOT IN (SELECT id FROM main.$name)',
          [entity]);
      await db.customStatement(
          'INSERT OR REPLACE INTO main.sync_touched (entity, entity_id, touched_at) '
          'SELECT entity, entity_id, touched_at FROM before.sync_touched '
          'WHERE entity = ? AND entity_id IN (SELECT id FROM main.$name)',
          [entity]);
    }
    // Tags of recipes in the cookbooks of others: as they are there.
    await db.customStatement('DELETE FROM main.sync_touched WHERE entity = ?', [SyncJournal.recipeTags]);
  }

  /// A photo that went up since does not have to go up again.
  static Future<void> _keepUploads(AppDatabase db) async {
    for (final (name, same) in const [
      ('recipes', 'b.id = r.id'),
      ('cookbooks', 'b.id = r.id'),
      ('steps', 'b.recipe_id = r.recipe_id AND b.sort_order = r.sort_order'),
    ]) {
      final match = 'FROM before.$name b WHERE $same AND b.image_path = r.image_path AND b.image_server_path IS NOT NULL';
      await db.customStatement('UPDATE main.$name AS r SET image_server_path = (SELECT b.image_server_path $match) '
          'WHERE r.image_server_path IS NULL AND EXISTS (SELECT 1 $match)');
    }
  }

  /// Menus, favorite items and the like have a date for each entry.
  static Future<void> _settleDocs(AppDatabase db) async {
    final rows = await db.customSelect('SELECT key, json FROM before.user_docs').get();
    for (final row in rows) {
      final key = row.read<String>('key');
      final was = {for (final i in UserDocItems.decode(row.read<String>('json'))) i.id: i};
      final here = await db.userDocsDao.getItems(key, withDeleted: true);
      final items = [
        for (final item in here)
          switch (was.remove(item.id)) {
            final then? when !item.deleted && (then.deleted || jsonEncode(then.data) != jsonEncode(item.data)) =>
              UserDocItem(
                id: item.id,
                data: item.data,
                updatedAt: (then.updatedAt.isAfter(item.updatedAt) ? then.updatedAt : item.updatedAt).add(_after),
              ),
            _ => item,
          },
        // Removals that may not have been sent yet.
        ...was.values.where((i) => i.deleted),
      ];
      await db.into(db.userDocs).insertOnConflictUpdate(
          UserDocsCompanion.insert(key: key, json: UserDocItems.encode(items), updatedAt: Value(DateTime.now())));
    }
  }
}
