import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart'
    show ValueListenable, ValueNotifier, kIsWeb;
import 'package:path/path.dart' as p;

import 'app_updater.dart';
import 'update_check_service.dart';
import 'update_manifest.dart';

/// Maximum download rate for background updates (about 16 Mbit/s).
const int kBackgroundBytesPerSecond = 2000000;

/// Retry backoff schedule after a background download network error.
const List<Duration> kBackgroundRetryWaits = [
  Duration(minutes: 5),
  Duration(minutes: 15),
  Duration(hours: 1),
];

/// Background download and install-at-quit coordinator for desktop updates.
///
/// Serializes all lifecycle operations ([start], [found], [turnOff],
/// [applyAtQuit]) through a single async queue and persists state in
/// `state.json` under an exclusive lock file (`state.lock`).
class BackgroundUpdater {
  BackgroundUpdater({
    required Future<Directory?> Function() root,
    required AppUpdater Function(Directory root) makeUpdater,
    required Future<({String version, int? build})> Function() running,
    int? bytesPerSecond = kBackgroundBytesPerSecond,
    List<Duration> retryWaits = kBackgroundRetryWaits,
    DateTime Function() now = DateTime.now,
    bool storeBuild = kStoreBuild,
    UpdatePlatform? platform,
    List<String>? trustedKeys,
  })  : _rootOf = root,
        _makeUpdater = makeUpdater,
        _running = running,
        _rate = bytesPerSecond,
        _retryWaits = retryWaits,
        _now = now,
        _storeBuild = storeBuild,
        _platform = platform ?? UpdatePlatform.current,
        _trustedKeys = trustedKeys ?? kUpdateSigningPublicKeys;

  final Future<Directory?> Function() _rootOf;
  final AppUpdater Function(Directory root) _makeUpdater;
  final Future<({String version, int? build})> Function() _running;
  final int? _rate;
  final List<Duration> _retryWaits;
  final DateTime Function() _now;
  final bool _storeBuild;
  final UpdatePlatform? _platform;
  final List<String> _trustedKeys;

  /// Whether background updates are permitted on this build and platform.
  bool get enabled =>
      !_storeBuild &&
      _platform != null &&
      kUpdateDownloadHost.isNotEmpty &&
      _trustedKeys.isNotEmpty;

  final _state = ValueNotifier<BackgroundUpdateState>(const BackgroundIdle());

  /// Current background update state.
  ValueListenable<BackgroundUpdateState> get state => _state;

  Directory? _root;
  AppUpdater? _updater;
  UpdateInfo? _release;
  String? _dir;
  String? _staged;
  String? _failed;

  Future<void>? _job;
  UpdateCancelToken? _token;
  Timer? _retry;
  int _retries = 0;

  Future<void> _queue = Future.value();

  bool _started = false;
  bool _off = false;
  bool _paused = false;
  bool _handedOver = false;
  bool _disposed = false;

  /// The [AppUpdater] bound to the storage root, once [start] opens it.
  AppUpdater? get updater => _updater;

  Future<T> _serial<T>(Future<T> Function() f) {
    final done = _queue.then((_) => f());
    _queue = done.then((_) {}, onError: (Object _) {});
    return done;
  }

  // -- Startup restoration ---------------------------------------------------

  /// Restores persisted background state from a previous run and resumes any
  /// unfinished or ready update. No-ops on Store builds and non-desktop platforms.
  Future<void> start() => _serial(() async {
        _off = false;
        if (_disposed || !enabled) return;
        if (!_started) await _restore();
        _kick();
      });

  Future<void> _restore() async {
    _started = true;
    if (!enabled) return;
    final root = await _openRoot();
    if (root == null) return;
    final saved = await _read();
    await _sweep(keep: saved?.dir);
    if (saved == null) return;
    if (saved.invalidRelease) {
      await _discard(keepFailed: false);
      return;
    }
    _failed = saved.failed;
    final release = saved.release;
    final dir = saved.dir;
    if (release == null || dir == null) return;

    // Re-verify the persisted signed manifest before trusting state.json or
    // recording _staged.
    final verified = await _verifyPersistedRelease(release);
    if (verified == null) {
      _dir = dir;
      await _discard(keepFailed: false);
      return;
    }
    _release = verified;
    _dir = dir;
    if (saved.staged != null) {
      final normalizedStaged = p.normalize(saved.staged!);
      if (_updater?.isOwnedStagedDir(normalizedStaged) ?? false) {
        _staged = normalizedStaged;
      }
    }

    final key = releaseKey(verified.version, verified.build);
    final now = await _running();
    final notNewer = compareReleases(
          verified.version,
          verified.build,
          now.version,
          now.build,
        ) <=
        0;
    final adopted = _updater?.adoptWorkDir(verified.version, dir) ?? false;
    if (saved.applying != null) {
      await _write(applying: null);
      if (notNewer) {
        await _discard(keepFailed: _failed != key);
        return;
      }
      final log = adopted ? _logIn(dir) : null;
      if (log == null || !File(updateSkippedMarkerFor(log)).existsSync()) {
        // Handed to the installer at the last quit and did not take effect:
        // record as failed so it is never retried in a loop on every quit.
        _failed = key;
        await _discard(keepFailed: true);
        return;
      }
      // Put off cleanly (skipped marker present): re-prepare below.
    }
    if (notNewer || _failed == key) {
      await _discard(keepFailed: !notNewer);
      return;
    }
    if (!adopted) {
      await _discard(keepFailed: true);
    }
  }

  Future<UpdateInfo?> _verifyPersistedRelease(UpdateInfo persisted) async {
    final platform = _platform;
    final manifest = persisted.signedManifest;
    if (platform == null || manifest == null) return null;
    final verified = await verifyAndParseSignedManifest(
      manifest,
      platform: platform,
      trustedKeys: _trustedKeys,
    );
    if (verified == null) return null;
    if (!sameRelease(verified, persisted)) return null;
    if (verified.downloadUrl != persisted.downloadUrl ||
        verified.package?.url != persisted.package?.url ||
        verified.package?.size != persisted.package?.size) {
      return null;
    }
    return verified;
  }

  // -- Release discovered ----------------------------------------------------

  /// Handles a newly discovered release [info]. Supersedes any older held
  /// release, ignores older or previously failed releases.
  Future<void> found(UpdateInfo info) => _serial(() async {
        if (_off || _disposed || !enabled || info.package == null) return;
        if (!_started) await _restore();
        if (_updater == null) return;
        if (info.signedManifest != null) {
          final verified = await _verifyPersistedRelease(info);
          if (verified == null) return;
          info = verified;
        }
        if (_failed == releaseKey(info.version, info.build)) return;
        final held = _release;
        if (held != null && sameRelease(held, info)) {
          _retries = 0;
          _kick();
          return;
        }
        if (held != null &&
            compareReleases(info.version, info.build, held.version, held.build) <=
                0) {
          return;
        }
        final now = await _running();
        if (compareReleases(info.version, info.build, now.version, now.build) <=
            0) {
          return;
        }
        await _stopJob();
        await _discard(keepFailed: true);
        _release = info;
        _retries = 0;
        _kick();
      });

  // -- Toggle off ------------------------------------------------------------

  /// Disables background updates, cancels active work, and cleans up all
  /// downloaded and staged files.
  Future<void> turnOff() => _serial(() async {
        _off = true;
        if (!enabled) return;
        await _stopJob();
        if (_root == null) await _openRoot();
        await _discard();
        _set(const BackgroundIdle());
      });

  // -- Foreground handoff ----------------------------------------------------

  /// Returns a retargeted [PreparedUpdate] if [info] is already staged and
  /// ready, or null otherwise.
  PreparedUpdate? preparedFor(UpdateInfo info, UpdateThen then) {
    final s = _state.value;
    final updater = _updater;
    if (s is! BackgroundReady ||
        updater == null ||
        !sameRelease(s.info, info)) {
      return null;
    }
    return updater.retarget(s.prepared, then);
  }

  /// Pauses background work while the foreground update dialog downloads.
  Future<void> pause() async {
    _paused = true;
    _retry?.cancel();
    await _stopJob();
  }

  /// Resumes background work after the foreground dialog closes without
  /// quitting.
  void resume() {
    _paused = false;
    _kick();
  }

  /// Records whether the foreground dialog already handed off installation.
  void handedOver(bool handed) => _handedOver = handed;

  // -- Apply at quit ---------------------------------------------------------

  /// Launches a ready, non-admin background update with [UpdateThen.atQuit].
  /// Returns true if handed over to the installer/helper. Never throws.
  Future<bool> applyAtQuit({
    Future<void> Function(PreparedUpdate prepared)? note,
    Future<void> Function()? unnote,
  }) =>
      _serial(() => _applyAtQuit(note: note, unnote: unnote));

  Future<bool> _applyAtQuit({
    Future<void> Function(PreparedUpdate prepared)? note,
    Future<void> Function()? unnote,
  }) async {
    try {
      if (_off || _handedOver || _disposed || !enabled) return false;
      final s = _state.value;
      final updater = _updater;
      if (s is! BackgroundReady || !s.atQuit || updater == null) return false;
      final lock = await _lock();
      if (lock == null) return false;
      try {
        final saved = await _read();
        final held = saved?.release;
        if (held == null ||
            !sameRelease(held, s.info) ||
            saved!.applying != null) {
          return false;
        }
        final prepared = updater.retarget(s.prepared, UpdateThen.atQuit);
        var marked = false;
        try {
          await updater.launch(
            prepared,
            beforeStart: () async {
              try {
                final skipped = File(updateSkippedMarkerFor(prepared.logPath));
                if (await skipped.exists()) await skipped.delete();
              } on FileSystemException {
                // Best-effort cleanup of stale skipped marker.
              }
              final wrote = await _write(
                applying: _now().toUtc().toIso8601String(),
                locked: true,
              );
              if (!wrote) {
                throw const FileSystemException(
                  'Failed to persist applying marker before launch',
                );
              }
              marked = true;
              await note?.call(prepared);
            },
          );
        } catch (_) {
          if (marked) {
            try {
              await _write(applying: null, locked: true);
            } catch (_) {}
            try {
              await unnote?.call();
            } catch (_) {}
          }
          rethrow;
        }
        _set(BackgroundApplied(s.info));
        return true;
      } finally {
        await _unlock(lock);
      }
    } catch (_) {
      return false;
    }
  }

  /// Waits for any active background download/prepare job to settle. Useful in
  /// tests and graceful shutdown.
  Future<void> waitForIdle() async {
    await _queue;
    final job = _job;
    if (job != null) {
      try {
        await job;
      } catch (_) {}
    }
  }

  void dispose() {
    _disposed = true;
    _retry?.cancel();
    _token?.cancel();
  }

  // -- Worker loop -----------------------------------------------------------

  void _kick() {
    if (_off ||
        _paused ||
        _disposed ||
        !enabled ||
        _job != null ||
        _release == null ||
        _updater == null) {
      return;
    }
    final s = _state.value;
    if (s is BackgroundReady && sameRelease(s.info, _release!)) return;
    if (s is BackgroundApplied) return;
    _retry?.cancel();
    final token = _token = UpdateCancelToken();
    _job = _work(_release!, token).whenComplete(() {
      _job = null;
      if (identical(_token, token)) _token = null;
    });
  }

  Future<void> _stopJob() async {
    _retry?.cancel();
    _token?.cancel();
    final job = _job;
    if (job != null) {
      try {
        await job;
      } catch (_) {}
    }
  }

  Future<void> _work(UpdateInfo info, UpdateCancelToken token) async {
    final updater = _updater!;
    try {
      final check = updater.check(info);
      if (check is! CanInstall) {
        _set(const BackgroundIdle());
        return;
      }
      _dir = (await updater.workDirFor(info.version)).path;
      await _write();
      var file = updater.downloadedFile(info)!;
      if (!await updater.stillTheRelease(file, info)) {
        if (token.cancelled) return;
        _set(BackgroundDownloading(info, 0, info.package!.size));
        var shown = -1;
        file = await updater.download(
          info,
          cancel: token,
          resume: true,
          bytesPerSecond: _rate,
          onProgress: (got, total) {
            final percent = total <= 0 ? 0 : got * 100 ~/ total;
            if (percent == shown) return;
            shown = percent;
            _set(BackgroundDownloading(info, got, total));
          },
        );
      }
      if (token.cancelled) return;
      _set(BackgroundPreparing(info));
      final now = await _running();
      final prepared = await updater.prepare(
        info,
        file,
        check.target,
        currentVersion: now.version,
        currentBuild: now.build,
        reopen: false,
        lowPriority: true,
      );
      if (token.cancelled) {
        await _deleteStaged(prepared.staged);
        return;
      }
      _staged = prepared.staged != null &&
              updater.isOwnedStagedDir(prepared.staged!)
          ? prepared.staged
          : null;
      await _write();
      _retries = 0;
      _set(
        BackgroundReady(
          info,
          prepared,
          atQuit: !updater.needsAdmin(check.target),
        ),
      );
    } on UpdateCancelled {
      if (!_off) _set(const BackgroundIdle());
    } on UpdateFailure catch (f) {
      if (token.cancelled) return;
      _set(BackgroundFailed(info, f));
      if (f.code == UpdateFailureCode.downloadFailed &&
          _retries < _retryWaits.length) {
        final wait = _retryWaits[_retries++];
        _retry?.cancel();
        _retry = Timer(wait, () => _serial(() async => _kick()));
      }
    } catch (e) {
      if (token.cancelled) return;
      _set(
        BackgroundFailed(
          info,
          UpdateFailure(
            UpdateFailureCode.downloadFailed,
            'The background update stopped: $e',
            e,
          ),
        ),
      );
    }
  }

  void _set(BackgroundUpdateState s) {
    if (_disposed) return;
    _state.value = s;
  }

  // -- Persistence -----------------------------------------------------------

  Future<Directory?> _openRoot() async {
    if (_root != null) return _root;
    try {
      final root = await _rootOf();
      if (root == null) return null;
      await root.create(recursive: true);
      if (!kIsWeb &&
          !Platform.isWindows &&
          FileStat.statSync(root.path).mode & 0x12 != 0) {
        return null;
      }
      _root = root;
      _updater = _makeUpdater(root);
      return root;
    } catch (_) {
      return null;
    }
  }

  File get _stateFile => File(p.join(_root!.path, 'state.json'));

  Future<_Saved?> _read() async {
    if (_root == null) return null;
    try {
      final raw = jsonDecode(await _stateFile.readAsString());
      if (raw is! Map) return null;
      String? text(String k) => raw[k] is String ? raw[k] as String : null;
      final hasRawRelease = raw.containsKey('release') && raw['release'] != null;
      final release = releaseFromJson(raw['release']);
      final dir = text('dir');
      final held = release != null && dir != null;
      return _Saved(
        held ? release : null,
        held ? dir : null,
        staged: text('staged'),
        failed: text('failed'),
        applying: text('applying'),
        invalidRelease: hasRawRelease && !held,
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool> _write({Object? applying = _keep, bool locked = false}) async {
    final root = _root;
    final release = _release;
    if (root == null) return false;
    final lock = locked ? null : await _lock();
    if (!locked && lock == null) return false;
    try {
      final String? applyingNow = identical(applying, _keep)
          ? (await _read())?.applying
          : applying as String?;
      if (release == null || _dir == null) {
        if (_failed == null) {
          if (await _stateFile.exists()) await _stateFile.delete();
          return true;
        }
      }
      final json = <String, Object?>{
        'v': 1,
        if (release != null) 'release': releaseToJson(release),
        if (_dir != null) 'dir': _dir,
        if (_staged != null) 'staged': _staged,
        if (_failed != null) 'failed': _failed,
        if (applyingNow != null) 'applying': applyingNow,
      };
      final tmp = File('${_stateFile.path}.new');
      await tmp.writeAsString(jsonEncode(json), flush: true);
      await tmp.rename(_stateFile.path);
      return true;
    } catch (_) {
      return false;
    } finally {
      if (lock != null) await _unlock(lock);
    }
  }

  Future<void> _discard({bool keepFailed = false}) async {
    final dir = _dir;
    final staged = _staged;
    _release = null;
    _dir = null;
    _staged = null;
    if (!keepFailed) _failed = null;
    _set(const BackgroundIdle());
    final ownedDir = dir == null ? null : _ownedWorkDirPath(dir);
    if (ownedDir != null) {
      await _deletePath(ownedDir);
    }
    await _deleteStaged(staged);
    await _write(applying: null);
  }

  String? _ownedWorkDirPath(String dir) {
    final root = _root;
    if (root == null || dir.isEmpty || dir.contains('\u0000')) return null;
    try {
      final normalizedDir = p.normalize(dir);
      final normalizedRoot = p.normalize(root.path);
      if (!p.equals(p.dirname(normalizedDir), normalizedRoot)) return null;
      if (!p.basename(normalizedDir).startsWith(kUpdateWorkDirPrefix)) {
        return null;
      }
      if (FileSystemEntity.typeSync(normalizedDir, followLinks: false) !=
          FileSystemEntityType.directory) {
        return null;
      }
      final realRoot = root.resolveSymbolicLinksSync();
      final realDir = Directory(normalizedDir).resolveSymbolicLinksSync();
      if (!p.equals(p.dirname(realDir), realRoot)) return null;
      return normalizedDir;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> _deleteStaged(String? path) async {
    if (path == null) return;
    final normalizedPath = p.normalize(path);
    if (!(_updater?.isOwnedStagedDir(normalizedPath) ?? false)) return;
    await _deletePath(normalizedPath);
  }

  Future<void> _sweep({String? keep}) async {
    final root = _root;
    if (root == null) return;
    try {
      await for (final e in root.list(followLinks: false)) {
        if (e is! Directory || !p.basename(e.path).startsWith(kUpdateWorkDirPrefix)) {
          continue;
        }
        final owned = _ownedWorkDirPath(e.path);
        if (owned == null) continue;
        if (keep != null && p.equals(owned, p.normalize(keep))) {
          continue;
        }
        await _deletePath(owned);
      }
    } on FileSystemException {
      // Retried on the next start.
    }
  }

  static Future<void> _deletePath(String path) async {
    try {
      final d = Directory(path);
      if (await d.exists()) await d.delete(recursive: true);
    } on FileSystemException {
      // Left for next sweep.
    }
  }

  static String? _logIn(String dir) {
    for (final name in const ['setup.log', 'swap.log']) {
      final log = p.join(dir, name);
      if (File(log).existsSync() ||
          File(updateSkippedMarkerFor(log)).existsSync()) {
        return log;
      }
    }
    return null;
  }

  Future<RandomAccessFile?> _lock() async {
    final root = _root;
    if (root == null) return null;
    RandomAccessFile? f;
    try {
      f = await File(p.join(root.path, 'state.lock'))
          .open(mode: FileMode.append);
      await f.lock(FileLock.blockingExclusive).timeout(const Duration(seconds: 3));
      return f;
    } catch (_) {
      try {
        await f?.close();
      } catch (_) {}
      return null;
    }
  }

  static Future<void> _unlock(RandomAccessFile f) async {
    try {
      await f.unlock();
    } catch (_) {}
    try {
      await f.close();
    } catch (_) {}
  }
}

const Object _keep = Object();

class _Saved {
  const _Saved(
    this.release,
    this.dir, {
    this.staged,
    this.failed,
    this.applying,
    this.invalidRelease = false,
  });
  final UpdateInfo? release;
  final String? dir;
  final String? staged;
  final String? failed;
  final String? applying;
  final bool invalidRelease;
}

/// Serializes [info] for `state.json`.
Map<String, Object?> releaseToJson(UpdateInfo info) => {
      'version': info.version,
      if (info.build != null) 'build': info.build,
      'downloadUrl': info.downloadUrl,
      if (info.notes != null) 'notes': info.notes,
      'critical': info.critical,
      if (info.package != null)
        'package': {
          'url': info.package!.url.toString(),
          'sha256': info.package!.sha256,
          'size': info.package!.size,
        },
      if (info.signedManifest != null) 'manifest': info.signedManifest,
    };

Map<String, Object?>? _stringKeyMap(Object? raw) {
  if (raw is! Map) return null;
  final out = <String, Object?>{};
  for (final entry in raw.entries) {
    if (entry.key is! String) return null;
    out[entry.key as String] = entry.value;
  }
  return out;
}

/// Deserializes a release from `state.json`, re-validating every trust bound
/// via [UpdatePackage.parse] and [isAllowedReleasePage].
UpdateInfo? releaseFromJson(Object? raw) {
  if (raw is! Map) return null;
  final version = raw['version'];
  final downloadUrl = raw['downloadUrl'];
  final build = raw['build'];
  final notes = raw['notes'];
  final pkg = UpdatePackage.parse(raw['package']);
  if (version is! String ||
      !RegExp(r'^\d+(\.\d+){0,3}(-[A-Za-z0-9.-]+)?$').hasMatch(version) ||
      downloadUrl is! String ||
      pkg == null) {
    return null;
  }
  final page = Uri.tryParse(downloadUrl);
  if (page == null || !isAllowedReleasePage(page)) return null;
  return UpdateInfo(
    version: version,
    build: build is int ? build : null,
    downloadUrl: downloadUrl,
    notes: notes is String ? notes : null,
    critical: raw['critical'] == true,
    package: pkg,
    signedManifest: _stringKeyMap(raw['manifest']),
  );
}

/// State emitted by [BackgroundUpdater.state].
sealed class BackgroundUpdateState {
  const BackgroundUpdateState();

  /// Release associated with this state, or null when idle.
  UpdateInfo? get info => null;
}

class BackgroundIdle extends BackgroundUpdateState {
  const BackgroundIdle();
}

class BackgroundDownloading extends BackgroundUpdateState {
  const BackgroundDownloading(this.info, this.received, this.total);
  @override
  final UpdateInfo info;
  final int received;
  final int total;
}

class BackgroundPreparing extends BackgroundUpdateState {
  const BackgroundPreparing(this.info);
  @override
  final UpdateInfo info;
}

class BackgroundReady extends BackgroundUpdateState {
  const BackgroundReady(this.info, this.prepared, {required this.atQuit});
  @override
  final UpdateInfo info;
  final PreparedUpdate prepared;
  final bool atQuit;
}

class BackgroundFailed extends BackgroundUpdateState {
  const BackgroundFailed(this.info, this.failure);
  @override
  final UpdateInfo info;
  final UpdateFailure failure;
}

class BackgroundApplied extends BackgroundUpdateState {
  const BackgroundApplied(this.info);
  @override
  final UpdateInfo info;
}
