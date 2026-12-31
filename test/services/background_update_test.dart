import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:recipespellbook/services/app_updater.dart';
import 'package:recipespellbook/services/background_update.dart';
import 'package:recipespellbook/services/update_check_service.dart';
import 'package:recipespellbook/services/update_manifest.dart';

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this._handler);
  final Future<http.StreamedResponse> Function(http.BaseRequest request) _handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) => _handler(request);
}

class _FakeProcess implements Process {
  @override
  int get pid => 5150;
  @override
  Future<int> get exitCode => Future.value(0);
  @override
  Stream<List<int>> get stdout => const Stream.empty();
  @override
  Stream<List<int>> get stderr => const Stream.empty();
  @override
  IOSink get stdin => throw UnimplementedError();
  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) => true;
}

Future<({SimpleKeyPair keyPair, String publicKeyBase64})> _newKeyPair() async {
  final kp = await Ed25519().newKeyPair();
  final pub = await kp.extractPublicKey();
  return (keyPair: kp, publicKeyBase64: base64.encode(pub.bytes));
}

Future<UpdateInfo> _signedRelease(
  String version,
  int build,
  Uint8List bytes,
  SimpleKeyPair keyPair,
) async {
  final sha = crypto.sha256.convert(bytes).toString();
  final url =
      'https://recipespellbook.app/downloads/RecipeSpellbook-$version-Setup.exe';
  final raw = <String, Object?>{
    'version': version,
    'build': build,
    'url': 'https://recipespellbook.app/download',
    'critical': false,
    'platforms': {
      'windows': {
        'url': url,
        'sha256': sha,
        'size': bytes.length,
      },
    },
  };
  final sig = await Ed25519().sign(canonicalManifestBytes(raw), keyPair: keyPair);
  final signed = {...raw, 'signature': base64.encode(sig.bytes)};
  return UpdateInfo(
    version: version,
    build: build,
    downloadUrl: 'https://recipespellbook.app/download',
    package: UpdatePackage(
      url: Uri.parse(url),
      sha256: sha,
      size: bytes.length,
    ),
    signedManifest: signed,
  );
}

void main() {
  late Directory temp;
  late Directory root;
  late Directory installDir;
  late SimpleKeyPair signingKey;
  late String trustedPublicKey;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('rsb_bg_update_test_');
    root = await Directory(p.join(temp.path, 'updates')).create();
    installDir = await Directory(p.join(temp.path, 'install')).create();
    await File(p.join(installDir.path, 'unins000.exe')).writeAsString('u');
    final kp = await _newKeyPair();
    signingKey = kp.keyPair;
    trustedPublicKey = kp.publicKeyBase64;
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  BackgroundUpdater makeBackground({
    required Map<String, Uint8List> payloads,
    String runningVersion = '2.8.0',
    int runningBuild = 79,
    bool needsAdmin = false,
    List<List<String>>? launchedArgs,
    bool failLaunch = false,
    bool storeBuild = false,
    UpdatePlatform platform = UpdatePlatform.windows,
    List<String>? trustedKeys,
  }) {
    return BackgroundUpdater(
      root: () async => root,
      running: () async => (version: runningVersion, build: runningBuild),
      bytesPerSecond: null,
      retryWaits: const [Duration(milliseconds: 20)],
      storeBuild: storeBuild,
      platform: platform,
      trustedKeys: trustedKeys ?? [trustedPublicKey],
      makeUpdater: (r) => AppUpdater(
        tempRoot: r,
        platform: platform,
        executable: p.join(installDir.path, kWindowsExecutableName),
        pid: 888,
        windowsNeedsAdmin: (_) => needsAdmin,
        clientFactory: () => _FakeHttpClient((req) async {
          final bytes = payloads[req.url.toString()];
          if (bytes == null) {
            return http.StreamedResponse(const Stream.empty(), 404);
          }
          return http.StreamedResponse(
            Stream.value(bytes),
            200,
            contentLength: bytes.length,
          );
        }),
        start: (exe, args, {mode = ProcessStartMode.normal}) async {
          if (failLaunch) throw const ProcessException('setup', [], 'boom');
          launchedArgs?.add(args);
          return _FakeProcess();
        },
      ),
    );
  }

  test('downloads, prepares, restores verified signed state across restart, and supersedes older release', () async {
    final bytes1 = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final bytes2 = Uint8List.fromList(utf8.encode('release-2.9.1'));
    final rel1 = await _signedRelease('2.9.0', 80, bytes1, signingKey);
    final rel2 = await _signedRelease('2.9.1', 81, bytes2, signingKey);
    final payloads = {
      rel1.package!.url.toString(): bytes1,
      rel2.package!.url.toString(): bytes2,
    };

    final bg1 = makeBackground(payloads: payloads);
    await bg1.start();
    await bg1.found(rel1);
    await bg1.waitForIdle();

    expect(bg1.state.value, isA<BackgroundReady>());
    final ready1 = bg1.state.value as BackgroundReady;
    expect(ready1.info.version, '2.9.0');
    expect(ready1.atQuit, isTrue);
    final dir1 = bg1.updater!.workDir('2.9.0');
    expect(await dir1.exists(), isTrue);
    bg1.dispose();

    // New BackgroundUpdater re-verifies signed manifest from state.json without re-downloading.
    final bg2 = makeBackground(payloads: const {});
    await bg2.start();
    await bg2.waitForIdle();
    expect(bg2.state.value, isA<BackgroundReady>());
    expect((bg2.state.value as BackgroundReady).info.version, '2.9.0');
    bg2.dispose();

    // Finding newer 2.9.1 supersedes 2.9.0 and cleans up 2.9.0's folder.
    final bg3 = makeBackground(payloads: payloads);
    await bg3.start();
    await bg3.waitForIdle();
    await bg3.found(rel2);
    await bg3.waitForIdle();
    expect(bg3.state.value, isA<BackgroundReady>());
    expect((bg3.state.value as BackgroundReady).info.version, '2.9.1');
    expect(await dir1.exists(), isFalse);
    bg3.dispose();
  });

  test('turnOff cancels, cleans downloaded files and state.json, and returns idle', () async {
    final bytes = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final rel = await _signedRelease('2.9.0', 80, bytes, signingKey);
    final bg = makeBackground(payloads: {rel.package!.url.toString(): bytes});
    await bg.start();
    await bg.found(rel);
    await bg.waitForIdle();
    expect(bg.state.value, isA<BackgroundReady>());

    final dir = bg.updater!.workDir('2.9.0');
    await bg.turnOff();
    expect(bg.state.value, isA<BackgroundIdle>());
    expect(await dir.exists(), isFalse);
    expect(File(p.join(root.path, 'state.json')).existsSync(), isFalse);
    bg.dispose();
  });

  test('applyAtQuit skips when needsAdmin is true', () async {
    final bytes = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final rel = await _signedRelease('2.9.0', 80, bytes, signingKey);
    final launched = <List<String>>[];
    final bg = makeBackground(
      payloads: {rel.package!.url.toString(): bytes},
      needsAdmin: true,
      launchedArgs: launched,
    );
    await bg.start();
    await bg.found(rel);
    await bg.waitForIdle();

    final ready = bg.state.value as BackgroundReady;
    expect(ready.atQuit, isFalse);

    final applied = await bg.applyAtQuit();
    expect(applied, isFalse);
    expect(launched, isEmpty);
    bg.dispose();
  });

  test('applyAtQuit launches with /ONQUIT and failed apply is recorded and never looped', () async {
    final bytes = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final rel = await _signedRelease('2.9.0', 80, bytes, signingKey);
    final launched = <List<String>>[];
    var noted = false;

    final bg1 = makeBackground(
      payloads: {rel.package!.url.toString(): bytes},
      launchedArgs: launched,
    );
    await bg1.start();
    await bg1.found(rel);
    await bg1.waitForIdle();

    final applied = await bg1.applyAtQuit(
      note: (_) async => noted = true,
    );
    expect(applied, isTrue);
    expect(noted, isTrue);
    expect(bg1.state.value, isA<BackgroundApplied>());
    expect(launched.single, contains('/ONQUIT=888'));
    bg1.dispose();

    // Next start still on 2.8.0 with no .skipped marker -> marks 2.9.0+80 failed.
    final bg2 = makeBackground(
      payloads: {rel.package!.url.toString(): bytes},
      runningVersion: '2.8.0',
      runningBuild: 79,
    );
    await bg2.start();
    await bg2.waitForIdle();
    expect(bg2.state.value, isA<BackgroundIdle>());

    final saved = jsonDecode(await File(p.join(root.path, 'state.json')).readAsString())
        as Map<String, Object?>;
    expect(saved['failed'], '2.9.0+80');

    // Re-discovering the same failed release does NOT download or loop again.
    await bg2.found(rel);
    await bg2.waitForIdle();
    expect(bg2.state.value, isA<BackgroundIdle>());
    bg2.dispose();
  });

  test('skipped marker on at-quit lets next start re-prepare instead of marking failed', () async {
    final bytes = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final rel = await _signedRelease('2.9.0', 80, bytes, signingKey);
    final launched = <List<String>>[];

    final bg1 = makeBackground(
      payloads: {rel.package!.url.toString(): bytes},
      launchedArgs: launched,
    );
    await bg1.start();
    await bg1.found(rel);
    await bg1.waitForIdle();
    final ready = bg1.state.value as BackgroundReady;
    expect(await bg1.applyAtQuit(), isTrue);

    // Simulate installer/helper writing .skipped because app reopened.
    await File(updateSkippedMarkerFor(ready.prepared.logPath)).writeAsString('');
    bg1.dispose();

    final bg2 = makeBackground(
      payloads: const {},
      runningVersion: '2.8.0',
      runningBuild: 79,
    );
    await bg2.start();
    await bg2.waitForIdle();
    expect(bg2.state.value, isA<BackgroundReady>());
    expect((bg2.state.value as BackgroundReady).info.version, '2.9.0');
    bg2.dispose();
  });

  test('launch failure during applyAtQuit clears applying marker and calls unnote', () async {
    final bytes = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final rel = await _signedRelease('2.9.0', 80, bytes, signingKey);
    var unnoted = false;

    final bg = makeBackground(
      payloads: {rel.package!.url.toString(): bytes},
      failLaunch: true,
    );
    await bg.start();
    await bg.found(rel);
    await bg.waitForIdle();

    final applied = await bg.applyAtQuit(
      note: (_) async {},
      unnote: () async => unnoted = true,
    );
    expect(applied, isFalse);
    expect(unnoted, isTrue);

    final saved = jsonDecode(await File(p.join(root.path, 'state.json')).readAsString())
        as Map<String, Object?>;
    expect(saved['applying'], isNull);
    bg.dispose();
  });

  test('tampered or unsigned state.json is discarded and workDir cleaned on restore', () async {
    final bytes = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final rel = await _signedRelease('2.9.0', 80, bytes, signingKey);
    final workDir = await root.createTemp('rsb-update-2.9.0-');
    await File(p.join(workDir.path, 'RecipeSpellbook-2.9.0-Setup.exe'))
        .writeAsBytes(bytes);

    // Case 1: missing signed manifest.
    final unsignedJson = releaseToJson(rel)..remove('manifest');
    await File(p.join(root.path, 'state.json')).writeAsString(
      jsonEncode({
        'v': 1,
        'release': unsignedJson,
        'dir': workDir.path,
      }),
    );

    final bg1 = makeBackground(payloads: const {});
    await bg1.start();
    await bg1.waitForIdle();
    expect(bg1.state.value, isA<BackgroundIdle>());
    expect(await workDir.exists(), isFalse);
    expect(File(p.join(root.path, 'state.json')).existsSync(), isFalse);
    bg1.dispose();

    // Case 2: manifest signed by untrusted key.
    final rogue = await _newKeyPair();
    final rogueRel = await _signedRelease('2.9.0', 80, bytes, rogue.keyPair);
    final workDir2 = await root.createTemp('rsb-update-2.9.0-');
    await File(p.join(workDir2.path, 'RecipeSpellbook-2.9.0-Setup.exe'))
        .writeAsBytes(bytes);
    await File(p.join(root.path, 'state.json')).writeAsString(
      jsonEncode({
        'v': 1,
        'release': releaseToJson(rogueRel),
        'dir': workDir2.path,
      }),
    );

    final bg2 = makeBackground(payloads: const {});
    await bg2.start();
    await bg2.waitForIdle();
    expect(bg2.state.value, isA<BackgroundIdle>());
    expect(await workDir2.exists(), isFalse);
    expect(File(p.join(root.path, 'state.json')).existsSync(), isFalse);
    bg2.dispose();
  });

  test('failing to write applying marker aborts applyAtQuit without launching', () async {
    final bytes = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final rel = await _signedRelease('2.9.0', 80, bytes, signingKey);
    final launched = <List<String>>[];
    var noted = false;

    final bg = makeBackground(
      payloads: {rel.package!.url.toString(): bytes},
      launchedArgs: launched,
    );
    await bg.start();
    await bg.found(rel);
    await bg.waitForIdle();
    expect(bg.state.value, isA<BackgroundReady>());

    // Place a directory at state.json.new so atomic write deterministically fails.
    await Directory(p.join(root.path, 'state.json.new')).create();

    final applied = await bg.applyAtQuit(
      note: (_) async => noted = true,
    );
    expect(applied, isFalse);
    expect(noted, isFalse);
    expect(launched, isEmpty);
    expect(bg.state.value, isA<BackgroundReady>());
    bg.dispose();
  });

  test('storeBuild=true no-ops start, found, and applyAtQuit even with persisted state.json', () async {
    final bytes = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final rel = await _signedRelease('2.9.0', 80, bytes, signingKey);
    final workDir = await root.createTemp('rsb-update-2.9.0-');
    await File(p.join(workDir.path, 'RecipeSpellbook-2.9.0-Setup.exe'))
        .writeAsBytes(bytes);
    await File(p.join(root.path, 'state.json')).writeAsString(
      jsonEncode({
        'v': 1,
        'release': releaseToJson(rel),
        'dir': workDir.path,
      }),
    );

    final launched = <List<String>>[];
    final bg = makeBackground(
      payloads: {rel.package!.url.toString(): bytes},
      launchedArgs: launched,
      storeBuild: true,
    );
    expect(bg.enabled, isFalse);

    await bg.start();
    await bg.waitForIdle();
    expect(bg.state.value, isA<BackgroundIdle>());
    expect(bg.updater, isNull);

    await bg.found(rel);
    await bg.waitForIdle();
    expect(bg.state.value, isA<BackgroundIdle>());

    expect(await bg.applyAtQuit(), isFalse);
    expect(launched, isEmpty);
    bg.dispose();
  });

  test('tampered state.json dir outside root is discarded without touching foreign folder', () async {
    final outside = await Directory(p.join(temp.path, 'do-not-delete')).create();
    final keepFile = File(p.join(outside.path, 'important.txt'));
    await keepFile.writeAsString('keep');
    final bytes = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final rel = await _signedRelease('2.9.0', 80, bytes, signingKey);

    await File(p.join(root.path, 'state.json')).writeAsString(
      jsonEncode({
        'v': 1,
        'release': releaseToJson(rel),
        'dir': outside.path,
      }),
    );

    final bg = makeBackground(payloads: const {});
    await bg.start();
    await bg.waitForIdle();
    expect(bg.state.value, isA<BackgroundIdle>());
    expect(await keepFile.exists(), isTrue);
    bg.dispose();
  });

  test('tampered state.json staged pointing to matching basename in foreign parent is never deleted', () async {
    final foreignParent = await Directory(p.join(temp.path, 'foreign')).create();
    final foreignStaged =
        await Directory(p.join(foreignParent.path, '.rsb-update-2.9.0-abc123'))
            .create();
    final sentinel = File(p.join(foreignStaged.path, 'keep.txt'));
    await sentinel.writeAsString('do-not-delete');

    final bytes = Uint8List.fromList(utf8.encode('release-2.9.0'));
    final rel = await _signedRelease('2.9.0', 80, bytes, signingKey);
    final workDir = await root.createTemp('rsb-update-2.9.0-');

    // Case 1: unsigned/tampered state.json with foreign staged dir.
    final unsigned = releaseToJson(rel)..remove('manifest');
    await File(p.join(root.path, 'state.json')).writeAsString(
      jsonEncode({
        'v': 1,
        'release': unsigned,
        'dir': workDir.path,
        'staged': foreignStaged.path,
      }),
    );

    final bg1 = makeBackground(
      payloads: const {},
      platform: UpdatePlatform.linux,
    );
    await bg1.start();
    await bg1.waitForIdle();
    expect(bg1.state.value, isA<BackgroundIdle>());
    expect(await sentinel.exists(), isTrue);
    expect(File(p.join(root.path, 'state.json')).existsSync(), isFalse);
    bg1.dispose();

    // Case 2: even with a valid signed manifest on Linux (or Windows), a staged
    // dir outside the install's parent directory is never deleted on discard.
    final workDir2 = await root.createTemp('rsb-update-2.9.0-');
    await File(p.join(root.path, 'state.json')).writeAsString(
      jsonEncode({
        'v': 1,
        'release': releaseToJson(rel),
        'dir': workDir2.path,
        'staged': foreignStaged.path,
      }),
    );

    final bg2 = makeBackground(
      payloads: const {},
      runningVersion: '2.9.0',
      runningBuild: 80,
      platform: UpdatePlatform.windows,
    );
    await bg2.start();
    await bg2.waitForIdle();
    expect(bg2.state.value, isA<BackgroundIdle>());
    expect(await sentinel.exists(), isTrue);
    bg2.dispose();

    // Case 3: direct AppUpdater.isOwnedStagedDir validation on Linux vs foreign parent and Windows.
    final ownedLinuxStaged = await Directory(
      p.join(p.dirname(installDir.path), '.rsb-update-2.9.0-owned'),
    ).create();
    final linuxUpdater = AppUpdater(
      tempRoot: root,
      platform: UpdatePlatform.linux,
      executable: p.join(installDir.path, kLinuxExecutableName),
    );
    expect(linuxUpdater.isOwnedStagedDir(ownedLinuxStaged.path), isTrue);
    expect(linuxUpdater.isOwnedStagedDir(foreignStaged.path), isFalse);
    final winUpdater = AppUpdater(
      tempRoot: root,
      platform: UpdatePlatform.windows,
      executable: p.join(installDir.path, kWindowsExecutableName),
    );
    expect(winUpdater.isOwnedStagedDir(ownedLinuxStaged.path), isFalse);
  });
}
