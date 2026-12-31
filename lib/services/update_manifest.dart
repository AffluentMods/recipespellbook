/// Trust model and canonical signing for Recipe Spellbook desktop updates.
///
/// The website serves one static JSON manifest at
/// `https://recipespellbook.app/app/latest.json`:
///
/// ```json
/// {
///   "version": "2.9.0", "build": 80,
///   "url": "https://recipespellbook.app/download",
///   "notes": "...", "critical": false,
///   "platforms": {
///     "windows": {"url": "https://recipespellbook.app/downloads/RecipeSpellbook-2.9.0-Setup.exe", "sha256": "<64 hex>", "size": 22123456},
///     "linux":   {"url": "https://recipespellbook.app/downloads/RecipeSpellbook-2.9.0-linux-x64.tar.gz", "sha256": "...", "size": 21000000},
///     "macos":   {"url": "https://recipespellbook.app/downloads/RecipeSpellbook-2.9.0.dmg", "sha256": "...", "size": 25000000}
///   },
///   "signature": "<base64 Ed25519 signature>"
/// }
/// ```
///
/// The Ed25519 signature covers the UTF-8 bytes of [kUpdateSignaturePrefix]
/// followed by [canonicalManifestBytes]: every key except `signature`, object
/// keys sorted by UTF-16 code units at every level, no whitespace, and whole
/// integers only. The signature is checked over the parsed values re-encoded
/// in canonical form so ambiguous JSON cannot bypass verification.
library;

import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Build-time host for update manifests and release downloads.
const String _kRsbUpdateHost = String.fromEnvironment(
  'RSB_UPDATE_HOST',
  defaultValue: 'recipespellbook.app',
);

/// Primary Ed25519 release signing public key (raw 32 bytes, base64).
const String _kRsbUpdateKey = String.fromEnvironment(
  'RSB_UPDATE_KEY',
  defaultValue: 'GjX3SJvKVo7VLGbcVIIENc2Y4AO0eoS6adkLUqbeV9o=',
);

/// Optional secondary Ed25519 release signing public key for key rotation.
const String _kRsbUpdateKey2 = String.fromEnvironment(
  'RSB_UPDATE_KEY_2',
  defaultValue: '',
);

/// Release public keys (raw Ed25519, base64). A manifest signed by any key
/// in this list is trusted.
List<String> get kUpdateSigningPublicKeys => [
      if (_kRsbUpdateKey.trim().isNotEmpty) _kRsbUpdateKey.trim(),
      if (_kRsbUpdateKey2.trim().isNotEmpty) _kRsbUpdateKey2.trim(),
    ];

/// Domain-separation prefix for Recipe Spellbook manifest signatures.
const String kUpdateSignaturePrefix = 'Recipe Spellbook update manifest v1\n';

/// Host release downloads and manifests are served from.
String get kUpdateDownloadHost => _kRsbUpdateHost.trim().toLowerCase();

/// Whether this build has an update host and at least one signing public key.
bool get updaterSetUp =>
    kUpdateDownloadHost.isNotEmpty && kUpdateSigningPublicKeys.isNotEmpty;

/// Path prefix on [kUpdateDownloadHost] for release artifacts.
const String kUpdateDownloadPath = '/downloads/';

/// Maximum allowed size of an update artifact (1 GiB).
const int kUpdateMaxSize = 1024 * 1024 * 1024;

/// Desktop platforms that support self-updating.
enum UpdatePlatform {
  windows,
  linux,
  macos;

  /// The current desktop platform, or null on mobile and web.
  static UpdatePlatform? get current {
    if (kIsWeb) return null;
    if (Platform.isWindows) return UpdatePlatform.windows;
    if (Platform.isLinux) return UpdatePlatform.linux;
    if (Platform.isMacOS) return UpdatePlatform.macos;
    return null;
  }
}

/// One platform's downloadable artifact named in a signed manifest.
class UpdatePackage {
  const UpdatePackage({
    required this.url,
    required this.sha256,
    required this.size,
  });

  final Uri url;

  /// Lower-case hex SHA-256 digest, 64 characters.
  final String sha256;

  /// Exact byte length of the artifact.
  final int size;

  /// File name at the end of [url].
  String get fileName =>
      url.pathSegments.isEmpty ? 'update' : url.pathSegments.last;

  /// Parses [raw] as a validated [UpdatePackage], or returns null if any field
  /// fails validation.
  static UpdatePackage? parse(Object? raw) {
    if (raw is! Map) return null;
    final url = raw['url'];
    final sha = raw['sha256'];
    final size = raw['size'];
    if (url is! String || sha is! String || size is! int) return null;
    final uri = Uri.tryParse(url);
    if (uri == null || !isAllowedDownloadUrl(uri)) return null;
    final hex = sha.toLowerCase();
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(hex)) return null;
    if (size <= 0 || size > kUpdateMaxSize) return null;
    return UpdatePackage(url: uri, sha256: hex, size: size);
  }
}

/// Whether [url] is an allowed release download URL: HTTPS on
/// [kUpdateDownloadHost], under [kUpdateDownloadPath], with no userinfo, no
/// non-default port, no query, no fragment, and a safe flat file name.
bool isAllowedDownloadUrl(Uri url) {
  if (url.scheme != 'https') return false;
  final host = kUpdateDownloadHost;
  if (host.isEmpty || url.host.toLowerCase() != host) return false;
  if (url.userInfo.isNotEmpty) return false;
  if (url.hasPort && url.port != 443) return false;
  if (url.hasQuery || url.hasFragment) return false;
  final path = url.path;
  if (!path.startsWith(kUpdateDownloadPath)) return false;
  final name = path.substring(kUpdateDownloadPath.length);
  return RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]*$').hasMatch(name) &&
      !name.contains('..');
}

/// Whether [url] is an allowed release page URL on [kUpdateDownloadHost].
bool isAllowedReleasePage(Uri url) {
  final host = kUpdateDownloadHost;
  return url.scheme == 'https' &&
      host.isNotEmpty &&
      url.host.toLowerCase() == host &&
      url.userInfo.isEmpty &&
      (!url.hasPort || url.port == 443);
}

/// Canonical UTF-8 bytes signed for [manifest]: [kUpdateSignaturePrefix]
/// followed by canonical JSON (excluding `signature`, keys sorted by UTF-16
/// code units at every level, no whitespace, whole ints only).
///
/// Throws [FormatException] if [manifest] contains a non-integer number, a
/// non-string map key, or any value that is not valid canonical JSON.
Uint8List canonicalManifestBytes(Map<String, Object?> manifest) {
  final rest = Map<String, Object?>.of(manifest)..remove('signature');
  return Uint8List.fromList(
    utf8.encode(kUpdateSignaturePrefix + _canonical(rest)),
  );
}

String _canonical(Object? v) {
  if (v == null || v is bool || v is String) return jsonEncode(v);
  if (v is int) return '$v';
  if (v is List) return '[${v.map(_canonical).join(',')}]';
  if (v is Map) {
    final keys = <String>[];
    for (final k in v.keys) {
      if (k is! String) {
        throw FormatException(
          'The update manifest holds a non-string key: $k',
        );
      }
      keys.add(k);
    }
    // Dart String.compareTo compares by UTF-16 code units.
    keys.sort();
    return '{${keys.map((k) => '${jsonEncode(k)}:${_canonical(v[k])}').join(',')}}';
  }
  throw FormatException(
    'The update manifest holds a value that is not signed: $v',
  );
}

/// Result of checking a manifest's Ed25519 signature.
enum ManifestSignature {
  /// Signature verified against one of the trusted public keys.
  good,

  /// Manifest has no `signature` field.
  missing,

  /// Signature is malformed, fails verification, or manifest cannot be
  /// canonicalized.
  bad,
}

/// Verifies [manifest]'s `signature` against [trustedKeys] (defaults to
/// [kUpdateSigningPublicKeys]).
Future<ManifestSignature> verifyManifestSignature(
  Map<String, Object?> manifest, {
  List<String>? trustedKeys,
}) async {
  trustedKeys ??= kUpdateSigningPublicKeys;
  final raw = manifest['signature'];
  if (raw == null) return ManifestSignature.missing;
  if (raw is! String || raw.isEmpty) return ManifestSignature.bad;

  final List<int> sig;
  final Uint8List bytes;
  try {
    sig = base64.decode(raw);
    bytes = canonicalManifestBytes(manifest);
  } on FormatException {
    return ManifestSignature.bad;
  }
  if (sig.length != 64) return ManifestSignature.bad;

  final ed = Ed25519();
  for (final key in trustedKeys) {
    final List<int> pub;
    try {
      pub = base64.decode(key);
    } on FormatException {
      continue;
    }
    if (pub.length != 32) continue;
    final ok = await ed.verify(
      bytes,
      signature: Signature(
        sig,
        publicKey: SimplePublicKey(pub, type: KeyPairType.ed25519),
      ),
    );
    if (ok) return ManifestSignature.good;
  }
  return ManifestSignature.bad;
}
