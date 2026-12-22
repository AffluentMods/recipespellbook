/// Where a picture that came with a Google or Apple account lives.
const _pictureHosts = ['googleusercontent.com', 'apple.com', 'icloud.com'];

/// Resolve a user's `avatarUrl` to something loadable: the picture of a
/// Google or Apple account passes through; bare storage keys (what the API
/// returns for uploaded avatars) are served from the web avatar endpoint.
/// Any other address is not opened: the endpoint has no picture for it, and
/// the initials show instead.
String resolveAvatarUrl(String avatarUrl) {
  const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://api.recipespellbook.app',
  );
  final uri = Uri.tryParse(avatarUrl);
  if (uri != null && uri.hasScheme) {
    final known = avatarUrl.startsWith('$apiUrl/') ||
        (uri.isScheme('https') && _pictureHosts.any((h) => uri.host == h || uri.host.endsWith('.$h')));
    return known ? avatarUrl : '$apiUrl/v1/web/avatar/none';
  }
  return '$apiUrl/v1/web/avatar/$avatarUrl';
}
