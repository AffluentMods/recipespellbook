import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database.dart';
import '../database/library_files.dart';
import '../utils/disk_full.dart';
import '../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import 'backup_archive.dart';
import 'backup_reminder_service.dart';
import 'export_import_service.dart';
import 'sync_service.dart';

enum AutoBackupEvery {
  day(Duration(days: 1)),
  week(Duration(days: 7));

  final Duration time;
  const AutoBackupEvery(this.time);
}

/// Why the last backup was not saved.
enum AutoBackupTrouble { failed, noSpace, noFolder }

class AutoBackupSettings {
  final bool on;
  final AutoBackupEvery every;
  final int keep;

  /// The folder the user chose. Null: inside the app.
  final String? folder;
  const AutoBackupSettings({this.on = true, this.every = AutoBackupEvery.week, this.keep = 3, this.folder});
}

class SavedBackup {
  final String path;
  final DateTime at;
  final int bytes;
  const SavedBackup({required this.path, required this.at, required this.bytes});
}

/// Full backups that make themselves, a day or a week apart, for Premium.
///
/// Each one is the zip a full export writes. It goes to a file of another
/// name first, is read back, and only then takes its name; the oldest ones go
/// after that. So whatever goes wrong, the backups that were there still are.
class AutoBackupService {
  AutoBackupService._();
  static final instance = AutoBackupService._();

  static const keepChoices = [2, 3, 5, 10];
  static const _onPref = 'auto_backup_on';
  static const _everyPref = 'auto_backup_every';
  static const _keepPref = 'auto_backup_keep';
  static const _folderPref = 'auto_backup_folder';
  static const _lastPref = 'auto_backup_last_';
  static const _triedPref = 'auto_backup_tried_';
  static const _troublePref = 'auto_backup_trouble_';

  /// How long a backup that failed is left alone, unless the user asks.
  static const _tryAgainAfter = Duration(hours: 6);

  static bool get isSupported => !kIsWeb;

  /// Phones of Apple and the sandboxed Mac app lose sight of a chosen folder
  /// when they are closed.
  static bool get canChooseFolder =>
      isSupported &&
      const {TargetPlatform.android, TargetPlatform.windows, TargetPlatform.linux}.contains(defaultTargetPlatform);

  /// Set while a backup is being made.
  final running = ValueNotifier(false);
  Future<AutoBackupTrouble?>? _run;

  Future<AutoBackupSettings> settings() async {
    final prefs = await SharedPreferences.getInstance();
    final keep = prefs.getInt(_keepPref) ?? 3;
    return AutoBackupSettings(
      on: prefs.getBool(_onPref) ?? true,
      every: prefs.getString(_everyPref) == AutoBackupEvery.day.name ? AutoBackupEvery.day : AutoBackupEvery.week,
      keep: keep < 1 ? 1 : keep,
      folder: canChooseFolder ? prefs.getString(_folderPref) : null,
    );
  }

  Future<void> setOn(bool on) async => (await SharedPreferences.getInstance()).setBool(_onPref, on);
  Future<void> setEvery(AutoBackupEvery every) async =>
      (await SharedPreferences.getInstance()).setString(_everyPref, every.name);
  Future<void> setKeep(int keep) async => (await SharedPreferences.getInstance()).setInt(_keepPref, keep);

  /// Backups go to [folder] from now on, null for inside the app. False when
  /// the app may not write there; then nothing changes.
  Future<bool> setFolder(String? folder) async {
    final prefs = await SharedPreferences.getInstance();
    if (folder == null) {
      await prefs.remove(_folderPref);
    } else {
      try {
        final probe = File(p.join(folder, 'RecipeSpellbook_test.zip'));
        await probe.writeAsBytes(const [0], flush: true);
        await probe.delete();
      } catch (e) {
        debugPrint('[AutoBackup] Cannot save to the folder: $e');
        return false;
      }
      await prefs.setString(_folderPref, folder);
    }
    await prefs.remove('$_troublePref${await LibraryFiles.current()}');
    return true;
  }

  Future<DateTime?> lastBackup() async {
    final at = (await SharedPreferences.getInstance()).getInt('$_lastPref${await LibraryFiles.current()}');
    return at == null ? null : DateTime.fromMillisecondsSinceEpoch(at);
  }

  Future<AutoBackupTrouble?> lastTrouble() async {
    final name = (await SharedPreferences.getInstance()).getString('$_troublePref${await LibraryFiles.current()}');
    return AutoBackupTrouble.values.asNameMap()[name];
  }

  static Future<Directory> _appFolder() async {
    final folder = Directory(p.join((await getApplicationSupportDirectory()).path, 'backups'));
    await folder.create(recursive: true);
    return folder;
  }

  static String _tail(String library) => library == LibraryFiles.mainKey ? '' : '_$library';
  static final _name = RegExp(r'^RecipeSpellbook_Backup_(\d{4})-(\d\d)-(\d\d)_(\d\d)(\d\d)(\d\d)(_\w+)?\.zip$');

  static List<SavedBackup> _listIn(Directory folder, String library) {
    final backups = <SavedBackup>[];
    if (!folder.existsSync()) return backups;
    for (final entry in folder.listSync()) {
      if (entry is! File) continue;
      final m = _name.firstMatch(p.basename(entry.path));
      if (m == null || (m.group(7) ?? '') != _tail(library)) continue;
      int n(int group) => int.parse(m.group(group)!);
      backups.add(
          SavedBackup(path: entry.path, at: DateTime(n(1), n(2), n(3), n(4), n(5), n(6)), bytes: entry.lengthSync()));
    }
    return backups..sort((a, b) => b.at.compareTo(a.at));
  }

  /// The backups of the open library, in the app and in the chosen folder,
  /// newest first.
  Future<List<SavedBackup>> list() async {
    if (!isSupported) return const [];
    final library = await LibraryFiles.current();
    final all = <SavedBackup>[];
    for (final folder in [await _appFolder(), if ((await settings()).folder case final f?) Directory(f)]) {
      try {
        all.addAll(_listIn(folder, library));
      } catch (e) {
        debugPrint('[AutoBackup] Could not look into the folder: $e');
      }
    }
    return all..sort((a, b) => b.at.compareTo(a.at));
  }

  /// Makes a backup when one is due. Called when the app starts and when it
  /// comes back. [unlocked]: the plan has automatic backups.
  Future<void> runIfDue(AppDatabase db, {required bool unlocked}) async {
    try {
      if (!isSupported || !unlocked || _run != null) return;
      final settings = await this.settings();
      if (!settings.on) return;
      final prefs = await SharedPreferences.getInstance();
      final library = await LibraryFiles.current();
      final now = DateTime.now();
      bool within(int? at, Duration time) {
        if (at == null) return false;
        final passed = now.difference(DateTime.fromMillisecondsSinceEpoch(at));
        // A date to come: the clock was set back.
        return !passed.isNegative && passed < time;
      }

      // An hour of room, or the time of day would creep forward.
      if (within(prefs.getInt('$_lastPref$library'), settings.every.time - const Duration(hours: 1)) ||
          within(prefs.getInt('$_triedPref$library'), _tryAgainAfter)) {
        return;
      }
      if ((await (db.select(db.recipes)..limit(1)).get()).isEmpty) return;
      await backUpNow(db);
    } catch (e) {
      debugPrint('[AutoBackup] Failed: $e');
    }
  }

  /// Makes a backup now. Null when it is saved, else what went wrong.
  Future<AutoBackupTrouble?> backUpNow(AppDatabase db) =>
      _run ??= _backUp(db).whenComplete(() => _run = null);

  Future<AutoBackupTrouble?> _backUp(AppDatabase db) async {
    running.value = true;
    final prefs = await SharedPreferences.getInstance();
    final library = await LibraryFiles.current();
    String? part;
    AutoBackupTrouble? trouble;
    try {
      await prefs.setInt('$_triedPref$library', DateTime.now().millisecondsSinceEpoch);
      // What a sync is still bringing in belongs in the backup.
      for (var i = 0; i < 60 && SyncService.instance.isSyncing; i++) {
        await Future<void>.delayed(const Duration(seconds: 2));
      }
      final settings = await this.settings();
      var folder = await _appFolder();
      if (settings.folder case final chosen?) {
        folder = Directory(chosen);
        if (!folder.existsSync()) return trouble = AutoBackupTrouble.noFolder;
      }
      _clearUnfinished(folder);

      final now = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final name = 'RecipeSpellbook_Backup_${now.year}-${two(now.month)}-${two(now.day)}'
          '_${two(now.hour)}${two(now.minute)}${two(now.second)}${_tail(library)}.zip';
      final path = p.join(folder.path, name);
      part = '$path$_unfinished';
      await ExportImportService(db).exportFullZipToPath(part);
      if (!await compute(isSoundBackup, part)) throw StateError('The backup cannot be read back');
      // Another library was opened meanwhile: this may be half of each.
      if (await LibraryFiles.current() != library) throw StateError('Another library was opened');
      await File(part).rename(path);
      part = null;
      await prefs.setInt('$_lastPref$library', now.millisecondsSinceEpoch);
      await BackupReminderService.markBackupDone();
      for (final old in _listIn(folder, library).skip(settings.keep)) {
        try {
          await File(old.path).delete();
        } catch (e) {
          debugPrint('[AutoBackup] Could not delete an old backup: $e');
        }
      }
      return null;
    } catch (e) {
      debugPrint('[AutoBackup] Not saved: $e');
      return trouble = isDiskFull(e) ? AutoBackupTrouble.noSpace : AutoBackupTrouble.failed;
    } finally {
      if (part != null) {
        try {
          final left = File(part);
          if (left.existsSync()) await left.delete();
        } catch (_) {}
      }
      final key = '$_troublePref$library';
      trouble == null ? await prefs.remove(key) : await prefs.setString(key, trouble.name);
      running.value = false;
    }
  }

  static const _unfinished = '.part';

  /// What a backup left behind that was cut short, the app closed on it.
  static void _clearUnfinished(Directory folder) {
    for (final entry in folder.listSync()) {
      if (entry is! File || !entry.path.endsWith('.zip$_unfinished')) continue;
      if (!_name.hasMatch(p.basename(entry.path.substring(0, entry.path.length - _unfinished.length)))) continue;
      try {
        File(entry.path).deleteSync();
      } catch (_) {}
    }
  }

  /// Deletes the backups inside the app, for "Delete everything". Those in a
  /// folder the user chose are the user's own files.
  Future<void> deleteInApp() async {
    if (!isSupported) return;
    await _run;
    for (final backup in _listIn(await _appFolder(), await LibraryFiles.current())) {
      try {
        await File(backup.path).delete();
      } catch (e) {
        debugPrint('[AutoBackup] Could not delete a backup: $e');
      }
    }
  }
}
