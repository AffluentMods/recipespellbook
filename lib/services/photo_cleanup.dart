import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database.dart';
import '../database/safety_copies.dart';
import '../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import 'device_data_wiper.dart';
import 'imported_recipe_saver.dart';

/// Removes photo files no recipe points at any more: ones that were replaced,
/// and those of recipes deleted for good.
///
/// Careful on purpose. Only files the app named itself, in the folders it
/// saves to. A file has to be unused for [patience], seen by two runs at
/// least, and one that is mentioned by another library on this device, by a
/// safety copy or by a preference counts as used. When any of that cannot be
/// read, nothing is removed.
abstract final class PhotoCleanup {
  static const patience = Duration(days: 30);
  static const _every = Duration(days: 7);
  static const _unusedPref = 'photo_cleanup_unused';
  static const _ranPref = 'photo_cleanup_at';

  /// Returns how many files went.
  static Future<int> run(AppDatabase db, {DateTime? now, String? documentsDir}) async {
    if (kIsWeb) return 0;
    try {
      final time = now ?? DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      final ran = prefs.getInt(_ranPref);
      if (ran != null && time.difference(DateTime.fromMillisecondsSinceEpoch(ran)).abs() < _every) return 0;

      final docs = documentsDir ?? (await getApplicationDocumentsDirectory()).path;
      final files = _candidates(docs);
      final elsewhere = await SafetyCopies.photoPathsElsewhere();
      if (elsewhere == null) return 0;
      // By name: on iOS the folder in front of it changes with an update.
      final used = {
        for (final path in {...elsewhere, ...await DeviceDataWiper.photoPaths(db, strict: true)}) _nameOf(path),
      };
      final mentions = [
        for (final key in prefs.getKeys())
          if (key != _unusedPref && prefs.get(key) is String) prefs.getString(key)!,
      ].join('\n');

      Map<String, dynamic> before;
      try {
        before = jsonDecode(prefs.getString(_unusedPref) ?? '{}') as Map<String, dynamic>;
      } catch (_) {
        before = {};
      }
      final unused = <String, int>{};
      var removed = 0;
      for (final file in files) {
        final name = _nameOf(file.path);
        if (used.contains(name) || mentions.contains(name)) continue;
        final since = before[name] is int ? before[name] as int : time.millisecondsSinceEpoch;
        if (time.difference(DateTime.fromMillisecondsSinceEpoch(since)) < patience) {
          unused[name] = since;
          continue;
        }
        try {
          await file.delete();
          removed++;
        } catch (e) {
          debugPrint('[PhotoCleanup] Could not delete a file: $e');
        }
      }
      await prefs.setString(_unusedPref, jsonEncode(unused));
      await prefs.setInt(_ranPref, time.millisecondsSinceEpoch);
      if (removed > 0) debugPrint('[PhotoCleanup] Removed $removed unused photo(s)');
      return removed;
    } catch (e) {
      debugPrint('[PhotoCleanup] Left everything as it is: $e');
      return 0;
    }
  }

  static String _nameOf(String path) => path.split(RegExp(r'[/\\]')).last;

  static List<File> _candidates(String docs) {
    final images = p.join(docs, 'images');
    final files = <File>[];
    void look(String folder, {bool ownNamesOnly = false}) {
      final dir = Directory(folder);
      if (!dir.existsSync()) return;
      for (final entry in dir.listSync()) {
        if (entry is File && (!ownNamesOnly || DeviceDataWiper.appImageName.hasMatch(_nameOf(entry.path)))) {
          files.add(entry);
        }
      }
    }

    // On Windows and Linux `images` lies in the user's own Documents folder.
    look(images, ownNamesOnly: true);
    for (final folder in DeviceDataWiper.appImageFolders) {
      look(p.join(images, folder));
    }
    look(p.join(docs, ImportedRecipeSaver.imageFolder));
    return files;
  }
}
