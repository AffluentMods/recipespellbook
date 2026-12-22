import 'clip_request.dart' show isLocalOrPrivateHost;

/// Which photo addresses the app accepts from anyone else: the server, a
/// person sharing a cookbook, a backup, a transfer. A path such as
/// `C:\Users\...` or `\\host\share` would make this device read (and upload)
/// one of its own files, or contact a computer of the sender's choosing.

final _serverPath = RegExp(r'^[A-Za-z0-9_-]+/[A-Za-z0-9_-][A-Za-z0-9._-]*$');
final _scheme = RegExp(r'^[A-Za-z][A-Za-z0-9+.-]+:');

/// A photo stored in the cloud: "userId/file".
bool isServerPhotoPath(String? path) =>
    path != null && _serverPath.hasMatch(path) && !path.contains('..') && !path.startsWith('assets/');

/// [value] as a public https address; an http one is upgraded. Null for
/// anything else.
String? safePhotoUrl(Object? value) {
  if (value is! String || value.length > 2000 || value.contains(RegExp(r'[\s\\"<>]'))) return null;
  final uri = Uri.tryParse(value);
  if (uri == null || (!uri.isScheme('https') && !uri.isScheme('http')) || uri.userInfo.isNotEmpty) return null;
  if (isLocalOrPrivateHost(uri.host)) return null;
  if (uri.isScheme('https')) return value;
  return (uri.hasPort ? uri.replace(scheme: 'https', port: 443) : uri.replace(scheme: 'https')).toString();
}

/// The one check for every photo address that arrives from outside: a cloud
/// path or a public https address, else null.
String? safeIncomingPhoto(Object? value) =>
    value is String && isServerPhotoPath(value) ? value : safePhotoUrl(value);

/// [path], already stored on this device, when it may stay; null when it must
/// go; an http address comes back as https. [documentsDir] is where the app
/// keeps its photos. With [foreign] (a cookbook of someone else) a file
/// anywhere else is refused too: the app never puts one there itself.
String? cleanStoredPhoto(String path, {required String documentsDir, bool foreign = false}) {
  if (path.startsWith('assets/')) return path;
  final incoming = safeIncomingPhoto(path);
  if (incoming != null) return incoming;
  final normal = path.replaceAll('\\', '/');
  if (normal.split('/').contains('..')) return null;
  final docs = documentsDir.replaceAll('\\', '/').toLowerCase();
  if (normal.toLowerCase().startsWith('$docs/')) return path;
  // A drive letter is one character; a scheme has more.
  if (_scheme.hasMatch(normal) || normal.startsWith('//')) return null;
  return foreign && !normal.contains('/images/') ? null : path;
}
