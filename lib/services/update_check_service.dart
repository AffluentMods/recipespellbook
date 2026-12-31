import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'update_manifest.dart';

/// Live manifest URL served by the website.
///
/// The client fetches this static file with a plain GET (no version, no id,
/// no telemetry) and compares versions locally.
String get kUpdateManifestUrl => kUpdateDownloadHost.isEmpty
    ? ''
    : 'https://$kUpdateDownloadHost/app/latest.json';

/// Optional build-time-only test manifest override set via
/// `--dart-define=RSB_UPDATE_MANIFEST_URL=https://recipespellbook.app/downloads/<name>.json`.
///
/// Ignored unless it satisfies [isAllowedManifestUrl]. Still requires a valid
/// release signature and download URLs under `/downloads/`.
const String kUpdateManifestUrlFromBuild = String.fromEnvironment(
  'RSB_UPDATE_MANIFEST_URL',
);

/// Manifest URL active in this build.
String get kBuildUpdateManifestUrl =>
    updateManifestUrlFor(kUpdateManifestUrlFromBuild);

/// Resolves [fromBuild] to an allowed manifest URL, falling back to
/// [kUpdateManifestUrl] if empty or disallowed.
String updateManifestUrlFor(String fromBuild) {
  if (fromBuild.isEmpty) return kUpdateManifestUrl;
  final uri = Uri.tryParse(fromBuild.trim());
  return uri != null && isAllowedManifestUrl(uri)
      ? uri.toString()
      : kUpdateManifestUrl;
}

/// Whether [url] is an allowed manifest URL: HTTPS on [kUpdateDownloadHost],
/// no userinfo, no custom port, no query/fragment, and either the live
/// manifest path (`/app/latest.json`) or a `.json` file under `/downloads/`.
bool isAllowedManifestUrl(Uri url) {
  final host = kUpdateDownloadHost;
  if (host.isEmpty) return false;
  if (url.scheme != 'https' || url.host.toLowerCase() != host) return false;
  if (url.userInfo.isNotEmpty || (url.hasPort && url.port != 443)) {
    return false;
  }
  if (url.hasQuery || url.hasFragment) return false;
  if (url.path == Uri.parse(kUpdateManifestUrl).path) return true;
  return isAllowedDownloadUrl(url) && url.path.toLowerCase().endsWith('.json');
}

/// Fallback release download page when the manifest omits or supplies an
/// unallowed `url`.
String get kUpdateDownloadFallback => kUpdateDownloadHost.isEmpty
    ? ''
    : 'https://$kUpdateDownloadHost/download';

/// Whether this build is a Microsoft Store MSIX package, compiled with
/// `--dart-define=RSB_STORE=true`. Store builds never check the website.
const bool kStoreBuild = bool.fromEnvironment('RSB_STORE');

/// Maximum response body size for a manifest fetch (64 KiB).
const int kUpdateManifestMaxBytes = 64 * 1024;

/// A newer release offered to the user.
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.downloadUrl,
    this.build,
    this.notes,
    this.critical = false,
    this.package,
    this.signedManifest,
  });

  final String version;

  /// Allowed release page URL on [kUpdateDownloadHost].
  final String downloadUrl;
  final int? build;
  final String? notes;

  /// Whether the manifest flagged this release as critical/important.
  final bool critical;

  /// Signed downloadable artifact for the current desktop platform, or null.
  final UpdatePackage? package;

  /// Verified raw signed manifest map carried for re-verification on restore.
  final Map<String, Object?>? signedManifest;
}

/// Result of checking for updates.
sealed class UpdateCheckOutcome {
  const UpdateCheckOutcome();
}

/// A newer signed release is available.
class UpdateAvailable extends UpdateCheckOutcome {
  const UpdateAvailable(this.info);
  final UpdateInfo info;
}

/// Running version is up to date (or newer than the manifest).
class UpdateCheckUpToDate extends UpdateCheckOutcome {
  const UpdateCheckUpToDate(this.current);

  /// The running version, e.g. "2.9.0".
  final String current;
}

/// Update check could not complete, is unsupported, or refused an untrusted
/// manifest ([refused] == true).
class UpdateCheckFailed extends UpdateCheckOutcome {
  const UpdateCheckFailed({this.refused = false});

  /// True when the manifest claimed a newer release but lacked a valid
  /// Ed25519 signature.
  final bool refused;
}

/// Checks a static signed manifest for newer Recipe Spellbook desktop releases.
class UpdateCheckService {
  UpdateCheckService({
    http.Client? client,
    String? manifestUrl,
    bool storeBuild = kStoreBuild,
    List<String>? trustedKeys,
    UpdatePlatform? platform,
    String? operatingSystem,
    Future<({String version, int? build})> Function()? runningInfo,
    Duration timeout = const Duration(seconds: 6),
  })  : _client = client ?? http.Client(),
        _manifestUrl = manifestUrl ?? kBuildUpdateManifestUrl,
        _storeBuild = storeBuild,
        _trustedKeys = trustedKeys ?? kUpdateSigningPublicKeys,
        _platform = platform ?? UpdatePlatform.current,
        _operatingSystem =
            operatingSystem ?? (kIsWeb ? 'web' : Platform.operatingSystem),
        _runningInfo = runningInfo ?? _defaultRunningInfo,
        _timeout = timeout;

  final http.Client _client;
  final String _manifestUrl;
  final bool _storeBuild;
  final List<String> _trustedKeys;
  final UpdatePlatform? _platform;
  final String _operatingSystem;
  final Future<({String version, int? build})> Function() _runningInfo;
  final Duration _timeout;

  static Future<({String version, int? build})> _defaultRunningInfo() async {
    final info = await PackageInfo.fromPlatform();
    return (
      version: info.version,
      build: int.tryParse(info.buildNumber.trim()),
    );
  }

  /// Manifest URL this instance reads.
  String get manifestUrl => _manifestUrl;

  /// Whether manual update checks are supported on this build and platform.
  static bool get manualCheckSupported =>
      updaterSetUp && manualCheckSupportedIn(storeBuild: kStoreBuild);

  /// Whether manual checks are supported for a build with [storeBuild].
  static bool manualCheckSupportedIn({required bool storeBuild}) {
    if (storeBuild || kIsWeb) return false;
    return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
  }

  /// Whether this instance performs update checks at all.
  bool get checksForUpdates =>
      checksOn(_operatingSystem, storeBuild: _storeBuild) &&
      _manifestUrl.isNotEmpty &&
      _trustedKeys.isNotEmpty;

  /// Whether [os] (matching [Platform.operatingSystem]) checks for updates
  /// when [storeBuild] is false.
  static bool checksOn(String os, {required bool storeBuild}) =>
      !storeBuild && (os == 'windows' || os == 'macos' || os == 'linux');

  /// Returns [UpdateInfo] if a signed newer release exists, else null.
  /// Never throws.
  Future<UpdateInfo?> check() async {
    final outcome = await checkNow();
    return outcome is UpdateAvailable ? outcome.info : null;
  }

  /// Performs an update check and returns a typed [UpdateCheckOutcome].
  /// Never throws and makes zero network requests when [!checksForUpdates].
  Future<UpdateCheckOutcome> checkNow() async {
    if (!checksForUpdates) return const UpdateCheckFailed();
    try {
      final running = await _runningInfo();
      final current = running.version;
      final currentBuild = running.build;

      // Zero telemetry: plain GET with only Accept header, no off-host
      // redirects, and a streaming 64 KiB cap.
      final bodyBytes = await _fetchManifest(Uri.parse(_manifestUrl));
      if (bodyBytes == null) return const UpdateCheckFailed();

      final decoded = jsonDecode(utf8.decode(bodyBytes));
      if (decoded is! Map<String, Object?>) return const UpdateCheckFailed();

      final latest = decoded['version'];
      if (latest is! String || latest.isEmpty) return const UpdateCheckFailed();
      final latestBuild =
          decoded['build'] is int ? decoded['build'] as int : null;

      // Never offer downgrades or same-release re-installs.
      if (compareReleases(latest, latestBuild, current, currentBuild) <= 0) {
        return UpdateCheckUpToDate(current);
      }

      // Newer release must carry a valid Ed25519 signature.
      final signature = await verifyManifestSignature(
        decoded,
        trustedKeys: _trustedKeys,
      );
      if (signature != ManifestSignature.good) {
        debugPrint(
          'Update manifest for $latest refused: signature ${signature.name}',
        );
        return const UpdateCheckFailed(refused: true);
      }

      final rawUrl = decoded['url'];
      final page = rawUrl is String ? Uri.tryParse(rawUrl) : null;
      final url = page != null && isAllowedReleasePage(page)
          ? rawUrl as String
          : kUpdateDownloadFallback;

      final platforms = decoded['platforms'];
      final package = _platform != null && platforms is Map
          ? UpdatePackage.parse(platforms[_platform.name])
          : null;

      return UpdateAvailable(
        UpdateInfo(
          version: latest,
          downloadUrl: url,
          build: latestBuild,
          notes: decoded['notes'] is String &&
                  (decoded['notes'] as String).isNotEmpty
              ? decoded['notes'] as String
              : null,
          critical: decoded['critical'] == true,
          package: package,
          signedManifest: Map<String, Object?>.of(decoded),
        ),
      );
    } catch (e) {
      debugPrint('Update check skipped: $e');
      return const UpdateCheckFailed();
    }
  }

  Future<Uint8List?> _fetchManifest(Uri initialUrl) async {
    var at = initialUrl;
    for (var hop = 0; hop < 4; hop++) {
      final req = http.Request('GET', at)
        ..followRedirects = false
        ..headers['Accept'] = 'application/json';
      final resp = await _client.send(req).timeout(_timeout);
      final code = resp.statusCode;
      if (code >= 300 && code < 400) {
        final loc = resp.headers['location'];
        await resp.stream.drain<void>().timeout(_timeout);
        final next = loc == null ? null : at.resolve(loc);
        if (next == null || !isAllowedManifestUrl(next)) return null;
        at = next;
        continue;
      }
      if (code != 200) {
        await resp.stream.drain<void>().timeout(_timeout);
        return null;
      }
      final declared = resp.contentLength;
      if (declared != null && declared > kUpdateManifestMaxBytes) {
        await resp.stream.drain<void>().timeout(_timeout);
        return null;
      }
      final builder = BytesBuilder(copy: false);
      await for (final chunk in resp.stream.timeout(_timeout)) {
        if (builder.length + chunk.length > kUpdateManifestMaxBytes) {
          return null;
        }
        builder.add(chunk);
      }
      return builder.takeBytes();
    }
    return null;
  }

  void dispose() => _client.close();
}

/// Compares two dotted version strings, e.g. `compareVersions("2.8.0", "2.9.0") < 0`.
///
/// Ignores `+build` suffixes, treats missing trailing numeric parts as 0,
/// treats non-numeric core components as 0, and orders `-prerelease` tags per
/// SemVer (pre-release < final release).
int compareVersions(String a, String b) {
  (List<int>, String?) parts(String v) {
    final plain = v.split('+').first;
    final dash = plain.indexOf('-');
    final core = dash < 0 ? plain : plain.substring(0, dash);
    final pre = dash < 0 ? null : plain.substring(dash + 1).trim();
    return (
      core.split('.').map((p) => int.tryParse(p.trim()) ?? 0).toList(),
      pre,
    );
  }

  final (pa, preA) = parts(a);
  final (pb, preB) = parts(b);
  final n = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < n; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x - y;
  }
  if (preA == preB) return 0;
  if (preA == null) return 1;
  if (preB == null) return -1;
  return _comparePreRelease(preA, preB);
}

int _comparePreRelease(String a, String b) {
  final ia = a.split('.');
  final ib = b.split('.');
  for (var i = 0; i < ia.length && i < ib.length; i++) {
    final na = int.tryParse(ia[i]);
    final nb = int.tryParse(ib[i]);
    final int c;
    if (na != null && nb != null) {
      c = na.compareTo(nb);
    } else if (na != null) {
      c = -1;
    } else if (nb != null) {
      c = 1;
    } else {
      c = ia[i].compareTo(ib[i]);
    }
    if (c != 0) return c;
  }
  return ia.length.compareTo(ib.length);
}

/// Whether [latest] has a higher major version number than [current].
bool isMajorUpdate(String current, String latest) {
  int major(String v) =>
      int.tryParse(v.split('+').first.split('.').first.trim()) ?? 0;
  return major(latest) > major(current);
}

/// Compares two releases by version first ([compareVersions]), then by build
/// number when versions match and both build numbers are known.
int compareReleases(
  String aVersion,
  int? aBuild,
  String bVersion,
  int? bBuild,
) {
  final byVersion = compareVersions(aVersion, bVersion);
  if (byVersion != 0 || aBuild == null || bBuild == null) return byVersion;
  return aBuild.compareTo(bBuild);
}

/// Whether [a] and [b] identify the exact same release (version, build, and
/// package SHA-256).
bool sameRelease(UpdateInfo a, UpdateInfo b) =>
    a.version == b.version &&
    a.build == b.build &&
    a.package?.sha256 == b.package?.sha256;

/// Canonical string key for a release: `"version+build"` or `"version"`.
String releaseKey(String version, int? build) =>
    build == null ? version : '$version+$build';

/// Re-verifies [manifest]'s Ed25519 signature against [trustedKeys] and parses
/// a validated [UpdateInfo] for [platform], or returns null if signature
/// verification or field validation fails.
Future<UpdateInfo?> verifyAndParseSignedManifest(
  Map<String, Object?> manifest, {
  required UpdatePlatform platform,
  List<String>? trustedKeys,
}) async {
  final sig = await verifyManifestSignature(
    manifest,
    trustedKeys: trustedKeys,
  );
  if (sig != ManifestSignature.good) return null;

  final version = manifest['version'];
  if (version is! String || version.isEmpty) return null;
  final build = manifest['build'] is int ? manifest['build'] as int : null;

  final rawUrl = manifest['url'];
  final page = rawUrl is String ? Uri.tryParse(rawUrl) : null;
  final downloadUrl = page != null && isAllowedReleasePage(page)
      ? rawUrl as String
      : kUpdateDownloadFallback;
  if (downloadUrl.isEmpty) return null;

  final platforms = manifest['platforms'];
  final package = platforms is Map
      ? UpdatePackage.parse(platforms[platform.name])
      : null;
  if (package == null) return null;

  return UpdateInfo(
    version: version,
    downloadUrl: downloadUrl,
    build: build,
    notes: manifest['notes'] is String && (manifest['notes'] as String).isNotEmpty
        ? manifest['notes'] as String
        : null,
    critical: manifest['critical'] == true,
    package: package,
    signedManifest: Map<String, Object?>.of(manifest),
  );
}
