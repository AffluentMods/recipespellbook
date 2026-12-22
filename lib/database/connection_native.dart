import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'library_files.dart';
import 'safety_copies.dart';

QueryExecutor openConnection(int schemaVersion) {
  return LazyDatabase(() async {
    final key = await LibraryFiles.current();
    final file = File(await libraryPath(key));
    try {
      await SafetyCopies.applyRequested(file.path);
      await SafetyCopies.beforeUpgrade(file.path, key, schemaVersion);
    } catch (e) {
      // A full disk must not keep the library closed.
      debugPrint('[SafetyCopies] $e');
    }
    return NativeDatabase.createInBackground(file);
  });
}

/// Where a library lives. The first one stays in Documents, where every
/// version so far has looked for it.
Future<String> libraryPath(String key) async {
  if (key == LibraryFiles.mainKey) {
    return p.join((await getApplicationDocumentsDirectory()).path, 'recipespellbook.sqlite');
  }
  final folder = Directory(p.join((await getApplicationSupportDirectory()).path, 'libraries'));
  await folder.create(recursive: true);
  return p.join(folder.path, '$key.sqlite');
}

/// The schema version in the header of a database file; null when it is not one.
int? databaseVersion(String path) {
  final file = File(path);
  if (!file.existsSync() || file.lengthSync() < 100) return null;
  final raf = file.openSync();
  try {
    final header = raf.readSync(100);
    if (String.fromCharCodes(header.take(15)) != 'SQLite format 3') return null;
    return ByteData.sublistView(header).getUint32(60);
  } finally {
    raf.closeSync();
  }
}

class _AsItIs extends QueryExecutorUser {
  _AsItIs(this.schemaVersion);
  @override
  final int schemaVersion;
  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}

/// Runs [queries] on a database file without upgrading it; a query the file
/// is too old for gives nothing. Not the library that is open.
Future<List<String>> readTexts(String path, List<String> queries) => compute(_readTexts, (path, queries));

Future<List<String>> _readTexts((String, List<String>) job) async {
  final (path, queries) = job;
  final version = databaseVersion(path);
  if (version == null) return const [];
  final db = NativeDatabase(File(path));
  try {
    await db.ensureOpen(_AsItIs(version));
    final out = <String>[];
    for (final query in queries) {
      try {
        for (final row in await db.runSelect(query, const [])) {
          final text = row.values.first;
          if (text is String) out.add(text);
        }
      } catch (_) {}
    }
    return out;
  } finally {
    await db.close();
  }
}

/// Whether a database file can be opened and passes SQLite's own check.
Future<bool> isSoundDatabase(String path) async {
  try {
    return (await readTexts(path, const ['PRAGMA quick_check(1)'])).firstOrNull == 'ok';
  } catch (_) {
    return false;
  }
}
