import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/services/update_manifest.dart';

Future<({SimpleKeyPair keyPair, String publicKeyBase64})> _newKeyPair() async {
  final ed = Ed25519();
  final keyPair = await ed.newKeyPair();
  final pub = await keyPair.extractPublicKey();
  return (keyPair: keyPair, publicKeyBase64: base64.encode(pub.bytes));
}

Future<Map<String, Object?>> _signManifest(
  Map<String, Object?> manifest,
  SimpleKeyPair keyPair,
) async {
  final bytes = canonicalManifestBytes(manifest);
  final sig = await Ed25519().sign(bytes, keyPair: keyPair);
  return {
    ...manifest,
    'signature': base64.encode(sig.bytes),
  };
}

void main() {
  const validSha =
      '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';

  group('default release config', () {
    test('default host, prefix, and public key format are valid', () {
      expect(kUpdateSignaturePrefix, 'Recipe Spellbook update manifest v1\n');
      expect(kUpdateDownloadHost, 'recipespellbook.app');
      expect(kUpdateDownloadPath, '/downloads/');
      expect(kUpdateMaxSize, 1024 * 1024 * 1024);
      expect(updaterSetUp, isTrue);
      expect(kUpdateSigningPublicKeys, isNotEmpty);
      final rawPub = base64.decode(kUpdateSigningPublicKeys.first);
      expect(rawPub.length, 32);
    });
  });

  group('canonicalManifestBytes', () {
    test('sorts keys recursively by UTF-16 code units and omits signature', () {
      final a = <String, Object?>{
        'signature': 'ignored-sig',
        'version': '2.9.0',
        'build': 80,
        'platforms': {
          'windows': {'size': 123, 'url': 'https://recipespellbook.app/downloads/a.exe', 'sha256': validSha},
          'linux': {'sha256': validSha, 'size': 456, 'url': 'https://recipespellbook.app/downloads/a.tar.gz'},
        },
        'critical': false,
        'notes': 'Line 1',
      };
      final b = <String, Object?>{
        'notes': 'Line 1',
        'critical': false,
        'build': 80,
        'version': '2.9.0',
        'platforms': {
          'linux': {'url': 'https://recipespellbook.app/downloads/a.tar.gz', 'size': 456, 'sha256': validSha},
          'windows': {'sha256': validSha, 'url': 'https://recipespellbook.app/downloads/a.exe', 'size': 123},
        },
      };

      final bytesA = canonicalManifestBytes(a);
      final bytesB = canonicalManifestBytes(b);
      expect(bytesA, equals(bytesB));

      final text = utf8.decode(bytesA);
      expect(text.startsWith(kUpdateSignaturePrefix), isTrue);
      expect(text.contains('signature'), isFalse);
      final jsonPart = text.substring(kUpdateSignaturePrefix.length);
      expect(
        jsonPart,
        '{"build":80,"critical":false,"notes":"Line 1","platforms":{"linux":{"sha256":"$validSha","size":456,"url":"https://recipespellbook.app/downloads/a.tar.gz"},"windows":{"sha256":"$validSha","size":123,"url":"https://recipespellbook.app/downloads/a.exe"}},"version":"2.9.0"}',
      );
    });

    test('rejects floating point numbers', () {
      expect(
        () => canonicalManifestBytes({'version': '2.9.0', 'build': 80.5}),
        throwsFormatException,
      );
    });

    test('rejects non-string nested map keys', () {
      expect(
        () => canonicalManifestBytes({
          'version': '2.9.0',
          'bad': {1: 'x'},
        }),
        throwsFormatException,
      );
    });
  });

  group('verifyManifestSignature', () {
    test('verifies a validly signed manifest and supports key rotation', () async {
      final key1 = await _newKeyPair();
      final key2 = await _newKeyPair();
      final manifest = await _signManifest(
        {
          'version': '2.9.0',
          'build': 80,
          'url': 'https://recipespellbook.app/download',
          'critical': false,
        },
        key2.keyPair,
      );

      final result = await verifyManifestSignature(
        manifest,
        trustedKeys: [key1.publicKeyBase64, key2.publicKeyBase64],
      );
      expect(result, ManifestSignature.good);
    });

    test('detects missing signature', () async {
      final key = await _newKeyPair();
      final result = await verifyManifestSignature(
        {'version': '2.9.0'},
        trustedKeys: [key.publicKeyBase64],
      );
      expect(result, ManifestSignature.missing);
    });

    test('rejects tampered field, wrong key, malformed base64, and wrong length', () async {
      final key = await _newKeyPair();
      final other = await _newKeyPair();
      final signed = await _signManifest(
        {'version': '2.9.0', 'build': 80, 'critical': false},
        key.keyPair,
      );

      final tampered = Map<String, Object?>.of(signed)..['version'] = '2.9.1';
      expect(
        await verifyManifestSignature(tampered, trustedKeys: [key.publicKeyBase64]),
        ManifestSignature.bad,
      );

      expect(
        await verifyManifestSignature(signed, trustedKeys: [other.publicKeyBase64]),
        ManifestSignature.bad,
      );

      expect(
        await verifyManifestSignature(
          {...signed, 'signature': 'not-valid-base64!!!'},
          trustedKeys: [key.publicKeyBase64],
        ),
        ManifestSignature.bad,
      );

      expect(
        await verifyManifestSignature(
          {...signed, 'signature': base64.encode(Uint8List(32))},
          trustedKeys: [key.publicKeyBase64],
        ),
        ManifestSignature.bad,
      );

      expect(
        await verifyManifestSignature(
          {...signed, 'signature': ''},
          trustedKeys: [key.publicKeyBase64],
        ),
        ManifestSignature.bad,
      );
    });

    test('rejects non-canonical values even with signature string present', () async {
      final key = await _newKeyPair();
      final result = await verifyManifestSignature(
        {
          'version': '2.9.0',
          'badFloat': 1.25,
          'signature': base64.encode(Uint8List(64)),
        },
        trustedKeys: [key.publicKeyBase64],
      );
      expect(result, ManifestSignature.bad);
    });
  });

  group('URL and package validation', () {
    test('isAllowedDownloadUrl accepts valid download URLs', () {
      expect(
        isAllowedDownloadUrl(
          Uri.parse('https://recipespellbook.app/downloads/RecipeSpellbook-2.9.0-Setup.exe'),
        ),
        isTrue,
      );
      expect(
        isAllowedDownloadUrl(
          Uri.parse('https://RECIPESPELLBOOK.APP:443/downloads/app_2.9.0.tar.gz'),
        ),
        isTrue,
      );
    });

    test('isAllowedDownloadUrl rejects unsafe schemes, hosts, ports, queries, traversal', () {
      final badUrls = [
        'http://recipespellbook.app/downloads/Setup.exe',
        'https://evil.example/downloads/Setup.exe',
        'https://user@recipespellbook.app/downloads/Setup.exe',
        'https://recipespellbook.app:8443/downloads/Setup.exe',
        'https://recipespellbook.app/downloads/Setup.exe?token=1',
        'https://recipespellbook.app/downloads/Setup.exe#frag',
        'https://recipespellbook.app/other/Setup.exe',
        'https://recipespellbook.app/downloads/sub/Setup.exe',
        'https://recipespellbook.app/downloads/..Setup.exe',
        'https://recipespellbook.app/downloads/a..b.exe',
        'https://recipespellbook.app/downloads/.hidden',
        'https://recipespellbook.app/downloads/',
      ];
      for (final raw in badUrls) {
        expect(isAllowedDownloadUrl(Uri.parse(raw)), isFalse, reason: raw);
      }
    });

    test('isAllowedReleasePage enforces https on update host', () {
      expect(
        isAllowedReleasePage(Uri.parse('https://recipespellbook.app/download')),
        isTrue,
      );
      expect(
        isAllowedReleasePage(Uri.parse('http://recipespellbook.app/download')),
        isFalse,
      );
      expect(
        isAllowedReleasePage(Uri.parse('https://evil.example/download')),
        isFalse,
      );
      expect(
        isAllowedReleasePage(Uri.parse('https://user@recipespellbook.app/download')),
        isFalse,
      );
      expect(
        isAllowedReleasePage(Uri.parse('https://recipespellbook.app:8443/download')),
        isFalse,
      );
    });

    test('UpdatePackage.parse validates url, sha256, and size bounds', () {
      final ok = UpdatePackage.parse({
        'url': 'https://recipespellbook.app/downloads/RecipeSpellbook-2.9.0-Setup.exe',
        'sha256': validSha.toUpperCase(),
        'size': 2048,
      });
      expect(ok, isNotNull);
      expect(ok!.sha256, validSha);
      expect(ok.fileName, 'RecipeSpellbook-2.9.0-Setup.exe');

      expect(
        UpdatePackage.parse({
          'url': 'https://recipespellbook.app/downloads/Setup.exe',
          'sha256': 'abc',
          'size': 100,
        }),
        isNull,
      );
      expect(
        UpdatePackage.parse({
          'url': 'https://recipespellbook.app/downloads/Setup.exe',
          'sha256': validSha,
          'size': 0,
        }),
        isNull,
      );
      expect(
        UpdatePackage.parse({
          'url': 'https://recipespellbook.app/downloads/Setup.exe',
          'sha256': validSha,
          'size': kUpdateMaxSize + 1,
        }),
        isNull,
      );
      expect(
        UpdatePackage.parse({
          'url': 'https://recipespellbook.app/downloads/Setup.exe',
          'sha256': validSha,
          'size': 100.5,
        }),
        isNull,
      );
    });
  });
}
