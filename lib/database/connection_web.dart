import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:drift/drift.dart';
// ignore: experimental_member_use
import 'package:drift/web.dart';

import 'library_files.dart';

const _mainName = 'recipespellbook';

/// The web database lives in IndexedDB. It used to live in localStorage,
/// which holds about 5 MB for the whole site (preferences included), so a
/// library of a few hundred recipes ran out of room. Where a browser has no
/// IndexedDB it stays in localStorage.
QueryExecutor openConnection(int schemaVersion) {
  return LazyDatabase(() async {
    final key = await LibraryFiles.current();
    final storage = await DriftWebStorage.indexedDbIfSupported(await libraryPath(key));
    if (key == LibraryFiles.mainKey && await DriftWebStorage.supportsIndexedDb()) await _dropLocalStorageCopy(storage);
    return WebDatabase.withStorage(storage);
  });
}

/// The name a library is stored under.
Future<String> libraryPath(String key) async => key == LibraryFiles.mainKey ? _mainName : '${_mainName}_$key';

// There are no database files in a browser.
int? databaseVersion(String path) => null;
Future<List<String>> readTexts(String path, List<String> queries) async => const [];
Future<bool> isSoundDatabase(String path) async => false;

/// Opening the IndexedDB storage the first time copies the localStorage
/// database over (drift does this). Once the copy is there, the old one is
/// removed, which gives localStorage its room back.
Future<void> _dropLocalStorageCopy(DriftWebStorage storage) async {
  try {
    final local = globalContext.getProperty<JSObject?>('localStorage'.toJS);
    if (local == null) return;
    const key = 'moor_db_str_$_mainName';
    if (local.callMethod<JSAny?>('getItem'.toJS, key.toJS) == null) return;
    await storage.open();
    final copied = await storage.restore();
    await storage.close();
    if (copied == null || copied.isEmpty) return;
    local.callMethod<JSAny?>('removeItem'.toJS, key.toJS);
    local.callMethod<JSAny?>('removeItem'.toJS, 'moor_db_version_$_mainName'.toJS);
  } catch (_) {
    // The old copy stays; nothing reads it any more.
  }
}
