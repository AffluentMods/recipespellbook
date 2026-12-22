import 'package:flutter/foundation.dart' show listEquals;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../utils/io_stub.dart' if (dart.library.io) 'dart:io';

/// What another app shared to this one: a text (often with a link in it),
/// photos or a file.
class SharedImport {
  final String? text;
  final List<String> paths;

  const SharedImport({this.text, this.paths = const []});

  bool get isEmpty => paths.isEmpty && (text ?? '').trim().isEmpty;

  @override
  bool operator ==(Object other) => other is SharedImport && other.text == text && listEquals(other.paths, paths);

  @override
  int get hashCode => Object.hash(text, Object.hashAll(paths));

  /// The same with files that can be read, at the paths they really have.
  ///
  /// On iOS the files are written by the share extension into the folder it
  /// has in common with the app. They are moved to the temporary one, so
  /// that folder does not grow. Their paths arrive the way a link is
  /// written, with "%20" for a space.
  Future<SharedImport> withReadableFiles() async {
    if (paths.isEmpty) return this;
    final readable = <String>[];
    for (final path in paths) {
      final file = await _existing(path);
      if (file != null) readable.add(isExtensionFile(file) ? await _moved(file) : file);
    }
    return SharedImport(text: text, paths: readable);
  }

  /// Whether [path] is in the folder the iOS share extension writes to.
  /// Every other shared file is somebody else's and stays where it is.
  static bool isExtensionFile(String path) => path.contains('/Containers/Shared/AppGroup/');

  static Future<String?> _existing(String path) async {
    if (await File(path).exists()) return path;
    try {
      final decoded = Uri.decodeComponent(path);
      if (decoded != path && await File(decoded).exists()) return decoded;
    } catch (_) {
      // A lone "%" in a file name.
    }
    return null;
  }

  static Future<String> _moved(String path) async {
    try {
      final temp = await getTemporaryDirectory();
      final folder = Directory(p.join(temp.path, 'shared_import', '${DateTime.now().microsecondsSinceEpoch}'));
      await folder.create(recursive: true);
      final target = p.join(folder.path, p.basename(path));
      await File(path).copy(target);
      await File(path).delete();
      await _removeIfEmpty(File(path).parent);
      return target;
    } catch (_) {
      return path;
    }
  }

  /// The extension gives every share a folder of its own (SharedItemReader).
  static Future<void> _removeIfEmpty(Directory folder) async {
    if (p.basename(p.dirname(folder.path)) != 'SharedRecipes') return;
    try {
      // Refused while another file is in it.
      await folder.delete();
    } catch (_) {
      // Otherwise a later share removes it.
    }
  }
}
