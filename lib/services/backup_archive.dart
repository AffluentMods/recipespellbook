import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../utils/disk_full.dart';
import '../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import '../utils/zip_stream_stub.dart' if (dart.library.io) '../utils/zip_stream_io.dart';
import '../utils/app_text.dart';
import 'export_import_service.dart' show ImportFailure;
import 'recipe_file_importers/file_import_error.dart' show ZipTooLargeException;
import 'recipe_file_importers/import_support.dart' show BoundedUnzip;

// Writing and reading the file of a backup. The top-level functions here run
// on another isolate: a large library takes a while to pack and unpack.

// ── Writing ──

class BackupZipJob {
  final String outPath;
  final Map<String, dynamic> manifest;
  final Map<String, dynamic> data;

  /// Photos as (file, place in the zip).
  final List<(String, String)> images;
  const BackupZipJob({required this.outPath, required this.manifest, required this.data, required this.images});
}

/// The text files of a backup by their place in the zip: the data itself, and
/// each recipe as schema.org JSON for other apps.
Map<String, String> backupTextFiles(Map<String, dynamic> manifest, Map<String, dynamic> data) {
  const encoder = JsonEncoder.withIndent('  ');
  final files = <String, String>{
    'manifest.json': encoder.convert(manifest),
    'data.json': encoder.convert(data),
  };
  for (final cookbook in ((data['cookbooks'] as List?) ?? const []).cast<Map<String, dynamic>>()) {
    final name = cookbook['name'] as String? ?? 'Cookbook';
    for (final r in ((cookbook['recipes'] as List?) ?? const []).cast<Map<String, dynamic>>()) {
      final title = (r['title'] as String? ?? AppText.current.untitled).replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final id = (r['id'] as String? ?? '').replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
      var path = 'recipes/$title.json';
      if (files.containsKey(path)) {
        final suffix = id.isNotEmpty ? id : '${files.length}';
        path = 'recipes/${title}_$suffix.json';
        for (var n = 2; files.containsKey(path); n++) {
          path = 'recipes/${title}_${suffix}_$n.json';
        }
      }
      files[path] = encoder.convert(_schemaOrg(r, name));
    }
  }
  return files;
}

/// Writes a backup zip and returns the number of photos in it, which the
/// manifest says too. Photos are stored as they are: they are JPEGs, packing
/// them again gains nothing. One that cannot be read is left out; a full disk ends the backup, and what was
/// written of it goes.
Future<int> writeBackupZip(BackupZipJob job) async {
  final writer = StreamedZipWriter()..create(job.outPath);
  var written = 0;
  try {
    for (final (file, zipPath) in job.images) {
      try {
        if (File(file).lengthSync() == 0) continue;
        await writer.addDiskFile(file, zipPath, store: true);
        written++;
      } catch (e) {
        if (isDiskFull(e)) rethrow;
      }
    }
    // Last: only now it is known how many photos are in it.
    backupTextFiles({...job.manifest, 'imageCount': written}, job.data)
        .forEach((zipPath, content) => writer.addTextFile(zipPath, utf8.encode(content)));
    await writer.close();
  } catch (_) {
    try {
      await writer.close();
    } catch (_) {}
    try {
      await File(job.outPath).delete();
    } catch (_) {}
    rethrow;
  }
  return written;
}

/// Whether the backup at [path] can be read back: its data is whole, and every
/// photo its manifest counts is in it.
bool isSoundBackup(String path) {
  final input = openZipInputStream(path)!;
  try {
    final archive = ZipDecoder().decodeBuffer(input);
    Map<String, dynamic> read(String name) =>
        jsonDecode(utf8.decode(archive.findFile(name)!.content as List<int>)) as Map<String, dynamic>;
    final manifest = read('manifest.json');
    final cookbooks = read('data.json')['cookbooks'] as List;
    final recipes = cookbooks.fold<int>(0, (n, c) => n + ((c as Map)['recipes'] as List).length);
    final photos = archive.files.where((f) => f.isFile && f.name.startsWith('images/')).length;
    return recipes == manifest['recipeCount'] && photos == manifest['imageCount'];
  } catch (e) {
    debugPrint('[Backup] Not sound: $e');
    return false;
  } finally {
    closeZipInputStream(input);
  }
}

/// Convert a recipe map to schema.org Recipe JSON-LD format.
/// This is the standard format that other recipe apps can import.
Map<String, dynamic> _schemaOrg(Map<String, dynamic> r, String cookbookName) {
  final ingredients = (r['ingredients'] as List?) ?? [];
  final steps = (r['steps'] as List?) ?? [];
  final prepMins = r['prepTimeMinutes'] as int?;
  final cookMins = r['cookTimeMinutes'] as int?;
  final totalMins = (prepMins ?? 0) + (cookMins ?? 0);

  return {
    '@context': 'https://schema.org',
    '@type': 'Recipe',
    'name': r['title'] ?? AppText.current.untitled,
    'description': r['description'],
    if (r['imagePath'] != null) 'image': r['imagePath'],
    'author': {
      '@type': 'Organization',
      'name': 'Recipe Spellbook',
    },
    if (prepMins != null) 'prepTime': 'PT${prepMins}M',
    if (cookMins != null) 'cookTime': 'PT${cookMins}M',
    if (totalMins > 0) 'totalTime': 'PT${totalMins}M',
    if (r['servings'] != null) 'recipeYield': r['servings'],
    'recipeCategory': r['categoryId'],
    'recipeIngredient': ingredients.map((i) {
      final ing = i as Map<String, dynamic>;
      final parts = <String>[];
      if (ing['amount'] != null) parts.add(ing['amount'] as String);
      if (ing['unit'] != null) parts.add(ing['unit'] as String);
      parts.add(ing['name'] as String? ?? '');
      return parts.join(' ').trim();
    }).toList(),
    'recipeInstructions': steps.map((s) {
      final step = s as Map<String, dynamic>;
      return {
        '@type': 'HowToStep',
        'text': step['instruction'] ?? '',
        if (step['imagePath'] != null) 'image': step['imagePath'],
      };
    }).toList(),
    if (r['notes'] != null) 'comment': r['notes'],
    if (r['sourceUrl'] != null) 'url': r['sourceUrl'],
    if (r['rating'] != null && (r['rating'] as int) > 0)
      'aggregateRating': {
        '@type': 'AggregateRating',
        'ratingValue': r['rating'],
        'ratingCount': 1,
      },
    // Extra metadata for Recipe Spellbook reimport
    'recipeCuisine': cookbookName,
    '_spellbook': {
      'recipeId': r['id'],
      'isFavorite': r['isFavorite'],
      'nutritionJson': r['nutritionJson'],
      'tagIds': r['tagIds'],
    },
  };
}

// ── Reading ──

/// A backup to read: a zip or JSON file, or data already parsed.
class BackupSource {
  final String? path;
  final Uint8List? bytes;
  final Map<String, dynamic>? data;
  final bool isZip;
  const BackupSource.zip({this.path, this.bytes})
      : isZip = true,
        data = null;
  const BackupSource.json({this.path, this.bytes})
      : isZip = false,
        data = null;
  const BackupSource.data(this.data)
      : isZip = false,
        path = null,
        bytes = null;
}

/// What came out of a backup.
class BackupContents {
  final Map<String, dynamic>? data;

  /// The file saved for each photo name used in [data].
  final Map<String, String> photos;
  final int photosFailed;
  final ImportFailure? failure;
  final String? error;
  const BackupContents({this.data, this.photos = const {}, this.photosFailed = 0, this.failure, this.error});
}

/// How much a backup of [packedLength] bytes may unpack to, see
/// ExportImportService.restoreLimits.
BoundedUnzip backupLimits(int packedLength) => BoundedUnzip(maxTotalBytes: packedLength * 50 + 64 * 1024 * 1024);

/// Reads a backup and saves its photos in [imagesDir] (null where there are
/// no files). Nothing is left behind when it fails.
Future<BackupContents> unpackBackup(({BackupSource source, String? imagesDir, String prefix}) job) async {
  final (:source, :imagesDir, :prefix) = job;
  final photos = <String, String>{};
  InputStreamBase? input;
  Future<BackupContents> fail(ImportFailure failure, [Object? error]) async {
    for (final path in photos.values) {
      await _remove(path);
    }
    return BackupContents(failure: failure, error: error?.toString());
  }

  try {
    var failed = 0;
    Object? data = source.data;
    if (source.isZip) {
      final Archive archive;
      final BoundedUnzip unzip;
      if (source.bytes != null) {
        archive = ZipDecoder().decodeBytes(source.bytes!);
        unzip = backupLimits(source.bytes!.length);
      } else {
        // Reads the list of files only: nothing is unpacked until asked for.
        input = openZipInputStream(source.path!)!;
        final packedLength = input.length;
        archive = ZipDecoder().decodeBuffer(input);
        unzip = backupLimits(packedLength);
      }
      final found = _dataFileOf(archive);
      if (found == null) return await fail(ImportFailure.missingData);
      final (dataFile, root) = found;
      data = jsonDecode(utf8.decode(unzip.bytesOf(dataFile)));
      dataFile.clear();
      if (data is! Map<String, dynamic>) return await fail(ImportFailure.notABackup);

      final folder = '${root}images/';
      final images = archive.files.where((f) => f.isFile && f.name.startsWith(folder));
      if (imagesDir == null) {
        failed = images.length;
      } else {
        for (final file in images) {
          final target = safeBackupImagePath(imagesDir, file.name.substring(folder.length),
              prefix: '${prefix}_${photos.length + failed}_');
          if (target == null) continue;
          try {
            await File(target).writeAsBytes(unzip.bytesOf(file));
            photos[file.name.substring(root.length)] = target;
          } catch (e) {
            await _remove(target);
            // A photo or a backup this large is no backup.
            if (e is ZipTooLargeException || isDiskFull(e)) rethrow;
            failed++;
          }
          // Drop this entry's bytes now instead of piling up every photo.
          file.clear();
        }
      }
    } else {
      data ??= jsonDecode(utf8.decode(source.bytes ?? await File(source.path!).readAsBytes()));
      if (data is! Map<String, dynamic>) return await fail(ImportFailure.notABackup);
    }

    // Photos a JSON backup carries inside itself get the same treatment: a
    // file, and its name in the row. The names are the app's own.
    Future<void> saveEmbedded(Object? node) async {
      if (node is List) {
        for (final child in node) {
          await saveEmbedded(child);
        }
      } else if (node is Map<String, dynamic>) {
        final base64 = node.remove('imageBase64');
        final missing = base64 is String && base64.isNotEmpty && !photos.containsKey(node['imagePath']);
        if (missing && imagesDir == null) failed++;
        if (missing && imagesDir != null) {
          final target = p.join(imagesDir, '${prefix}_${photos.length + failed}.jpg');
          try {
            // About 21 MB of photo.
            if (base64.length > 28 * 1024 * 1024) throw const FormatException('photo too large');
            await File(target).writeAsBytes(base64Decode(base64));
            node['imagePath'] = 'embedded:${photos.length}';
            photos['embedded:${photos.length}'] = target;
          } catch (e) {
            await _remove(target);
            if (isDiskFull(e)) rethrow;
            failed++;
          }
        }
        for (final child in node.values.toList()) {
          await saveEmbedded(child);
        }
      }
    }

    await saveEmbedded(data);
    return BackupContents(data: data, photos: photos, photosFailed: failed);
  } on ZipTooLargeException {
    return fail(ImportFailure.tooLarge);
  } catch (e) {
    return fail(isDiskFull(e) ? ImportFailure.diskFull : ImportFailure.unreadable, e);
  } finally {
    closeZipInputStream(input);
  }
}

/// data.json and the folder it is in. A backup that was unzipped and zipped
/// again (Finder, Explorer) holds everything one folder down.
(ArchiveFile, String)? _dataFileOf(Archive archive) {
  final top = archive.findFile('data.json');
  if (top != null) return (top, '');
  for (final file in archive.files) {
    final name = file.name;
    if (!file.isFile || !name.endsWith('/data.json') || name.startsWith('__MACOSX/')) continue;
    final folder = name.substring(0, name.length - 'data.json'.length);
    // Only directly below the top, and only next to a manifest:
    // recipes/data.json is the schema.org file of a recipe named "data".
    if (folder.indexOf('/') != folder.length - 1) continue;
    if (archive.findFile('${folder}manifest.json') == null) continue;
    return (file, folder);
  }
  return null;
}

Future<void> _remove(String path) async {
  try {
    if (await File(path).exists()) await File(path).delete();
  } catch (_) {}
}

const _imageExtensions = {'.jpg', '.jpeg', '.png', '.webp'};
final _pathSeparator = RegExp(r'[/\\]');
final _unsafeFileNameChar = RegExp(r'[^A-Za-z0-9._-]');
final _leadingDots = RegExp(r'^\.+');
final _windowsDeviceName = RegExp(r'^(con|prn|aux|nul|com[0-9]|lpt[0-9])$', caseSensitive: false);

/// Where a photo named by a backup may be written: always a plain file
/// directly inside [imagesDir], or null when it must be left out.
///
/// [name] comes out of a file someone handed the user, so it is never
/// used as a path. Before this, an entry called
/// images/../../recipespellbook.sqlite was written over the database.
/// Folders in the name are folded into the file name, every character
/// that is not plainly harmless becomes an underscore, and a name that
/// tries to climb out ("..", a leading slash, a drive letter) or is not
/// an image is refused. The result is checked once more to be inside
/// [imagesDir]. [prefix] is put in front of the file name, for a caller
/// that keeps the photos of one restore apart from those of another.
/// [pathContext] is the platform's own unless a test wants to see how
/// Windows or POSIX paths come out.
String? safeBackupImagePath(String imagesDir, String name, {String prefix = '', p.Context? pathContext}) {
  final context = pathContext ?? p.context;
  final segments = name.split(_pathSeparator);
  if (segments.first.isEmpty || segments.any((s) => s == '..' || s.contains(':'))) return null;

  var fileName = segments
      .where((s) => s.isNotEmpty && s != '.')
      .join('_')
      .replaceAll(_unsafeFileNameChar, '_')
      .replaceFirst(_leadingDots, '');
  final dot = fileName.lastIndexOf('.');
  if (dot <= 0 || !_imageExtensions.contains(fileName.substring(dot).toLowerCase())) return null;
  // Windows opens these names as devices whatever extension follows.
  if (_windowsDeviceName.hasMatch(fileName.substring(0, fileName.indexOf('.')))) fileName = '_$fileName';

  final target = context.join(imagesDir, '$prefix$fileName');
  return context.isWithin(imagesDir, target) ? target : null;
}
