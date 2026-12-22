import 'package:drift/drift.dart' show Variable;
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database.dart';
import '../database/library_files.dart';
import '../models/recipe_extras.dart';
import '../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import '../utils/platform_utils.dart';
import 'auth_service.dart';
import 'collab_service.dart';
import 'family_service.dart';
import 'grocery_service.dart';
import 'imported_recipe_saver.dart';
import 'recipe_translation_service.dart';
import 'revenuecat_service.dart';
import 'sync_service.dart';

/// What "Delete all data" removes from this device besides the database:
/// the app's photos, everything kept in preferences (every setting, the
/// pantry, cook history, Kitchen Buddy, sync and Community state) and the
/// Kroger connection.
class DeviceDataWiper {
  DeviceDataWiper._();

  /// Folders under `<documents>/images` that only hold the app's photos:
  /// book scans, Community downloads, restored and transferred photos, PDF
  /// page images and step photos.
  static const appImageFolders = ['book_scan', 'community', 'imported', 'imported_pdf', 'transferred', 'steps'];

  /// Photos the app saves straight into `<documents>/images`.
  static final appImageName =
      RegExp(r'^(recipe|cookbook|step|cover|img)_.+\.(jpe?g|png|webp|heic|gif|bmp)$', caseSensitive: false);

  /// The photo paths the database points at. Read before the database is
  /// wiped: on Windows and Linux they tell the app's own photos apart.
  /// With [strict] one that cannot be read is an error, not left out.
  static Future<Set<String>> photoPaths(AppDatabase db, {bool strict = false}) async {
    final paths = <String>{};
    for (final table in ['recipes', 'steps', 'cookbooks', 'extras_json']) {
      try {
        if (table == 'extras_json') {
          final rows = await (db.selectOnly(db.recipes)
                ..addColumns([db.recipes.extrasJson])
                ..where(db.recipes.extrasJson.isNotNull()))
              .get();
          for (final row in rows) {
            for (final photo in RecipeExtras.parse(row.read(db.recipes.extrasJson)).photos) {
              if (photo.path?.isNotEmpty ?? false) paths.add(photo.path!);
            }
          }
          continue;
        }
        final rows = await db
            .customSelect(
              'SELECT image_path AS path FROM $table WHERE image_path IS NOT NULL AND image_path != ?1',
              variables: [Variable.withString('')],
            )
            .get();
        paths.addAll(rows.map((r) => r.read<String>('path')));
      } catch (e) {
        if (strict) rethrow;
        debugPrint('[Wipe] Could not read photo paths of $table: $e');
      }
    }
    return paths;
  }

  /// Removes the photos, preferences and stored connections. Best-effort:
  /// what cannot be removed is logged and the rest still goes.
  ///
  /// [documentsDir] and [sharedDocuments] are for tests; by default the
  /// app's documents folder is used, which on Windows and Linux is the
  /// user's own Documents folder ([sharedDocuments]).
  ///
  /// [keep] are the photos of the libraries other accounts have on this
  /// device. They stay, and so does what says whose library is whose. Null
  /// when they could not be read: then only [photoPaths] go.
  static Future<void> wipe({
    Set<String> photoPaths = const {},
    Set<String>? keep = const {},
    String? documentsDir,
    bool? sharedDocuments,
  }) async {
    if (supportsLocalFileSystem) {
      try {
        final docs = documentsDir ?? (await getApplicationDocumentsDirectory()).path;
        await _wipePhotos(docs, photoPaths, keep, shared: sharedDocuments ?? (isWindows || isLinux));
      } catch (e) {
        debugPrint('[Wipe] Photos: $e');
      }
      if (documentsDir == null) {
        // Also remove any pending transfer bundle and cached remote photos.
        try {
          final supportDir = await getApplicationSupportDirectory();
          for (final name in const ['transfer_bundle.json', 'transfer_bundle.txt']) {
            final f = File(p.join(supportDir.path, name));
            if (f.existsSync()) await f.delete();
          }
        } catch (e) {
          debugPrint('[Wipe] Transfer bundle: $e');
        }
        try {
          final tempDir = await getTemporaryDirectory();
          await _delete(Directory(p.join(tempDir.path, 'remote_photos')));
        } catch (e) {
          debugPrint('[Wipe] Remote photos: $e');
        }
      }
    }

    try {
      final putBack = await LibraryFiles.keepAcrossWipe();
      await (await SharedPreferences.getInstance()).clear();
      await putBack();
    } catch (e) {
      debugPrint('[Wipe] Preferences: $e');
    }

    try {
      await GroceryService.disconnect(GroceryProvider.kroger);
    } catch (e) {
      debugPrint('[Wipe] Kroger connection: $e');
    }
    try {
      await AuthService.instance.signOut();
    } catch (e) {
      debugPrint('[Wipe] Session: $e');
    }
    await AuthService.instance.forgetLastBoundUserId();
    try {
      await CollabService.instance.reset();
      FamilyService.instance.reset();
      SyncService.instance.reset();
      RevenueCatService.instance.reset();
      RecipeTranslationService.instance.clearCache();
    } catch (e) {
      debugPrint('[Wipe] Service state: $e');
    }
  }

  static Future<void> _wipePhotos(String docs, Set<String> referenced, Set<String>? keep,
      {required bool shared}) async {
    if (keep == null || keep.isNotEmpty) {
      // By name, as the folder in front can be an older one (iOS).
      String nameOf(String path) => path.split(RegExp(r'[/\\]')).last;
      final kept = {for (final path in keep ?? const <String>{}) nameOf(path)};
      final images = p.join(docs, 'images');
      final files = [
        for (final path in referenced)
          if (p.isWithin(docs, path)) File(path),
        if (keep != null)
          for (final folder in [
            images,
            for (final f in appImageFolders) p.join(images, f),
            p.join(docs, ImportedRecipeSaver.imageFolder),
          ])
            if (Directory(folder).existsSync())
              for (final entry in Directory(folder).listSync())
                if (entry is File && (folder != images || appImageName.hasMatch(p.basename(entry.path)))) entry,
      ];
      for (final file in files) {
        if (!kept.contains(nameOf(file.path))) await _delete(file);
      }
      return;
    }
    await _delete(Directory(p.join(docs, ImportedRecipeSaver.imageFolder)));
    final images = Directory(p.join(docs, 'images'));
    if (!shared) {
      // Android, iOS and the sandboxed macOS app: the folder is the app's.
      await _delete(images);
      return;
    }
    // Windows and Linux: Documents is the user's own folder, and an
    // "images" folder in it may hold their own pictures. Remove only what
    // the app put there, and the folder itself once it is empty.
    if (!images.existsSync()) return;
    for (final folder in appImageFolders) {
      await _delete(Directory(p.join(images.path, folder)));
    }
    for (final path in referenced) {
      if (p.isWithin(images.path, path)) await _delete(File(path));
    }
    for (final entry in images.listSync()) {
      if (entry is File && appImageName.hasMatch(p.basename(entry.path))) await _delete(entry);
    }
    if (images.listSync().isEmpty) await _delete(images);
  }

  static Future<void> _delete(Object entry) async {
    try {
      if (entry is Directory) {
        if (entry.existsSync()) await entry.delete(recursive: true);
      } else if (entry is File) {
        if (entry.existsSync()) await entry.delete();
      }
    } catch (e) {
      debugPrint('[Wipe] Could not delete a photo or folder: $e');
    }
  }
}
