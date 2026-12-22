import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/device_storage.dart';
import '../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import 'connection.dart' as connection;
import 'database.dart';
import 'library_files.dart';

/// Why a safety copy was made.
enum SafetyReason { upgrade, restore, reset, goBack }

class SafetyCopy {
  final String path;
  final String library;
  final DateTime at;
  final SafetyReason reason;
  const SafetyCopy({required this.path, required this.library, required this.at, required this.reason});
}

/// Copies of the whole database, made just before something that changes a
/// lot of it: a new version of the app, a restored backup, a reset. The last
/// three of a library are kept, on every plan. Photos are not in them; they
/// stay where they are for as long as a copy points at them.
abstract final class SafetyCopies {
  static const keep = 3;
  static const _requestPref = 'safety_copy_requested';
  static final _name = RegExp(r'^(\w+)_(\d+)_(upgrade|restore|reset|goBack)\.sqlite$');

  static Future<Directory?> _folder() async {
    if (kIsWeb) return null;
    final folder = Directory(p.join((await getApplicationSupportDirectory()).path, 'safety_copies'));
    await folder.create(recursive: true);
    unawaited(DeviceStorage.keepOutOfDeviceBackup(folder.path));
    return folder;
  }

  /// The copies of [library] (the open one by default), newest first.
  static Future<List<SafetyCopy>> list({String? library, bool allLibraries = false}) async {
    final folder = await _folder();
    if (folder == null) return const [];
    final key = library ?? await LibraryFiles.current();
    final copies = <SafetyCopy>[];
    for (final entry in folder.listSync()) {
      if (entry is! File) continue;
      final m = _name.firstMatch(p.basename(entry.path));
      if (m == null || (!allLibraries && m.group(1) != key)) continue;
      copies.add(SafetyCopy(
        path: entry.path,
        library: m.group(1)!,
        at: DateTime.fromMillisecondsSinceEpoch(int.parse(m.group(2)!)),
        reason: SafetyReason.values.byName(m.group(3)!),
      ));
    }
    return copies..sort((a, b) => b.at.compareTo(a.at));
  }

  /// Copies the open library. False when that failed (a full disk).
  static Future<bool> make(AppDatabase db, SafetyReason reason) async => await _make(db, reason) != null;

  static Future<String?> _make(AppDatabase db, SafetyReason reason) async {
    try {
      final folder = await _folder();
      if (folder == null) return null;
      final key = await LibraryFiles.current();
      final path = _pathFor(folder, key, reason);
      final temp = File('$path.tmp');
      if (temp.existsSync()) await temp.delete();
      // On the database's own thread, and consistent whatever is being written.
      await db.customStatement('VACUUM INTO ?', [temp.path]);
      if (!await connection.isSoundDatabase(temp.path)) {
        await temp.delete();
        return null;
      }
      await temp.rename(path);
      await _prune(key);
      return path;
    } catch (e) {
      debugPrint('[SafetyCopies] Copy failed: $e');
      return null;
    }
  }

  static String _pathFor(Directory folder, String key, SafetyReason reason) =>
      p.join(folder.path, '${key}_${DateTime.now().millisecondsSinceEpoch}_${reason.name}.sqlite');

  static Future<void> _prune(String key) async {
    final copies = await list(library: key);
    for (final old in copies.skip(keep)) {
      await File(old.path).delete();
    }
  }

  /// Before the database file is opened: a copy when this version of the app
  /// is about to upgrade it.
  static Future<void> beforeUpgrade(String database, String key, int schemaVersion) async {
    final version = connection.databaseVersion(database);
    if (version == null || version == 0 || version >= schemaVersion) return;
    final folder = await _folder();
    if (folder == null) return;
    // An upgrade that was cut short runs again: the copy made before its first
    // try is the good one.
    final last = (await list(library: key)).firstOrNull;
    if (last != null &&
        last.reason == SafetyReason.upgrade &&
        connection.databaseVersion(last.path) == version &&
        DateTime.now().difference(last.at) < const Duration(days: 1)) {
      return;
    }
    final path = _pathFor(folder, key, SafetyReason.upgrade);
    // An unfinished write lives in a second file; SQLite finishes or undoes it
    // when the copy is opened with it.
    for (final suffix in ['-journal', '-wal']) {
      final side = File('$database$suffix');
      if (side.existsSync() && side.lengthSync() > 0) await side.copy('$path$suffix');
    }
    await File(database).copy('$path.tmp');
    await File('$path.tmp').rename(path);
    await _prune(key);
  }

  /// Asks for [copy] to take the place of the open library the next time it is
  /// opened. The library as it is now is copied first: returns that copy, or
  /// null when [copy] cannot be used.
  static Future<String?> request(AppDatabase db, SafetyCopy copy) async {
    if (!await connection.isSoundDatabase(copy.path)) return null;
    // Read before the copy below can push the oldest one out.
    final held = File('${copy.path}.asked');
    await File(copy.path).copy(held.path);
    final before = await _make(db, SafetyReason.goBack);
    if (before == null) {
      await held.delete();
      return null;
    }
    await (await SharedPreferences.getInstance()).setString(_requestPref, held.path);
    return before;
  }

  /// Whether the last [request] was carried out.
  static bool applied = false;

  /// Carries out [request], while the database file is closed. When that does
  /// not work the library stays as it is.
  static Future<void> applyRequested(String database) async {
    final prefs = await SharedPreferences.getInstance();
    final asked = prefs.getString(_requestPref);
    if (asked == null) return;
    applied = false;
    await prefs.remove(_requestPref);
    final from = File(asked);
    if (!from.existsSync()) return;
    try {
      final next = await from.copy('$database.next');
      for (final suffix in ['-journal', '-wal', '-shm']) {
        final side = File('$database$suffix');
        if (side.existsSync()) await side.delete();
      }
      await next.rename(database);
      applied = true;
    } finally {
      await from.delete();
    }
  }

  /// Deletes every copy of the open library ("Delete all data").
  static Future<void> deleteAll() async {
    for (final copy in await list()) {
      try {
        await File(copy.path).delete();
      } catch (e) {
        debugPrint('[SafetyCopies] Could not delete a copy: $e');
      }
    }
  }

  /// Every photo path other libraries and the safety copies point at. Null
  /// when one of them could not be read: then nothing is known to be unused.
  static Future<Set<String>?> photoPathsElsewhere() async {
    try {
      final current = await LibraryFiles.current();
      final files = [
        for (final key in await LibraryFiles.all())
          if (key != current) await connection.libraryPath(key),
        for (final copy in await list(allLibraries: true)) copy.path,
      ];
      final paths = <String>{};
      for (final path in files) {
        if (!File(path).existsSync()) continue;
        if (connection.databaseVersion(path) == null) return null;
        paths.addAll(await connection.readTexts(path, const [
          'SELECT image_path FROM recipes WHERE image_path IS NOT NULL',
          'SELECT image_path FROM steps WHERE image_path IS NOT NULL',
          'SELECT image_path FROM cookbooks WHERE image_path IS NOT NULL',
          r"SELECT json_extract(p.value, '$.path') FROM recipes, json_each(extras_json, '$.photos') p "
              'WHERE extras_json IS NOT NULL',
        ]));
      }
      return paths;
    } catch (e) {
      debugPrint('[SafetyCopies] Could not read the photos in use elsewhere: $e');
      return null;
    }
  }
}
