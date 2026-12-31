import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:recipespellbook/services/app_updater.dart';
import 'package:recipespellbook/services/update_check_service.dart';
import 'package:recipespellbook/services/update_manifest.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this._handler);

  final Future<http.StreamedResponse> Function(http.BaseRequest request) _handler;
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) => _handler(request);

  @override
  void close() {
    closed = true;
    super.close();
  }
}

class _FakeProcess implements Process {
  _FakeProcess({this.pid = 4242});

  @override
  final int pid;

  final _exit = Completer<int>();
  bool killed = false;

  void finish(int code) {
    if (!_exit.isCompleted) _exit.complete(code);
  }

  @override
  Future<int> get exitCode => _exit.future;

  @override
  Stream<List<int>> get stdout => const Stream.empty();

  @override
  Stream<List<int>> get stderr => const Stream.empty();

  @override
  IOSink get stdin => throw UnimplementedError();

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    killed = true;
    finish(-1);
    return true;
  }
}

UpdateInfo _makeInfo({
  String version = '2.9.0',
  int? build = 80,
  required Uint8List bytes,
  String fileName = 'RecipeSpellbook-2.9.0-Setup.exe',
  String? shaOverride,
  int? sizeOverride,
}) {
  final sha = shaOverride ?? crypto.sha256.convert(bytes).toString();
  return UpdateInfo(
    version: version,
    build: build,
    downloadUrl: 'https://recipespellbook.app/download',
    package: UpdatePackage(
      url: Uri.parse('https://recipespellbook.app/downloads/$fileName'),
      sha256: sha,
      size: sizeOverride ?? bytes.length,
    ),
  );
}

void main() {
  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('rsb_app_updater_test_');
  });

  tearDown(() async {
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  group('download security and resume', () {
    test('downloads, verifies SHA-256 and size, and reuses verified file', () async {
      final payload = Uint8List.fromList(utf8.encode('recipe-spellbook-binary-v2.9'));
      final info = _makeInfo(bytes: payload);
      var requests = 0;

      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.windows,
        clientFactory: () => _FakeHttpClient((req) async {
          requests++;
          return http.StreamedResponse(
            Stream.value(payload),
            200,
            contentLength: payload.length,
          );
        }),
      );

      final progress = <int>[];
      final file = await updater.download(
        info,
        onProgress: (r, _) => progress.add(r),
      );
      expect(await file.exists(), isTrue);
      expect(await file.readAsBytes(), equals(payload));
      expect(progress.last, payload.length);
      expect(requests, 1);

      // Second call reuses verified target without hitting network.
      final again = await updater.download(info);
      expect(again.path, file.path);
      expect(requests, 1);
    });

    test('deletes file on SHA-256 mismatch and size mismatch', () async {
      final payload = Uint8List.fromList(utf8.encode('good-bytes'));
      final badBytes = Uint8List.fromList(utf8.encode('evil-bytes'));
      final info = _makeInfo(bytes: payload);

      final updaterHash = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.windows,
        clientFactory: () => _FakeHttpClient(
          (_) async => http.StreamedResponse(
            Stream.value(badBytes),
            200,
            contentLength: badBytes.length,
          ),
        ),
      );

      await expectLater(
        () => updaterHash.download(info),
        throwsA(
          isA<UpdateFailure>()
              .having((f) => f.code, 'code', UpdateFailureCode.fileMismatch),
        ),
      );
      final dir = updaterHash.workDir(info.version);
      expect(dir.listSync(), isEmpty);

      // Overrun bytes beyond manifest size also fails and deletes part.
      final overrun = Uint8List.fromList([...payload, 1, 2, 3]);
      final updaterOverrun = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.windows,
        clientFactory: () => _FakeHttpClient(
          (_) async => http.StreamedResponse(Stream.value(overrun), 200),
        ),
      );
      await expectLater(
        () => updaterOverrun.download(info),
        throwsA(
          isA<UpdateFailure>()
              .having((f) => f.code, 'code', UpdateFailureCode.fileMismatch),
        ),
      );
      expect(updaterOverrun.workDir(info.version).listSync(), isEmpty);
    });

    test('refuses redirect to foreign host and follows allowed redirect', () async {
      final payload = Uint8List.fromList(utf8.encode('installer-bytes'));
      final info = _makeInfo(bytes: payload);

      final foreignUpdater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.windows,
        clientFactory: () => _FakeHttpClient(
          (_) async => http.StreamedResponse(
            const Stream.empty(),
            302,
            headers: {'location': 'https://evil.example/downloads/Setup.exe'},
          ),
        ),
      );
      await expectLater(
        () => foreignUpdater.download(info),
        throwsA(
          isA<UpdateFailure>()
              .having((f) => f.code, 'code', UpdateFailureCode.downloadFailed),
        ),
      );

      var hop = 0;
      final allowedUpdater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.windows,
        clientFactory: () => _FakeHttpClient((req) async {
          hop++;
          if (hop == 1) {
            return http.StreamedResponse(
              const Stream.empty(),
              302,
              headers: {
                'location': 'https://recipespellbook.app/downloads/RecipeSpellbook-2.9.0-mirror.exe',
              },
            );
          }
          return http.StreamedResponse(
            Stream.value(payload),
            200,
            contentLength: payload.length,
          );
        }),
      );
      final file = await allowedUpdater.download(info);
      expect(await file.readAsBytes(), equals(payload));
      expect(hop, 2);
    });

    test('resumes partial download using Range header and retries dropped stream', () async {
      final payload = Uint8List.fromList(List<int>.generate(40, (i) => i));
      final info = _makeInfo(bytes: payload);

      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.windows,
        resumeWaits: const [Duration(milliseconds: 5)],
        clientFactory: () => _FakeHttpClient((req) async {
          final range = req.headers['Range'];
          if (range == null) {
            // Drop mid-stream after first 15 bytes.
            final controller = StreamController<List<int>>();
            controller.add(payload.sublist(0, 15));
            controller.addError(const SocketException('dropped'));
            unawaited(controller.close());
            return http.StreamedResponse(
              controller.stream,
              200,
              contentLength: payload.length,
            );
          }
          expect(range, 'bytes=15-');
          return http.StreamedResponse(
            Stream.value(payload.sublist(15)),
            206,
            headers: {'content-range': 'bytes 15-39/40'},
          );
        }),
      );

      final file = await updater.download(info, resume: true);
      expect(await file.readAsBytes(), equals(payload));
    });
  });

  group('adoptWorkDir security', () {
    test('accepts valid workdir directly under tempRoot and rejects traversal/prefix', () async {
      final updater = AppUpdater(tempRoot: temp, platform: UpdatePlatform.windows);
      final valid = await temp.createTemp('rsb-update-2.9.0-');
      expect(updater.adoptWorkDir('2.9.0', valid.path), isTrue);

      // Wrong version prefix
      final wrongVer = await temp.createTemp('rsb-update-2.8.0-');
      expect(updater.adoptWorkDir('2.9.0', wrongVer.path), isFalse);

      // Traversal outside tempRoot
      final outside = await Directory.systemTemp.createTemp('rsb-update-2.9.0-');
      addTearDown(() => outside.delete(recursive: true));
      expect(updater.adoptWorkDir('2.9.0', outside.path), isFalse);
      expect(
        updater.adoptWorkDir('2.9.0', p.join(temp.path, '..', p.basename(outside.path))),
        isFalse,
      );

      // Nested subdirectory under tempRoot
      final nestedParent = await Directory(p.join(temp.path, 'sub')).create();
      final nested = await nestedParent.createTemp('rsb-update-2.9.0-');
      expect(updater.adoptWorkDir('2.9.0', nested.path), isFalse);

      // Non-existent path
      expect(
        updater.adoptWorkDir('2.9.0', p.join(temp.path, 'rsb-update-2.9.0-missing')),
        isFalse,
      );
    });
  });

  group('eligibility checks', () {
    test('Windows checks for unins000.exe beside executable', () async {
      final installDir = await Directory(p.join(temp.path, 'app')).create();
      final exe = p.join(installDir.path, kWindowsExecutableName);
      final info = _makeInfo(bytes: Uint8List.fromList([1, 2, 3]));

      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.windows,
        executable: exe,
      );
      expect(
        updater.check(info),
        isA<CannotInstall>()
            .having((c) => c.reason, 'reason', InstallBlock.notInstalledBySetup),
      );

      await File(p.join(installDir.path, 'unins000.exe')).writeAsString('x');
      final eligible = updater.check(info);
      expect(eligible, isA<CanInstall>());
      expect((eligible as CanInstall).target.installDir, installDir.path);
    });

    test('Linux rejects Flatpak/Snap/AppImage and apt/dnf package installs', () async {
      final info = _makeInfo(
        bytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'RecipeSpellbook-2.9.0-linux-x64.tar.gz',
      );
      final flatpakUpdater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.linux,
        executable: p.join(temp.path, 'recipespellbook'),
        environment: const {'FLATPAK_ID': 'com.affluentlabs.RecipeSpellbook'},
      );
      expect(
        flatpakUpdater.check(info),
        isA<CannotInstall>()
            .having((c) => c.reason, 'reason', InstallBlock.systemPackage),
      );

      final sysRoot = await Directory(p.join(temp.path, 'sysroot')).create();
      final optBin = p.join(sysRoot.path, 'opt', 'recipespellbook', 'recipespellbook');
      final pixmap = File(
        p.join(sysRoot.path, 'usr', 'share', 'pixmaps', 'recipespellbook.png'),
      );
      await pixmap.create(recursive: true);
      final pkgUpdater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.linux,
        executable: optBin,
        systemRoot: sysRoot.path,
        environment: const {},
      );
      expect(
        pkgUpdater.check(info),
        isA<CannotInstall>()
            .having((c) => c.reason, 'reason', InstallBlock.packageManager),
      );
    });

    test('macOS detects /Volumes/ disk image and AppTranslocation', () {
      final info = _makeInfo(
        bytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'RecipeSpellbook-2.9.0.dmg',
      );
      final dmgUpdater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.macos,
        executable: '/Volumes/Recipe Spellbook/Recipe Spellbook.app/Contents/MacOS/recipespellbook',
      );
      expect(
        dmgUpdater.check(info),
        isA<CannotInstall>()
            .having((c) => c.reason, 'reason', InstallBlock.diskImage),
      );

      final transUpdater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.macos,
        executable: '/private/var/folders/x/AppTranslocation/ABC/d/Recipe Spellbook.app/Contents/MacOS/recipespellbook',
      );
      expect(
        transUpdater.check(info),
        isA<CannotInstall>()
            .having((c) => c.reason, 'reason', InstallBlock.translocated),
      );
    });
  });

  group('Windows prepare, UAC wait, and launch', () {
    test('waits for setup.log before returning and calls onWaiting', () async {
      final payload = Uint8List.fromList(utf8.encode('fake-inno-setup'));
      final info = _makeInfo(bytes: payload);
      final installDir = await Directory(p.join(temp.path, 'install')).create();
      final setupFile = File(p.join(temp.path, 'setup.exe'));
      await setupFile.writeAsBytes(payload);

      final fakeProc = _FakeProcess();
      var waitingCalled = false;

      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.windows,
        executable: p.join(installDir.path, kWindowsExecutableName),
        pid: 777,
        setupPoll: const Duration(milliseconds: 10),
        setupQuietWait: const Duration(milliseconds: 15),
        setupStartTimeout: const Duration(seconds: 2),
        windowsNeedsAdmin: (_) => true,
        start: (exe, args, {mode = ProcessStartMode.normal}) async {
          final logArg = args.firstWhere((a) => a.startsWith('/LOG='));
          final logPath = logArg.substring('/LOG='.length);
          unawaited(
            Future<void>.delayed(const Duration(milliseconds: 40), () async {
              await File(logPath).writeAsString('Inno Setup started\n');
            }),
          );
          return fakeProc;
        },
      );

      final target = InstallTarget(
        platform: UpdatePlatform.windows,
        executable: p.join(installDir.path, kWindowsExecutableName),
        installDir: installDir.path,
      );
      expect(updater.needsAdmin(target), isTrue);

      final prepared = await updater.prepare(
        info,
        setupFile,
        target,
        currentVersion: '2.8.0',
        currentBuild: 79,
      );
      expect(prepared.waitsForSetupLog, isTrue);
      expect(prepared.arguments, contains('/RELAUNCH'));
      expect(prepared.arguments, contains('/CLOSEAPPLICATIONS'));

      await updater.launch(prepared, onWaiting: () => waitingCalled = true);
      expect(waitingCalled, isTrue);

      final atQuit = updater.retarget(prepared, UpdateThen.atQuit);
      expect(atQuit.waitsForSetupLog, isFalse);
      expect(atQuit.arguments, contains('/ONQUIT=777'));
      expect(atQuit.arguments, contains('/NOCLOSEAPPLICATIONS'));
      expect(atQuit.arguments, isNot(contains('/RELAUNCH')));
    });

    test('declined UAC (exit code 2 without log) throws UpdateFailure.notAllowed', () async {
      final payload = Uint8List.fromList(utf8.encode('fake-inno-setup'));
      final info = _makeInfo(bytes: payload);
      final setupFile = File(p.join(temp.path, 'setup.exe'));
      await setupFile.writeAsBytes(payload);

      final fakeProc = _FakeProcess();
      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.windows,
        setupPoll: const Duration(milliseconds: 5),
        start: (_, __, {mode = ProcessStartMode.normal}) async {
          fakeProc.finish(kSetupCancelledExitCode);
          return fakeProc;
        },
      );

      final prepared = await updater.prepare(
        info,
        setupFile,
        InstallTarget(
          platform: UpdatePlatform.windows,
          executable: p.join(temp.path, kWindowsExecutableName),
          installDir: temp.path,
        ),
        currentVersion: '2.8.0',
        currentBuild: 79,
      );

      await expectLater(
        () => updater.launch(prepared),
        throwsA(
          isA<UpdateFailure>().having((f) => f.notAllowed, 'notAllowed', isTrue),
        ),
      );
    });

    test('timeout writes .cancelled marker and stops setup', () async {
      final payload = Uint8List.fromList(utf8.encode('fake-inno-setup'));
      final info = _makeInfo(bytes: payload);
      final setupFile = File(p.join(temp.path, 'setup.exe'));
      await setupFile.writeAsBytes(payload);

      final fakeProc = _FakeProcess(pid: 9999);
      final ranCommands = <String>[];
      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.windows,
        setupPoll: const Duration(milliseconds: 10),
        setupStartTimeout: const Duration(milliseconds: 35),
        start: (_, __, {mode = ProcessStartMode.normal}) async => fakeProc,
        run: (exe, args) async {
          ranCommands.add('$exe ${args.join(' ')}');
          return ProcessResult(0, 0, '', '');
        },
      );

      final prepared = await updater.prepare(
        info,
        setupFile,
        InstallTarget(
          platform: UpdatePlatform.windows,
          executable: p.join(temp.path, kWindowsExecutableName),
          installDir: temp.path,
        ),
        currentVersion: '2.8.0',
        currentBuild: 79,
      );

      await expectLater(
        () => updater.launch(prepared),
        throwsA(
          isA<UpdateFailure>().having((f) => f.notAllowed, 'notAllowed', isTrue),
        ),
      );
      expect(File(windowsCancelMarkerFor(prepared.logPath)).existsSync(), isTrue);
      expect(fakeProc.killed, isTrue);
      expect(ranCommands.any((c) => c.contains('taskkill /PID 9999')), isTrue);
    });
  });

  group('Linux and macOS prepare + tar slip protection', () {
    test('Linux prepare rejects tar-slip entries before extracting', () async {
      final payload = Uint8List.fromList(utf8.encode('fake-tar'));
      final info = _makeInfo(
        bytes: payload,
        fileName: 'RecipeSpellbook-2.9.0-linux-x64.tar.gz',
      );
      final archive = File(p.join(temp.path, 'update.tar.gz'));
      await archive.writeAsBytes(payload);
      final installDir = await Directory(p.join(temp.path, 'app')).create();

      var extractCalled = false;
      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.linux,
        run: (exe, args) async {
          if (args.contains('-tzf')) {
            return ProcessResult(0, 0, 'recipespellbook\n../../etc/evil\n', '');
          }
          extractCalled = true;
          return ProcessResult(0, 0, '', '');
        },
      );

      await expectLater(
        () => updater.prepare(
          info,
          archive,
          InstallTarget(
            platform: UpdatePlatform.linux,
            executable: p.join(installDir.path, kLinuxExecutableName),
            installDir: installDir.path,
          ),
          currentVersion: '2.8.0',
          currentBuild: 79,
        ),
        throwsA(
          isA<UpdateFailure>()
              .having((f) => f.code, 'code', UpdateFailureCode.fileMismatch),
        ),
      );
      expect(extractCalled, isFalse);
    });

    test('Linux prepare stages binary, writes swap script, and retargets to quit', () async {
      final payload = Uint8List.fromList(utf8.encode('fake-tar'));
      final info = _makeInfo(
        bytes: payload,
        fileName: 'RecipeSpellbook-2.9.0-linux-x64.tar.gz',
      );
      final archive = File(p.join(temp.path, 'update.tar.gz'));
      await archive.writeAsBytes(payload);
      final installDir = await Directory(p.join(temp.path, 'app')).create();

      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.linux,
        pid: 321,
        run: (exe, args) async {
          if (args.contains('-tzf')) {
            return ProcessResult(0, 0, 'recipespellbook\ndata/flutter_assets\n', '');
          }
          if (args.contains('-xzf')) {
            final dest = args[args.indexOf('-C') + 1];
            await File(p.join(dest, kLinuxExecutableName)).writeAsString('bin');
            return ProcessResult(0, 0, '', '');
          }
          return ProcessResult(0, 1, '', 'unexpected');
        },
      );

      final prepared = await updater.prepare(
        info,
        archive,
        InstallTarget(
          platform: UpdatePlatform.linux,
          executable: p.join(installDir.path, kLinuxExecutableName),
          installDir: installDir.path,
        ),
        currentVersion: '2.8.0',
        currentBuild: 79,
      );
      expect(prepared.executable, '/bin/sh');
      expect(prepared.arguments.length, 6);
      expect(prepared.arguments[1], '321');
      expect(prepared.arguments[5], 'open');
      expect(prepared.staged, isNotNull);

      final atQuit = updater.retarget(prepared, UpdateThen.atQuit);
      expect(atQuit.arguments[5], 'quit');
    });

    test('macOS prepare verifies Info.plist version and build and detaches DMG', () async {
      final payload = Uint8List.fromList(utf8.encode('fake-dmg'));
      final info = _makeInfo(
        bytes: payload,
        fileName: 'RecipeSpellbook-2.9.0.dmg',
      );
      final dmg = File(p.join(temp.path, 'update.dmg'));
      await dmg.writeAsBytes(payload);
      final appsDir = await Directory(p.join(temp.path, 'Applications')).create();
      final bundle = p.join(appsDir.path, kMacAppBundleName);
      await Directory(p.join(bundle, 'Contents', 'MacOS')).create(recursive: true);

      var detached = false;
      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.macos,
        pid: 555,
        run: (exe, args) async {
          if (exe == '/usr/bin/hdiutil' && args.first == 'attach') {
            final mnt = args[args.indexOf('-mountpoint') + 1];
            await Directory(p.join(mnt, kMacAppBundleName, 'Contents', 'MacOS'))
                .create(recursive: true);
            return ProcessResult(0, 0, '', '');
          }
          if (exe == '/usr/bin/ditto') {
            final dst = args[1];
            await Directory(p.join(dst, 'Contents', 'MacOS')).create(recursive: true);
            return ProcessResult(0, 0, '', '');
          }
          if (exe == '/usr/libexec/PlistBuddy') {
            if (args[1].contains('CFBundleShortVersionString')) {
              return ProcessResult(0, 0, '2.9.0\n', '');
            }
            if (args[1].contains('CFBundleVersion')) {
              return ProcessResult(0, 0, '80\n', '');
            }
          }
          if (exe == '/usr/bin/hdiutil' && args.first == 'detach') {
            detached = true;
            return ProcessResult(0, 0, '', '');
          }
          return ProcessResult(0, 1, '', 'unexpected $exe $args');
        },
      );

      final prepared = await updater.prepare(
        info,
        dmg,
        InstallTarget(
          platform: UpdatePlatform.macos,
          executable: p.join(bundle, 'Contents', 'MacOS', 'recipespellbook'),
          installDir: bundle,
        ),
        currentVersion: '2.8.0',
        currentBuild: 79,
      );
      expect(detached, isTrue);
      expect(prepared.executable, '/bin/sh');
      expect(prepared.arguments[5], 'open');
      expect(prepared.staged!.endsWith('.app'), isTrue);
      expect(prepared.stagedDigest, isNotNull);
      expect(prepared.checks.any((c) => c.path == dmg.path), isTrue);
    });

    test('Linux launch rejects tampered staged file without spawning swap helper', () async {
      final payload = Uint8List.fromList(utf8.encode('fake-tar'));
      final info = _makeInfo(
        bytes: payload,
        fileName: 'RecipeSpellbook-2.9.0-linux-x64.tar.gz',
      );
      final archive = File(p.join(temp.path, 'update.tar.gz'));
      await archive.writeAsBytes(payload);
      final installDir = await Directory(p.join(temp.path, 'app')).create();

      var started = false;
      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.linux,
        pid: 321,
        start: (_, __, {mode = ProcessStartMode.normal}) async {
          started = true;
          return _FakeProcess();
        },
        run: (exe, args) async {
          if (args.contains('-tzf')) {
            return ProcessResult(0, 0, 'recipespellbook\n', '');
          }
          if (args.contains('-xzf')) {
            final dest = args[args.indexOf('-C') + 1];
            await File(p.join(dest, kLinuxExecutableName)).writeAsString('good-bin');
            return ProcessResult(0, 0, '', '');
          }
          return ProcessResult(0, 1, '', 'unexpected');
        },
      );

      final prepared = await updater.prepare(
        info,
        archive,
        InstallTarget(
          platform: UpdatePlatform.linux,
          executable: p.join(installDir.path, kLinuxExecutableName),
          installDir: installDir.path,
        ),
        currentVersion: '2.8.0',
        currentBuild: 79,
      );
      expect(prepared.stagedDigest, isNotNull);

      // Tamper with the staged binary after prepare.
      await File(p.join(prepared.staged!, kLinuxExecutableName))
          .writeAsString('tampered-bin');

      await expectLater(
        () => updater.launch(prepared),
        throwsA(
          isA<UpdateFailure>()
              .having((f) => f.code, 'code', UpdateFailureCode.fileMismatch),
        ),
      );
      expect(started, isFalse);
      expect(Directory(prepared.staged!).existsSync(), isFalse);
    });

    test('macOS launch rejects tampered staged bundle file without spawning swap helper', () async {
      final payload = Uint8List.fromList(utf8.encode('fake-dmg'));
      final info = _makeInfo(
        bytes: payload,
        fileName: 'RecipeSpellbook-2.9.0.dmg',
      );
      final dmg = File(p.join(temp.path, 'update.dmg'));
      await dmg.writeAsBytes(payload);
      final appsDir = await Directory(p.join(temp.path, 'Applications')).create();
      final bundle = p.join(appsDir.path, kMacAppBundleName);
      await Directory(p.join(bundle, 'Contents', 'MacOS')).create(recursive: true);

      var started = false;
      final updater = AppUpdater(
        tempRoot: temp,
        platform: UpdatePlatform.macos,
        pid: 555,
        start: (_, __, {mode = ProcessStartMode.normal}) async {
          started = true;
          return _FakeProcess();
        },
        run: (exe, args) async {
          if (exe == '/usr/bin/hdiutil' && args.first == 'attach') {
            final mnt = args[args.indexOf('-mountpoint') + 1];
            await Directory(p.join(mnt, kMacAppBundleName, 'Contents', 'MacOS'))
                .create(recursive: true);
            return ProcessResult(0, 0, '', '');
          }
          if (exe == '/usr/bin/ditto') {
            final dst = args[1];
            await Directory(p.join(dst, 'Contents', 'MacOS'))
                .create(recursive: true);
            await File(p.join(dst, 'Contents', 'MacOS', 'recipespellbook'))
                .writeAsString('good-mac-bin');
            return ProcessResult(0, 0, '', '');
          }
          if (exe == '/usr/libexec/PlistBuddy') {
            if (args[1].contains('CFBundleShortVersionString')) {
              return ProcessResult(0, 0, '2.9.0\n', '');
            }
            if (args[1].contains('CFBundleVersion')) {
              return ProcessResult(0, 0, '80\n', '');
            }
          }
          if (exe == '/usr/bin/hdiutil' && args.first == 'detach') {
            return ProcessResult(0, 0, '', '');
          }
          return ProcessResult(0, 1, '', 'unexpected $exe $args');
        },
      );

      final prepared = await updater.prepare(
        info,
        dmg,
        InstallTarget(
          platform: UpdatePlatform.macos,
          executable: p.join(bundle, 'Contents', 'MacOS', 'recipespellbook'),
          installDir: bundle,
        ),
        currentVersion: '2.8.0',
        currentBuild: 79,
      );

      // Retarget keeps stagedDigest; tampering with bundle file must fail launch.
      final retargeted = updater.retarget(prepared, UpdateThen.atQuit);
      expect(retargeted.stagedDigest, equals(prepared.stagedDigest));
      await File(p.join(prepared.staged!, 'Contents', 'MacOS', 'recipespellbook'))
          .writeAsString('tampered-mac-bin');

      await expectLater(
        () => updater.launch(retargeted),
        throwsA(
          isA<UpdateFailure>()
              .having((f) => f.code, 'code', UpdateFailureCode.fileMismatch),
        ),
      );
      expect(started, isFalse);
      expect(Directory(prepared.staged!).existsSync(), isFalse);
    });
  });

  group('UpdatePending', () {
    test('reports installed, put off, and not installed with log tail', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final logFile = File(p.join(temp.path, 'setup.log'));
      await logFile.writeAsString(
        List.generate(80, (i) => 'line $i').join('\n'),
      );

      final prepared = PreparedUpdate(
        version: '2.9.0',
        build: 80,
        platform: UpdatePlatform.windows,
        executable: 'setup.exe',
        arguments: const [],
        logPath: logFile.path,
      );

      // Installed case
      await UpdatePending.mark(prefs, prepared, from: '2.8.0', atQuit: true);
      final installed = await UpdatePending.take(prefs, '2.9.0', runningBuild: 80);
      expect(installed, isA<LastUpdateInstalled>());
      expect((installed as LastUpdateInstalled).atQuit, isTrue);
      expect(await UpdatePending.take(prefs, '2.9.0', runningBuild: 80), isNull);

      // Put off case (atQuit + .skipped marker)
      final skipped = File(updateSkippedMarkerFor(logFile.path));
      await skipped.writeAsString('');
      await UpdatePending.mark(prefs, prepared, from: '2.8.0', atQuit: true);
      final putOff = await UpdatePending.take(prefs, '2.8.0', runningBuild: 79);
      expect(putOff, isA<LastUpdatePutOff>());
      await skipped.delete();

      // Failed case (still on 2.8.0, no skipped marker, log tail capped to 60 lines)
      await UpdatePending.mark(prefs, prepared, from: '2.8.0', atQuit: false);
      final failed = await UpdatePending.take(prefs, '2.8.0', runningBuild: 79);
      expect(failed, isA<LastUpdateNotInstalled>());
      final logTail = (failed as LastUpdateNotInstalled).log!;
      expect(logTail.split('\n').length, 60);
      expect(logTail, contains('line 79'));
      expect(logTail, isNot(contains('line 0\n')));
    });
  });
}
