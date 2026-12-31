import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Rect;
import '../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../data/default_recipes.dart';
import '../database/database.dart';
import '../database/safety_copies.dart';
import '../database/seeded_defaults.dart';
import '../database/sync_journal.dart';
import '../models/recipe_extras.dart';
import '../models/recipe_pair.dart';
import '../utils/disk_full.dart';
import '../utils/photo_paths.dart';
import '../utils/platform_utils.dart';
import '../utils/app_text.dart';
import 'backup_archive.dart';
import 'backup_extras.dart';
import 'backup_reminder_service.dart';
import 'image_service.dart';
import 'recipe_file_importers/import_support.dart' show BoundedUnzip;
import 'recipe_photos.dart';
import 'share_file.dart';
import 'pantry_service.dart';

// ════════════════════════════════════════════
//  EXPORT / IMPORT OPTIONS
// ════════════════════════════════════════════

class ExportOptions {
  final bool cookbooks;
  final bool shoppingLists;
  final bool mealPlans;
  final bool tags;
  final bool customCategories;
  final bool customCourses;

  const ExportOptions({
    this.cookbooks = true,
    this.shoppingLists = false,
    this.mealPlans = false,
    this.tags = false,
    this.customCategories = false,
    this.customCourses = false,
  });

  /// A full backup: it also holds the trash, the settings and the rest of
  /// [BackupExtras].
  bool get everything => cookbooks && mealPlans && tags && customCategories && customCourses;

  const ExportOptions.all()
      : cookbooks = true,
        shoppingLists = true,
        mealPlans = true,
        tags = true,
        customCategories = true,
        customCourses = true;
}

/// Progress callback: (current, total, label)
typedef ImportProgressCallback = void Function(int current, int total, String label);

// ════════════════════════════════════════════
//  SERVICE
// ════════════════════════════════════════════

class ExportImportService {
  static const _uuid = Uuid();
  static const _importIdKey = 'importId';

  static Map<String, dynamic> _decodeExtrasMap(String? extrasJson) {
    if (extrasJson == null || extrasJson.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(extrasJson);
      if (decoded is Map<String, dynamic>) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return <String, dynamic>{};
  }

  static String? _importIdOf(String? extrasJson) {
    final id = _decodeExtrasMap(extrasJson)[_importIdKey];
    return id is String && id.isNotEmpty ? id : null;
  }

  static String? _withImportId(String? extrasJson, String? importId) {
    final map = _decodeExtrasMap(extrasJson);
    if (importId == null || importId.isEmpty) {
      map.remove(_importIdKey);
    } else {
      map[_importIdKey] = importId;
    }
    return map.isEmpty ? null : jsonEncode(map);
  }

  final AppDatabase db;

  ExportImportService(this.db);

  // ──────────────────────────────────────────
  //  EXPORT — SINGLE COOKBOOK (v1 compat)
  // ──────────────────────────────────────────

  Future<Map<String, dynamic>> exportCookbook(String cookbookId) async {
    final cookbook = await (db.select(db.cookbooks)
      ..where((t) => t.id.equals(cookbookId)))
        .getSingle();

    final recipesData = await _exportRecipesForCookbook(cookbookId, forSharing: true);

    // A shared cookbook brings along what its recipes point at. Without
    // the tags, categories and courses the person receiving it would see
    // bare ids where their names should be.
    final usedTagIds = <Object?>{
      for (final recipe in recipesData) ...recipe['tagIds'] as List,
    };

    return {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'cookbook': {
        'id': cookbook.id,
        'name': cookbook.name,
        'description': cookbook.description,
        'imageBase64': await _encodeImage(cookbook.imagePath),
      },
      'recipes': recipesData,
      'tags': (await _exportTags()).where((t) => usedTagIds.contains(t['id'])).toList(),
      'customCategories': (await _exportCustomCategories()).where((c) => c['cookbookId'] == cookbookId).toList(),
      'customCourses': (await _exportCustomCourses()).where((c) => c['cookbookId'] == cookbookId).toList(),
    };
  }

  // ──────────────────────────────────────────
  //  EXPORT — FULL BACKUP (v2)
  // ──────────────────────────────────────────

  /// [embedImages] — when true (default), images are base64-embedded in
  /// the JSON (standalone .json exports). The streamed zip export passes
  /// false and gets `localImagePath` fields instead, so image bytes are
  /// never held in memory, and `cloudImagePath` (the copy in the cloud) for
  /// a photo this device has no file of.
  Future<Map<String, dynamic>> exportSelective(ExportOptions options, {bool embedImages = true}) async {
    final data = <String, dynamic>{
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'appName': 'Recipe Spellbook',
    };

    if (options.cookbooks) {
      data['cookbooks'] = await _exportAllCookbooks(embedImages: embedImages);
    }
    if (options.shoppingLists) {
      data['shoppingLists'] = await _exportShoppingLists();
      // The pantry goes along with the shopping lists. A backup is never
      // lost over it.
      try {
        data['pantry'] = await PantryService.instance.toDoc();
      } catch (e) {
        debugPrint('[Export] Left out the pantry: $e');
      }
    }
    if (options.mealPlans) {
      data['mealPlans'] = await _exportMealPlans();
    }
    if (options.tags) {
      data['tags'] = await _exportTags();
    }
    if (options.customCategories) {
      data['customCategories'] = await _exportCustomCategories();
    }
    if (options.customCourses) {
      data['customCourses'] = await _exportCustomCourses();
    }
    if (options.everything) {
      data['library'] = await BackupExtras.collect(db);
      data['trash'] = await _exportTrash(embedImages: embedImages);
    }

    return data;
  }

  Future<Map<String, dynamic>> exportAll() async {
    return exportSelective(const ExportOptions.all());
  }

  // ──────────────────────────────────────────
  //  EXPORT HELPERS
  // ──────────────────────────────────────────

  Future<List<Map<String, dynamic>>> _exportAllCookbooks({bool embedImages = true}) async {
    final cookbooks = await (db.select(db.cookbooks)..where((t) => t.deletedAt.isNull())).get();
    // Each table read once for the whole library, not four queries a recipe.
    final children = await _RecipeChildren.read(db);
    final result = <Map<String, dynamic>>[];
    for (final cb in cookbooks) {
      result.add({
        'id': cb.id,
        'name': cb.name,
        'description': cb.description,
        'updatedAt': cb.updatedAt?.toIso8601String(),
        // Someone else's: a restore leaves it to the sync.
        if (cb.sharedOwnerId != null) 'sharedOwnerId': cb.sharedOwnerId,
        // Cookbook covers were missing from exports entirely — restores
        // lost them. Same embed-vs-path split as recipe images.
        if (embedImages) 'imageBase64': await _encodeImage(cb.imagePath)
        else ...{'localImagePath': cb.imagePath, 'cloudImagePath': _cloudCopy(cb.imagePath, cb.imageServerPath)},
        'recipes': await _exportRecipesForCookbook(cb.id, embedImages: embedImages, children: children),
      });
    }
    return result;
  }

  /// What is in the trash, as cookbooks holding only their deleted recipes. A
  /// key of its own: older versions would restore them as live recipes.
  Future<List<Map<String, dynamic>>> _exportTrash({required bool embedImages}) async {
    final out = <Map<String, dynamic>>[];
    for (final cb in await db.select(db.cookbooks).get()) {
      if (cb.sharedOwnerId != null) continue;
      final recipes = await _exportRecipesForCookbook(cb.id, embedImages: embedImages, trashed: true);
      if (cb.deletedAt == null && recipes.isEmpty) continue;
      out.add({
        'id': cb.id,
        'name': cb.name,
        'description': cb.description,
        'updatedAt': cb.updatedAt?.toIso8601String(),
        if (cb.deletedAt != null) 'deletedAt': cb.deletedAt!.toIso8601String(),
        if (cb.deletedAt != null)
          if (embedImages) 'imageBase64': await _encodeImage(cb.imagePath)
          else ...{'localImagePath': cb.imagePath, 'cloudImagePath': _cloudCopy(cb.imagePath, cb.imageServerPath)},
        'recipes': recipes,
      });
    }
    return out;
  }

  /// [children]: what the recipes hold, read beforehand; read here for this
  /// cookbook's recipes when null.
  Future<List<Map<String, dynamic>>> _exportRecipesForCookbook(String cookbookId,
      {bool embedImages = true, _RecipeChildren? children, bool trashed = false, bool forSharing = false}) async {
    // Recipes in the trash stay behind. A restore used to bring them back
    // as live recipes, and a shared cookbook handed them to someone else.
    final recipes = await (db.select(db.recipes)
      ..where((t) => t.cookbookId.equals(cookbookId) & (trashed ? t.deletedAt.isNotNull() : t.deletedAt.isNull())))
        .get();
    if (recipes.isEmpty) return const [];
    children ??= await _RecipeChildren.read(db, recipeIds: [for (final r in recipes) r.id]);

    final recipesData = <Map<String, dynamic>>[];

    for (final recipe in recipes) {
      final ingredients = children.ingredients[recipe.id] ?? const <Ingredient>[];
      final steps = children.steps[recipe.id] ?? const <Step>[];
      final links = children.links[recipe.id] ?? const <RecipeLink>[];
      final tagIds = children.tagIds[recipe.id] ?? const <String>[];

      // Encode step images (or pass local paths for the streamed zip export)
      final stepMaps = <Map<String, dynamic>>[];
      for (final s in steps) {
        stepMaps.add({
          'id': s.id, 'sortOrder': s.sortOrder,
          'instruction': s.instruction, 'durationMinutes': s.durationMinutes,
          if (s.notes != null) 'notes': s.notes,
          if (embedImages) 'imageBase64': await _encodeImage(s.imagePath)
          else ...{'localImagePath': s.imagePath, 'cloudImagePath': _cloudCopy(s.imagePath, s.imageServerPath)},
        });
      }

      var extras = RecipeExtras.parse(recipe.extrasJson);
      // When someone cooked it and their personal notes are nobody else's business.
      if (forSharing) {
        extras = extras.copyWith(cookLog: const [], removedCooks: const [], myNotes: () => null);
      }
      final extraPhotos = <Map<String, dynamic>>[
        for (final photo in extras.photos)
          {
            'id': photo.id,
            if (embedImages) 'imageBase64': await _encodeImage(photo.path)
            else ...{'localImagePath': photo.path, 'cloudImagePath': _cloudCopy(photo.path, photo.serverPath)},
          },
      ];

      final rawExtras = extras.copyWith(photos: const []).encode();
      final encodedExtras = forSharing ? _withImportId(rawExtras, null) : rawExtras;

      recipesData.add({
        'id': recipe.id,
        'title': recipe.title,
        'description': recipe.description,
        'servings': recipe.servings,
        'prepTimeMinutes': recipe.prepTimeMinutes,
        'cookTimeMinutes': recipe.cookTimeMinutes,
        'sourceUrl': recipe.sourceUrl,
        'categoryId': recipe.categoryId,
        'courseId': recipe.courseId,
        'isFavorite': recipe.isFavorite,
        'isPinned': recipe.isPinned,
        'rating': recipe.rating,
        'notes': recipe.notes,
        'nutritionJson': recipe.nutritionJson,
        'createdAt': recipe.createdAt.toIso8601String(),
        'updatedAt': recipe.updatedAt.toIso8601String(),
        if (trashed) 'deletedAt': recipe.deletedAt!.toIso8601String(),
        if (encodedExtras != null) 'extras': encodedExtras,
        if (extraPhotos.isNotEmpty) 'extraPhotos': extraPhotos,
        'lastViewedAt': recipe.lastViewedAt?.toIso8601String(),
        if (embedImages) 'imageBase64': await _encodeImage(recipe.imagePath)
        else ...{'localImagePath': recipe.imagePath, 'cloudImagePath': _cloudCopy(recipe.imagePath, recipe.imageServerPath)},
        'tagIds': tagIds,
        'ingredients': ingredients.map((i) => {
          'id': i.id, 'sortOrder': i.sortOrder, 'amount': i.amount,
          'unit': i.unit, 'name': i.name, 'notes': i.notes,
        }).toList(),
        'steps': stepMaps,
        'recipeLinks': links.map((l) => {
          'ingredientId': l.ingredientId, 'linkedRecipeId': l.linkedRecipeId,
          'scale': l.scale, 'sortOrder': l.sortOrder,
        }).toList(),
      });
    }
    return recipesData;
  }

  Future<List<Map<String, dynamic>>> _exportShoppingLists() async {
    final lists = await (db.select(db.shoppingLists)..where((t) => t.deletedAt.isNull())).get();
    final result = <Map<String, dynamic>>[];

    for (final list in lists) {
      final items = await (db.select(db.shoppingListItems)
        ..where((t) => t.listId.equals(list.id) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
          .get();

      result.add({
        'id': list.id,
        'name': list.name,
        'color': list.color,
        'isDefault': list.isDefault,
        'items': items.map((i) => {
          'id': i.id, 'name': i.name, 'quantity': i.quantity,
          'unit': i.unit, 'shoppingCategoryId': i.shoppingCategoryId,
          'isChecked': i.isChecked, 'isFavorite': i.isFavorite,
          'note': i.note, 'sortOrder': i.sortOrder, 'recipeId': i.recipeId,
        }).toList(),
      });
    }
    return result;
  }

  Future<List<Map<String, dynamic>>> _exportMealPlans() async {
    final plans = await (db.select(db.mealPlans)..where((t) => t.deletedAt.isNull())).get();
    return plans.map((mp) => {
      'id': mp.id, 'date': mp.date.toIso8601String(),
      'time': mp.time?.toIso8601String(), 'name': mp.name,
      'mealType': mp.mealType, 'customMeal': mp.customMeal,
      'recipeId': mp.recipeId, 'notes': mp.notes,
      'alertEnabled': mp.alertEnabled, 'cardColor': mp.cardColor,
      'servings': mp.servings,
    }).toList();
  }

  Future<List<Map<String, dynamic>>> _exportTags() async {
    final allTags = await (db.select(db.tags)..where((t) => t.deletedAt.isNull())).get();
    return allTags.map((t) => {
      'id': t.id, 'name': t.name, 'color': t.color,
      'icon': t.icon, 'sortOrder': t.sortOrder, 'isBuiltIn': t.isBuiltIn,
    }).toList();
  }

  Future<List<Map<String, dynamic>>> _exportCustomCategories() async {
    final cats = await (db.select(db.customCategories)..where((t) => t.deletedAt.isNull())).get();
    return cats.map((c) => {
      'id': c.id, 'cookbookId': c.cookbookId, 'name': c.name,
      'emoji': c.emoji, 'sortOrder': c.sortOrder,
    }).toList();
  }

  Future<List<Map<String, dynamic>>> _exportCustomCourses() async {
    final courses = await (db.select(db.customCourses)..where((t) => t.deletedAt.isNull())).get();
    return courses.map((c) => {
      'id': c.id, 'cookbookId': c.cookbookId, 'name': c.name,
      'emoji': c.emoji, 'sortOrder': c.sortOrder,
    }).toList();
  }

  // ──────────────────────────────────────────
  //  SHARE / SAVE
  // ──────────────────────────────────────────

  /// Share the export through the share sheet (Save as where files cannot
  /// be shared). [sharePositionOrigin] anchors the iPad / macOS popover.
  Future<FileShareOutcome> shareExport(Map<String, dynamic> data, String filename, {Rect? sharePositionOrigin}) async {
    final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
    if (isWeb) {
      // On web, share as XFile from bytes (no local filesystem)
      final bytes = utf8.encode(jsonStr);
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(Uint8List.fromList(bytes), name: filename, mimeType: 'application/json')],
        subject: AppText.current.exportSubject,
      ));
      return FileShareOutcome.shared;
    } else {
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, filename));
      await file.writeAsString(jsonStr);
      return shareOrSaveFile(file.path,
          subject: AppText.current.exportSubject, sharePositionOrigin: sharePositionOrigin);
    }
  }

  Future<bool> saveExport(Map<String, dynamic> data, String defaultName) async {
    final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
    if (isWeb) {
      // On web, FilePicker.saveFile returns null; use bytes param instead
      final result = await FilePicker.platform.saveFile(
        dialogTitle: AppText.current.exportSaveRecipes,
        fileName: defaultName,
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: Uint8List.fromList(utf8.encode(jsonStr)),
      );
      return result != null;
    }
    final result = await FilePicker.platform.saveFile(
      dialogTitle: AppText.current.exportSaveRecipes,
      fileName: defaultName,
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result != null) {
      final file = File(result);
      await file.writeAsString(jsonStr);
      return true;
    }
    return false;
  }

  // ──────────────────────────────────────────
  //  FULL EXPORT — ZIP (data + images + schema.org)
  // ──────────────────────────────────────────

  /// Export everything as a .zip containing:
  ///   manifest.json  — metadata (version, date, counts)
  ///   data.json      — full native data (all tables, image refs as relative paths)
  ///   images/        — all recipe/cookbook/step images
  ///   recipes/       — individual schema.org Recipe JSON-LD files (for other apps)
  ///
  /// Built in memory, for the web, which has no file system. See
  /// [exportFullZipWithReport].
  Future<Uint8List> exportFullZip({
    ExportOptions options = const ExportOptions.all(),
    void Function(String status)? onProgress,
  }) async =>
      (await exportFullZipWithReport(options: options, onProgress: onProgress)).bytes;

  /// [exportFullZip], and how many photos the backup could not take. On the
  /// web every photo is in the cloud: they are fetched as bytes, and one
  /// that cannot be fetched is counted. Such backups used to hold no photos
  /// at all and say none were left out.
  Future<({Uint8List bytes, int photosLeftOut})> exportFullZipWithReport({
    ExportOptions options = const ExportOptions.all(),
    void Function(String status)? onProgress,
  }) async {
    final archive = Archive();

    onProgress?.call(AppText.current.backupCollecting);
    final data = await exportSelective(options, embedImages: false);
    final cookbooks = data['cookbooks'] as List? ?? [];
    final images = _collectZipImages([...cookbooks, ...?(data['trash'] as List?)]);

    var imageCount = 0;
    var leftOut = 0;
    for (final MapEntry(key: local, value: zipPath) in images.files) {
      try {
        archive.addFile(ArchiveFile(zipPath, 0, await File(local).readAsBytes()));
        imageCount++;
      } catch (_) {
        leftOut++;
      }
    }
    if (images.inCloud.isNotEmpty) {
      onProgress?.call(AppText.current.backupDownloadingPhotos(images.inCloud.length));
      final cloudPaths = images.inCloud.keys.toList();
      final fetched = await _fetchCloudPhotoBytes(cloudPaths);
      for (final (i, path) in cloudPaths.indexed) {
        final photo = images.inCloud[path]!;
        final bytes = fetched[i];
        if (bytes == null) {
          leftOut++;
          for (final holder in photo.holders) {
            holder['imagePath'] = null;
          }
          continue;
        }
        archive.addFile(ArchiveFile(photo.zipPath, 0, bytes));
        imageCount++;
      }
    }

    // ── manifest.json ──
    int totalRecipes = 0;
    for (final cb in cookbooks) {
      totalRecipes += ((cb as Map)['recipes'] as List?)?.length ?? 0;
    }
    final manifest = {
      'app': 'Recipe Spellbook',
      'version': 2,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'cookbookCount': cookbooks.length,
      'recipeCount': totalRecipes,
      'imageCount': imageCount,
      'shoppingListCount': (data['shoppingLists'] as List?)?.length ?? 0,
      'mealPlanCount': (data['mealPlans'] as List?)?.length ?? 0,
    };

    onProgress?.call(AppText.current.backupWriting);
    backupTextFiles(manifest, data).forEach((name, text) {
      archive.addFile(ArchiveFile(name, 0, utf8.encode(text)));
    });

    onProgress?.call(AppText.current.backupCompressing);
    final zipBytes = ZipEncoder().encode(archive);
    return (bytes: Uint8List.fromList(zipBytes!), photosLeftOut: leftOut);
  }

  /// Rewrites the image fields of an export made with `embedImages: false`
  /// to their place in the zip, and says where each photo comes from: a file
  /// on this device, or the cloud (one path may be shown by several rows).
  _ZipImages _collectZipImages(List cookbooks) {
    final images = _ZipImages();

    void collectImage(Map<String, dynamic> holder, String? localPath, String zipPath) {
      final cloudPath = holder.remove('cloudImagePath') as String?;
      if (!isWeb && _isFileHere(localPath) && File(localPath!).existsSync()) {
        holder['imagePath'] = zipPath;
        if (images.added.add(zipPath)) {
          images.files.add(MapEntry(localPath, zipPath));
        }
      } else if (cloudPath != null) {
        holder['imagePath'] = images.inCloud.putIfAbsent(cloudPath, () => (zipPath: zipPath, holders: [])).zipPath;
        images.inCloud[cloudPath]!.holders.add(holder);
      } else {
        holder['imagePath'] = null;
      }
    }

    for (final cbData in cookbooks) {
      final cbMap = cbData as Map<String, dynamic>;
      // Cookbook cover
      final cbId = cbMap['id'] as String? ?? 'cb';
      collectImage(cbMap, cbMap.remove('localImagePath') as String?, 'images/cookbooks/${cbId}_cover.jpg');

      final recipes = cbMap['recipes'] as List? ?? [];
      for (final recData in recipes) {
        final r = recData as Map<String, dynamic>;
        final recipeId = r['id'] as String? ?? 'unknown';
        collectImage(r, r.remove('localImagePath') as String?, 'images/recipes/${recipeId}_cover.jpg');

        final steps = r['steps'] as List? ?? [];
        for (final stepData in steps) {
          final s = stepData as Map<String, dynamic>;
          collectImage(s, s.remove('localImagePath') as String?, 'images/recipes/${recipeId}_step_${s['sortOrder']}.jpg');
        }
        for (final (i, photo) in ((r['extraPhotos'] as List?) ?? const []).cast<Map<String, dynamic>>().indexed) {
          collectImage(photo, photo.remove('localImagePath') as String?, 'images/recipes/${recipeId}_photo_$i.jpg');
        }
      }
    }
    return images;
  }

  /// STREAMED full backup export — writes the zip directly to [outPath]
  /// without ever holding the archive (or any base64 blobs) in memory.
  ///
  /// The in-memory [exportFullZip] peaks at roughly 3× the library size
  /// (base64 JSON + decoded image bytes + final zip). On a 256MB Java
  /// heap that's a crash for big libraries; this version's peak is one
  /// image at a time. Use everywhere except web (no file system there).
  ///
  /// A photo this device has no file of (it came from another device
  /// through the cloud) is fetched from the cloud into a temporary folder
  /// and goes in like any other. Returns how many photos the backup could
  /// not take: ones that could not be fetched (offline, signed out) or read.
  Future<int> exportFullZipToPath(
    String outPath, {
    ExportOptions options = const ExportOptions.all(),
    void Function(String status)? onProgress,
  }) async {
    onProgress?.call(AppText.current.backupCollecting);
    // No base64 — recipes carry localImagePath fields instead.
    final data = await exportSelective(options, embedImages: false);
    final cookbooks = data['cookbooks'] as List? ?? [];

    // Rewrite local image paths to zip-relative ones, collecting the
    // (local file → zip entry) pairs to stream in afterwards, and the photos
    // only in the cloud.
    final images = _collectZipImages([...cookbooks, ...?(data['trash'] as List?)]);
    final imageFiles = images.files;
    final addedImages = images.added;
    final inCloud = images.inCloud;

    // Fetch the photos only in the cloud before data.json is written: one
    // that cannot be fetched is left out of it as well.
    var notFetched = 0;
    Directory? fetchedDir;
    if (inCloud.isNotEmpty) {
      onProgress?.call(AppText.current.backupDownloadingPhotos(inCloud.length));
      fetchedDir = Directory(p.join(
          (await getTemporaryDirectory()).path, 'backup_photos_${DateTime.now().microsecondsSinceEpoch}'));
      final fetched = await _fetchCloudPhotos(inCloud.keys.toList(), fetchedDir);
      for (final (i, entry) in inCloud.entries.indexed) {
        final file = fetched[i];
        if (file != null && addedImages.add(entry.value.zipPath)) {
          imageFiles.add(MapEntry(file, entry.value.zipPath));
        } else if (file == null) {
          notFetched++;
          for (final holder in entry.value.holders) {
            holder['imagePath'] = null;
          }
        }
      }
    }

    int totalRecipes = 0;
    for (final cb in cookbooks) {
      totalRecipes += ((cb as Map)['recipes'] as List?)?.length ?? 0;
    }
    final manifest = {
      'app': 'Recipe Spellbook',
      'version': 2,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'cookbookCount': cookbooks.length,
      'recipeCount': totalRecipes,
      'imageCount': imageFiles.length,
      'shoppingListCount': (data['shoppingLists'] as List?)?.length ?? 0,
      'mealPlanCount': (data['mealPlans'] as List?)?.length ?? 0,
    };

    onProgress?.call(AppText.current.backupWritingPhotos(imageFiles.length));
    try {
      // Turning the library into text and writing the zip take a while, and
      // froze the whole phone when they ran where the screen is drawn.
      final written = await compute(writeBackupZip, BackupZipJob(
        outPath: outPath,
        manifest: manifest,
        data: data,
        images: [for (final e in imageFiles) (e.key, e.value)],
      ));
      return notFetched + imageFiles.length - written;
    } finally {
      if (fetchedDir != null) await _discardFolder(fetchedDir);
    }
  }

  /// Fetches the photos at these cloud paths into [dir], a few at a time.
  /// The result lines up with [cloudPaths]; null is a photo that could not
  /// be fetched. The links come in batches (see ImageService.getImageUrls):
  /// one request a photo ran into the server's rate limit.
  Future<List<String?>> _fetchCloudPhotos(List<String> cloudPaths, Directory dir) async {
    final urls = await ImageService.instance.getImageUrls(cloudPaths);
    return _eachFetched(cloudPaths, (i, url) =>
        ImageService.instance.downloadAndSaveImage(url, 'photo_$i${p.extension(cloudPaths[i])}', directory: dir), urls);
  }

  /// [_fetchCloudPhotos] as bytes, where there are no files (the web).
  Future<List<Uint8List?>> _fetchCloudPhotoBytes(List<String> cloudPaths) async {
    final urls = await ImageService.instance.getImageUrls(cloudPaths);
    return _eachFetched(cloudPaths, (_, url) => ImageService.instance.downloadImageBytes(url), urls);
  }

  /// [fetch] for each cloud path that has a link in [urls], four at a time.
  Future<List<T?>> _eachFetched<T>(
      List<String> cloudPaths, Future<T?> Function(int i, String url) fetch, Map<String, String> urls) async {
    final results = List<T?>.filled(cloudPaths.length, null);
    var next = 0;
    Future<void> worker() async {
      while (next < cloudPaths.length) {
        final i = next++;
        final url = urls[cloudPaths[i]];
        if (url == null) continue;
        results[i] = await fetch(i, url);
      }
    }

    await Future.wait([for (var w = 0; w < 4 && w < cloudPaths.length; w++) worker()]);
    return results;
  }

  Future<void> _discardFolder(Directory dir) async {
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      debugPrint('[Export] Could not remove ${dir.path}: $e');
    }
  }

  String get _exportFilename {
    final date = DateTime.now();
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return 'RecipeSpellbook_Export_$dateStr.zip';
  }

  /// Largest backup handed to the file picker on a phone. file_picker takes
  /// the file there as bytes only (Android's storage framework, iOS's
  /// document picker), which puts the whole zip in memory more than once on
  /// its way across. A larger one goes to the share sheet, which reads the
  /// file from disk ("Save to Files", Drive and the like).
  @visibleForTesting
  static int saveInMemoryLimit = 64 * 1024 * 1024;

  /// The folder a backup is written to before it is saved or shared, emptied
  /// of the backups earlier runs left there. A shared one cannot be deleted
  /// right away: the app it went to may still be reading it.
  Future<Directory> _backupTempDir() async {
    final dir = Directory(p.join((await getTemporaryDirectory()).path, 'backup'));
    await _discardFolder(dir);
    await dir.create(recursive: true);
    return dir;
  }

  /// Save the full zip export to a file via file picker.
  Future<BackupExportResult> saveFullZipExport({
    ExportOptions options = const ExportOptions.all(),
    void Function(String status)? onProgress,
    Rect? sharePositionOrigin,
  }) async {
    final filename = _exportFilename;

    if (isWeb) {
      // Web has no file system — in-memory is the only option there.
      // FilePicker.saveFile initiates the browser download and returns null on web.
      final zip = await exportFullZipWithReport(options: options, onProgress: onProgress);
      await FilePicker.platform.saveFile(
        dialogTitle: AppText.current.exportSaveBackup,
        fileName: filename,
        type: FileType.custom,
        allowedExtensions: ['zip'],
        bytes: zip.bytes,
      );
      await BackupReminderService.markBackupDone();
      return BackupExportResult(done: true, photosLeftOut: zip.photosLeftOut);
    }

    if (isDesktop) {
      // Desktop saveFile returns a destination path — stream straight to it.
      final result = await FilePicker.platform.saveFile(
        dialogTitle: AppText.current.exportSaveBackup,
        fileName: filename,
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );
      if (result == null) return const BackupExportResult(done: false);
      final leftOut = await exportFullZipToPath(result, options: options, onProgress: onProgress);
      await BackupReminderService.markBackupDone();
      return BackupExportResult(done: true, photosLeftOut: leftOut);
    }

    // Mobile saveFile requires bytes (SAF). Stream the zip to temp first,
    // then hand it over as bytes when it is small enough, else by path
    // through the share sheet. The temp file is not kept either way.
    final tmp = File(p.join((await _backupTempDir()).path, filename));
    var shared = false;
    try {
      final leftOut = await exportFullZipToPath(tmp.path, options: options, onProgress: onProgress);
      final bool done;
      if (await tmp.length() > saveInMemoryLimit) {
        shared = true;
        done = await _shareZip(tmp, sharePositionOrigin);
      } else {
        final result = await FilePicker.platform.saveFile(
          dialogTitle: AppText.current.exportSaveBackup,
          fileName: filename,
          type: FileType.custom,
          allowedExtensions: ['zip'],
          bytes: await tmp.readAsBytes(),
        );
        done = result != null;
      }
      if (done) await BackupReminderService.markBackupDone();
      return BackupExportResult(done: done, photosLeftOut: leftOut);
    } finally {
      // A shared file may still be read by the app it went to; the next
      // backup clears it out (see _backupTempDir).
      if (!shared) await _discard(tmp);
    }
  }

  /// Share the full zip export (Save as where files cannot be shared).
  Future<BackupExportResult> shareFullZipExport({
    ExportOptions options = const ExportOptions.all(),
    void Function(String status)? onProgress,
    Rect? sharePositionOrigin,
  }) async {
    final filename = _exportFilename;

    final bool done;
    var leftOut = 0;
    if (isWeb) {
      final zip = await exportFullZipWithReport(options: options, onProgress: onProgress);
      leftOut = zip.photosLeftOut;
      final result = await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(zip.bytes, name: filename, mimeType: 'application/zip')],
        subject: AppText.current.backupSubject,
      ));
      done = result.status != ShareResultStatus.dismissed;
    } else {
      // Fully streamed: zip is written to temp on disk and shared by
      // path — the archive never exists in memory at all.
      final file = File(p.join((await _backupTempDir()).path, filename));
      leftOut = await exportFullZipToPath(file.path, options: options, onProgress: onProgress);
      done = await _shareZip(file, sharePositionOrigin);
    }
    // A share sheet closed without choosing anything is no backup.
    if (done) await BackupReminderService.markBackupDone();
    return BackupExportResult(done: done, photosLeftOut: leftOut);
  }

  /// Opens the share sheet with the backup [file]. Says whether it went
  /// somewhere: only a sheet the user closed without choosing counts as no,
  /// and where the platform cannot tell, it counts as shared.
  /// Where files cannot be shared (Linux) this offers Save as instead.
  static Future<bool> shareBackupFile(String path, {Rect? sharePositionOrigin}) =>
      _shareZip(File(path), sharePositionOrigin);

  static Future<bool> _shareZip(File file, Rect? sharePositionOrigin) async {
    if (!supportsFileSharing) {
      final outcome = await shareOrSaveFile(file.path,
          subject: AppText.current.backupSubject, sharePositionOrigin: sharePositionOrigin);
      return outcome != FileShareOutcome.cancelled;
    }
    final result = await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'application/zip')],
      subject: AppText.current.backupSubject,
      sharePositionOrigin: sharePositionOrigin,
    ));
    return result.status != ShareResultStatus.dismissed;
  }

  // ──────────────────────────────────────────
  //  IMPORT — ZIP
  // ──────────────────────────────────────────

  /// Import from a .zip file exported by [exportFullZip].
  /// Reads data.json and restores images from the images/ folder.
  Future<ImportResult> importFromZipFile({
    ImportProgressCallback? onProgress,
    bool updateExisting = false,
  }) async {
    final (picked, refusal) = await _pickBackup(const ['zip']);
    if (picked == null) return refusal!;
    if (picked.path != null) {
      return importFromZipPath(picked.path!, onProgress: onProgress, updateExisting: updateExisting);
    }
    if (picked.bytes != null) {
      return importFromZipBytes(picked.bytes!, onProgress: onProgress, updateExisting: updateExisting);
    }
    return ImportResult(success: false, message: 'Could not read zip file', failure: ImportFailure.unreadable);
  }

  /// Lets the user pick a backup file, or says why there is none to import.
  /// The picker itself can fail, for one when another is still open. That
  /// used to be thrown on to the screen, which then left "Importing..." up
  /// with nothing after it.
  Future<(PlatformFile?, ImportResult?)> _pickBackup(List<String> extensions) async {
    try {
      // withData only on web (no file paths there). On mobile/desktop the
      // picker hands over a path and the zip importer streams from it:
      // loading a multi-hundred-MB backup into memory was OOM-killing the
      // app before it could even error.
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: extensions,
        withData: isWeb,
      );
      if (result == null || result.files.isEmpty) {
        return (null, ImportResult(success: false, message: 'No file selected', failure: ImportFailure.noFile));
      }
      return (result.files.single, null);
    } catch (e) {
      debugPrint('[Import] Could not open the file picker: $e');
      return (
        null,
        ImportResult(
          success: false,
          message: 'The file picker could not be opened. Try again.',
          failure: ImportFailure.noPicker,
        ),
      );
    }
  }

  /// Import a backup zip by file path — STREAMED from disk. Use this on
  /// mobile/desktop: the zip is never loaded into memory whole; entries
  /// decompress one at a time and are released after writing. Large
  /// backups (hundreds of MB of images) used to OOM-kill the app when
  /// the whole archive was decoded from bytes on the UI isolate.
  Future<ImportResult> importFromZipPath(
    String path, {
    ImportProgressCallback? onProgress,
    bool updateExisting = false,
  }) async {
    if (isWeb) {
      return importFromZipBytes(await File(path).readAsBytes(), onProgress: onProgress, updateExisting: updateExisting);
    }
    return _unpackAndRestore(BackupSource.zip(path: path), onProgress: onProgress, updateExisting: updateExisting);
  }

  /// Import from zip bytes (web fallback — keeps everything in memory).
  Future<ImportResult> importFromZipBytes(
    Uint8List zipBytes, {
    ImportProgressCallback? onProgress,
    bool updateExisting = false,
  }) async {
    return _unpackAndRestore(BackupSource.zip(bytes: zipBytes), onProgress: onProgress, updateExisting: updateExisting);
  }

  /// How much a backup of [packedLength] bytes may unpack to: no file over
  /// [BoundedUnzip.defaultMaxEntryBytes], and all of them together no more
  /// than fifty times the backup and some room on top. Photos hardly pack
  /// and data.json packs to a tenth or so, so a real backup stays far below
  /// that, and a zip bomb is stopped long before it fills the memory or the
  /// disk. Unlike a file import, a restore writes each photo out and lets it
  /// go, so a large library is not held to the import's total of 1 GB.
  @visibleForTesting
  static BoundedUnzip restoreLimits(int packedLength) =>
      backupLimits(packedLength);

  /// What the user is told when a backup unpacks to more than
  /// [restoreLimits] allow.
  static ImportResult _tooLargeBackup() => ImportResult(
        success: false,
        message: 'This backup unpacks to more than the app can handle. Nothing was imported.',
        failure: ImportFailure.tooLarge,
      );

  /// What the user is told when the picked file cannot be read at all: cut
  /// short by a failed download, empty, or not a backup in the first place.
  /// The exception text means nothing to them, so it goes to the log.
  static ImportResult _unreadableBackup(Object error) {
    debugPrint('[Import] Could not read the backup: $error');
    return ImportResult(
      success: false,
      message: 'This backup file could not be read. It may be damaged or incomplete.',
      failure: ImportFailure.unreadable,
    );
  }

  /// Reads the backup on another isolate (unzipping, parsing and saving the
  /// photos of a large one takes a while), then restores what was in it.
  Future<ImportResult> _unpackAndRestore(
    BackupSource source, {
    ImportProgressCallback? onProgress,
    bool updateExisting = false,
  }) async {
    final BackupContents contents;
    try {
      contents = await compute(unpackBackup, (
        source: source,
        imagesDir: isWeb ? null : await _restoredImagesDir(),
        // Every restore unpacks under names of its own. They used to be the
        // names in the backup, the same in every backup of one library, so a
        // second restore wrote its photos over those of the first.
        prefix: _uuid.v4().replaceAll('-', '').substring(0, 12),
      ));
    } catch (e) {
      return _unreadableBackup(e);
    }
    switch (contents.failure) {
      case ImportFailure.tooLarge:
        return _tooLargeBackup();
      case ImportFailure.diskFull:
        return _diskFull();
      case ImportFailure.missingData:
        return ImportResult(
            success: false, message: 'Invalid backup: missing data.json', failure: ImportFailure.missingData);
      case ImportFailure.notABackup:
        return ImportResult(
            success: false, message: 'This file is not a Recipe Spellbook backup', failure: ImportFailure.notABackup);
      case ImportFailure():
        return _unreadableBackup(contents.error ?? 'unreadable');
      case null:
        break;
    }

    final photos = _UnpackedPhotos()..files.addAll(contents.photos);
    final result = await _restore(contents.data!,
        photos: photos, photosFailed: contents.photosFailed, onProgress: onProgress, updateExisting: updateExisting);

    // What was unpacked for nothing goes again: the photos of recipes that
    // were here already, and every one of them when the restore failed.
    for (final path in photos.files.values) {
      if (!photos.used.contains(path)) await _discard(File(path));
    }
    return result;
  }

  static ImportResult _diskFull() => ImportResult(
        success: false,
        message: 'There is not enough space on this device. Nothing was imported.',
        failure: ImportFailure.diskFull,
      );

  /// The folder restored photos are kept in.
  /// Null when there is no such folder and none can be made: the recipes come
  /// back without photos then.
  Future<String?> _restoredImagesDir() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(p.join(appDir.path, 'images', 'imported'));
      if (!await imagesDir.exists()) await imagesDir.create(recursive: true);
      return imagesDir.path;
    } catch (e) {
      debugPrint('[Import] No folder for photos: $e');
      return null;
    }
  }

  /// See [safeBackupImagePath].
  static String? safeImagePath(String imagesDir, String name, {String prefix = '', p.Context? pathContext}) =>
      safeBackupImagePath(imagesDir, name, prefix: prefix, pathContext: pathContext);

  // ──────────────────────────────────────────
  //  IMPORT — JSON FILE PICKER
  // ──────────────────────────────────────────

  /// Lets the user pick a backup and restores it. Whatever goes wrong comes
  /// back as an [ImportResult], this never throws.
  Future<ImportResult> importFromFile({
    ImportProgressCallback? onProgress,
    bool updateExisting = false,
  }) async {
    final (pickedFile, refusal) = await _pickBackup(const ['json', 'zip']);
    if (pickedFile == null) return refusal!;
    try {
      final ext = p.extension(pickedFile.name).toLowerCase();

      // Route .zip files to the zip importer. Awaited, so that anything
      // thrown in there is caught below instead of escaping to the caller,
      // which left the "Importing..." message up with nothing after it.
      if (ext == '.zip') {
        if (pickedFile.path != null) {
          return await importFromZipPath(
            pickedFile.path!,
            onProgress: onProgress,
            updateExisting: updateExisting,
          );
        }
        if (pickedFile.bytes != null) {
          return await importFromZipBytes(
            pickedFile.bytes!,
            onProgress: onProgress,
            updateExisting: updateExisting,
          );
        }
        return ImportResult(success: false, message: 'Could not read zip file', failure: ImportFailure.unreadable);
      }

      // Standard .json import (cap at 100 MB before loading into memory)
      const maxJsonBackupBytes = 100 * 1024 * 1024;
      final length = pickedFile.bytes?.length ?? await File(pickedFile.path!).length();
      if (length > maxJsonBackupBytes) return _tooLargeBackup();
      return await _unpackAndRestore(
        BackupSource.json(path: pickedFile.path, bytes: pickedFile.bytes),
        onProgress: onProgress,
        updateExisting: updateExisting,
      );
    } catch (e) {
      return _unreadableBackup(e);
    }
  }

  // ──────────────────────────────────────────
  //  IMPORT — PREVIEW
  // ──────────────────────────────────────────

  /// Peek at file contents and return counts per section.
  static ImportPreview previewData(Map<String, dynamic> data) {
    final version = data['version'] as int? ?? 1;
    int recipeCount = 0, cookbookCount = 0;

    if (version >= 2 && data.containsKey('cookbooks')) {
      final cbs = data['cookbooks'] as List;
      cookbookCount = cbs.length;
      for (final cb in cbs) {
        recipeCount += ((cb as Map)['recipes'] as List?)?.length ?? 0;
      }
    } else if (data.containsKey('cookbooks')) {
      final cbs = data['cookbooks'] as List;
      cookbookCount = cbs.length;
      for (final cb in cbs) {
        recipeCount += ((cb as Map)['recipes'] as List?)?.length ?? 0;
      }
    } else if (data.containsKey('cookbook')) {
      cookbookCount = 1;
      recipeCount = (data['recipes'] as List?)?.length ?? 0;
    }

    return ImportPreview(
      version: version,
      cookbookCount: cookbookCount,
      recipeCount: recipeCount,
      shoppingListCount: (data['shoppingLists'] as List?)?.length ?? 0,
      mealPlanCount: (data['mealPlans'] as List?)?.length ?? 0,
      tagCount: (data['tags'] as List?)?.length ?? 0,
      customCategoryCount: (data['customCategories'] as List?)?.length ?? 0,
      customCourseCount: (data['customCourses'] as List?)?.length ?? 0,
    );
  }

  // ──────────────────────────────────────────
  //  IMPORT — MAIN
  // ──────────────────────────────────────────

  Future<ImportResult> importData(
    Map<String, dynamic> data, {
    ImportProgressCallback? onProgress,
    bool updateExisting = false,
  }) {
    return _unpackAndRestore(BackupSource.data(data), onProgress: onProgress, updateExisting: updateExisting);
  }

  /// Restores [data]. [photos] holds, for the image names a zip backup
  /// uses in its data, the files just unpacked for them. No other path
  /// found in [data] is ever opened: a backup is a file someone else may
  /// have written, and it must not be able to point a recipe at a file
  /// that is already on this device.
  Future<ImportResult> _restore(
    Map<String, dynamic> data, {
    _UnpackedPhotos? photos,
    int photosFailed = 0,
    ImportProgressCallback? onProgress,
    bool updateExisting = false,
  }) async {
    int recipesImported = 0, recipesSkipped = 0, cookbooksImported = 0;
    int shoppingListsImported = 0, mealPlansImported = 0, tagsImported = 0;
    // The cookbook the screen shows afterwards: one that got recipes, or
    // failing that one that holds recipes of the backup already.
    String? cookbookWithNew, cookbookWithKnown, lastCookbookId;
    final unpacked = photos ?? _UnpackedPhotos();

    try {
      final cookbooks = _backupCookbooks(data);

      // Count total recipes for progress
      int totalRecipes = 0;
      for (final cookbook in cookbooks) {
        totalRecipes += cookbook.recipes.length;
      }

      int currentRecipe = 0;
      final ids = _RestoredIds(copiesApart: updateExisting);
      // Progress is reported in the caller's zone, as it was before there
      // was a transaction. A timer the screen starts from the callback
      // must not inherit a transaction that is closed by the time it fires.
      final callerZone = Zone.current;

      final own = data.containsKey('cookbooks');
      final library = own && data['library'] is Map<String, dynamic> ? data['library'] as Map<String, dynamic> : null;
      final madeAt = _parseDate(data['exportedAt']);
      if (own && !isWeb) await SafetyCopies.make(db, SafetyReason.restore);

      // One transaction for the whole restore. Without it a restore that
      // failed part way left part of a library behind, and trying again
      // doubled the part that had made it in.
      await db.transaction(() async {
        // Cookbooks first: categories, courses and recipes all need to know
        // which cookbook stands in for the one in the backup. A file with
        // one cookbook in it is a cookbook someone shared, and that never
        // changes a recipe or a cookbook the person receiving it has.
        final plans = await _placeCookbooks(cookbooks, ids, unpacked,
            ownLibrary: own, updateExisting: updateExisting, madeAt: madeAt, trash: [
              if (own && data['trash'] is List)
                for (final c in (data['trash'] as List).whereType<Map>()) ...?(c['recipes'] as List?),
            ]);
        if (library != null) {
          await BackupExtras.restoreAisles(db, library, ids.aisles);
          await BackupExtras.restoreCategories(db, library);
        }

        // Custom Categories
        if (data.containsKey('customCategories')) {
          await _importCustomCategories(data['customCategories'] as List, ids);
        }

        // Custom Courses
        if (data.containsKey('customCourses')) {
          await _importCustomCourses(data['customCourses'] as List, ids);
        }

        // Tags
        if (data.containsKey('tags')) {
          tagsImported = await _importTags(data['tags'] as List, ids, usedTagIds: {
            for (final cookbook in cookbooks)
              for (final recipe in cookbook.recipes.whereType<Map>()) ...?(recipe['tagIds'] as List?),
          });
        }
        final knownTagIds = {for (final tag in await db.select(db.tags).get()) tag.id};

        // Recipes
        for (final plan in plans) {
          final r = await _importRecipesBatched(
            plan, ids, knownTagIds, unpacked,
            onRecipeImported: () {
              currentRecipe++;
              callerZone.run(() => onProgress?.call(currentRecipe, totalRecipes, 'recipes'));
            },
          );
          cookbooksImported++;
          recipesImported += r.imported;
          recipesSkipped += r.skipped;
          lastCookbookId = r.cookbookId;
          if (r.imported > 0) cookbookWithNew = r.cookbookId;
          if (r.skipped > 0) cookbookWithKnown = r.cookbookId;
        }
        if (own && data['trash'] is List) {
          plans.addAll(await _importTrash(data['trash'] as List, ids, knownTagIds, unpacked));
        }
        await _importRecipeLinks(plans, ids);
        await _importRecipePairs(plans, ids);
        if (library != null) await BackupExtras.restoreDocs(db, library, ids.recipes);

        // Shopping Lists
        if (data.containsKey('shoppingLists')) {
          shoppingListsImported = await _importShoppingLists(data['shoppingLists'] as List, ids, intoExisting: updateExisting);
        }

        // Meal Plans
        if (data.containsKey('mealPlans')) {
          mealPlansImported = await _importMealPlans(data['mealPlans'] as List, ids);
        }
        // A row that was deleted here before is back: the recorded deletion
        // must not take it away with the next sync.
        await SyncJournal.reviveLiving(db);
      });
      if (library != null) await BackupExtras.restorePreferences(library, ids.recipes);

      // The pantry is not a table: what the backup has joins what is here.
      if (data['pantry'] != null) {
        try {
          await PantryService.instance.mergeDoc(data['pantry']);
        } catch (e) {
          debugPrint('[Import] Left out the pantry: $e');
        }
      }

      // Build summary
      final parts = <String>[];
      if (cookbooksImported > 0) parts.add('$cookbooksImported cookbook(s), $recipesImported recipe(s)');
      if (shoppingListsImported > 0) parts.add('$shoppingListsImported shopping list(s)');
      if (mealPlansImported > 0) parts.add('$mealPlansImported meal plan(s)');
      if (tagsImported > 0) parts.add('$tagsImported tag(s)');
      final skipMsg = recipesSkipped > 0 ? ' ($recipesSkipped duplicates skipped)' : '';

      final alreadyHere = parts.isEmpty && ids.alreadyHere > 0;
      return ImportResult(
        success: parts.isNotEmpty || alreadyHere,
        alreadyHere: alreadyHere,
        message: parts.isNotEmpty
            ? 'Imported ${parts.join(', ')}$skipMsg'
            : (alreadyHere ? 'Everything in this backup is already here' : 'Nothing to import'),
        failure: parts.isNotEmpty || alreadyHere ? null : ImportFailure.nothingToImport,
        cookbooksImported: cookbooksImported,
        recipesImported: recipesImported,
        shoppingListsImported: shoppingListsImported,
        mealPlansImported: mealPlansImported,
        tagsImported: tagsImported,
        recipesSkipped: recipesSkipped,
        photosFailed: photosFailed,
        importedCookbookId: cookbookWithNew ?? cookbookWithKnown ?? lastCookbookId,
      );
    } catch (e) {
      debugPrint('[Import] Restore failed: $e');
      // Rolled back with everything else: no row holds an unpacked photo.
      unpacked.used.clear();
      if (isDiskFull(e)) return _diskFull();
      return ImportResult(
        success: false,
        message: 'This backup could not be restored. Nothing was imported.',
        failure: ImportFailure.restoreFailed,
      );
    }
  }

  /// The cookbooks of a backup in one shape, whichever version wrote it:
  /// a list of cookbooks (the first exports nested each one under its own
  /// "cookbook" key) or a single shared cookbook.
  static List<_BackupCookbook> _backupCookbooks(Map<String, dynamic> data) {
    if (data.containsKey('cookbooks')) {
      return [
        for (final cbData in data['cookbooks'] as List)
          _BackupCookbook(
            (cbData as Map<String, dynamic>)['cookbook'] as Map<String, dynamic>? ?? cbData,
            cbData['recipes'] as List? ?? const [],
          ),
      ];
    }
    if (data.containsKey('cookbook')) {
      return [_BackupCookbook(data['cookbook'] as Map<String, dynamic>, data['recipes'] as List? ?? const [])];
    }
    return const [];
  }

  // ──────────────────────────────────────────
  //  IMPORT — BATCHED COOKBOOK
  // ──────────────────────────────────────────

  /// An id from a backup that may be used as it is.
  static final _plainId = RegExp(r'^[A-Za-z0-9_-]{1,80}$');

  static String _newRecipeId() => 'recipe_${_uuid.v4()}';

  /// Decides, before any recipe is written, which cookbook each cookbook
  /// of the backup goes into and what happens to each of its recipes.
  ///
  /// With [updateExisting], when a cookbook is already here (live or in the
  /// trash), a recipe is matched by its id in the same cookbook, else by its
  /// title there, else by its id in another cookbook (someone may have moved
  /// it), and the one changed last stays. A cookbook the user does not have
  /// yet is created whole with all of its recipes, giving a new id wherever an
  /// id is already held elsewhere. Every cookbook gets the recipes that are in
  /// it here before any of them can match elsewhere, so the order of the
  /// cookbooks makes no difference. [madeAt] stands in for the date of a
  /// recipe in a backup that does not say. A backup can hold one id in two
  /// cookbooks: only one of the two recipes gets it here.
  /// [trash]: the recipes in the trash of the backup, which are not placed.
  Future<List<_CookbookPlan>> _placeCookbooks(
    List<_BackupCookbook> cookbooks,
    _RestoredIds ids,
    _UnpackedPhotos photos, {
    required bool ownLibrary,
    bool updateExisting = false,
    DateTime? madeAt,
    List trash = const [],
  }) async {
    // Live cookbooks by name. The ones made here join in as they are
    // created, so two cookbooks of one name in a backup stay two. Nothing is
    // restored into a cookbook that belongs to somebody else.
    final cookbookByName = <String, String>{};
    final localCookbooks = <String, Cookbook>{};
    final foreignCookbookIds = <String>{};
    for (final cb in await db.select(db.cookbooks).get()) {
      if (cb.sharedOwnerId != null) {
        foreignCookbookIds.add(cb.id);
        continue;
      }
      localCookbooks[cb.id] = cb;
      if (cb.deletedAt == null) cookbookByName.putIfAbsent(cb.name.trim().toLowerCase(), () => cb.id);
    }
    bool isLive(String? id) => id != null && localCookbooks[id]?.deletedAt == null && localCookbooks.containsKey(id);
    // Starter recipes have the same ids on every install, so the copy in
    // the backup may already be here.
    final localStarters = {
      for (final r in await (db.select(db.recipes)..where((t) => t.id.like('default_%'))).get())
        if (r.id.startsWith('default_')) r.id: r,
    };
    final localRecipes = {
      if (updateExisting)
        for (final r in await db.select(db.recipes).get()) r.id: r,
    };
    if (updateExisting) {
      await _followRenames([
        for (final cookbook in cookbooks)
          if (!ownLibrary || cookbook.info['sharedOwnerId'] == null) cookbook.info,
      ], cookbookByName, localCookbooks);
    }
    // The starter cookbook of a device in another language is the same
    // cookbook under another name, as long as nobody renamed either.
    String? namedHere(String name, Object? originalId) {
      final starter = localCookbooks[SeededDefaults.starterCookbookId];
      final sameStarter = originalId == SeededDefaults.starterCookbookId &&
          starter != null &&
          starter.deletedAt == null &&
          SeededDefaults.isStarterName(name) &&
          SeededDefaults.isStarterName(starter.name);
      return cookbookByName[name.toLowerCase()] ?? (sameStarter ? starter.id : null);
    }

    String nameOf(Map<String, dynamic> info) => (info['name'] as String?)?.trim().isNotEmpty == true
        ? (info['name'] as String).trim()
        : AppText.current.importedCookbookName;

    final reserved = updateExisting
        ? _reserveLocal([
            for (final cookbook in cookbooks)
              if (!ownLibrary || cookbook.info['sharedOwnerId'] == null)
                (
                  switch (cookbook.info['id']) {
                    final String id when isLive(id) => id,
                    // One in the trash is about to come back, with what is in it.
                    final id => namedHere(nameOf(cookbook.info), id) ?? (localCookbooks.containsKey(id) ? id as String : null),
                  },
                  cookbook.recipes,
                ),
          ], trash, localRecipes, foreignCookbookIds)
        : Map<Object, Recipe>.identity();
    // Recipe ids this restore has given out.
    final claimed = {for (final local in reserved.values) local.id};
    final arriving = <String, int>{}; // cookbook id → recipes this restore adds to it
    final plans = <_CookbookPlan>[];

    for (final cookbook in cookbooks) {
      final cookbookData = cookbook.info;
      if (ownLibrary && cookbookData['sharedOwnerId'] != null) continue;
      final baseName = nameOf(cookbookData);
      final originalId = cookbookData['id'];
      final sameNameId = namedHere(baseName, originalId);
      final updating = !updateExisting
          ? null
          : originalId is String && isLive(originalId)
              ? originalId
              : sameNameId;
      final String? trashedId =
          updateExisting && originalId is String && localCookbooks.containsKey(originalId) ? originalId : null;
      final hasCookbook = updating != null || trashedId != null;

      final actions = <_RecipeAction>[];
      final targets = <String>[];
      var arrivingHere = 0;
      // The cookbook that holds the recipes of this one that are here already.
      String? knownIn;

      if (updateExisting) {
        for (final recipeData in cookbook.recipes) {
          final recipe = recipeData as Map<String, dynamic>;
          final id = recipe['id'];
          final sameId = localRecipes[id];
          final foreign = sameId != null && foreignCookbookIds.contains(sameId.cookbookId);
          // What is in this cookbook goes first. One found elsewhere by its
          // id is only matched when this cookbook already exists here (the
          // user may have moved it); a new cookbook the user does not have yet
          // gets all of its own recipes without touching other cookbooks.
          final inPlace = reserved[recipe];
          final taken = claimed.contains(id);
          final local = !hasCookbook ? null : (inPlace ?? (taken || foreign ? null : sameId));
          if (local == null || (inPlace == null && !claimed.add(local.id))) {
            actions.add(_RecipeAction.add);
            // Under its own id, so that restoring again finds it.
            final keep = id is String && _plainId.hasMatch(id) && !localRecipes.containsKey(id) && claimed.add(id);
            targets.add(keep ? id : _newRecipeId());
            arrivingHere++;
            continue;
          }
          if (id is String) claimed.add(id);
          final changed = _parseDate(recipe['updatedAt']) ?? madeAt;
          // One in the trash is wanted back, whatever its date.
          final newer = local.deletedAt != null || changed == null || local.updatedAt.isBefore(changed);
          actions.add(newer ? _RecipeAction.replace : _RecipeAction.skip);
          targets.add(local.id);
          if (local.deletedAt == null) knownIn ??= local.cookbookId;
        }
      } else {
        for (final recipeData in cookbook.recipes) {
          final recipe = recipeData as Map<String, dynamic>;
          final local = localStarters[recipe['id']];
          final action = local == null
              ? _RecipeAction.add
              : await _starterAction(recipe, local, photos.files, replaceUntouched: ownLibrary);
          if (action == _RecipeAction.add) {
            arrivingHere++;
          } else {
            knownIn ??= local!.cookbookId;
          }
          actions.add(action);
          targets.add(action == _RecipeAction.add ? _newRecipeId() : local!.id);
        }
      }

      // Name handling: keep the ORIGINAL cookbook name whenever possible.
      // The old unconditional "(imported)" suffix meant a full restore
      // left every cookbook renamed, tedious to undo by hand.
      //  • Same-name cookbook exists and updateExisting is true: update it in
      //    place so community publication links stay intact.
      //  • Same-name cookbook exists but is EMPTY (e.g. the default
      //    "My Recipes" on a fresh install): import straight into it.
      //  • Same-name cookbook exists with recipes: suffix to disambiguate,
      //    unless the backup has nothing to add to it. That used to leave
      //    an empty "(imported)" cookbook behind.
      //  • No collision: original name, untouched.
      //  • Every recipe of it is here already, in a cookbook of whatever
      //    name (the default cookbook renamed on either phone): that
      //    cookbook stands in for it, and none is created.
      final String cookbookId;
      // Whether the cookbook is this restore's to describe. One that only
      // stands in keeps its own description and cover.
      var restoreDetails = true;
      if (updating != null) {
        cookbookId = updating;
        final changed = _parseDate(cookbookData['updatedAt']) ?? madeAt;
        restoreDetails = changed == null || (localCookbooks[updating]!.updatedAt?.isBefore(changed) ?? true);
        if (restoreDetails) {
          await (db.update(db.cookbooks)..where((t) => t.id.equals(cookbookId)))
              .write(CookbooksCompanion(updatedAt: Value(DateTime.now())));
        }
      } else if (trashedId != null) {
        // It is in the trash: back it comes.
        cookbookId = trashedId;
        await (db.update(db.cookbooks)..where((t) => t.id.equals(cookbookId)))
            .write(CookbooksCompanion(deletedAt: const Value(null), updatedAt: Value(DateTime.now())));
        localCookbooks[cookbookId] = localCookbooks[cookbookId]!.copyWith(deletedAt: const Value(null));
        cookbookByName.putIfAbsent(baseName.toLowerCase(), () => cookbookId);
      } else if (arrivingHere == 0 && isLive(knownIn)) {
        cookbookId = knownIn!;
        restoreDetails = false;
      } else if (sameNameId == null) {
        cookbookId = await _createCookbook(baseName, cookbookByName,
            id: updateExisting && originalId is String && _plainId.hasMatch(originalId) &&
                    !foreignCookbookIds.contains(originalId)
                ? originalId
                : null);
      } else {
        final count = await (db.selectOnly(db.recipes)
              ..addColumns([db.recipes.id.count()])
              ..where(db.recipes.cookbookId.equals(sameNameId) & db.recipes.deletedAt.isNull()))
            .map((row) => row.read(db.recipes.id.count()) ?? 0)
            .getSingle();
        if (count + (arriving[sameNameId] ?? 0) == 0) {
          // Empty twin: fill it instead of creating a renamed duplicate.
          cookbookId = sameNameId;
        } else if (arrivingHere == 0) {
          // All of it is here already. Leave the cookbook as it is.
          cookbookId = sameNameId;
          restoreDetails = false;
        } else {
          cookbookId = await _createCookbook(AppText.current.nameImported(baseName), cookbookByName);
        }
      }
      arriving[cookbookId] = (arriving[cookbookId] ?? 0) + arrivingHere;
      if (originalId is String) ids.cookbooks[originalId] = cookbookId;
      final plan = _CookbookPlan(cookbookId, cookbook.recipes, actions, targets, own: ownLibrary);
      for (final (i, id) in targets.indexed) {
        final local = localRecipes[id];
        if (actions[i] == _RecipeAction.replace && local?.deletedAt != null && !isLive(local!.cookbookId)) {
          plan.moveTo[id] = cookbookId;
        }
      }
      plans.add(plan);

      // Cookbook description + cover. Cover arrives either as a file a zip
      // restore has just unpacked, or as base64 inside the JSON. A cookbook
      // that only stands in gets them from the user's own backup where it
      // has none: they used to be dropped, and a cookbook the user had
      // described on the old phone came back bare. That is for the cookbook
      // of the backup under its id or its name, not for another one that
      // happens to hold its recipes.
      final standIn = restoreDetails
          ? null
          : await (db.select(db.cookbooks)..where((t) => t.id.equals(cookbookId))).getSingleOrNull();
      final itsOwn = ownLibrary && (cookbookId == originalId || cookbookId == sameNameId);
      bool wanted(String? own) => restoreDetails || (itsOwn && (own == null || own.isEmpty));
      final cbDesc = cookbookData['description'] as String?;
      if (cbDesc != null && cbDesc.isNotEmpty && wanted(standIn?.description)) {
        await (db.update(db.cookbooks)..where((t) => t.id.equals(cookbookId)))
            .write(CookbooksCompanion(description: Value(cbDesc)));
      }
      if (!wanted(standIn?.imagePath)) continue;
      final cbCover = photos.take(cookbookData['imagePath']);
      if (cbCover != null) {
        await (db.update(db.cookbooks)..where((t) => t.id.equals(cookbookId)))
            .write(CookbooksCompanion(imagePath: Value(cbCover), imageServerPath: const Value(null)));
      }
    }
    return plans;
  }

  /// Finds, for the recipes of a backup, the ones that are in their own
  /// cookbook here: by id, then by stored importId, then by title. Each
  /// cookbook of [cookbooks] comes with the one here it goes into. A recipe
  /// that is not in the result has nothing in its own cookbook and may be
  /// matched by its id elsewhere.
  ///
  /// One here whose id the backup has for another recipe, also in its [trash],
  /// is matched by title only when the two are copies of each other there, and
  /// not when it has another rating here. Else one recipe would get the text or
  /// the rating of another: better one too many.
  static Map<Object, Recipe> _reserveLocal(List<(String? home, List recipes)> cookbooks, List trash,
      Map<String, Recipe> localRecipes, Set<String> foreignCookbookIds) {
    String key(String? title) => (title ?? '').trim().toLowerCase();
    // By the recipe itself: a backup can name one id more than once.
    final reserved = Map<Object, Recipe>.identity();
    final given = <String>{};
    final backupIds = <Object?>{};
    final named = <Object?, List<Map>>{};
    for (final recipe in [for (final (_, recipes) in cookbooks) ...recipes, ...trash].whereType<Map>()) {
      (named[recipe['id']] ??= []).add(recipe);
    }
    final byImportId = <(String, String), List<Recipe>>{};
    final byTitle = <(String, String), List<Recipe>>{};
    for (final r in localRecipes.values) {
      final importedFrom = _importIdOf(r.extrasJson);
      if (importedFrom != null) {
        (byImportId[(r.cookbookId, importedFrom)] ??= []).add(r);
      }
      (byTitle[(r.cookbookId, key(r.title))] ??= []).add(r);
    }

    // Pass 1: exact id in the same cookbook.
    final afterExact = <(String, Map<String, dynamic>, {bool again})>[];
    for (final (home, recipes) in cookbooks) {
      for (final recipe in recipes.cast<Map<String, dynamic>>()) {
        final id = recipe['id'];
        final again = !backupIds.add(id);
        if (home == null) continue;
        final sameId = localRecipes[id];
        if (sameId != null && sameId.cookbookId == home && given.add(sameId.id)) {
          reserved[recipe] = sameId;
        } else {
          afterExact.add((home, recipe, again: again));
        }
      }
    }

    // Pass 2: stored importId in the same cookbook, so re-keyed copies match
    // even after a title rename instead of falling through to another cookbook.
    final unmatched = <(String, Map<String, dynamic>, {bool again})>[];
    for (final entry in afterExact) {
      final (home, recipe, :again) = entry;
      final id = recipe['id'];
      Recipe? local;
      if (id is String && id.isNotEmpty) {
        final candidates = (byImportId[(home, id)] ?? const <Recipe>[])
            .where((r) => !given.contains(r.id) && !backupIds.contains(r.id))
            .toList();
        local = candidates.where((r) => r.deletedAt == null).firstOrNull;
        if (local == null && candidates.length == 1) {
          // If another trashed recipe in this cookbook shares the incoming
          // title, defer to the ambiguous-trash rule below.
          final sameTitleTrashed = (byTitle[(home, key(recipe['title'] as String?))] ?? const <Recipe>[])
              .where((r) => !given.contains(r.id) && r.deletedAt != null)
              .length;
          if (sameTitleTrashed <= 1) {
            local = candidates.single;
          }
        }
      }
      if (local != null && given.add(local.id)) {
        reserved[recipe] = local;
      } else {
        unmatched.add(entry);
      }
    }

    // A recipe with a row of its own in another cookbook that nobody needs
    // there was moved. Those go last: the others have nothing else.
    bool moved(Map<String, dynamic> recipe) {
      final sameId = localRecipes[recipe['id']];
      return sameId != null && !given.contains(sameId.id) && !foreignCookbookIds.contains(sameId.cookbookId);
    }

    void reserveByTitle((String, Map<String, dynamic>, {bool again}) entry) {
      final (home, recipe, :again) = entry;
      final id = recipe['id'];
      final wasMoved = moved(recipe);
      final titled = (byTitle[(home, key(recipe['title'] as String?))] ?? const <Recipe>[])
          // One the backup names too was moved here, and is found by its id.
          .where((r) => !given.contains(r.id) && !(wasMoved && backupIds.contains(r.id)))
          .where((r) => r.id == id || (named[r.id] ?? const []).every((other) =>
              _areCopies(recipe, other) && _sameRating(recipe['rating'], r.rating)));
      var local = titled.where((r) => r.deletedAt == null).firstOrNull;
      if (local == null) {
        // One in the trash is wanted back when it is a copy an earlier
        // restore made or one the backup names, unless it could be either
        // of two. Any other the user threw out stays there.
        final trashed = titled.toList();
        if (trashed.length == 1 &&
            (again || localRecipes.containsKey(id) || backupIds.contains(trashed.single.id))) {
          local = trashed.single;
        }
      }
      if (local == null) return;
      given.add(local.id);
      reserved[recipe] = local;
    }

    final last = <(String, Map<String, dynamic>, {bool again})>[];
    for (final entry in unmatched) {
      moved(entry.$2) ? last.add(entry) : reserveByTitle(entry);
    }
    last.forEach(reserveByTitle);
    return reserved;
  }

  /// Whether two recipes of a backup are the same one under two ids: the same
  /// title, notes, ingredients and steps. Without any of the last two nothing
  /// says so. A rating may be missing from one of them, but not differ.
  static bool _areCopies(Map a, Map b) {
    List<String> of(Map recipe) => [
          for (final (list, fields) in const [
            ('ingredients', ['amount', 'unit', 'name', 'notes']),
            ('steps', ['instruction', 'notes', 'durationMinutes']),
          ])
            for (final line in ((recipe[list] as List?) ?? const []).whereType<Map>())
              jsonEncode([list, for (final f in fields) '${line[f] ?? ''}'.trim()]),
        ];
    String text(Map recipe, String field) => '${recipe[field] ?? ''}'.trim();
    final lines = of(a);
    return lines.isNotEmpty &&
        text(a, 'title').toLowerCase() == text(b, 'title').toLowerCase() &&
        text(a, 'notes') == text(b, 'notes') &&
        _sameRating(a['rating'], b['rating']) &&
        listEquals(lines, of(b));
  }

  /// Whether two ratings do not contradict each other. 0 is no rating too.
  static bool _sameRating(Object? a, Object? b) => (a ?? 0) == 0 || (b ?? 0) == 0 || a == b;

  /// Finds the cookbooks here that have another name in the backup now, by
  /// the "formerNames" the backup gives them, and renames them. A name that
  /// is not one of those is the user's own and stays. Afterwards
  /// [cookbookByName] leads from the new name to the cookbook, renamed or not.
  Future<void> _followRenames(List<Map<String, dynamic>> infos, Map<String, String> cookbookByName,
      Map<String, Cookbook> localCookbooks) async {
    String key(String name) => name.trim().toLowerCase();
    String nameOf(Map<String, dynamic> info) => (info['name'] as String? ?? '').trim();
    String? liveHome(Map<String, dynamic> info) {
      final local = localCookbooks[info['id']];
      return local != null && local.deletedAt == null ? local.id : cookbookByName[key(nameOf(info))];
    }

    // One that a cookbook of the backup has by id or name is not free.
    final spokenFor = {for (final info in infos) ?liveHome(info)};
    for (final info in infos) {
      final (name, saved) = (nameOf(info), info['formerNames']);
      if (name.isEmpty || saved is! List) continue;
      final formerNames = [for (final n in saved.whereType<String>()) if (n.trim().isNotEmpty) n.trim()];
      var id = liveHome(info);
      if (id == null) {
        id = formerNames.map((n) => cookbookByName[key(n)]).nonNulls.where((id) => !spokenFor.contains(id)).firstOrNull;
        if (id != null) {
          spokenFor.add(id);
          cookbookByName[key(name)] = id;
        }
      }
      // One in the trash under the same id is about to come back.
      final local = localCookbooks[id ?? info['id']];
      if (local == null || local.name == name || !formerNames.contains(local.name.trim())) continue;
      final others = await (db.select(db.cookbooks)
            ..where((t) => t.deletedAt.isNull() & t.id.equals(local.id).not()))
          .get();
      if (others.any((c) => key(c.name) == key(name))) continue;
      // Dated, or Cloud Sync would not send it.
      await (db.update(db.cookbooks)..where((t) => t.id.equals(local.id)))
          .write(CookbooksCompanion(name: Value(name), updatedAt: Value(DateTime.now())));
      // The date stays as it was here: it still decides about the rest.
      localCookbooks[local.id] = local.copyWith(name: name);
      if (local.deletedAt != null) continue;
      if (cookbookByName[key(local.name)] == local.id) cookbookByName.remove(key(local.name));
      cookbookByName[key(name)] = local.id;
    }
  }

  /// A new cookbook under an id of its own. The id used to be the clock in
  /// milliseconds, and two cookbooks made in the same millisecond collided.
  Future<String> _createCookbook(String name, Map<String, String> cookbookByName, {String? id}) async {
    id ??= 'imported_${_uuid.v4()}';
    await db.into(db.cookbooks).insert(CookbooksCompanion.insert(id: id, name: name));
    cookbookByName.putIfAbsent(name.toLowerCase(), () => id!);
    return id;
  }

  /// What to do with a starter recipe from the backup when this device has
  /// a recipe under the same id. Going by the id alone threw away the
  /// user's own version of a starter whenever the device they restored on
  /// had the untouched one.
  Future<_RecipeAction> _starterAction(
    Map<String, dynamic> recipe,
    Recipe local,
    Map<String, String> extractedImages, {
    required bool replaceUntouched,
  }) async {
    // One in the trash is not on the device as far as the user can see.
    if (local.deletedAt != null) return _RecipeAction.add;
    final rows = await _rowsUnder(local.id);
    if (await sameAsLocal(recipe, local, extractedImages, rows)) return _RecipeAction.skip;
    // The two differ. If nobody has touched the one here it gives way to
    // the one from the backup, otherwise both are kept. A shared cookbook
    // only ever adds: someone else's version of a starter must not take
    // the place of the one here without a word.
    if (!replaceUntouched) return _RecipeAction.add;
    return await untouchedStarter(local, rows) ? _RecipeAction.replace : _RecipeAction.add;
  }

  /// The starter recipes the app ships, by id.
  static final _shippedStarters = {for (final recipe in defaultRecipes) recipe.id: recipe};

  /// Whether [id] is the id of a starter recipe the app ships.
  static bool isStarterId(Object? id) => _shippedStarters.containsKey(id);

  /// Whether [local] is a starter recipe nobody has touched since the app
  /// put it there: it still reads the way it is shipped, and it was not
  /// changed after it was made. Going by the clock alone ("changed within
  /// a few seconds of being made") was wrong on slow storage: seeding the
  /// starters took longer there than any such allowance, and the two that
  /// are linked to a sauce or a dough at the very end looked edited.
  Future<bool> untouchedStarter(Recipe local, [RecipeRows? rows]) async {
    if (!_shippedStarters.containsKey(local.id)) return false;
    final mine = rows ?? await _rowsUnder(local.id);
    if (changedSinceMade(local.createdAt, local.updatedAt, mine.lastLinkAt)) return false;
    return isShippedStarter({
      'id': local.id,
      'title': local.title,
      'description': local.description,
      'servings': local.servings,
      'prepTimeMinutes': local.prepTimeMinutes,
      'cookTimeMinutes': local.cookTimeMinutes,
      'sourceUrl': local.sourceUrl,
      'notes': local.notes,
      'rating': local.rating,
      'isFavorite': local.isFavorite,
      'isPinned': local.isPinned,
      'imagePath': local.imagePath,
      'extrasJson': local.extrasJson,
      'tagIds': mine.tagIds.toList(),
      'recipeLinks': [
        for (final id in mine.linkedRecipeIds) {'linkedRecipeId': id},
      ],
      'ingredients': [
        for (final i in mine.ingredients) {'amount': i.amount, 'unit': i.unit, 'name': i.name, 'notes': i.notes},
      ],
      'steps': [
        for (final s in mine.steps)
          {
            'instruction': s.instruction,
            'durationMinutes': s.durationMinutes,
            'notes': s.notes,
            'imagePath': s.imagePath,
          },
      ],
    });
  }

  /// Whether a starter recipe was changed after the app had finished making
  /// it. Seeding links a few starters to another one once they are all
  /// written, and that dates the recipe again, so its newest link counts as
  /// part of the making. The two seconds are for the clock ticking over
  /// between writing a link and dating its recipe.
  static bool changedSinceMade(DateTime made, DateTime changed, DateTime? lastLinkAt) {
    final finished = lastLinkAt != null && lastLinkAt.isAfter(made) ? lastLinkAt : made;
    return changed.isAfter(finished.add(const Duration(seconds: 2)));
  }

  /// Whether [recipe], as a backup or a transfer carries it, still reads
  /// like the starter recipe the app ships under its id: the same text,
  /// ingredients and steps, no rating, heart, pin, tag, web address or
  /// photo of the user's own, and no link to anything but another starter.
  /// Course and category are not looked at, they are stored under ids the
  /// starters do not carry.
  static bool isShippedStarter(Map<String, dynamic> recipe) {
    final shipped = _shippedStarters[recipe['id']];
    if (shipped == null) return false;
    bool empty(Object? value) =>
        value == null || (value is String && value.isEmpty) || (value is List && value.isEmpty);
    // A backup calls them recipeLinks, a transfer sourceLinks.
    for (final links in [recipe['recipeLinks'], recipe['sourceLinks']]) {
      if (links is List && !links.every((link) => link is Map && isStarterId(link['linkedRecipeId']))) return false;
    }

    if (recipe['title'] != shipped.title ||
        recipe['description'] != shipped.description ||
        recipe['servings'] != shipped.servings ||
        recipe['prepTimeMinutes'] != shipped.prepTimeMinutes ||
        recipe['cookTimeMinutes'] != shipped.cookTimeMinutes ||
        recipe['notes'] != shipped.notes ||
        (recipe['rating'] ?? 0) != 0 ||
        recipe['isFavorite'] == true ||
        recipe['isPinned'] == true ||
        !empty(recipe['sourceUrl']) ||
        !empty(recipe['imagePath']) ||
        !empty(recipe['imageBase64']) ||
        !empty(recipe['tagIds']) ||
        !empty(recipe['extras']) ||
        !empty(recipe['extraPhotos']) ||
        !empty(recipe['extrasJson']) ||
        !empty(recipe['recipeTags'])) {
      return false;
    }

    final ingredients = recipe['ingredients'];
    if (ingredients is! List || ingredients.length != shipped.ingredients.length) return false;
    for (var i = 0; i < ingredients.length; i++) {
      final ingredient = ingredients[i];
      final shippedIngredient = shipped.ingredients[i];
      if (ingredient is! Map ||
          ingredient['amount'] != shippedIngredient.amount ||
          ingredient['unit'] != shippedIngredient.unit ||
          ingredient['name'] != shippedIngredient.name ||
          ingredient['notes'] != (shippedIngredient.isHeader ? '__header__' : null)) {
        return false;
      }
    }

    final steps = recipe['steps'];
    if (steps is! List || steps.length != shipped.instructions.length) return false;
    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      if (step is! Map ||
          step['instruction'] != shipped.instructions[i] ||
          step['durationMinutes'] != null ||
          step['notes'] != null ||
          !empty(step['imagePath']) ||
          !empty(step['imageBase64'])) {
        return false;
      }
    }
    return true;
  }

  /// Everything this device has under one recipe.
  Future<RecipeRows> _rowsUnder(String recipeId) async {
    final rows = RecipeRows();
    rows.ingredients.addAll(await (db.select(db.ingredients)
          ..where((t) => t.recipeId.equals(recipeId))
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get());
    rows.steps.addAll(await (db.select(db.steps)
          ..where((t) => t.recipeId.equals(recipeId))
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get());
    for (final tag in await (db.select(db.recipeTags)..where((t) => t.recipeId.equals(recipeId))).get()) {
      rows.tagIds.add(tag.tagId);
    }
    (await (db.select(db.recipeLinks)..where((t) => t.sourceRecipeId.equals(recipeId))).get()).forEach(rows.addLink);
    return rows;
  }

  /// Whether a recipe in the backup is, to the person cooking from it, the
  /// recipe already here: same text, same ingredients and steps, same
  /// rating, tags and links, and no photo that would be new. Only what the
  /// backup actually carries is compared, older files hold fewer fields.
  /// A device transfer asks the same question of the recipes it brings,
  /// and hands in [rows] because it has read them for the whole library.
  Future<bool> sameAsLocal(
    Map<String, dynamic> recipe,
    Recipe local, [
    Map<String, String> extractedImages = const {},
    RecipeRows? rows,
  ]) async {
    bool differs(String key, Object? mine) => recipe.containsKey(key) && recipe[key] != mine;
    bool bringsImage(Map<String, dynamic> holder) =>
        !isWeb &&
        (extractedImages.containsKey(holder['imagePath']) || (holder['imageBase64'] as String?)?.isNotEmpty == true);

    if (differs('title', local.title) ||
        differs('description', local.description) ||
        differs('servings', local.servings) ||
        differs('prepTimeMinutes', local.prepTimeMinutes) ||
        differs('cookTimeMinutes', local.cookTimeMinutes) ||
        differs('sourceUrl', local.sourceUrl) ||
        differs('categoryId', local.categoryId) ||
        differs('courseId', local.courseId) ||
        differs('notes', local.notes) ||
        (recipe['isFavorite'] is bool && recipe['isFavorite'] != local.isFavorite) ||
        (recipe['isPinned'] is bool && recipe['isPinned'] != local.isPinned) ||
        (recipe.containsKey('rating') && (recipe['rating'] ?? 0) != (local.rating ?? 0)) ||
        (local.extrasJson == null &&
            (recipe['extras'] is String || recipe['extrasJson'] is String || recipe['extraPhotos'] is List)) ||
        (bringsImage(recipe) && local.imagePath == null)) {
      return false;
    }

    final here = rows ?? await _rowsUnder(local.id);
    final ingredients = recipe['ingredients'];
    if (ingredients is List) {
      final mine = here.ingredients;
      if (ingredients.length != mine.length) return false;
      for (var i = 0; i < mine.length; i++) {
        final ingredient = ingredients[i] as Map<String, dynamic>;
        if (ingredient['amount'] != mine[i].amount ||
            ingredient['unit'] != mine[i].unit ||
            ingredient['name'] != mine[i].name ||
            ingredient['notes'] != mine[i].notes) {
          return false;
        }
      }
    }

    final steps = recipe['steps'];
    if (steps is List) {
      final mine = here.steps;
      if (steps.length != mine.length) return false;
      for (var i = 0; i < mine.length; i++) {
        final step = steps[i] as Map<String, dynamic>;
        if (step['instruction'] != mine[i].instruction ||
            step['durationMinutes'] != mine[i].durationMinutes ||
            step['notes'] != mine[i].notes ||
            (bringsImage(step) && mine[i].imagePath == null)) {
          return false;
        }
      }
    }

    final tagIds = recipe['tagIds'];
    if (tagIds is List) {
      final mine = here.tagIds;
      if (tagIds.length != mine.length || !mine.every(tagIds.contains)) return false;
    }

    // Links are compared by what they point at. Which ingredient row holds
    // the link, and at what scale, differs between the seeds of different
    // app versions without anyone having changed a thing.
    final links = recipe['recipeLinks'];
    if (links is List) {
      final theirs = {for (final link in links) (link as Map<String, dynamic>)['linkedRecipeId']};
      final mine = here.linkedRecipeIds;
      if (theirs.length != mine.length || !mine.containsAll(theirs)) return false;
    }

    return true;
  }

  Future<_ImportCookbookResult> _importRecipesBatched(
      _CookbookPlan plan,
      _RestoredIds ids,
      Set<String> knownTagIds,
      _UnpackedPhotos photos, {
        VoidCallback? onRecipeImported,
      }) async {
    final recipes = plan.recipes;
    final newCookbookId = plan.cookbookId;
    int imported = 0, skipped = 0;

    // Live recipe counts by normalized title in [newCookbookId], read only
    // when a skipped re-keyed match is eligible for importId backfill.
    Map<String, int>? liveTitleCounts;
    if (!plan.trashed) {
      final hasBackfillCandidate = [
        for (var i = 0; i < recipes.length; i++)
          if (plan.actions[i] == _RecipeAction.skip)
            if ((recipes[i] as Map<String, dynamic>)['id'] case final String orig
                when orig.isNotEmpty && plan.targets[i] != orig && _plainId.hasMatch(orig))
              true,
      ].isNotEmpty;
      if (hasBackfillCandidate) {
        final titles = await (db.selectOnly(db.recipes)
              ..addColumns([db.recipes.title])
              ..where(db.recipes.cookbookId.equals(newCookbookId) & db.recipes.deletedAt.isNull()))
            .map((row) => (row.read(db.recipes.title) ?? '').trim().toLowerCase())
            .get();
        liveTitleCounts = <String, int>{};
        for (final t in titles) {
          liveTitleCounts[t] = (liveTitleCounts[t] ?? 0) + 1;
        }
      }
    }

    // Process recipes in batches of 50 for better performance
    const batchSize = 50;
    for (var batchStart = 0; batchStart < recipes.length; batchStart += batchSize) {
      final batchEnd = (batchStart + batchSize).clamp(0, recipes.length);
      final replaced = [
        for (var i = batchStart; i < batchEnd; i++)
          if (plan.actions[i] == _RecipeAction.replace) plan.targets[i],
      ];
      final backfillCandidates = [
        for (var i = batchStart; i < batchEnd; i++)
          if (!plan.trashed && plan.actions[i] == _RecipeAction.skip)
            if ((recipes[i] as Map<String, dynamic>)['id'] case final String orig
                when orig.isNotEmpty && plan.targets[i] != orig && _plainId.hasMatch(orig))
              plan.targets[i],
      ];
      final toRead = [...replaced, ...backfillCandidates];
      final localHere = toRead.isEmpty
          ? const <String, Recipe>{}
          : {
              for (final r in await (db.select(db.recipes)..where((t) => t.id.isIn(toRead))).get())
                r.id: r,
            };
      final stepsHere = <String, List<Step>>{};
      if (replaced.isNotEmpty) {
        for (final s in await (db.select(db.steps)
              ..where((t) => t.recipeId.isIn(replaced))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get()) {
          (stepsHere[s.recipeId] ??= []).add(s);
        }
      }
      // A recipe that came out of a cookbook someone shares can hold a tag as
      // "ownerId:tag_quick", which is shown as "tag_quick" (see [TagsDao]).
      final tagsHere = {
        for (final t in await (db.select(db.recipeTags)..where((t) => t.recipeId.isIn(replaced))).get())
          (t.recipeId, t.tagId.split(':').last),
      };

      await db.batch((batch) {
        for (var index = batchStart; index < batchEnd; index++) {
          final recipe = recipes[index] as Map<String, dynamic>;
          final originalId = recipe['id'] as String? ?? '';
          final action = plan.actions[index];

          if (action == _RecipeAction.skip) {
            skipped++;
            final targetId = plan.targets[index];
            ids.placed(originalId, targetId, plan);
            // Backfill importId on legacy re-keyed rows matched unambiguously
            // in place so a later renamed update still resolves to this copy.
            if (!plan.trashed &&
                originalId.isNotEmpty &&
                targetId != originalId &&
                _plainId.hasMatch(originalId)) {
              final local = localHere[targetId];
              final normTitle = local?.title.trim().toLowerCase() ?? '';
              if (local != null &&
                  local.cookbookId == newCookbookId &&
                  local.deletedAt == null &&
                  _importIdOf(local.extrasJson) == null &&
                  (liveTitleCounts?[normTitle] ?? 0) == 1) {
                batch.update(
                  db.recipes,
                  RecipesCompanion(
                    extrasJson: Value(_withImportId(local.extrasJson, originalId)),
                  ),
                  where: (t) => t.id.equals(targetId),
                );
              }
            }
            continue;
          }

          final replacing = action == _RecipeAction.replace;
          final newRecipeId = plan.targets[index];
          ids.placed(originalId, newRecipeId, plan);

          // A field the file does not have is left alone. That only shows
          // when replacing: an old backup must not blank what it never held.
          Value<T?> field<T>(String key) => recipe.containsKey(key) ? Value(recipe[key] as T?) : const Value.absent();
          Value<bool> flag(String key) => recipe[key] is bool ? Value(recipe[key] as bool) : const Value.absent();
          final cover = photos.take(recipe['imagePath']);
          final createdAt = _parseDate(recipe['createdAt']);
          // What the person thinks of a recipe is not for someone else's file
          // to say, and a file without a rating never clears one.
          final keepOpinion = replacing && !plan.own;
          final keepRating = keepOpinion || (replacing && (recipe['rating'] ?? 0) == 0);
          final local = localHere[newRecipeId];
          final incomingViewed = _parseDate(recipe['lastViewedAt']);
          final localViewed = local?.lastViewedAt;
          final Value<DateTime?> lastViewedAt;
          if (replacing) {
            // Someone else's file never changes when this device opened a
            // recipe, and a backup without a later date never clears or moves
            // it backwards.
            final keepLocalViewed = !plan.own ||
                incomingViewed == null ||
                (localViewed != null && !incomingViewed.isAfter(localViewed));
            lastViewedAt = keepLocalViewed ? const Value.absent() : Value(incomingViewed);
          } else {
            // Backups made before this was saved get today, as they always did.
            lastViewedAt = recipe.containsKey('lastViewedAt') ? Value(incomingViewed) : Value(DateTime.now());
          }
          final importId = !plan.trashed &&
                  originalId.isNotEmpty &&
                  newRecipeId != originalId &&
                  _plainId.hasMatch(originalId)
              ? originalId
              : null;
          final row = RecipesCompanion(
            title: Value(recipe['title'] as String),
            description: field('description'),
            servings: field('servings'),
            prepTimeMinutes: field('prepTimeMinutes'),
            cookTimeMinutes: field('cookTimeMinutes'),
            sourceUrl: field('sourceUrl'),
            categoryId: recipe.containsKey('categoryId')
                ? Value(ids.categoryList(recipe['categoryId'] as String?))
                : const Value.absent(),
            courseId: recipe.containsKey('courseId')
                ? Value(ids.course(recipe['courseId'] as String?))
                : const Value.absent(),
            rating: keepRating ? const Value.absent() : field('rating'),
            notes: field('notes'),
            isFavorite: keepOpinion ? const Value.absent() : flag('isFavorite'),
            isPinned: keepOpinion ? const Value.absent() : flag('isPinned'),
            extrasJson: _extrasOf(recipe, photos, own: plan.own, here: local?.extrasJson, importId: importId),
            deletedAt: plan.trashed
                ? Value(_parseDate(recipe['deletedAt']) ?? DateTime.now())
                : replacing ? const Value(null) : const Value.absent(),
            imagePath: cover != null ? Value(cover) : const Value.absent(),
            imageServerPath: replacing && cover != null ? const Value(null) : const Value.absent(),
            nutritionJson: field('nutritionJson'),
            createdAt: createdAt != null ? Value(createdAt) : const Value.absent(),
            lastViewedAt: lastViewedAt,
          );
          if (replacing) {
            batch.update(db.recipes,
                row.copyWith(updatedAt: Value(DateTime.now()), cookbookId: Value.absentIfNull(plan.moveTo[newRecipeId])),
                where: (t) => t.id.equals(newRecipeId));
          } else {
            batch.insert(db.recipes, row.copyWith(id: Value(newRecipeId), cookbookId: Value(newCookbookId)));
          }

          // Ingredients. Numbered by position: two rows sharing a sort
          // order used to get the same id and fail the whole import.
          final ingredients = recipe['ingredients'] as List?;
          if (replacing && ingredients != null) {
            batch.deleteWhere(db.ingredients, (t) => t.recipeId.equals(newRecipeId));
          }
          if (replacing && recipe['recipeLinks'] is List) {
            batch.deleteWhere(db.recipeLinks, (t) => t.sourceRecipeId.equals(newRecipeId));
          }
          final ingredientIds = ids.ingredients[newRecipeId] = {};
          for (var i = 0; i < (ingredients?.length ?? 0); i++) {
            final ingredient = ingredients![i] as Map<String, dynamic>;
            final oldIngId = ingredient['id'] as String? ?? '';
            final newIngId = '${newRecipeId}_ing_$i';
            if (oldIngId.isNotEmpty) ingredientIds[oldIngId] = newIngId;

            batch.insert(db.ingredients, IngredientsCompanion.insert(
              id: newIngId,
              recipeId: newRecipeId,
              sortOrder: ingredient['sortOrder'] as int? ?? i,
              name: ingredient['name'] as String,
              amount: Value(ingredient['amount'] as String?),
              unit: Value(ingredient['unit'] as String?),
              notes: Value(ingredient['notes'] as String?),
            ));
          }

          // Steps
          final steps = recipe['steps'] as List?;
          if (replacing && steps != null) {
            batch.deleteWhere(db.steps, (t) => t.recipeId.equals(newRecipeId));
          }
          final existingSteps = replacing ? (stepsHere[newRecipeId] ?? const <Step>[]) : const <Step>[];
          final matchedSteps = steps != null ? _matchExistingSteps(steps, existingSteps) : const <Step?>[];
          final claimedStepIds = {
            for (final s in matchedSteps)
              if (s != null) s.id,
          };
          final existingByOrder = {for (final s in existingSteps) s.sortOrder: s};
          for (var i = 0; i < (steps?.length ?? 0); i++) {
            final step = steps![i] as Map<String, dynamic>;
            final stepId = '${newRecipeId}_step_$i';
            final sortOrder = step['sortOrder'] as int? ?? i;
            final stepImage = photos.take(step['imagePath']);
            // Keep the local step photo when the incoming file has none for this step.
            var kept = stepImage == null ? matchedSteps[i] : null;
            if (stepImage == null && kept == null) {
              final atOrder = existingByOrder[sortOrder];
              if (atOrder != null && claimedStepIds.add(atOrder.id)) {
                kept = atOrder;
              }
            }
            batch.insert(db.steps, StepsCompanion.insert(
              id: stepId,
              recipeId: newRecipeId,
              sortOrder: sortOrder,
              instruction: step['instruction'] as String,
              durationMinutes: Value(step['durationMinutes'] as int?),
              notes: Value(step['notes'] as String?),
              imagePath: Value(stepImage ?? kept?.imagePath),
              imageServerPath: Value(stepImage != null ? null : kept?.imageServerPath),
            ));
          }

          // Tag associations, for the tags this device has. One for a tag
          // that never arrived would sit in the table pointing at nothing.
          // A recipe that is replaced keeps the tags it has: the person sorts
          // their recipes with them, so the file only adds.
          for (final tagId in recipe['tagIds'] as List? ?? const []) {
            final tagHere = ids.tags[tagId] ?? tagId;
            if (!knownTagIds.contains(tagHere) || tagsHere.contains((newRecipeId, tagHere))) continue;
            batch.insert(db.recipeTags,
              RecipeTagsCompanion.insert(recipeId: newRecipeId, tagId: tagHere as String),
              mode: InsertMode.insertOrIgnore,
            );
          }

          imported++;
        }
      });

      // Report progress after each batch
      for (var i = batchStart; i < batchEnd; i++) {
        onRecipeImported?.call();
      }

      // Yield to the event loop so the UI can update
      await Future.delayed(Duration.zero);
    }

    return _ImportCookbookResult(imported: imported, skipped: skipped, cookbookId: newCookbookId);
  }

  /// Recipe links, once every cookbook's recipes are in: a link may point
  /// at a recipe in another cookbook, and those used to be dropped.
  Future<void> _importRecipeLinks(List<_CookbookPlan> plans, _RestoredIds ids) async {
    await db.batch((batch) {
      for (final plan in plans) {
        for (final (index, recipeData) in plan.recipes.indexed) {
          final recipe = recipeData as Map<String, dynamic>;
          final links = recipe['recipeLinks'] as List? ?? [];
          if (links.isEmpty) continue;
          final originalId = recipe['id'] as String? ?? '';
          final newSourceId = ids.copiesApart ? plan.targets[index] : ids.recipes[originalId];

          for (final linkData in links) {
            final link = linkData as Map<String, dynamic>;
            final newIngId = ids.ingredients[newSourceId]?[link['ingredientId']];
            final linkedId = link['linkedRecipeId'];
            final newLinkedId = ids.recipesIn[plan.cookbookId]?[linkedId] ?? ids.recipes[linkedId];
            if (newSourceId == null || newIngId == null || newLinkedId == null) continue;

            batch.insertAllOnConflictUpdate(db.recipeLinks, [
              RecipeLinksCompanion.insert(
                sourceRecipeId: newSourceId,
                ingredientId: newIngId,
                linkedRecipeId: newLinkedId,
                scale: Value((link['scale'] as num?)?.toDouble() ?? 1.0),
                sortOrder: Value(link['sortOrder'] as int? ?? 0),
              ),
            ]);
          }
        }
      }
    });
  }

  /// Matches incoming [steps] to the steps already stored on this device
  /// ([here]): first by same sortOrder and instruction, then by instruction
  /// elsewhere. Used when replacing a recipe so step photos the file does not
  /// carry stay on their steps.
  static List<Step?> _matchExistingSteps(List steps, List<Step> here) {
    final matched = List<Step?>.filled(steps.length, null);
    if (here.isEmpty) return matched;

    final byOrder = {for (final s in here) s.sortOrder: s};
    final used = <String>{};
    for (final (i, raw) in steps.indexed) {
      if (raw is! Map) continue;
      final order = raw['sortOrder'] as int? ?? i;
      final candidate = byOrder[order];
      if (candidate != null && candidate.instruction == raw['instruction'] && used.add(candidate.id)) {
        matched[i] = candidate;
      }
    }
    final elsewhere = <String, List<Step>>{};
    for (final s in here.reversed) {
      if (!used.contains(s.id)) (elsewhere[s.instruction] ??= []).add(s);
    }
    for (final (i, raw) in steps.indexed) {
      if (matched[i] != null || raw is! Map) continue;
      final candidates = elsewhere[raw['instruction']];
      if (candidates != null && candidates.isNotEmpty) {
        final picked = candidates.removeLast();
        used.add(picked.id);
        matched[i] = picked;
      }
    }
    return matched;
  }

  /// Writes "At home | Chef" pairs in one pass after all recipes are placed,
  /// rewriting partner ids through [ids]. Writes only the `pair` key in
  /// `extras_json`, never overwrites a working pair the user already made,
  /// and for skipped recipes reads only top-level `recipe['pair']` (so an old
  /// backup cannot resurrect a pair the user removed).
  Future<void> _importRecipePairs(List<_CookbookPlan> plans, _RestoredIds ids) async {
    final rawEntries = <({_CookbookPlan plan, int index, RecipePair pair})>[];
    for (final plan in plans) {
      for (final (index, recipeData) in plan.recipes.indexed) {
        final recipe = recipeData as Map<String, dynamic>;
        final action = plan.actions[index];
        final topPair = RecipePair.fromJson(recipe['pair']);
        final extrasPair = action == _RecipeAction.skip
            ? null
            : RecipeExtras.parse(recipe['extras'] is String ? recipe['extras'] as String : null).pair;
        final rawPair = topPair ?? extrasPair;
        if (rawPair == null) continue;
        rawEntries.add((plan: plan, index: index, pair: rawPair));
      }
    }
    if (rawEntries.isEmpty) return;

    // Working pairs the user already has on this device: never overwrite them.
    final existingRows = await (db.selectOnly(db.recipes)
          ..addColumns([db.recipes.id, db.recipes.extrasJson])
          ..where(db.recipes.deletedAt.isNull() & db.recipes.extrasJson.like('%"pair"%')))
        .get();
    final existingClaims = <String, RecipePair>{};
    for (final row in existingRows) {
      final id = row.read(db.recipes.id);
      final raw = row.read(db.recipes.extrasJson);
      if (id == null || raw == null) continue;
      final pair = RecipeExtras.parse(raw).pair;
      if (pair != null) existingClaims[id] = pair;
    }
    final workingPairs = resolveRecipePairs(existingClaims);

    final incomingClaims = <String, RecipePair>{};
    for (final entry in rawEntries) {
      final newSourceId = entry.plan.targets[entry.index];
      final withId = entry.pair.withId;
      final newPartnerId = ids.recipesIn[entry.plan.cookbookId]?[withId] ??
          ids.recipes[withId] ??
          (ids.copiesApart && existingClaims[withId]?.withId == newSourceId ? withId : null);
      if (newPartnerId == null || newSourceId == newPartnerId) continue;
      if (workingPairs.containsKey(newSourceId) || workingPairs.containsKey(newPartnerId)) {
        continue;
      }
      incomingClaims[newSourceId] = entry.pair.copyWith(withId: newPartnerId);
    }
    if (incomingClaims.isEmpty) return;

    final resolved = resolveRecipePairs({...existingClaims, ...incomingClaims});
    final toWrite = <String, RecipePair>{};
    for (final MapEntry(key: id, value: claim) in incomingClaims.entries) {
      final valid = resolved[id];
      if (valid != null && valid.partnerId == claim.withId && valid.role == claim.role) {
        toWrite[id] = claim;
      }
    }
    if (toWrite.isEmpty) return;

    final rows = await (db.select(db.recipes)..where((t) => t.id.isIn(toWrite.keys.toList()))).get();
    final now = DateTime.now();
    await db.batch((batch) {
      for (final row in rows) {
        final pair = toWrite[row.id];
        if (pair == null) continue;
        final updated = RecipeExtras.parse(row.extrasJson).copyWith(pair: () => pair).encode();
        batch.update(
          db.recipes,
          RecipesCompanion(extrasJson: Value(updated), updatedAt: Value(now)),
          where: (t) => t.id.equals(row.id),
        );
      }
    });
  }

  /// The recipe's cooking log, video, personal notes and further photos. Left
  /// alone when the backup says nothing about them. [here] is what a recipe
  /// that is replaced has: whatever the file has nothing for stays. The
  /// person's own backup and the cooking log here are put together as a sync
  /// does it, and someone else's file has no say in the log, personal notes,
  /// or translated original. Pairs are handled separately in [_importRecipePairs]
  /// after all recipe ids are known.
  Value<String?> _extrasOf(
    Map<String, dynamic> recipe,
    _UnpackedPhotos photos, {
    required bool own,
    String? here,
    String? importId,
  }) {
    final (saved, saidPhotos) = (recipe['extras'], recipe['extraPhotos']);
    if (saved is! String && saidPhotos is! List) {
      if (importId != null && _importIdOf(here) != importId) {
        return Value(_withImportId(here, importId));
      }
      return const Value.absent();
    }
    final theirs = saved is String ? saved : null;
    final (file, mine) = (RecipeExtras.parse(theirs), RecipeExtras.parse(here));
    final log = !own
        ? mine
        : here == null
            ? file
            : RecipeExtras.parse(RecipePhotos.fromServer(theirs, here));

    final photosHere = {for (final photo in mine.photos) photo.id: photo};
    final allPhotos = <RecipePhoto>[];
    for (final photo in (saidPhotos is List ? saidPhotos : const []).whereType<Map>()) {
      final known = photosHere.remove(photo['id']);
      final path = known != null && RecipePhotos.hasFile(known) ? null : photos.take(photo['imagePath']);
      if (path != null) {
        final id = photo['id'] is String ? photo['id'] as String : _uuid.v4();
        allPhotos.add(RecipePhoto(id: id, path: path, serverPath: known?.serverPath));
      } else if (known != null) {
        allPhotos.add(known);
      }
    }

    Map<String, dynamic> keys(RecipeExtras extras) => jsonDecode(extras.encode() ?? '{}') as Map<String, dynamic>;
    final (under, over) = own ? (mine, file) : (file, mine);
    // Both, for the keys this version does not know. The others follow.
    final merged = RecipeExtras.parse(jsonEncode({...keys(under), ...keys(over)}))
        .copyWith(
          videoUrl: () => safePhotoUrl(file.videoUrl) ?? mine.videoUrl,
          cookLog: log.cookLog,
          removedCooks: log.removedCooks,
          photos: [...allPhotos, ...photosHere.values],
          original: () => own ? (file.original ?? mine.original) : mine.original,
          myNotes: () => own ? (file.myNotes ?? mine.myNotes) : mine.myNotes,
          pair: () => mine.pair,
        )
        .encode();
    final localImportId = _importIdOf(here);
    if (importId != null) return Value(_withImportId(merged, importId));
    if (localImportId != null) return Value(_withImportId(merged, localImportId));
    if (!own) return Value(_withImportId(merged, null));
    return Value(merged);
  }

  /// Puts back what was in the trash, into the trash. What this device has
  /// already, wherever it is, stays as it is.
  Future<List<_CookbookPlan>> _importTrash(
      List data, _RestoredIds ids, Set<String> knownTagIds, _UnpackedPhotos photos) async {
    final cookbooks = {for (final c in await db.select(db.cookbooks).get()) c.id: c};
    final recipeIds = {
      for (final id in await (db.selectOnly(db.recipes)..addColumns([db.recipes.id])).map((r) => r.read(db.recipes.id)!).get())
        id,
    };
    final out = <_CookbookPlan>[];
    for (final info in data.whereType<Map<String, dynamic>>()) {
      final id = info['id'];
      if (id is! String) continue;
      var cookbookId = ids.cookbooks[id];
      if (cookbookId == null) {
        final here = cookbooks[id];
        if (here?.sharedOwnerId != null || (here == null && !_plainId.hasMatch(id))) continue;
        cookbookId = id;
        if (here == null) {
          final deletedAt = _parseDate(info['deletedAt']) ?? DateTime.now();
          await db.into(db.cookbooks).insert(CookbooksCompanion.insert(
                id: id,
                name: (info['name'] as String?)?.trim().isNotEmpty == true ? info['name'] as String : AppText.current.importedCookbookName,
                description: Value(info['description'] as String?),
                imagePath: Value(photos.take(info['imagePath'])),
                deletedAt: Value(deletedAt),
              ));
        }
        ids.cookbooks[id] = id;
      }
      final recipes = [
        for (final r in ((info['recipes'] as List?) ?? const []).whereType<Map<String, dynamic>>())
          if (r['id'] is String && _plainId.hasMatch(r['id'] as String) && recipeIds.add(r['id'] as String)) r,
      ];
      final plan = _CookbookPlan(cookbookId, recipes, List.filled(recipes.length, _RecipeAction.add),
          [for (final r in recipes) r['id'] as String], trashed: true);
      await _importRecipesBatched(plan, ids, knownTagIds, photos);
      out.add(plan);
    }
    return out;
  }

  static DateTime? _parseDate(Object? value) => value is String ? DateTime.tryParse(value) : null;

  // ──────────────────────────────────────────
  //  IMPORT HELPERS
  // ──────────────────────────────────────────

  /// A list that is here already with all of its items is not added again.
  /// Otherwise its items go into the list of the same name when that one is
  /// empty or [intoExisting] says so, else into a new list next to it.
  Future<int> _importShoppingLists(List data, _RestoredIds ids, {bool intoExisting = false}) async {
    int count = 0;
    String itemKey(Object? name, Object? unit) => '${name ?? ''}\n${unit ?? ''}'.toLowerCase();
    final here = [
      for (final l in await db.select(db.shoppingLists).get())
        if (l.deletedAt == null) l,
    ];
    final itemsHere = <String, List<ShoppingListItem>>{};
    for (final i in await (db.select(db.shoppingListItems)..where((t) => t.deletedAt.isNull())).get()) {
      (itemsHere[i.listId] ??= []).add(i);
    }
    final names = {for (final l in here) l.name.trim().toLowerCase()};
    final taken = <String>{};
    for (final listData in data) {
      final list = listData as Map<String, dynamic>;
      final items = ((list['items'] as List?) ?? const []).cast<Map<String, dynamic>>();

      final baseName = (list['name'] as String?)?.trim().isNotEmpty == true
          ? (list['name'] as String).trim()
          : AppText.current.shoppingImportedList;
      // A list name holds 100 characters. With " (imported)" behind it a
      // long one went over, and that one row failed the whole restore.
      final suffixLength = AppText.current.nameImported('').length;
      final plainName = _clipped(baseName, _listNameLength);
      final importedName = AppText.current.nameImported(_clipped(baseName, _listNameLength - suffixLength));

      final wanted = {for (final i in items) itemKey(i['name'], i['unit'])};
      final twins = [
        for (final l in here)
          if (!taken.contains(l.id) &&
              (l.id == list['id'] || [plainName, importedName].any((n) => n.toLowerCase() == l.name.trim().toLowerCase())))
            l,
      ];
      Set<String> has(String id) => {for (final i in itemsHere[id] ?? const <ShoppingListItem>[]) itemKey(i.name, i.unit)};
      final complete = twins.where((l) => has(l.id).containsAll(wanted)).firstOrNull;
      if (complete != null) {
        taken.add(complete.id);
        ids.alreadyHere++;
        continue;
      }
      final into = twins.where((l) => intoExisting || (itemsHere[l.id] ?? const []).isEmpty).firstOrNull;

      final String listId;
      var add = items;
      var firstOrder = 0;
      if (into != null) {
        listId = into.id;
        final known = has(into.id);
        add = [for (final i in items) if (!known.contains(itemKey(i['name'], i['unit']))) i];
        firstOrder = itemsHere[into.id]?.length ?? 0;
        taken.add(into.id);
      } else {
        listId = 'imported_list_${_uuid.v4()}';
        final name = names.contains(plainName.toLowerCase()) ? importedName : plainName;
        names.add(name.toLowerCase());
        await db.into(db.shoppingLists).insert(ShoppingListsCompanion.insert(
          id: listId,
          name: name,
          color: Value(list['color'] as String?),
          isDefault: const Value(false),
        ));
      }

      await db.batch((batch) {
        for (final (i, item) in add.indexed) {
          final aisle = item['shoppingCategoryId'] as String?;
          batch.insert(db.shoppingListItems, ShoppingListItemsCompanion.insert(
            id: into == null ? '${listId}_item_$i' : 'imported_item_${_uuid.v4()}',
            listId: listId,
            name: item['name'] as String,
            quantity: Value(item['quantity'] as String?),
            unit: Value(item['unit'] as String?),
            shoppingCategoryId: Value(ids.aisles[aisle] ?? aisle),
            isChecked: Value(item['isChecked'] as bool? ?? false),
            isFavorite: Value(item['isFavorite'] as bool? ?? false),
            note: Value(renameSources(item['note'] as String?, ids.recipes)),
            sortOrder: Value(firstOrder + (item['sortOrder'] as int? ?? i)),
            recipeId: Value(ids.recipe(item['recipeId'] as String?)),
          ));
        }
      });
      count++;
    }
    return count;
  }

  /// The note of a shopping item, with the recipes it names looked up in
  /// [recipeIds]. An item the app makes from a recipe keeps in its note, as
  /// JSON, which recipes it comes from, and the shopping list takes the
  /// link under the item from there. Left as it was written, the link
  /// opened a recipe that is not on the device, taking the recipe off the
  /// list again removed nothing, and adding it again doubled the amount.
  /// A note that is the user's own text comes back as it is.
  static String? renameSources(String? note, Map<String, String> recipeIds) {
    final sources = ShoppingSourceTracker.parseSources(note);
    var renamed = false;
    for (final source in sources) {
      final recipeId = recipeIds[source['recipeId']];
      if (recipeId == null || recipeId == source['recipeId']) continue;
      source['recipeId'] = recipeId;
      renamed = true;
    }
    return renamed ? ShoppingSourceTracker.encodeSources(sources) : note;
  }

  Future<int> _importMealPlans(List data, _RestoredIds ids) async {
    if (data.isEmpty) return 0;
    int count = 0;
    String key(DateTime date, DateTime? time, String? type, String? recipe, String? custom, String? name) =>
        '${date.year}-${date.month}-${date.day} ${time?.hour}:${time?.minute} $type $recipe $custom $name';
    // The same meal at the same time is the same meal.
    final planned = {
      for (final m in await (db.select(db.mealPlans)..where((t) => t.deletedAt.isNull())).get())
        key(m.date, m.time, m.mealType, m.recipeId, m.customMeal, m.name),
    };
    await db.batch((batch) {
      for (final mpData in data) {
        final mp = mpData as Map<String, dynamic>;
        if (planned.contains(key(DateTime.parse(mp['date'] as String), _parseDate(mp['time']),
            mp['mealType'] as String? ?? 'Dinner', ids.recipe(mp['recipeId'] as String?),
            mp['customMeal'] as String?, mp['name'] as String?))) {
          ids.alreadyHere++;
          continue;
        }
        final newId = 'imported_mp_${_uuid.v4()}';

        batch.insert(db.mealPlans, MealPlansCompanion.insert(
          id: newId,
          date: DateTime.parse(mp['date'] as String),
          time: Value(mp['time'] != null ? DateTime.parse(mp['time'] as String) : null),
          name: Value(mp['name'] as String?),
          mealType: Value(mp['mealType'] as String? ?? 'Dinner'),
          customMeal: Value(mp['customMeal'] as String?),
          recipeId: Value(ids.recipe(mp['recipeId'] as String?)),
          notes: Value(mp['notes'] as String?),
          cardColor: Value(mp['cardColor'] as String?),
          servings: Value((mp['servings'] as num?)?.round()),
          alertEnabled: Value(mp['alertEnabled'] as bool? ?? false),
        ));
        count++;
      }
    });
    return count;
  }

  /// Adds the tags of the backup this device does not have. A tag that is
  /// here under another id, by the same name, is not added a second time:
  /// [ids] remembers it, and the recipes that carry it in the backup are
  /// given the one here. A cookbook shared by someone who also has a
  /// "Holiday" tag used to leave two of them.
  ///
  /// A built-in tag the backup holds as the app seeded it, on no recipe of
  /// the backup, is not added either: this device does not have it because
  /// the user deleted it here (see [SeededDefaults]).
  Future<int> _importTags(List data, _RestoredIds ids, {Set<Object?> usedTagIds = const {}}) async {
    int count = 0;
    final existing = await db.select(db.tags).get();
    final existingIds = {for (final t in existing) t.id};
    final idByName = <String, String>{};
    for (final t in existing) {
      idByName.putIfAbsent(t.name.trim().toLowerCase(), () => t.id);
    }
    final toInsert = <TagsCompanion>[];

    for (final tagData in data) {
      final tag = tagData as Map<String, dynamic>;
      final id = tag['id'] as String;
      if (existingIds.contains(id)) continue;
      if (!usedTagIds.contains(id) && SeededDefaults.untouched(SeededDefaults.tagRows, id, _tagRow(tag))) continue;
      final name = (tag['name'] as String).trim().toLowerCase();
      final sameName = idByName[name];
      if (sameName != null) {
        ids.tags[id] = sameName;
        continue;
      }
      existingIds.add(id);
      idByName[name] = id;

      toInsert.add(TagsCompanion.insert(
        id: id,
        name: tag['name'] as String,
        color: Value(tag['color'] as String?),
        icon: Value(tag['icon'] as String?),
        sortOrder: Value(tag['sortOrder'] as int? ?? 0),
        isBuiltIn: Value(tag['isBuiltIn'] as bool? ?? false),
      ));
      count++;
    }

    if (toInsert.isNotEmpty) {
      await db.batch((batch) {
        for (final t in toInsert) {
          batch.insert(db.tags, t, mode: InsertMode.insertOrIgnore);
        }
      });
    }
    return count;
  }

  static TagsCompanion _tagRow(Map<String, dynamic> tag) => TagsCompanion(
        name: Value(tag['name'] as String),
        color: Value(tag['color'] as String?),
        icon: Value(tag['icon'] as String?),
        sortOrder: Value(tag['sortOrder'] as int? ?? 0),
      );

  /// Custom categories belong to a cookbook, and recipes name them by id.
  /// Each one goes under the cookbook its own was restored into, and
  /// [ids] remembers which id the recipes should name from now on. Before,
  /// they were filed under the old cookbook id with a made-up id of their
  /// own, so the restored cookbook listed none and recipes showed raw ids.
  Future<void> _importCustomCategories(List data, _RestoredIds ids) async {
    final existing = await db.select(db.customCategories).get();
    final takenIds = {for (final c in existing) c.id};
    final idByCookbookAndName = {for (final c in existing) _taxonomyKey(c.cookbookId, c.name): c.id};

    final toInsert = <CustomCategoriesCompanion>[];
    for (final catData in data) {
      final cat = catData as Map<String, dynamic>;
      final oldId = cat['id'] as String;
      final oldCookbookId = cat['cookbookId'] as String? ?? 'starter';
      final cookbookId = ids.cookbooks[oldCookbookId] ?? oldCookbookId;

      // A cookbook lists a name once, so the same name there is the same row.
      final key = _taxonomyKey(cookbookId, cat['name'] as String);
      var id = idByCookbookAndName[key];
      if (id == null) {
        // The old id is kept while it is free. It is taken when the backup
        // is restored a second time into another cookbook.
        id = takenIds.add(oldId) ? oldId : 'custom_category_${_uuid.v4()}';
        takenIds.add(id);
        idByCookbookAndName[key] = id;
        toInsert.add(CustomCategoriesCompanion.insert(
          id: id,
          cookbookId: cookbookId,
          name: cat['name'] as String,
          emoji: Value(cat['emoji'] as String? ?? '🏷️'),
          sortOrder: Value(cat['sortOrder'] as int? ?? 0),
        ));
      }
      ids.categories[oldId] = id;
    }

    if (toInsert.isNotEmpty) {
      await db.batch((batch) {
        for (final c in toInsert) {
          batch.insert(db.customCategories, c);
        }
      });
    }
  }

  /// Custom courses, restored the same way as custom categories.
  Future<void> _importCustomCourses(List data, _RestoredIds ids) async {
    final existing = await db.select(db.customCourses).get();
    final takenIds = {for (final c in existing) c.id};
    final idByCookbookAndName = {for (final c in existing) _taxonomyKey(c.cookbookId, c.name): c.id};

    final toInsert = <CustomCoursesCompanion>[];
    for (final courseData in data) {
      final course = courseData as Map<String, dynamic>;
      final oldId = course['id'] as String;
      final oldCookbookId = course['cookbookId'] as String? ?? 'starter';
      final cookbookId = ids.cookbooks[oldCookbookId] ?? oldCookbookId;

      final key = _taxonomyKey(cookbookId, course['name'] as String);
      var id = idByCookbookAndName[key];
      if (id == null) {
        id = takenIds.add(oldId) ? oldId : 'custom_course_${_uuid.v4()}';
        takenIds.add(id);
        idByCookbookAndName[key] = id;
        toInsert.add(CustomCoursesCompanion.insert(
          id: id,
          cookbookId: cookbookId,
          name: course['name'] as String,
          emoji: Value(course['emoji'] as String? ?? '🍽️'),
          sortOrder: Value(course['sortOrder'] as int? ?? 0),
        ));
      }
      ids.courses[oldId] = id;
    }

    if (toInsert.isNotEmpty) {
      await db.batch((batch) {
        for (final c in toInsert) {
          batch.insert(db.customCourses, c);
        }
      });
    }
  }

  static String _taxonomyKey(String cookbookId, String name) => '$cookbookId\n${name.trim().toLowerCase()}';

  static const _listNameLength = 100;

  /// [text] cut to [length] characters at most, never in the middle of an
  /// emoji or another character that takes two places.
  static String _clipped(String text, int length) {
    if (text.length <= length) return text;
    final cut = (text.codeUnitAt(length - 1) & 0xFC00) == 0xD800 ? length - 1 : length;
    return text.substring(0, cut).trimRight();
  }

  /// Whether [path] can be a file on this device at all. A photo that only
  /// exists in the cloud is stored as "account/file name". Opened as a
  /// file, that is read from wherever the app happens to be running, and a
  /// path made to look like one could put a file of this device into a
  /// backup or a shared cookbook.
  static bool _isFileHere(String? path) => path != null && path.isNotEmpty && !ImageService.isServerPath(path);

  /// The photo's copy in the cloud ("account/file name"), for a backup to
  /// fetch when this device has no file of it.
  static String? _cloudCopy(String? path, String? serverPath) =>
      ImageService.isServerPath(serverPath) ? serverPath : (ImageService.isServerPath(path) ? path : null);

  Future<void> _discard(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (e) {
      debugPrint('[Import] Could not remove ${file.path}: $e');
    }
  }

  // ──────────────────────────────────────────
  //  IMAGE ENCODING
  // ──────────────────────────────────────────

  /// Encodes an image file to base64.
  /// Returns null if the file doesn't exist.
  Future<String?> _encodeImage(String? imagePath) async {
    if (!_isFileHere(imagePath)) return null;
    try {
      final file = File(imagePath!);
      if (!await file.exists()) return null;
      return base64Encode(await file.readAsBytes());
    } catch (_) {
      return null;
    }
  }
}

// ════════════════════════════════════════════
//  DATA CLASSES
// ════════════════════════════════════════════

class _ImportCookbookResult {
  final int imported;
  final int skipped;
  final String cookbookId;
  _ImportCookbookResult({required this.imported, required this.skipped, required this.cookbookId});
}

/// What this device has under one recipe, for a caller of
/// [ExportImportService.sameAsLocal] that has read it already. Ingredients
/// and steps are in the order they are shown.
class RecipeRows {
  final ingredients = <Ingredient>[];
  final steps = <Step>[];
  final tagIds = <String>{};
  final links = <RecipeLink>[];
  final linkedRecipeIds = <String>{};

  /// When the newest of its links to other recipes was made.
  DateTime? lastLinkAt;

  void addLink(RecipeLink link) {
    links.add(link);
    linkedRecipeIds.add(link.linkedRecipeId);
    if (lastLinkAt == null || link.createdAt.isAfter(lastLinkAt!)) lastLinkAt = link.createdAt;
  }
}

/// One cookbook as a backup holds it: its own fields and its recipes.
class _BackupCookbook {
  final Map<String, dynamic> info;
  final List recipes;
  const _BackupCookbook(this.info, this.recipes);
}

/// What a restore does with one recipe of the backup.
enum _RecipeAction {
  /// Insert it as a new recipe.
  add,

  /// Overwrite the starter recipe the device has under the same id.
  replace,

  /// Leave it out, the device already has this very recipe.
  skip,
}

/// Where the recipes of one backup cookbook go, and what happens to each.
class _CookbookPlan {
  final String cookbookId;
  final List recipes;
  final List<_RecipeAction> actions;
  /// The id each recipe has here afterwards.
  final List<String> targets;

  /// From the user's own backup, not from someone else's cookbook.
  final bool own;

  /// These go to the trash.
  final bool trashed;

  /// Recipes that come back from the trash into another cookbook than theirs.
  final moveTo = <String, String>{};

  _CookbookPlan(this.cookbookId, this.recipes, this.actions, this.targets, {this.own = true, this.trashed = false});
}

/// Which row stands in for each row of the backup. A restore gives
/// cookbooks, recipes and ingredients new ids, so whatever points at one
/// of them is looked up here before it is written.
class _RestoredIds {
  _RestoredIds({required this.copiesApart});

  /// Whether two recipes of the backup under one id are told apart. When
  /// they are not, the last one stands for both.
  final bool copiesApart;

  final cookbooks = <String, String>{};
  final recipes = <String, String>{};

  /// The same per cookbook here, for the links between its recipes. Only
  /// filled with [copiesApart].
  final recipesIn = <String, Map<String, String>>{};

  /// Recipe [id] of the backup is [here] now. Of two copies the one that
  /// kept the id stands for it, else the first, and never one in the trash.
  void placed(String id, String here, _CookbookPlan plan) {
    if (!copiesApart) {
      recipes[id] = here;
      return;
    }
    for (final known in [recipes, recipesIn[plan.cookbookId] ??= {}]) {
      if (!known.containsKey(id) || (here == id && !plan.trashed)) known[id] = here;
    }
  }

  /// Tags of the backup this device has by the same name, under another id.
  final tags = <Object?, String>{};

  /// Old ingredient id to new, per recipe as it is here.
  final ingredients = <String, Map<String, String>>{};
  final categories = <String, String>{};
  final courses = <String, String>{};

  /// Lists and meals of the backup that were here already.
  int alreadyHere = 0;

  /// Shopping aisles this device has by the same name, under another id.
  final aisles = <String, String>{};

  /// A recipe that is not in the backup keeps the id it was written with:
  /// an export of meal plans alone is restored next to recipes already here.
  String? recipe(String? id) => recipes[id] ?? id;

  String? course(String? id) => courses[id] ?? id;

  /// A recipe names its categories as a comma separated list of ids.
  String? categoryList(String? list) =>
      list == null || categories.isEmpty ? list : list.split(',').map((id) => categories[id] ?? id).join(',');
}

/// The photos a zip restore has unpacked: the file for each image name the
/// backup's data uses, and which of the files ended up on a row.
class _UnpackedPhotos {
  final files = <String, String>{};
  final used = <String>{};

  /// The file unpacked for [name], for a caller about to put it on a row.
  String? take(Object? name) {
    final path = files[name];
    if (path != null) used.add(path);
    return path;
  }
}

/// Why nothing was imported, for a screen that says it in the user's own
/// language. [ImportResult.message] says the same in English.
enum ImportFailure {
  /// The file picker could not be opened.
  noPicker,

  /// The file cannot be read: cut short, empty, or not a backup file at all.
  unreadable,

  /// It can be read, but it is not a backup this app made.
  notABackup,

  /// A zip file without the data a backup holds.
  missingData,

  /// Restoring failed part way. Nothing of the backup was kept.
  restoreFailed,

  /// The picker was closed without a file.
  noFile,

  /// A file in the backup unpacks to more than the app allows (a damaged
  /// file or a zip bomb). Nothing was imported.
  tooLarge,

  /// The device ran out of space. Nothing was imported.
  diskFull,

  /// The backup held nothing that could be imported.
  nothingToImport,
}

class ImportResult {
  final bool success;
  final String message;

  /// Set when a file was picked and could not be imported, or none could
  /// be picked at all.
  final ImportFailure? failure;
  final int cookbooksImported;
  final int recipesImported;
  final int shoppingListsImported;
  final int mealPlansImported;
  final int tagsImported;

  /// Recipes already in the library, not added a second time.
  final int recipesSkipped;

  /// Photos in the backup that could not be saved.
  final int photosFailed;

  /// Nothing was added because all of it was here.
  final bool alreadyHere;
  final String? importedCookbookId; // A cookbook that received or holds what was imported

  ImportResult({
    required this.success,
    required this.message,
    this.failure,
    this.cookbooksImported = 0,
    this.recipesImported = 0,
    this.shoppingListsImported = 0,
    this.mealPlansImported = 0,
    this.tagsImported = 0,
    this.recipesSkipped = 0,
    this.photosFailed = 0,
    this.alreadyHere = false,
    this.importedCookbookId,
  });
}

/// What saving or sharing a full backup came to.
/// The photos of a zip backup: files on this device (file, zip entry) and
/// photos only in the cloud (cloud path to zip entry and the rows showing it).
class _ZipImages {
  final files = <MapEntry<String, String>>[];
  final added = <String>{};
  final inCloud = <String, ({String zipPath, List<Map<String, dynamic>> holders})>{};
}

/// The ingredients, steps, links and tag ids of recipes, read with one
/// query a table and handed out by recipe.
class _RecipeChildren {
  final ingredients = <String, List<Ingredient>>{};
  final steps = <String, List<Step>>{};
  final links = <String, List<RecipeLink>>{};
  final tagIds = <String, List<String>>{};

  /// Of [recipeIds], or of every recipe when null.
  static Future<_RecipeChildren> read(AppDatabase db, {List<String>? recipeIds}) async {
    final out = _RecipeChildren();
    final chunks = recipeIds == null
        ? const <List<String>?>[null]
        : [for (var i = 0; i < recipeIds.length; i += 500) recipeIds.sublist(i, (i + 500).clamp(0, recipeIds.length))];
    for (final ids in chunks) {
      for (final i in await (db.select(db.ingredients)
            ..where((t) => ids == null ? const Constant(true) : t.recipeId.isIn(ids))
            ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
          .get()) {
        (out.ingredients[i.recipeId] ??= []).add(i);
      }
      for (final s in await (db.select(db.steps)
            ..where((t) => ids == null ? const Constant(true) : t.recipeId.isIn(ids))
            ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
          .get()) {
        (out.steps[s.recipeId] ??= []).add(s);
      }
      for (final l in await (db.select(db.recipeLinks)
            ..where((t) => ids == null ? const Constant(true) : t.sourceRecipeId.isIn(ids)))
          .get()) {
        (out.links[l.sourceRecipeId] ??= []).add(l);
      }
      for (final t in await (db.select(db.recipeTags)
            ..where((t) => ids == null ? const Constant(true) : t.recipeId.isIn(ids)))
          .get()) {
        (out.tagIds[t.recipeId] ??= []).add(t.tagId);
      }
    }
    return out;
  }
}

class BackupExportResult {
  const BackupExportResult({required this.done, this.photosLeftOut = 0});

  /// Saved, or sent through the share sheet. False when the user backed out.
  final bool done;

  /// Photos the backup holds no copy of: ones only in the cloud that could
  /// not be fetched (offline, signed out), or files that could not be read.
  final int photosLeftOut;
}

class ImportPreview {
  final int version;
  final int cookbookCount;
  final int recipeCount;
  final int shoppingListCount;
  final int mealPlanCount;
  final int tagCount;
  final int customCategoryCount;
  final int customCourseCount;

  const ImportPreview({
    required this.version,
    this.cookbookCount = 0,
    this.recipeCount = 0,
    this.shoppingListCount = 0,
    this.mealPlanCount = 0,
    this.tagCount = 0,
    this.customCategoryCount = 0,
    this.customCourseCount = 0,
  });

  bool get hasCookbooks => cookbookCount > 0;
  bool get hasShoppingLists => shoppingListCount > 0;
  bool get hasMealPlans => mealPlanCount > 0;
  bool get hasTags => tagCount > 0;
  bool get hasCustomCategories => customCategoryCount > 0;
  bool get hasCustomCourses => customCourseCount > 0;
  bool get isEmpty => cookbookCount == 0 && shoppingListCount == 0 && mealPlanCount == 0 && tagCount == 0;
}
