import '../models/recipe_extras.dart';
import '../utils/native_file_image.dart';
import '../utils/photo_paths.dart';

/// The further photos of a recipe (`recipes.extras_json`).
abstract final class RecipePhotos {
  /// What to hand to `RecipeImage(imagePath: ...)` for [photo]: the file on
  /// this device when it is here, else the cloud copy or web address. Null
  /// when there is nothing to show.
  static String? display(RecipePhoto photo) {
    final path = photo.path;
    if (path != null && path.isNotEmpty && safeIncomingPhoto(path) == null && localFileExists(path)) return path;
    return safeIncomingPhoto(photo.serverPath) ?? safeIncomingPhoto(path);
  }

  /// [extras] as it goes to the server: only the cloud copy of a photo means
  /// anything on another device.
  static String? forServer(String? extras) {
    final parsed = RecipeExtras.parse(extras);
    if (parsed.photos.isEmpty) return extras;
    return parsed
        .copyWith(photos: [
          for (final p in parsed.photos)
            if (_cloud(p) case final cloud?) RecipePhoto(id: p.id, serverPath: cloud),
        ])
        .encode();
  }

  /// [incoming] as it is stored here. A photo whose file is on this device
  /// keeps it, and one that has not reached the cloud yet stays.
  static String? fromServer(String? incoming, String? here) {
    final theirs = RecipeExtras.parse(incoming);
    final ours = {for (final p in RecipeExtras.parse(here).photos) p.id: p};
    final video = theirs.videoUrl;
    final photos = <RecipePhoto>[
      for (final p in theirs.photos)
        if (_cloud(p) case final cloud?)
          RecipePhoto(id: p.id, path: _cloud(ours[p.id]) == cloud ? _file(ours[p.id]) : null, serverPath: cloud),
    ];
    final known = {for (final p in photos) p.id};
    photos.addAll(ours.values.where((p) => !known.contains(p.id) && _cloud(p) == null && _file(p) != null));
    return theirs
        .copyWith(
          photos: photos,
          videoUrl: video != null && !RegExp(r'^https?://', caseSensitive: false).hasMatch(video) ? () => null : null,
        )
        .encode();
  }

  /// Whether [photo] still has to be uploaded: its file is here, no cloud copy.
  static bool isWaiting(RecipePhoto photo) => _cloud(photo) == null && _file(photo) != null;

  /// Whether the file of [photo] is on this device.
  static bool hasFile(RecipePhoto photo) => _file(photo) != null;

  static String? _cloud(RecipePhoto? p) => p == null ? null : safeIncomingPhoto(p.serverPath) ?? safeIncomingPhoto(p.path);

  static String? _file(RecipePhoto? p) {
    final path = p?.path;
    return path != null && path.isNotEmpty && safeIncomingPhoto(path) == null && localFileExists(path) ? path : null;
  }
}
