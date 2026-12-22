import 'package:flutter/widgets.dart';

const _apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://api.recipespellbook.app',
);

/// An uploaded avatar as the API names it: "userId/file.jpg".
final _storageKey = RegExp(r'^[A-Za-z0-9_-][A-Za-z0-9._-]*(/[A-Za-z0-9_-][A-Za-z0-9._-]*)*$');

/// Resolve a user's `avatarUrl` to something loadable, or null when there is
/// none to load: https URLs pass through; bare storage keys (what the API
/// returns for uploaded avatars) are served from the web avatar endpoint.
/// Anything else (plain http, other schemes, odd paths) is refused, so the
/// person's initial shows instead.
String? resolveAvatarUrlOrNull(String? avatarUrl) {
  final value = avatarUrl?.trim() ?? '';
  if (value.isEmpty) return null;
  final uri = Uri.tryParse(value);
  if (uri == null) return null;
  if (uri.hasScheme) {
    return uri.isScheme('https') && uri.host.isNotEmpty ? value : null;
  }
  if (!_storageKey.hasMatch(value)) return null;
  return '$_apiUrl/v1/web/avatar/$value';
}

/// [resolveAvatarUrlOrNull] for callers that need a string: empty when the
/// address is refused, which loads nothing.
String resolveAvatarUrl(String avatarUrl) => resolveAvatarUrlOrNull(avatarUrl) ?? '';

/// The picture of [avatarUrl], or null when there is none to load.
ImageProvider? avatarImage(String? avatarUrl) {
  final url = resolveAvatarUrlOrNull(avatarUrl);
  return url == null ? null : NetworkImage(url);
}
