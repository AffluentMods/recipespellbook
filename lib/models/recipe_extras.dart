import 'dart:convert';

/// One time a recipe was cooked.
class CookEntry {
  final String id;
  final DateTime at;
  final String? note;
  const CookEntry({required this.id, required this.at, this.note});

  Map<String, dynamic> toJson() => {'id': id, 'at': at.toUtc().toIso8601String(), if (note != null) 'note': note};

  static CookEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final at = DateTime.tryParse('${json['at']}');
    if (id is! String || at == null) return null;
    final note = json['note'];
    return CookEntry(id: id, at: at.toLocal(), note: note is String && note.isNotEmpty ? note : null);
  }
}

/// A further photo of a recipe. Like the main photo, [path] is what this
/// device shows and [serverPath] the cloud copy.
class RecipePhoto {
  final String id;
  final String? path;
  final String? serverPath;
  const RecipePhoto({required this.id, this.path, this.serverPath});

  Map<String, dynamic> toJson() =>
      {'id': id, if (path != null) 'path': path, if (serverPath != null) 'serverPath': serverPath};

  static RecipePhoto? fromJson(Object? json) {
    if (json is! Map || json['id'] is! String) return null;
    final path = json['path'];
    final serverPath = json['serverPath'];
    return RecipePhoto(
      id: json['id'] as String,
      path: path is String ? path : null,
      serverPath: serverPath is String ? serverPath : null,
    );
  }
}

/// What `recipes.extras_json` holds. Keys this version does not know are kept,
/// so an older app never drops what a newer one saved.
class RecipeExtras {
  final String? videoUrl;
  final List<RecipePhoto> photos;
  final List<CookEntry> cookLog;

  /// Ids of deleted [cookLog] entries, so that another device that still has
  /// one does not bring it back.
  final List<String> removedCooks;

  /// The recipe as it was before a translation was saved over it.
  final Map<String, dynamic>? original;
  final Map<String, dynamic> _unknown;

  const RecipeExtras({
    this.videoUrl,
    this.photos = const [],
    this.cookLog = const [],
    this.removedCooks = const [],
    this.original,
    Map<String, dynamic> unknown = const {},
  }) : _unknown = unknown;

  static const _known = {'videoUrl', 'photos', 'cookLog', 'removedCooks', 'original'};

  factory RecipeExtras.parse(String? source) {
    if (source == null || source.isEmpty) return const RecipeExtras();
    try {
      final json = jsonDecode(source);
      if (json is! Map<String, dynamic>) return const RecipeExtras();
      final video = json['videoUrl'];
      final photos = json['photos'];
      final log = json['cookLog'];
      final removed = json['removedCooks'];
      final original = json['original'];
      return RecipeExtras(
        videoUrl: video is String && video.isNotEmpty ? video : null,
        photos: photos is List ? photos.map(RecipePhoto.fromJson).nonNulls.toList() : const [],
        cookLog: log is List ? log.map(CookEntry.fromJson).nonNulls.toList() : const [],
        removedCooks: removed is List ? removed.whereType<String>().toList() : const [],
        original: original is Map<String, dynamic> ? original : null,
        unknown: {
          for (final e in json.entries)
            if (!_known.contains(e.key)) e.key: e.value,
        },
      );
    } on FormatException {
      return const RecipeExtras();
    }
  }

  bool get isEmpty =>
      videoUrl == null &&
      photos.isEmpty &&
      cookLog.isEmpty &&
      removedCooks.isEmpty &&
      original == null &&
      _unknown.isEmpty;

  /// Null when there is nothing to keep, which is what the column holds then.
  String? encode() => isEmpty
      ? null
      : jsonEncode({
          ..._unknown,
          if (videoUrl != null) 'videoUrl': videoUrl,
          if (photos.isNotEmpty) 'photos': [for (final p in photos) p.toJson()],
          if (cookLog.isNotEmpty) 'cookLog': [for (final c in cookLog) c.toJson()],
          if (removedCooks.isNotEmpty) 'removedCooks': removedCooks,
          if (original != null) 'original': original,
        });

  RecipeExtras copyWith({
    String? Function()? videoUrl,
    List<RecipePhoto>? photos,
    List<CookEntry>? cookLog,
    List<String>? removedCooks,
    Map<String, dynamic>? Function()? original,
  }) =>
      RecipeExtras(
        videoUrl: videoUrl != null ? videoUrl() : this.videoUrl,
        photos: photos ?? this.photos,
        cookLog: cookLog ?? this.cookLog,
        removedCooks: removedCooks ?? this.removedCooks,
        original: original != null ? original() : this.original,
        unknown: _unknown,
      );
}
