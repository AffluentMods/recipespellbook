import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../models/imported_recipe.dart';
import '../../utils/io_stub.dart' if (dart.library.io) 'dart:io';

/// Keeps the photos of a file import out of memory. While a file is read in
/// [inFolder], each recipe is given to [release] as soon as it is read: the
/// photos it carries as text go to files, and the recipe points at them. An
/// export of a thousand photos then holds one of them at a time.
class ImportPhotos {
  ImportPhotos._(this._folder);

  final String _folder;
  var _made = false;
  var _count = 0;

  /// Runs [body] with the photos of its recipes going to [folder], or staying
  /// where they are when it is null (in the browser).
  static R inFolder<R>(String? folder, R Function() body) =>
      folder == null ? body() : runZoned(body, zoneValues: {ImportPhotos: ImportPhotos._(folder)});

  /// Writes the photos [recipe] carries as text to files. Data that is no
  /// picture is left as it is, for the save to turn down.
  static void release(ImportedRecipe recipe) {
    final photos = Zone.current[ImportPhotos] as ImportPhotos?;
    if (photos == null) return;
    if ((recipe.imagePath ?? '').isEmpty) {
      final path = photos._write(recipe.imageData);
      if (path != null) {
        recipe
          ..imagePath = path
          ..imageData = null;
      }
    }
    final steps = recipe.stepRows;
    if (steps == null) return;
    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      final path = photos._write(step.imageData);
      if (path == null) continue;
      steps[i] = ImportedStep(
        instruction: step.instruction,
        durationMinutes: step.durationMinutes,
        isHeading: step.isHeading,
        imagePath: path,
      );
    }
  }

  String? _write(String? data) {
    if (data == null || data.trim().isEmpty) return null;
    try {
      final comma = data.indexOf(',');
      final body = (comma >= 0 ? data.substring(comma + 1) : data).replaceAll(RegExp(r'\s'), '');
      final bytes = base64.decode(base64.normalize(body));
      final extension = _extension(bytes);
      if (extension == null) return null;
      if (!_made) {
        Directory(_folder).createSync(recursive: true);
        _made = true;
      }
      final path = p.join(_folder, 'photo_${_count++}$extension');
      File(path).writeAsBytesSync(bytes);
      return path;
    } catch (_) {
      // Damaged, or the disk is full: the text is kept.
      return null;
    }
  }

  /// The file extension of a photo by how its bytes start, or null.
  static String? _extension(Uint8List bytes) {
    bool has(int offset, List<int> signature) {
      if (bytes.length < offset + signature.length) return false;
      for (var i = 0; i < signature.length; i++) {
        if (bytes[offset + i] != signature[i]) return false;
      }
      return true;
    }

    if (has(0, const [0xFF, 0xD8, 0xFF])) return '.jpg';
    if (has(0, const [0x89, 0x50, 0x4E, 0x47])) return '.png';
    if (has(0, 'GIF8'.codeUnits)) return '.gif';
    if (has(0, 'RIFF'.codeUnits) && has(8, 'WEBP'.codeUnits)) return '.webp';
    if (has(0, 'BM'.codeUnits)) return '.bmp';
    return null;
  }
}
