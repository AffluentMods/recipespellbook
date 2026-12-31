import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/services/update_check_service.dart';
import 'package:recipespellbook/services/update_manifest.dart';

const _validSha =
    'abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789';

Future<({SimpleKeyPair keyPair, String publicKeyBase64})> _newKeyPair() async {
  final kp = await Ed25519().newKeyPair();
  final pub = await kp.extractPublicKey();
  return (keyPair: kp, publicKeyBase64: base64.encode(pub.bytes));
}

Future<Map<String, Object?>> _signedManifest(
  Map<String, Object?> raw,
  SimpleKeyPair keyPair,
) async {
  final sig = await Ed25519().sign(canonicalManifestBytes(raw), keyPair: keyPair);
  return {...raw, 'signature': base64.encode(sig.bytes)};
}

void main() {
  group('version and release comparisons', () {
    test('compareVersions handles core versions, missing parts, and prereleases', () {
      expect(compareVersions('2.8.0', '2.9.0'), lessThan(0));
      expect(compareVersions('2.9', '2.9.0'), 0);
      expect(compareVersions('2.9.0+79', '2.9.0+99'), 0);
      expect(compareVersions('2.9.0-rc.2', '2.9.0-rc.10'), lessThan(0));
      expect(compareVersions('2.9.0-beta', '2.9.0-rc.1'), lessThan(0));
      expect(compareVersions('2.9.0-rc.1', '2.9.0'), lessThan(0));
      expect(compareVersions('2.9.0', '2.9.0-rc.1'), greaterThan(0));
      expect(compareVersions('2.10.0', '2.9.9'), greaterThan(0));
    });

    test('compareReleases uses build number only when versions match and both known', () {
      expect(compareReleases('2.9.0', 81, '2.9.0', 80), greaterThan(0));
      expect(compareReleases('2.9.0', 80, '2.9.0', 80), 0);
      expect(compareReleases('2.9.0', 79, '2.9.0', 80), lessThan(0));
      expect(compareReleases('2.9.0', 81, '2.9.0', null), 0);
      expect(compareReleases('2.9.0', null, '2.9.0', 80), 0);
      expect(compareReleases('2.10.0', 1, '2.9.0', 999), greaterThan(0));
    });

    test('sameRelease and isMajorUpdate', () {
      final pkg = UpdatePackage(
        url: Uri.parse('https://recipespellbook.app/downloads/a.exe'),
        sha256: _validSha,
        size: 10,
      );
      final a = UpdateInfo(
        version: '2.9.0',
        build: 80,
        downloadUrl: 'https://recipespellbook.app/download',
        package: pkg,
      );
      final b = UpdateInfo(
        version: '2.9.0',
        build: 80,
        downloadUrl: 'https://recipespellbook.app/download',
        package: pkg,
      );
      final c = UpdateInfo(
        version: '2.9.0',
        build: 81,
        downloadUrl: 'https://recipespellbook.app/download',
        package: pkg,
      );
      expect(sameRelease(a, b), isTrue);
      expect(sameRelease(a, c), isFalse);
      expect(isMajorUpdate('2.9.0', '3.0.0'), isTrue);
      expect(isMajorUpdate('2.9.0', '2.10.0'), isFalse);
    });
  });

  group('build-time manifest URL validation', () {
    test('accepts live manifest path and /downloads/*.json only', () {
      expect(
        isAllowedManifestUrl(Uri.parse('https://recipespellbook.app/app/latest.json')),
        isTrue,
      );
      expect(
        isAllowedManifestUrl(
          Uri.parse('https://recipespellbook.app/downloads/test-2.9.json'),
        ),
        isTrue,
      );
      expect(
        updateManifestUrlFor('https://recipespellbook.app/downloads/test.json'),
        'https://recipespellbook.app/downloads/test.json',
      );
    });

    test('rejects disallowed manifest URLs and falls back to live manifest', () {
      final bad = [
        'http://recipespellbook.app/app/latest.json',
        'https://evil.example/app/latest.json',
        'https://recipespellbook.app/downloads/Setup.exe',
        'https://recipespellbook.app/downloads/test.json?x=1',
        'https://recipespellbook.app/downloads/test.json#top',
        'https://recipespellbook.app:8443/app/latest.json',
        'https://recipespellbook.app/other/test.json',
        'https://recipespellbook.app/downloads/..test.json',
      ];
      for (final raw in bad) {
        expect(isAllowedManifestUrl(Uri.parse(raw)), isFalse, reason: raw);
        expect(updateManifestUrlFor(raw), kUpdateManifestUrl, reason: raw);
      }
    });
  });

  group('UpdateCheckService guards and verification', () {
    test('storeBuild makes zero network calls', () async {
      var hits = 0;
      final client = MockClient((req) async {
        hits++;
        return http.Response('{}', 200);
      });
      final service = UpdateCheckService(
        client: client,
        storeBuild: true,
        operatingSystem: 'windows',
        runningInfo: () async => (version: '2.8.0', build: 79),
      );
      expect(service.checksForUpdates, isFalse);
      final outcome = await service.checkNow();
      expect(outcome, isA<UpdateCheckFailed>());
      expect((outcome as UpdateCheckFailed).refused, isFalse);
      expect(hits, 0);
    });

    test('mobile and web OSes make zero network calls', () async {
      for (final os in const ['android', 'ios', 'web']) {
        var hits = 0;
        final client = MockClient((req) async {
          hits++;
          return http.Response('{}', 200);
        });
        final service = UpdateCheckService(
          client: client,
          storeBuild: false,
          operatingSystem: os,
          runningInfo: () async => (version: '2.8.0', build: 79),
        );
        expect(service.checksForUpdates, isFalse, reason: os);
        final outcome = await service.checkNow();
        expect(outcome, isA<UpdateCheckFailed>());
        expect(hits, 0, reason: os);
      }
    });

    test('returns UpdateAvailable for validly signed newer release with zero telemetry', () async {
      final kp = await _newKeyPair();
      final body = await _signedManifest(
        {
          'version': '2.9.0',
          'build': 80,
          'url': 'https://recipespellbook.app/download',
          'notes': 'Desktop updater',
          'critical': true,
          'platforms': {
            'windows': {
              'url': 'https://recipespellbook.app/downloads/RecipeSpellbook-2.9.0-Setup.exe',
              'sha256': _validSha,
              'size': 25000000,
            },
          },
        },
        kp.keyPair,
      );

      http.Request? captured;
      final client = MockClient((req) async {
        captured = req;
        return http.Response(jsonEncode(body), 200);
      });
      final service = UpdateCheckService(
        client: client,
        storeBuild: false,
        operatingSystem: 'windows',
        platform: UpdatePlatform.windows,
        trustedKeys: [kp.publicKeyBase64],
        runningInfo: () async => (version: '2.8.0', build: 79),
      );

      final outcome = await service.checkNow();
      expect(outcome, isA<UpdateAvailable>());
      final info = (outcome as UpdateAvailable).info;
      expect(info.version, '2.9.0');
      expect(info.build, 80);
      expect(info.critical, isTrue);
      expect(info.notes, 'Desktop updater');
      expect(info.package, isNotNull);
      expect(info.package!.size, 25000000);

      // Zero telemetry check: plain GET, Accept header only, no query params.
      expect(captured!.method, 'GET');
      expect(captured!.url.hasQuery, isFalse);
      expect(captured!.headers, equals({'Accept': 'application/json'}));
    });

    test('replaces foreign release page url with kUpdateDownloadFallback', () async {
      final kp = await _newKeyPair();
      final body = await _signedManifest(
        {
          'version': '2.9.0',
          'build': 80,
          'url': 'https://evil.example/phish',
        },
        kp.keyPair,
      );
      final service = UpdateCheckService(
        client: MockClient((_) async => http.Response(jsonEncode(body), 200)),
        storeBuild: false,
        operatingSystem: 'windows',
        platform: UpdatePlatform.windows,
        trustedKeys: [kp.publicKeyBase64],
        runningInfo: () async => (version: '2.8.0', build: 79),
      );

      final outcome = await service.checkNow();
      expect(outcome, isA<UpdateAvailable>());
      expect((outcome as UpdateAvailable).info.downloadUrl, kUpdateDownloadFallback);
    });

    test('refuses unsigned or tampered newer manifest with refused=true', () async {
      final kp = await _newKeyPair();
      final unsigned = {'version': '2.9.0', 'build': 80};
      final unsignedService = UpdateCheckService(
        client: MockClient((_) async => http.Response(jsonEncode(unsigned), 200)),
        storeBuild: false,
        operatingSystem: 'windows',
        platform: UpdatePlatform.windows,
        trustedKeys: [kp.publicKeyBase64],
        runningInfo: () async => (version: '2.8.0', build: 79),
      );
      final res1 = await unsignedService.checkNow();
      expect(res1, isA<UpdateCheckFailed>());
      expect((res1 as UpdateCheckFailed).refused, isTrue);

      final signed = await _signedManifest(unsigned, kp.keyPair);
      final tampered = {...signed, 'notes': 'injected'};
      final tamperedService = UpdateCheckService(
        client: MockClient((_) async => http.Response(jsonEncode(tampered), 200)),
        storeBuild: false,
        operatingSystem: 'windows',
        platform: UpdatePlatform.windows,
        trustedKeys: [kp.publicKeyBase64],
        runningInfo: () async => (version: '2.8.0', build: 79),
      );
      final res2 = await tamperedService.checkNow();
      expect(res2, isA<UpdateCheckFailed>());
      expect((res2 as UpdateCheckFailed).refused, isTrue);
    });

    test('returns UpdateCheckUpToDate on same version or downgrade (no downgrade offered)', () async {
      final kp = await _newKeyPair();
      for (final ver in const ['2.8.0', '2.7.1']) {
        final service = UpdateCheckService(
          client: MockClient(
            (_) async => http.Response(jsonEncode({'version': ver, 'build': 79}), 200),
          ),
          storeBuild: false,
          operatingSystem: 'windows',
          platform: UpdatePlatform.windows,
          trustedKeys: [kp.publicKeyBase64],
          runningInfo: () async => (version: '2.8.0', build: 79),
        );
        final res = await service.checkNow();
        expect(res, isA<UpdateCheckUpToDate>(), reason: ver);
      }
    });

    test('upgrades same version when signed manifest has higher build number', () async {
      final kp = await _newKeyPair();
      final body = await _signedManifest({'version': '2.9.0', 'build': 81}, kp.keyPair);
      final service = UpdateCheckService(
        client: MockClient((_) async => http.Response(jsonEncode(body), 200)),
        storeBuild: false,
        operatingSystem: 'linux',
        platform: UpdatePlatform.linux,
        trustedKeys: [kp.publicKeyBase64],
        runningInfo: () async => (version: '2.9.0', build: 80),
      );
      final res = await service.checkNow();
      expect(res, isA<UpdateAvailable>());
      expect((res as UpdateAvailable).info.build, 81);
    });

    test('rejects oversized manifest response (>64 KiB) and handles timeout', () async {
      final kp = await _newKeyPair();
      final huge = Uint8List(kUpdateManifestMaxBytes + 1);
      final oversizedService = UpdateCheckService(
        client: MockClient((_) async => http.Response.bytes(huge, 200)),
        storeBuild: false,
        operatingSystem: 'windows',
        platform: UpdatePlatform.windows,
        trustedKeys: [kp.publicKeyBase64],
        runningInfo: () async => (version: '2.8.0', build: 79),
      );
      final res1 = await oversizedService.checkNow();
      expect(res1, isA<UpdateCheckFailed>());
      expect((res1 as UpdateCheckFailed).refused, isFalse);

      final slowService = UpdateCheckService(
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          return http.Response('{}', 200);
        }),
        storeBuild: false,
        operatingSystem: 'windows',
        platform: UpdatePlatform.windows,
        trustedKeys: [kp.publicKeyBase64],
        runningInfo: () async => (version: '2.8.0', build: 79),
        timeout: const Duration(milliseconds: 30),
      );
      final res2 = await slowService.checkNow();
      expect(res2, isA<UpdateCheckFailed>());
      expect((res2 as UpdateCheckFailed).refused, isFalse);
    });

    test('refuses redirect to foreign host and follows allowed manifest redirect', () async {
      final kp = await _newKeyPair();
      final body = await _signedManifest({'version': '2.9.0', 'build': 80}, kp.keyPair);

      final foreignService = UpdateCheckService(
        client: MockClient(
          (_) async => http.Response(
            '',
            302,
            headers: {'location': 'https://evil.example/app/latest.json'},
          ),
        ),
        storeBuild: false,
        operatingSystem: 'windows',
        platform: UpdatePlatform.windows,
        trustedKeys: [kp.publicKeyBase64],
        runningInfo: () async => (version: '2.8.0', build: 79),
      );
      expect(await foreignService.checkNow(), isA<UpdateCheckFailed>());

      var hop = 0;
      final allowedService = UpdateCheckService(
        client: MockClient((req) async {
          hop++;
          if (hop == 1) {
            return http.Response(
              '',
              302,
              headers: {
                'location': 'https://recipespellbook.app/downloads/latest-2.9.json',
              },
            );
          }
          return http.Response(jsonEncode(body), 200);
        }),
        storeBuild: false,
        operatingSystem: 'windows',
        platform: UpdatePlatform.windows,
        trustedKeys: [kp.publicKeyBase64],
        runningInfo: () async => (version: '2.8.0', build: 79),
      );
      final ok = await allowedService.checkNow();
      expect(ok, isA<UpdateAvailable>());
      expect(hop, 2);
    });

    test('carries signedManifest on UpdateInfo and re-verifies with verifyAndParseSignedManifest', () async {
      final kp = await _newKeyPair();
      final other = await _newKeyPair();
      final body = await _signedManifest(
        {
          'version': '2.9.0',
          'build': 80,
          'url': 'https://recipespellbook.app/download',
          'platforms': {
            'windows': {
              'url': 'https://recipespellbook.app/downloads/RecipeSpellbook-2.9.0-Setup.exe',
              'sha256': _validSha,
              'size': 25000000,
            },
          },
        },
        kp.keyPair,
      );
      final service = UpdateCheckService(
        client: MockClient((_) async => http.Response(jsonEncode(body), 200)),
        storeBuild: false,
        operatingSystem: 'windows',
        platform: UpdatePlatform.windows,
        trustedKeys: [kp.publicKeyBase64],
        runningInfo: () async => (version: '2.8.0', build: 79),
      );

      final outcome = await service.checkNow();
      expect(outcome, isA<UpdateAvailable>());
      final info = (outcome as UpdateAvailable).info;
      expect(info.signedManifest, isNotNull);

      final reparsed = await verifyAndParseSignedManifest(
        info.signedManifest!,
        platform: UpdatePlatform.windows,
        trustedKeys: [kp.publicKeyBase64],
      );
      expect(reparsed, isNotNull);
      expect(sameRelease(reparsed!, info), isTrue);

      // Wrong key or tampered manifest is rejected.
      expect(
        await verifyAndParseSignedManifest(
          info.signedManifest!,
          platform: UpdatePlatform.windows,
          trustedKeys: [other.publicKeyBase64],
        ),
        isNull,
      );
      final tampered = Map<String, Object?>.of(info.signedManifest!)
        ..['version'] = '2.9.9';
      expect(
        await verifyAndParseSignedManifest(
          tampered,
          platform: UpdatePlatform.windows,
          trustedKeys: [kp.publicKeyBase64],
        ),
        isNull,
      );
    });
  });
}
