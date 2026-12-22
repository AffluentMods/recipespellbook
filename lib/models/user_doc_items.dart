import 'dart:convert';

/// The keys used in the `user_docs` table.
abstract final class UserDocKeys {
  static const menus = 'menus';
  static const favoriteItems = 'favorite_items';
  static const savedFilters = 'saved_filters';
}

/// One entry of a user document. A removed entry stays as a marker, so that
/// the removal reaches the other devices.
class UserDocItem {
  final String id;
  final DateTime updatedAt;
  final bool deleted;
  final Map<String, dynamic> data;
  const UserDocItem({required this.id, required this.updatedAt, this.deleted = false, this.data = const {}});

  Map<String, dynamic> toJson() => {
        'id': id,
        'updatedAt': updatedAt.toUtc().toIso8601String(),
        if (deleted) 'deleted': true,
        if (!deleted) 'data': data,
      };

  static UserDocItem? fromJson(Object? json) {
    if (json is! Map || json['id'] is! String) return null;
    final at = DateTime.tryParse('${json['updatedAt']}');
    if (at == null) return null;
    final data = json['data'];
    return UserDocItem(
      id: json['id'] as String,
      updatedAt: at.toUtc(),
      deleted: json['deleted'] == true,
      data: data is Map<String, dynamic> ? data : const {},
    );
  }
}

/// Reads, writes and merges a user document: `{"items": [...]}`.
abstract final class UserDocItems {
  static List<UserDocItem> decode(String? source) {
    if (source == null || source.isEmpty) return const [];
    try {
      final json = jsonDecode(source);
      final items = json is Map ? json['items'] : null;
      return items is List ? items.map(UserDocItem.fromJson).nonNulls.toList() : const [];
    } on FormatException {
      return const [];
    }
  }

  static String encode(Iterable<UserDocItem> items) => jsonEncode({
        'items': [for (final i in items) i.toJson()],
      });

  /// The newer version of each entry wins. A tie keeps the removal, so that
  /// both sides end up the same whichever merges first.
  static List<UserDocItem> merge(Iterable<UserDocItem> a, Iterable<UserDocItem> b) {
    final byId = <String, UserDocItem>{};
    for (final item in [...a, ...b]) {
      final have = byId[item.id];
      if (have == null ||
          item.updatedAt.isAfter(have.updatedAt) ||
          (item.updatedAt.isAtSameMomentAs(have.updatedAt) && item.deleted && !have.deleted)) {
        byId[item.id] = item;
      }
    }
    return byId.values.toList();
  }
}
