import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/database.dart';
import '../models/recipe_extras.dart';
import '../utils/photo_paths.dart';

/// Points photo paths that went stale back at their files.
///
/// Photos are saved under the app's documents folder (`<docs>/images/...`)
/// and the full path is stored. iOS gives an app a new container folder when
/// it is updated or restored, so `.../Application/<old id>/Documents/images/a.jpg`
/// no longer exists although the file does, under the new folder. Every
/// recipe, step and cookbook would then show the default picture. On start,
/// a local path that is missing but whose `images/...` part exists under
/// today's documents folder is rewritten to that file.
///
/// Older versions also stored any address a server or another person sent.
/// One this app would no longer accept (see [cleanStoredPhoto]) is removed.
class PhotoPathRepair {
  PhotoPathRepair._();

  /// Table, and the condition for a row of a cookbook someone else shares.
  static const _tables = [
    ('recipes', 'cookbook_id IN (SELECT id FROM cookbooks WHERE shared_owner_id IS NOT NULL)'),
    (
      'steps',
      'recipe_id IN (SELECT r.id FROM recipes r JOIN cookbooks c ON c.id = r.cookbook_id '
          'WHERE c.shared_owner_id IS NOT NULL)'
    ),
    ('cookbooks', 'shared_owner_id IS NOT NULL'),
  ];

  /// Rewrites stale paths in [db]; returns how many were fixed.
  ///
  /// Runs at every launch over every photo, so the file checks happen on
  /// another isolate (not the one drawing the app) and the fixes are
  /// written in one transaction.
  static Future<int> run(AppDatabase db, {String? documentsDir}) async {
    if (kIsWeb) return 0;
    final docs = documentsDir ?? (await getApplicationDocumentsDirectory()).path;
    final rows = <_Stored>[];
    for (final (table, foreign) in _tables) {
      final found = await db.customSelect('SELECT rowid AS rid, image_path AS path, image_server_path AS cloud, '
          '($foreign) AS theirs${table == 'recipes' ? ", CASE WHEN extras_json LIKE '%\"photos\"%' THEN extras_json END AS extras" : ''} '
          'FROM $table WHERE image_path IS NOT NULL OR image_server_path IS NOT NULL'
          "${table == 'recipes' ? " OR extras_json LIKE '%\"photos\"%'" : ''}").get();
      for (final row in found) {
        rows.add((
          table: table,
          rid: row.read<int>('rid'),
          path: row.readNullable<String>('path'),
          cloud: row.readNullable<String>('cloud'),
          extras: table == 'recipes' ? row.readNullable<String>('extras') : null,
          theirs: row.read<bool>('theirs'),
        ));
      }
    }
    if (rows.isEmpty) return 0;
    final fixes = await compute(_fixAll, (rows, docs));
    if (fixes.isEmpty) return 0;
    await db.transaction(() async {
      for (final fix in fixes) {
        await db.customUpdate(
          'UPDATE ${fix.table} SET image_path = ?1, image_server_path = ?2${fix.table == 'recipes' ? ', extras_json = COALESCE(?4, extras_json)' : ''} '
          'WHERE rowid = ?3',
          variables: [
            Variable(fix.path),
            Variable(fix.cloud),
            Variable.withInt(fix.rid),
            if (fix.table == 'recipes') Variable(fix.extras),
          ],
          updates: {db.allTables.firstWhere((t) => t.actualTableName == fix.table)},
        );
      }
    });
    debugPrint('[PhotoPathRepair] Fixed the photo path(s) of ${fixes.length} row(s)');
    return fixes.length;
  }

  /// The rows that need a change, as they should be. On whatever isolate runs it.
  static List<_Stored> _fixAll((List<_Stored>, String) job) {
    final (rows, docs) = job;
    String? fixed(String? path, bool theirs) {
      if (path == null || path.isEmpty) return path;
      final clean = cleanStoredPhoto(path, documentsDir: docs, foreign: theirs);
      return clean == null ? null : relocated(clean, docs) ?? clean;
    }

    final out = <_Stored>[];
    for (final row in rows) {
      final path = fixed(row.path, row.theirs);
      final cloud = isServerPhotoPath(row.cloud) ? row.cloud : null;
      String? extras;
      if (row.extras != null) {
        final parsed = RecipeExtras.parse(row.extras);
        final photos = [
          for (final p in parsed.photos)
            RecipePhoto(id: p.id, path: fixed(p.path, row.theirs), serverPath: safeIncomingPhoto(p.serverPath)),
        ];
        final changed = photos.indexed.any((e) =>
            e.$2.path != parsed.photos[e.$1].path || e.$2.serverPath != parsed.photos[e.$1].serverPath);
        if (changed) extras = parsed.copyWith(photos: photos).encode();
      }
      if (path == row.path && cloud == row.cloud && extras == null) continue;
      out.add((table: row.table, rid: row.rid, path: path, cloud: cloud, extras: extras, theirs: row.theirs));
    }
    return out;
  }

  /// The same photo under [docs] when [path] is a local path that no longer
  /// exists and the file is there; otherwise null.
  @visibleForTesting
  static String? relocated(String path, String docs) {
    if (safeIncomingPhoto(path) != null || _exists(path)) return null;
    final normalized = path.replaceAll('\\', '/');
    final at = normalized.lastIndexOf('/images/');
    if (at < 0) return null;
    final candidate = p.joinAll([docs, ...normalized.substring(at + 1).split('/')]);
    if (p.equals(candidate, path) || !_exists(candidate)) return null;
    return candidate;
  }

  static bool _exists(String path) {
    try {
      return File(path).existsSync();
    } catch (_) {
      return false;
    }
  }
}

typedef _Stored = ({String table, int rid, String? path, String? cloud, String? extras, bool theirs});
