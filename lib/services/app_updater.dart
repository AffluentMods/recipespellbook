import 'dart:async';
import 'dart:convert' show jsonDecode, jsonEncode, utf8;
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'update_check_service.dart';
import 'update_manifest.dart';

/// Backoff delays before retrying a dropped download connection.
const kDownloadResumeWaits = [
  Duration(seconds: 1),
  Duration(seconds: 2),
  Duration(seconds: 4),
];

/// What happens once an update finishes installing.
enum UpdateThen { reopen, stay, atQuit }

/// Windows Inno Setup uninstall registry key (matching `windows/installer.iss`).
const String kWindowsUninstallKey =
    r'Software\Microsoft\Windows\CurrentVersion\Uninstall\{6F1C2B7E-3D4A-4E9B-9B51-7A2E8C5D4F10}_is1';

/// Temporary working directory prefix for update artifacts and logs.
const String kUpdateWorkDirPrefix = 'rsb-update-';

/// Platform executable / bundle names for Recipe Spellbook.
const String kWindowsExecutableName = 'recipespellbook.exe';
const String kMacAppBundleName = 'Recipe Spellbook.app';
const String kLinuxExecutableName = 'recipespellbook';

/// Failure categories reported by [UpdateFailure].
enum UpdateFailureCode {
  notSigned,
  downloadFailed,
  fileMismatch,
  installFailed,
}

/// Core desktop in-app updater engine for Recipe Spellbook.
///
/// Pipeline:
/// 1. [check]: verifies this installation can update itself in place.
/// 2. [download]: streams the signed artifact from [kUpdateDownloadHost] into
///    an owner-only working directory, enforcing byte limits, safe redirects,
///    resumable retries, optional bandwidth throttling, and SHA-256 verification.
/// 3. [prepare]: re-hashes the file, stages platform artifacts (Windows setup
///    args, macOS read-only DMG mount + ditto + Info.plist version check, Linux
///    safe tar-slip-checked unpack), and writes atomic swap scripts where needed.
/// 4. [launch]: re-verifies every staged/checked file before starting the
///    installer or helper; on Windows waits for Inno Setup to create its log so
///    a cancelled UAC prompt never leaves the user without the app.
/// 5. [UpdatePending]: records the pending update across restart and classifies
///    the outcome on the next launch.
class AppUpdater {
  AppUpdater({
    http.Client Function()? clientFactory,
    ProcessStarter? start,
    ProcessRunner? run,
    Directory? tempRoot,
    String? executable,
    int? pid,
    Map<String, String>? environment,
    UpdatePlatform? platform,
    String systemRoot = '/',
    Duration setupStartTimeout = kSetupStartTimeout,
    Duration setupPoll = const Duration(milliseconds: 250),
    Duration setupQuietWait = const Duration(milliseconds: 1500),
    List<Duration> resumeWaits = kDownloadResumeWaits,
    bool Function(String installDir)? windowsNeedsAdmin,
  })  : _setupStartTimeout = setupStartTimeout,
        _resumeWaits = resumeWaits,
        _setupPoll = setupPoll,
        _setupQuietWait = setupQuietWait,
        _clientFactory = clientFactory ?? http.Client.new,
        _start = start ?? _startProcess,
        _run = run ?? _runProcess,
        _tempRoot = tempRoot,
        _executable = executable ?? (kIsWeb ? '' : Platform.resolvedExecutable),
        _pid = pid ??
            (!kIsWeb &&
                    (Platform.isWindows || Platform.isLinux || Platform.isMacOS)
                ? _ownPid()
                : 0),
        _env = environment ?? (kIsWeb ? const {} : Platform.environment),
        _platform = platform ?? UpdatePlatform.current,
        _systemRoot = systemRoot,
        _windowsNeedsAdmin = windowsNeedsAdmin ?? _windowsInstallNeedsAdmin;

  final http.Client Function() _clientFactory;
  final ProcessStarter _start;
  final ProcessRunner _run;
  final Directory? _tempRoot;
  final String _executable;
  final int _pid;
  final Map<String, String> _env;
  final UpdatePlatform? _platform;
  final bool Function(String installDir) _windowsNeedsAdmin;
  final String _systemRoot;
  final Duration _setupStartTimeout;
  final Duration _setupPoll;
  final Duration _setupQuietWait;
  final List<Duration> _resumeWaits;

  static int _ownPid() => pid;

  final _workDirs = <String, Directory>{};

  /// Returns the working directory created or adopted for [version].
  Directory workDir(String version) =>
      _workDirs[version] ??
      (throw StateError('No folder was made for $version'));

  Future<Directory> _madeWorkDir(String version) async {
    final had = _workDirs[version];
    if (had != null && await had.exists()) return had;
    final made = await (_tempRoot ?? Directory.systemTemp)
        .createTemp('$kUpdateWorkDirPrefix${_safeName(version)}-');
    if (!kIsWeb &&
        !Platform.isWindows &&
        FileStat.statSync(made.path).mode & 0x3f != 0) {
      throw FileSystemException(
        'Others can open the folder made for the update',
        made.path,
      );
    }
    return _workDirs[version] = made;
  }

  /// Creates or returns the working directory for [version].
  Future<Directory> workDirFor(String version) => _madeWorkDir(version);

  /// Safely adopts a working directory created by a previous run under
  /// [_tempRoot] for [version]. Rejects traversal, symlinks, mismatched names,
  /// or group/other-accessible directories on POSIX platforms.
  bool adoptWorkDir(String version, String path) {
    final root = _tempRoot;
    if (root == null) return false;
    try {
      final normalizedPath = p.normalize(path);
      final normalizedRoot = p.normalize(root.path);
      if (path.contains('\u0000')) return false;
      final base = p.basename(normalizedPath);
      if (base == '.' || base == '..' || base.contains('..')) return false;
      if (!p.equals(p.dirname(normalizedPath), normalizedRoot)) return false;
      if (!base.startsWith('$kUpdateWorkDirPrefix${_safeName(version)}-')) {
        return false;
      }
      if (FileSystemEntity.typeSync(normalizedPath, followLinks: false) !=
          FileSystemEntityType.directory) {
        return false;
      }
      // Verify canonical real path stays directly under canonical root.
      final realRoot = root.resolveSymbolicLinksSync();
      final realDir = Directory(normalizedPath).resolveSymbolicLinksSync();
      if (!p.equals(p.dirname(realDir), realRoot)) return false;
      if (!kIsWeb &&
          !Platform.isWindows &&
          FileStat.statSync(normalizedPath).mode & 0x3f != 0) {
        return false;
      }
    } on FileSystemException {
      return false;
    }
    _workDirs[version] = Directory(p.normalize(path));
    return true;
  }

  /// Whether [path] is a real (non-symlink) staged update directory owned by
  /// this installation under the exact expected parent directory and staging
  /// basename pattern. Always false on Windows (which uses no staged app dir).
  bool isOwnedStagedDir(String path) {
    final platform = _platform;
    if (platform == null ||
        platform == UpdatePlatform.windows ||
        path.isEmpty ||
        path.contains('\u0000') ||
        _executable.isEmpty) {
      return false;
    }
    final String expectedParent;
    final bool Function(String base) nameOk;
    switch (platform) {
      case UpdatePlatform.linux:
        final installDir = p.dirname(_executable);
        expectedParent = p.dirname(installDir);
        nameOk = (base) =>
            base.startsWith('.rsb-update-') &&
            base.length > '.rsb-update-'.length &&
            !base.contains('..');
      case UpdatePlatform.macos:
        final bundle = macBundleOf(_executable);
        if (bundle == null) return false;
        expectedParent = p.dirname(bundle);
        final prefix = '.${p.basenameWithoutExtension(bundle)}-update-';
        nameOk = (base) =>
            base.startsWith(prefix) &&
            base.endsWith('.app') &&
            base.length > prefix.length + '.app'.length &&
            !base.contains('..');
      case UpdatePlatform.windows:
        return false;
    }
    try {
      final normalizedPath = p.normalize(path);
      final normalizedParent = p.normalize(expectedParent);
      final base = p.basename(normalizedPath);
      if (base == '.' || base == '..' || !nameOk(base)) return false;
      if (!p.equals(p.dirname(normalizedPath), normalizedParent)) return false;
      if (FileSystemEntity.typeSync(normalizedPath, followLinks: false) !=
          FileSystemEntityType.directory) {
        return false;
      }
      final realParent = Directory(normalizedParent).resolveSymbolicLinksSync();
      final realStaged = Directory(normalizedPath).resolveSymbolicLinksSync();
      return p.equals(p.dirname(realStaged), realParent);
    } on FileSystemException {
      return false;
    }
  }

  /// Path to the downloaded artifact for [info], or null if no workdir exists.
  File? downloadedFile(UpdateInfo info) {
    final dir = _workDirs[info.version];
    final pkg = info.package;
    if (dir == null || pkg == null) return null;
    return File(p.join(dir.path, _safeName(pkg.fileName)));
  }

  /// Verifies [file] still matches [info]'s signed size and SHA-256. Deletes
  /// [file] if it exists and mismatches.
  Future<bool> stillTheRelease(File file, UpdateInfo info) async {
    final pkg = info.package;
    if (pkg == null) return false;
    try {
      if (!await file.exists()) return false;
      await _checkStill(file, sha256: pkg.sha256, size: pkg.size);
      return true;
    } on UpdateFailure {
      return false;
    }
  }

  Future<bool> _matchesRelease(
    File file, {
    required String sha256,
    required int size,
  }) async {
    try {
      if (!await file.exists()) return false;
      if (await file.length() != size) return false;
      final hash = (await crypto.sha256.bind(file.openRead()).first).toString();
      return hash == sha256;
    } on FileSystemException {
      return false;
    }
  }

  static String _stageSuffix() {
    final rng = math.Random.secure();
    final buf = StringBuffer();
    for (var i = 0; i < 8; i++) {
      buf.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buf.toString();
  }

  Future<void> _checkStill(
    File file, {
    required String sha256,
    required int size,
  }) async {
    final int found;
    final String hash;
    try {
      found = await file.length();
      hash = (await crypto.sha256.bind(file.openRead()).first).toString();
    } on FileSystemException catch (e) {
      throw UpdateFailure(
        UpdateFailureCode.fileMismatch,
        'The downloaded file could not be read again: ${e.message}',
        e,
      );
    }
    if (found == size && hash == sha256) return;
    try {
      await file.delete();
    } on FileSystemException {
      // Nothing runs the mismatched file.
    }
    throw UpdateFailure(
      UpdateFailureCode.fileMismatch,
      'The file changed after it was checked: expected $size bytes with '
      'SHA-256 $sha256, found $found with $hash.',
    );
  }

  // -- 1. Eligibility check --------------------------------------------------

  /// Checks whether this running copy can install [info] itself.
  UpdateEligibility check(UpdateInfo info) {
    final platform = _platform;
    if (platform == null) {
      return const CannotInstall(InstallBlock.notAComputer);
    }
    if (info.package == null) {
      return const CannotInstall(InstallBlock.noPackage);
    }
    switch (platform) {
      case UpdatePlatform.windows:
        final dir = p.dirname(_executable);
        final hasUninstaller = _safeList(dir).any(
          (f) => RegExp(
            r'^unins\d{3}\.exe$',
            caseSensitive: false,
          ).hasMatch(p.basename(f)),
        );
        if (!hasUninstaller) {
          return CannotInstall(InstallBlock.notInstalledBySetup, place: dir);
        }
        return CanInstall(
          InstallTarget(
            platform: platform,
            executable: _executable,
            installDir: dir,
          ),
        );
      case UpdatePlatform.linux:
        if (_env.containsKey('FLATPAK_ID') ||
            _env.containsKey('SNAP') ||
            _env.containsKey('APPIMAGE')) {
          return CannotInstall(
            InstallBlock.systemPackage,
            place: p.dirname(_executable),
          );
        }
        final dir = p.dirname(_executable);
        if (_executable ==
                p.join(
                  _systemRoot,
                  'opt',
                  'recipespellbook',
                  kLinuxExecutableName,
                ) &&
            File(
              p.join(
                _systemRoot,
                'usr',
                'share',
                'pixmaps',
                'recipespellbook.png',
              ),
            ).existsSync()) {
          return CannotInstall(InstallBlock.packageManager, place: dir);
        }
        if (!_writable(dir) || !_writable(p.dirname(dir))) {
          return CannotInstall(InstallBlock.folderNotWritable, place: dir);
        }
        return CanInstall(
          InstallTarget(
            platform: platform,
            executable: _executable,
            installDir: dir,
          ),
        );
      case UpdatePlatform.macos:
        final bundle = macBundleOf(_executable);
        if (bundle == null) {
          return CannotInstall(
            InstallBlock.notInstalledBySetup,
            place: p.dirname(_executable),
          );
        }
        if (bundle.startsWith('/Volumes/')) {
          return CannotInstall(InstallBlock.diskImage, place: bundle);
        }
        if (bundle.contains('/AppTranslocation/')) {
          return CannotInstall(InstallBlock.translocated, place: bundle);
        }
        if (!_writable(bundle) || !_writable(p.dirname(bundle))) {
          return CannotInstall(InstallBlock.folderNotWritable, place: bundle);
        }
        return CanInstall(
          InstallTarget(
            platform: platform,
            executable: _executable,
            installDir: bundle,
          ),
        );
    }
  }

  /// Extracts the `.app` bundle path from a macOS executable path, or null.
  static String? macBundleOf(String executable) {
    final macos = p.posix.dirname(executable);
    final contents = p.posix.dirname(macos);
    final bundle = p.posix.dirname(contents);
    if (p.posix.basename(macos) != 'MacOS' ||
        p.posix.basename(contents) != 'Contents' ||
        !bundle.endsWith('.app')) {
      return null;
    }
    return bundle;
  }

  // -- 2. Download -----------------------------------------------------------

  /// Streams [info]'s signed package into the version's working directory,
  /// verifying exact byte length and SHA-256 before moving it into place.
  Future<File> download(
    UpdateInfo info, {
    void Function(int received, int total)? onProgress,
    UpdateCancelToken? cancel,
    bool resume = false,
    int? bytesPerSecond,
  }) async {
    final pkg = info.package;
    if (pkg == null || !isAllowedDownloadUrl(pkg.url)) {
      throw const UpdateFailure(
        UpdateFailureCode.notSigned,
        'The release names no file for this computer that may be downloaded.',
      );
    }
    final File target;
    final File part;
    var had = 0;
    try {
      final dir = await _madeWorkDir(info.version);
      target = File(p.join(dir.path, _safeName(pkg.fileName)));
      if (await _matchesRelease(target, sha256: pkg.sha256, size: pkg.size)) {
        final stalePart = File('${target.path}.part');
        if (await stalePart.exists()) {
          try {
            await stalePart.delete();
          } on FileSystemException {
            // Best-effort cleanup.
          }
        }
        onProgress?.call(pkg.size, pkg.size);
        return target;
      }
      part = resume
          ? File('${target.path}.part')
          : File('${target.path}.${_stageSuffix()}.part');
      if (resume && await part.exists()) {
        had = await part.length();
        if (had <= 0 || had >= pkg.size) {
          had = 0;
          await part.delete();
        }
      } else if (!resume) {
        final stalePart = File('${target.path}.part');
        if (await stalePart.exists()) await stalePart.delete();
      }
    } on FileSystemException catch (e) {
      throw UpdateFailure(
        UpdateFailureCode.downloadFailed,
        'The temporary folder could not be written: ${e.message}',
        e,
      );
    }

    final client = _clientFactory();
    cancel?._onCancel = client.close;
    RandomAccessFile? out;
    try {
      var digest = _DigestSink();
      var hasher = crypto.sha256.startChunkedConversion(digest);
      var received = 0;
      http.StreamedResponse? coming;
      if (had > 0) {
        await for (final chunk in part.openRead()) {
          if (cancel?.cancelled ?? false) throw const UpdateCancelled();
          hasher.add(chunk);
          received += chunk.length;
        }
        out = await part.open(mode: FileMode.append);
        onProgress?.call(received, pkg.size);
      } else {
        final resp = await _get(client, pkg.url, cancel);
        final length = resp.contentLength;
        if (length != null && length != pkg.size) {
          await resp.stream.drain<void>();
          throw UpdateFailure(
            UpdateFailureCode.fileMismatch,
            'The site says the file is $length bytes; the signed release names '
            '${pkg.size}.',
          );
        }
        out = await part.open(mode: FileMode.write);
        onProgress?.call(0, pkg.size);
        coming = resp;
      }

      final paced = Stopwatch()..start();
      var pacedBytes = 0;
      var resumes = 0;
      while (true) {
        try {
          if (coming == null) {
            final again = await _get(client, pkg.url, cancel, from: received);
            if (again.statusCode == 200) {
              final length = again.contentLength;
              if (length != null && length != pkg.size) {
                await again.stream.drain<void>();
                throw UpdateFailure(
                  UpdateFailureCode.fileMismatch,
                  'The site says the file is $length bytes; the signed release '
                  'names ${pkg.size}.',
                );
              }
              await out!.close();
              out = null;
              out = await part.open(mode: FileMode.write);
              digest = _DigestSink();
              hasher = crypto.sha256.startChunkedConversion(digest);
              received = 0;
              onProgress?.call(0, pkg.size);
            } else if (again.headers['content-range'] !=
                'bytes $received-${pkg.size - 1}/${pkg.size}') {
              await again.stream.drain<void>();
              throw UpdateFailure(
                UpdateFailureCode.fileMismatch,
                'The site sent another part '
                '(${again.headers['content-range'] ?? 'none named'}) than the '
                'rest from byte $received of ${pkg.size}.',
              );
            }
            coming = again;
          }
          await for (final chunk
              in coming.stream.timeout(const Duration(seconds: 45))) {
            if (cancel?.cancelled ?? false) throw const UpdateCancelled();
            received += chunk.length;
            if (received > pkg.size) {
              throw UpdateFailure(
                UpdateFailureCode.fileMismatch,
                'More than the ${pkg.size} bytes the signed release names came; '
                'the download was stopped.',
              );
            }
            hasher.add(chunk);
            await out!.writeFrom(chunk);
            onProgress?.call(received, pkg.size);
            if (bytesPerSecond != null && bytesPerSecond > 0) {
              pacedBytes += chunk.length;
              final due = Duration(
                microseconds: pacedBytes *
                    Duration.microsecondsPerSecond ~/
                    bytesPerSecond,
              );
              final ahead = due - paced.elapsed;
              if (ahead > Duration.zero) await Future<void>.delayed(ahead);
            }
          }
          break;
        } on UpdateFailure {
          rethrow;
        } on UpdateCancelled {
          rethrow;
        } catch (e) {
          if ((cancel?.cancelled ?? false) || !_dropped(e)) rethrow;
          if (received == pkg.size) break;
          if (resumes >= _resumeWaits.length) rethrow;
          await Future<void>.delayed(_resumeWaits[resumes++]);
          if (cancel?.cancelled ?? false) throw const UpdateCancelled();
          coming = null;
        }
      }

      if (cancel?.cancelled ?? false) throw const UpdateCancelled();
      hasher.close();
      await out!.flush();
      await out.close();
      out = null;
      if (received != pkg.size) {
        throw UpdateFailure(
          UpdateFailureCode.fileMismatch,
          'Size: expected ${pkg.size} bytes, found $received.',
        );
      }
      final found = digest.value.toString();
      if (found != pkg.sha256) {
        throw UpdateFailure(
          UpdateFailureCode.fileMismatch,
          'SHA-256: expected ${pkg.sha256}, found $found.',
        );
      }
      await part.rename(target.path);
      return target;
    } on UpdateFailure catch (f) {
      await _quietDelete(
        part,
        out,
        keep: resume && f.code == UpdateFailureCode.downloadFailed,
      );
      rethrow;
    } on UpdateCancelled {
      await _quietDelete(part, out, keep: resume);
      rethrow;
    } catch (e) {
      await _quietDelete(
        part,
        out,
        keep: resume && (_dropped(e) || (cancel?.cancelled ?? false)),
      );
      if (cancel?.cancelled ?? false) throw const UpdateCancelled();
      final what = e is TimeoutException
          ? 'The site sent nothing for 45 seconds.'
          : e is FileSystemException
              ? 'The file could not be written: ${_fileError(e)}'
              : 'The download stopped: $e';
      throw UpdateFailure(UpdateFailureCode.downloadFailed, what, e);
    } finally {
      cancel?._onCancel = null;
      client.close();
    }
  }

  static bool _dropped(Object e) =>
      e is http.ClientException ||
      e is SocketException ||
      e is HttpException ||
      e is TimeoutException;

  Future<http.StreamedResponse> _get(
    http.Client client,
    Uri url,
    UpdateCancelToken? cancel, {
    int? from,
  }) async {
    var at = url;
    for (var hop = 0; hop < 4; hop++) {
      if (cancel?.cancelled ?? false) throw const UpdateCancelled();
      final req = http.Request('GET', at)
        ..followRedirects = false
        ..headers['Accept'] = '*/*';
      if (from != null) req.headers['Range'] = 'bytes=$from-';
      final resp = await client.send(req).timeout(const Duration(seconds: 30));
      final code = resp.statusCode;
      if (code >= 300 && code < 400) {
        final loc = resp.headers['location'];
        await resp.stream.drain<void>();
        final next = loc == null ? null : at.resolve(loc);
        if (next == null || !isAllowedDownloadUrl(next)) {
          throw UpdateFailure(
            UpdateFailureCode.downloadFailed,
            'The site sent the download elsewhere ($code to '
            '${next == null ? 'nowhere' : '${next.scheme}://${next.host}'}), '
            'which is not followed.',
          );
        }
        at = next;
        continue;
      }
      if (code == 416 && from != null) {
        await resp.stream.drain<void>();
        throw UpdateFailure(
          UpdateFailureCode.fileMismatch,
          'The site has no bytes from $from on (416): the part held is not of '
          'this file.',
        );
      }
      if (code != 200 && !(code == 206 && from != null)) {
        await resp.stream.drain<void>();
        throw UpdateFailure(
          UpdateFailureCode.downloadFailed,
          'The site answered $code for ${at.path}.',
        );
      }
      return resp;
    }
    throw const UpdateFailure(
      UpdateFailureCode.downloadFailed,
      'The site redirected the download more than three times.',
    );
  }

  // -- 3. Prepare ------------------------------------------------------------

  /// Re-verifies [file] and stages it for [target] without modifying the
  /// running copy.
  Future<PreparedUpdate> prepare(
    UpdateInfo info,
    File file,
    InstallTarget target, {
    required String currentVersion,
    int? currentBuild,
    bool reopen = true,
    bool lowPriority = false,
  }) async {
    if (compareReleases(info.version, info.build, currentVersion, currentBuild) <=
        0) {
      throw UpdateFailure(
        UpdateFailureCode.notSigned,
        'The release ${_named(info.version, info.build)} is not newer than '
        'this version (${_named(currentVersion, currentBuild)}): an update '
        'never goes back.',
      );
    }
    final pkg = info.package;
    if (pkg == null) {
      throw const UpdateFailure(
        UpdateFailureCode.notSigned,
        'The release names no file for this computer.',
      );
    }
    final Directory dir;
    try {
      dir = await _madeWorkDir(info.version);
    } on FileSystemException catch (e) {
      throw UpdateFailure(
        UpdateFailureCode.installFailed,
        'The temporary folder could not be written: ${e.message}',
        e,
      );
    }
    await _checkStill(file, sha256: pkg.sha256, size: pkg.size);
    switch (target.platform) {
      case UpdatePlatform.windows:
        final log = p.join(dir.path, 'setup.log');
        return PreparedUpdate(
          version: info.version,
          build: info.build,
          platform: UpdatePlatform.windows,
          executable: file.path,
          arguments: windowsInstallerArgs(logPath: log, relaunch: reopen),
          logPath: log,
          waitsForSetupLog: true,
          checks: [(path: file.path, sha256: pkg.sha256, size: pkg.size)],
        );
      case UpdatePlatform.linux:
        return _prepareLinux(
          info,
          file,
          target,
          dir,
          reopen: reopen,
          lowPriority: lowPriority,
        );
      case UpdatePlatform.macos:
        return _prepareMac(
          info,
          file,
          target,
          dir,
          reopen: reopen,
          lowPriority: lowPriority,
        );
    }
  }

  Future<ProcessResult> _runNiced(bool low, String exe, List<String> args) {
    if (low) {
      final nice = p.join(_systemRoot, 'usr', 'bin', 'nice');
      if (File(nice).existsSync()) {
        return _run(nice, ['-n', '10', exe, ...args]);
      }
    }
    return _run(exe, args);
  }

  /// Validates every entry listed by `tar -tzf` to prevent tar-slip path
  /// traversal or absolute writes before extracting.
  static bool isSafeTarEntry(String entry) {
    final trimmed = entry.trim();
    if (trimmed.isEmpty) return true;
    if (trimmed.contains('\u0000')) return false;
    if (trimmed.startsWith('/') || trimmed.startsWith(r'\')) return false;
    if (RegExp(r'^[A-Za-z]:').hasMatch(trimmed)) return false;
    final parts = trimmed.split(RegExp(r'[/\\]'));
    return !parts.contains('..');
  }

  Future<PreparedUpdate> _prepareLinux(
    UpdateInfo info,
    File file,
    InstallTarget target,
    Directory dir, {
    required bool reopen,
    bool lowPriority = false,
  }) async {
    final install = target.installDir;
    final staging = await _newFolderBeside(
      install,
      '.rsb-update-${_safeName(info.version)}-',
    );
    try {
      // List archive entries first and reject any path traversal or absolute
      // path before unpacking.
      final listing = await _run('tar', ['-tzf', file.path]);
      if (listing.exitCode != 0) {
        await _deleteIfThere(staging);
        throw UpdateFailure(
          UpdateFailureCode.installFailed,
          'Inspecting the archive failed (tar exit ${listing.exitCode}): '
          '${_short(listing.stderr)}',
        );
      }
      final entries = '${listing.stdout}'.split(RegExp(r'\r?\n'));
      for (final entry in entries) {
        if (!isSafeTarEntry(entry)) {
          await _deleteIfThere(staging);
          throw UpdateFailure(
            UpdateFailureCode.fileMismatch,
            'The archive contains an unsafe path: $entry',
          );
        }
      }

      final r = await _runNiced(
        lowPriority,
        'tar',
        ['-xzf', file.path, '-C', staging],
      );
      if (r.exitCode != 0) {
        await _deleteIfThere(staging);
        throw UpdateFailure(
          UpdateFailureCode.installFailed,
          'Unpacking the archive failed (tar exit ${r.exitCode}): '
          '${_short(r.stderr)}',
        );
      }

      // Compute full staged tree digest and reject any symlink escaping staging.
      final stagedDigest = await _computeStagedDigest(staging);

      var root = staging;
      if (!File(p.join(root, kLinuxExecutableName)).existsSync()) {
        final dirs = Directory(root).listSync().whereType<Directory>().toList();
        if (dirs.length == 1 &&
            File(p.join(dirs.single.path, kLinuxExecutableName)).existsSync()) {
          root = dirs.single.path;
        }
      }
      if (!File(p.join(root, kLinuxExecutableName)).existsSync()) {
        await _deleteIfThere(staging);
        throw const UpdateFailure(
          UpdateFailureCode.installFailed,
          'The archive holds no recipespellbook program.',
        );
      }

      final pkg = info.package!;
      final script = File(p.join(dir.path, 'swap.sh'));
      await script.writeAsString(kLinuxSwapScript);
      final log = p.join(dir.path, 'swap.log');
      return PreparedUpdate(
        version: info.version,
        build: info.build,
        platform: UpdatePlatform.linux,
        executable: '/bin/sh',
        arguments: [
          script.path,
          '$_pid',
          install,
          root,
          log,
          swapThen(reopen: reopen),
        ],
        logPath: log,
        staged: staging,
        stagedDigest: stagedDigest,
        checks: [
          (path: file.path, sha256: pkg.sha256, size: pkg.size),
          _scriptCheck(script.path, kLinuxSwapScript),
        ],
      );
    } on UpdateFailure {
      await _deleteIfThere(staging);
      rethrow;
    } on FileSystemException catch (e) {
      await _deleteIfThere(staging);
      throw UpdateFailure(
        UpdateFailureCode.installFailed,
        'The new version could not be unpacked: ${e.message}',
        e,
      );
    }
  }

  Future<PreparedUpdate> _prepareMac(
    UpdateInfo info,
    File file,
    InstallTarget target,
    Directory dir, {
    required bool reopen,
    bool lowPriority = false,
  }) async {
    final bundle = target.installDir;
    final mount = p.join(dir.path, 'mnt');
    final staged = await _newFolderBeside(
      bundle,
      '.${p.basenameWithoutExtension(bundle)}-update-${_safeName(info.version)}-',
      suffix: '.app',
    );
    var attached = false;
    try {
      await Directory(mount).create(recursive: true);
      final a = await _run('/usr/bin/hdiutil', [
        'attach',
        '-nobrowse',
        '-readonly',
        '-noautoopen',
        '-mountpoint',
        mount,
        file.path,
      ]);
      if (a.exitCode != 0) {
        throw UpdateFailure(
          UpdateFailureCode.installFailed,
          'The disk image could not be opened (hdiutil exit ${a.exitCode}): '
          '${_short(a.stderr)}',
        );
      }
      attached = true;
      final apps = Directory(mount)
          .listSync()
          .whereType<Directory>()
          .where((d) => d.path.endsWith('.app'))
          .toList();
      final same = apps
          .where(
            (d) =>
                p.basename(d.path) == p.basename(bundle) ||
                p.basename(d.path) == kMacAppBundleName,
          )
          .toList();
      final source =
          same.isNotEmpty ? same.first : (apps.length == 1 ? apps.single : null);
      if (source == null) {
        throw const UpdateFailure(
          UpdateFailureCode.installFailed,
          'The disk image holds no Recipe Spellbook app.',
        );
      }
      final c = await _runNiced(
        lowPriority,
        '/usr/bin/ditto',
        [source.path, staged],
      );
      if (c.exitCode != 0) {
        throw UpdateFailure(
          UpdateFailureCode.installFailed,
          'The app could not be copied from the disk image (ditto exit '
          '${c.exitCode}): ${_short(c.stderr)}',
        );
      }
      final v = await _run('/usr/libexec/PlistBuddy', [
        '-c',
        'Print :CFBundleShortVersionString',
        p.join(staged, 'Contents', 'Info.plist'),
      ]);
      final found = '${v.stdout}'.trim();
      if (v.exitCode != 0 || compareVersions(found, info.version) != 0) {
        throw UpdateFailure(
          UpdateFailureCode.installFailed,
          'The disk image holds version ${found.isEmpty ? 'unknown' : found}; '
          'the release is ${info.version}.',
        );
      }
      if (info.build != null) {
        final b = await _run('/usr/libexec/PlistBuddy', [
          '-c',
          'Print :CFBundleVersion',
          p.join(staged, 'Contents', 'Info.plist'),
        ]);
        final foundBuild = int.tryParse('${b.stdout}'.trim());
        if (b.exitCode != 0 || foundBuild != info.build) {
          throw UpdateFailure(
            UpdateFailureCode.installFailed,
            'The disk image holds build ${foundBuild ?? 'unknown'}; the '
            'release is build ${info.build}.',
          );
        }
      }
      // Compute full staged bundle digest and verify no symlink escapes staged.
      final stagedDigest = await _computeStagedDigest(staged);
      final pkg = info.package!;
      final script = File(p.join(dir.path, 'swap.sh'));
      await script.writeAsString(kMacSwapScript);
      final log = p.join(dir.path, 'swap.log');
      return PreparedUpdate(
        version: info.version,
        build: info.build,
        platform: UpdatePlatform.macos,
        executable: '/bin/sh',
        arguments: [
          script.path,
          '$_pid',
          bundle,
          staged,
          log,
          swapThen(reopen: reopen),
        ],
        logPath: log,
        staged: staged,
        stagedDigest: stagedDigest,
        checks: [
          (path: file.path, sha256: pkg.sha256, size: pkg.size),
          _scriptCheck(script.path, kMacSwapScript),
        ],
      );
    } on UpdateFailure {
      await _deleteIfThere(staged);
      rethrow;
    } on FileSystemException catch (e) {
      await _deleteIfThere(staged);
      throw UpdateFailure(
        UpdateFailureCode.installFailed,
        'The new version could not be copied: ${e.message}',
        e,
      );
    } finally {
      if (attached) {
        final d = await _run('/usr/bin/hdiutil', ['detach', mount]);
        if (d.exitCode != 0) {
          await _run('/usr/bin/hdiutil', ['detach', '-force', mount]);
        }
      }
    }
  }

  /// Retargets [prepared] to [then] using the current process id.
  PreparedUpdate retarget(PreparedUpdate prepared, UpdateThen then) {
    final List<String> arguments;
    switch (prepared.platform) {
      case UpdatePlatform.windows:
        arguments = windowsInstallerArgs(
          logPath: prepared.logPath,
          relaunch: then == UpdateThen.reopen,
          onQuitPid: then == UpdateThen.atQuit ? _pid : null,
        );
      case UpdatePlatform.linux:
      case UpdatePlatform.macos:
        final a = prepared.arguments;
        if (a.length != 6) {
          throw StateError(
            'The helper is started with six arguments, not ${a.length}',
          );
        }
        arguments = [a[0], '$_pid', a[2], a[3], a[4], swapThenFor(then)];
      case null:
        throw StateError('A prepared update names its platform');
    }
    return PreparedUpdate(
      version: prepared.version,
      build: prepared.build,
      platform: prepared.platform,
      executable: prepared.executable,
      arguments: arguments,
      logPath: prepared.logPath,
      staged: prepared.staged,
      stagedDigest: prepared.stagedDigest,
      waitsForSetupLog:
          prepared.platform == UpdatePlatform.windows &&
              then != UpdateThen.atQuit,
      checks: prepared.checks,
    );
  }

  /// Whether installing into [target] would prompt Windows UAC (all-users
  /// install in HKLM, Program Files path, or non-writable install directory).
  bool needsAdmin(InstallTarget target) =>
      target.platform == UpdatePlatform.windows &&
      _windowsNeedsAdmin(target.installDir);

  static bool _windowsInstallNeedsAdmin(String dir) {
    if (kIsWeb || !Platform.isWindows) return false;
    String norm(String s) =>
        s.trim().replaceAll(RegExp(r'[\\/]+$'), '').toLowerCase();
    final targetNorm = norm(dir);

    final hkcu = _queryWindowsRegistryString('HKCU', kWindowsUninstallKey, 'InstallLocation');
    if (hkcu != null && norm(hkcu) == targetNorm) return false;

    final hklm = _queryWindowsRegistryString('HKLM', kWindowsUninstallKey, 'InstallLocation') ??
        _queryWindowsRegistryString('HKLM', kWindowsUninstallKey, 'InstallLocation', reg32: true);
    if (hklm != null && norm(hklm) == targetNorm) return true;

    for (final envKey in const ['ProgramFiles', 'ProgramFiles(x86)', 'ProgramW6432']) {
      final pf = Platform.environment[envKey];
      if (pf != null && pf.isNotEmpty) {
        final pfNorm = norm(pf);
        if (targetNorm == pfNorm || targetNorm.startsWith('$pfNorm\\')) {
          return true;
        }
      }
    }
    return !_writable(dir);
  }

  static String? _queryWindowsRegistryString(
    String hive,
    String key,
    String valueName, {
    bool reg32 = false,
  }) {
    try {
      final args = [
        'query',
        '$hive\\$key',
        '/v',
        valueName,
        if (reg32) '/reg:32',
      ];
      final res = Process.runSync('reg', args, runInShell: false);
      if (res.exitCode != 0) return null;
      final out = '${res.stdout}';
      final pattern = RegExp(
        '^\\s*${RegExp.escape(valueName)}\\s+REG_(?:EXPAND_)?SZ\\s+(.+)\$',
        caseSensitive: false,
        multiLine: true,
      );
      final match = pattern.firstMatch(out);
      return match?.group(1)?.trim();
    } catch (_) {
      return null;
    }
  }

  // -- 4. Launch -------------------------------------------------------------

  /// Re-verifies every checked file and staged folder, runs [beforeStart],
  /// and launches the installer or swap helper.
  ///
  /// On Windows (when [PreparedUpdate.waitsForSetupLog] is true), waits until
  /// Inno Setup creates its log file so a declined UAC prompt (exit code 2) or
  /// timeout never quits the running app.
  Future<void> launch(
    PreparedUpdate prepared, {
    UpdateCancelToken? cancel,
    void Function()? onWaiting,
    Future<void> Function()? beforeStart,
  }) async {
    try {
      for (final c in prepared.checks) {
        await _checkStill(File(c.path), sha256: c.sha256, size: c.size);
      }
      final staged = prepared.staged;
      if (staged != null) {
        final expectedDigest = prepared.stagedDigest;
        if (expectedDigest == null || expectedDigest.isEmpty) {
          throw UpdateFailure(
            UpdateFailureCode.fileMismatch,
            'The staged update has no recorded integrity digest: $staged',
          );
        }
        final actualDigest = await _computeStagedDigest(staged);
        if (actualDigest != expectedDigest) {
          throw UpdateFailure(
            UpdateFailureCode.fileMismatch,
            'The staged update changed after preparation: expected '
            '$expectedDigest, found $actualDigest.',
          );
        }
      }
    } on UpdateFailure {
      final staged = prepared.staged;
      if (staged != null &&
          FileSystemEntity.typeSync(staged, followLinks: false) ==
              FileSystemEntityType.directory) {
        await _deleteIfThere(staged);
      }
      rethrow;
    }
    await beforeStart?.call();
    if (prepared.waitsForSetupLog) {
      return _launchSetup(prepared, cancel, onWaiting);
    }
    try {
      await _start(
        prepared.executable,
        prepared.arguments,
        mode: ProcessStartMode.detached,
      );
    } catch (e) {
      if (prepared.staged != null) await _deleteIfThere(prepared.staged!);
      throw UpdateFailure(
        UpdateFailureCode.installFailed,
        'The installer could not be started: $e',
        e,
      );
    }
  }

  Future<void> _launchSetup(
    PreparedUpdate prepared,
    UpdateCancelToken? cancel,
    void Function()? onWaiting,
  ) async {
    final log = File(prepared.logPath);
    final marker = File(windowsCancelMarkerFor(prepared.logPath));
    try {
      if (await log.exists()) await log.delete();
      if (await marker.exists()) await marker.delete();
    } on FileSystemException catch (e) {
      throw UpdateFailure(
        UpdateFailureCode.installFailed,
        'The log of an earlier try could not be removed: ${e.message}',
        e,
      );
    }
    final Process setup;
    try {
      setup = await _start(
        prepared.executable,
        prepared.arguments,
        mode: ProcessStartMode.normal,
      );
    } catch (e) {
      throw UpdateFailure(
        UpdateFailureCode.installFailed,
        'The installer could not be started: $e',
        e,
      );
    }
    unawaited(setup.stdout.drain<void>().catchError((Object _) {}));
    unawaited(setup.stderr.drain<void>().catchError((Object _) {}));
    int? ended;
    unawaited(
      setup.exitCode.then((c) => ended = c, onError: (Object _) => ended = -1),
    );

    final since = DateTime.now();
    var told = false;
    while (true) {
      if (await log.exists()) return;
      final code = ended;
      if (code != null) {
        if (await log.exists()) return;
        if (code == kSetupCancelledExitCode) {
          throw const UpdateFailure.notAllowed(
            'The setup ended with exit code 2 before it opened its log: '
            'Windows asked to allow it and the answer was No. Nothing was changed.',
          );
        }
        throw UpdateFailure(
          UpdateFailureCode.installFailed,
          'The setup ended with exit code $code before it opened its log: '
          'it never started installing. Nothing was changed.',
        );
      }
      final waited = DateTime.now().difference(since);
      final cancelled = cancel?.cancelled ?? false;
      if (cancelled || waited >= _setupStartTimeout) {
        await _stopSetup(setup, marker);
        if (cancelled) throw const UpdateCancelled();
        throw UpdateFailure.notAllowed(
          'The setup had not started installing after '
          '${_setupStartTimeout.inSeconds} seconds (no log at '
          '${prepared.logPath}): it was stopped, and told not to install if '
          'Windows allows it later. Nothing was changed.',
        );
      }
      if (!told && waited >= _setupQuietWait) {
        told = true;
        onWaiting?.call();
      }
      await Future<void>.delayed(_setupPoll);
    }
  }

  Future<void> _stopSetup(Process setup, File marker) async {
    try {
      await marker.writeAsString(
        'The app stopped waiting for this update at '
        '${DateTime.now().toUtc().toIso8601String()}.\n',
      );
    } catch (_) {}
    try {
      await _run('taskkill', ['/PID', '${setup.pid}', '/T', '/F']);
    } catch (_) {}
    try {
      setup.kill();
    } catch (_) {}
  }

  /// Computes a deterministic SHA-256 integrity digest over every directory,
  /// file (byte length + SHA-256), and symlink inside [stagedDir], rejecting
  /// any symlink whose target escapes [stagedDir].
  Future<String> _computeStagedDigest(String stagedDir) async {
    try {
      if (FileSystemEntity.typeSync(stagedDir, followLinks: false) !=
          FileSystemEntityType.directory) {
        throw UpdateFailure(
          UpdateFailureCode.fileMismatch,
          'The new version made beside this one is missing or not a directory: '
          '$stagedDir',
        );
      }
      final realRoot = Directory(stagedDir).resolveSymbolicLinksSync();
      final entries = Directory(realRoot)
          .listSync(recursive: true, followLinks: false)
          .map((e) {
            final rel = p.posix.joinAll(
              p.split(p.relative(e.path, from: realRoot)),
            );
            return (rel: rel, entity: e);
          })
          .toList()
        ..sort((a, b) => a.rel.compareTo(b.rel));

      final digest = _DigestSink();
      final hasher = crypto.sha256.startChunkedConversion(digest);
      for (final item in entries) {
        final entity = item.entity;
        if (entity is Directory) {
          hasher.add(utf8.encode('D\u0000${item.rel}\u0000\n'));
        } else if (entity is Link) {
          final rawTarget = entity.targetSync();
          final resolved = p.normalize(
            p.isAbsolute(rawTarget)
                ? rawTarget
                : p.join(p.dirname(entity.path), rawTarget),
          );
          var escapes = !p.isWithin(realRoot, resolved) &&
              !p.equals(realRoot, resolved);
          if (!escapes &&
              FileSystemEntity.typeSync(entity.path, followLinks: true) !=
                  FileSystemEntityType.notFound) {
            final realTarget = entity.resolveSymbolicLinksSync();
            escapes = !p.isWithin(realRoot, realTarget) &&
                !p.equals(realRoot, realTarget);
          }
          if (escapes) {
            throw UpdateFailure(
              UpdateFailureCode.fileMismatch,
              'The staged folder contains a symlink outside itself: '
              '${entity.path} -> $rawTarget',
            );
          }
          hasher.add(utf8.encode('L\u0000${item.rel}\u0000$rawTarget\u0000\n'));
        } else if (entity is File) {
          final len = await entity.length();
          final fileHash =
              (await crypto.sha256.bind(entity.openRead()).first).toString();
          hasher.add(
            utf8.encode('F\u0000${item.rel}\u0000$len\u0000$fileHash\u0000\n'),
          );
        } else {
          throw UpdateFailure(
            UpdateFailureCode.fileMismatch,
            'The staged folder contains an unsupported entry: ${entity.path}',
          );
        }
      }
      hasher.close();
      return digest.value.toString();
    } on UpdateFailure {
      rethrow;
    } on FileSystemException catch (e) {
      throw UpdateFailure(
        UpdateFailureCode.fileMismatch,
        'The staged update could not be verified: ${e.message}',
        e,
      );
    }
  }

  // -- Helpers ---------------------------------------------------------------

  static ({String path, String sha256, int size}) _scriptCheck(
    String path,
    String text,
  ) {
    final bytes = utf8.encode(text);
    return (
      path: path,
      sha256: crypto.sha256.convert(bytes).toString(),
      size: bytes.length,
    );
  }

  static List<String> _safeList(String dir) {
    try {
      return [for (final e in Directory(dir).listSync()) e.path];
    } on FileSystemException {
      return const [];
    }
  }

  static bool _writable(String dir) {
    final probe = File(
      p.join(dir, '.rsb-write-test-${DateTime.now().microsecondsSinceEpoch}'),
    );
    try {
      probe.writeAsStringSync('');
      probe.deleteSync();
      return true;
    } on FileSystemException {
      return false;
    }
  }

  static Future<void> _deleteIfThere(String path) async {
    try {
      final d = Directory(path);
      if (await d.exists()) await d.delete(recursive: true);
    } on FileSystemException {
      // Best-effort cleanup.
    }
  }

  static Future<void> _quietDelete(
    File part,
    RandomAccessFile? out, {
    bool keep = false,
  }) async {
    try {
      await out?.close();
    } catch (_) {}
    if (keep) return;
    try {
      if (await part.exists()) await part.delete();
    } catch (_) {}
  }

  static String _fileError(FileSystemException e) {
    final why = e.osError?.message.trim() ?? '';
    return why.isEmpty ? e.message : '${e.message} ($why)';
  }

  static String _short(Object? text) {
    final s = '${text ?? ''}'.trim();
    return s.length <= 400 ? s : '${s.substring(0, 400)}...';
  }

  static String _named(String version, int? build) =>
      build == null ? version : '$version (build $build)';

  static String _safeName(String s) =>
      s.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

  static Future<Process> _startProcess(
    String exe,
    List<String> args, {
    ProcessStartMode mode = ProcessStartMode.normal,
  }) =>
      Process.start(exe, args, mode: mode, runInShell: false);

  static Future<ProcessResult> _runProcess(String exe, List<String> args) =>
      Process.run(exe, args, runInShell: false);
}

/// How long the app waits for Windows Inno Setup to start logging before
/// aborting and staying open.
const Duration kSetupStartTimeout = Duration(minutes: 2);

/// Inno Setup exit code when cancelled before install (e.g., UAC declined).
const int kSetupCancelledExitCode = 2;

/// Sidecar marker left beside the setup log if the app stopped waiting.
String windowsCancelMarkerFor(String logPath) => '$logPath.cancelled';

/// Sidecar marker left beside the log if an at-quit install was skipped
/// because the app was reopened before swapping.
String updateSkippedMarkerFor(String logPath) => '$logPath.skipped';

/// Arguments passed to the Windows Inno Setup installer.
List<String> windowsInstallerArgs({
  required String logPath,
  bool relaunch = true,
  int? onQuitPid,
}) =>
    [
      '/VERYSILENT',
      '/SUPPRESSMSGBOXES',
      '/NORESTART',
      if (onQuitPid != null) '/NOCLOSEAPPLICATIONS' else '/CLOSEAPPLICATIONS',
      '/FROMAPP',
      if (onQuitPid != null)
        '/ONQUIT=$onQuitPid'
      else if (relaunch)
        '/RELAUNCH',
      '/LOG=$logPath',
    ];

/// Final argument for Linux/macOS swap helper scripts.
String swapThen({required bool reopen}) => reopen ? 'open' : 'stay';

/// Maps [UpdateThen] to the helper script's final argument.
String swapThenFor(UpdateThen then) => switch (then) {
      UpdateThen.reopen => 'open',
      UpdateThen.stay => 'stay',
      UpdateThen.atQuit => 'quit',
    };

/// POSIX shell helper for atomic Linux directory replacement with rollback.
const String kLinuxSwapScript = r'''#!/bin/sh
# Recipe Spellbook update helper (Linux).
#   $1  pid of the quitting app
#   $2  install directory (containing recipespellbook)
#   $3  staged new directory beside it
#   $4  log file path
#   $5  open | stay | quit
set -u
pid="$1"
app="$2"
new="$3"
log="$4"
then="${5:-open}"
exec >>"$log" 2>&1
open_app() {
  if [ "$then" = "open" ]; then
    nohup "$app/recipespellbook" >/dev/null 2>&1 &
  fi
}
skipped() {
  if [ "$then" = "quit" ]; then
    : >"$log.skipped"
  fi
}
others_running() {
  self=$(readlink -f -- "$app/recipespellbook" 2>/dev/null) || self="$app/recipespellbook"
  for exe in /proc/[0-9]*/exe; do
    target=$(readlink -- "$exe" 2>/dev/null) || continue
    if [ "$target" = "$self" ]; then
      return 0
    fi
  done
  return 1
}
echo "Recipe Spellbook update helper: waiting for app (pid $pid) to quit"
if [ -z "$app" ] || [ ! -d "$app" ] || [ -z "$new" ] || [ ! -x "$new/recipespellbook" ]; then
  echo "Install directory or new version is missing: nothing was changed."
  exit 1
fi
tries=0
while kill -0 "$pid" 2>/dev/null; do
  if [ "$tries" -ge 120 ]; then
    echo "The app did not quit within a minute: nothing was changed."
    skipped
    exit 1
  fi
  if sleep 0.5 2>/dev/null; then
    tries=$((tries + 1))
  else
    sleep 1
    tries=$((tries + 2))
  fi
done
if [ "$then" = "quit" ] && others_running; then
  echo "Recipe Spellbook is open again: nothing was changed."
  skipped
  exit 3
fi
old="$app.old.$$"
if ! mv -- "$app" "$old"; then
  echo "The old version could not be moved aside: nothing was changed."
  open_app
  exit 1
fi
if ! mv -- "$new" "$app"; then
  echo "The new version could not be moved in: restoring the old version."
  mv -- "$old" "$app"
  open_app
  exit 1
fi
rm -rf -- "$old"
if [ "$then" = "open" ]; then
  echo "Updated: opening Recipe Spellbook"
else
  echo "Updated: Recipe Spellbook stays closed"
fi
open_app
exit 0
''';

/// POSIX shell helper for atomic macOS `.app` bundle replacement with rollback.
const String kMacSwapScript = r'''#!/bin/sh
# Recipe Spellbook update helper (macOS).
#   $1  pid of the quitting app
#   $2  app bundle (.../Recipe Spellbook.app)
#   $3  staged new .app bundle beside it
#   $4  log file path
#   $5  open | stay | quit
set -u
pid="$1"
app="$2"
new="$3"
log="$4"
then="${5:-open}"
exec >>"$log" 2>&1
open_app() {
  if [ "$then" = "open" ]; then
    /usr/bin/open "$app"
  fi
}
skipped() {
  if [ "$then" = "quit" ]; then
    : >"$log.skipped"
  fi
}
others_running() {
  /bin/ps -axo comm= 2>/dev/null | /usr/bin/grep -Fq -- "$app/Contents/MacOS/"
}
echo "Recipe Spellbook update helper: waiting for app (pid $pid) to quit"
if [ -z "$app" ] || [ ! -d "$app" ] || [ -z "$new" ] || [ ! -d "$new/Contents/MacOS" ]; then
  echo "App bundle or new version is missing: nothing was changed."
  exit 1
fi
tries=0
while kill -0 "$pid" 2>/dev/null; do
  if [ "$tries" -ge 120 ]; then
    echo "The app did not quit within a minute: nothing was changed."
    skipped
    exit 1
  fi
  if sleep 0.5 2>/dev/null; then
    tries=$((tries + 1))
  else
    sleep 1
    tries=$((tries + 2))
  fi
done
if [ "$then" = "quit" ] && others_running; then
  echo "Recipe Spellbook is open again: nothing was changed."
  skipped
  exit 3
fi
old="$app.old.$$"
if ! mv -- "$app" "$old"; then
  echo "The old app could not be moved aside: nothing was changed."
  open_app
  exit 1
fi
if ! mv -- "$new" "$app"; then
  echo "The new app could not be moved in: restoring the old app."
  mv -- "$old" "$app"
  open_app
  exit 1
fi
rm -rf -- "$old"
if [ "$then" = "open" ]; then
  echo "Updated: opening Recipe Spellbook"
else
  echo "Updated: Recipe Spellbook stays closed"
fi
open_app
exit 0
''';

typedef ProcessStarter = Future<Process> Function(
  String executable,
  List<String> arguments, {
  ProcessStartMode mode,
});

typedef ProcessRunner = Future<ProcessResult> Function(
  String executable,
  List<String> arguments,
);

/// Describes an installation that can self-update.
class InstallTarget {
  const InstallTarget({
    required this.platform,
    required this.executable,
    required this.installDir,
  });

  final UpdatePlatform platform;
  final String executable;

  /// Windows and Linux: install directory. macOS: `.app` bundle path.
  final String installDir;
}

/// Reasons an installation cannot update itself in place.
enum InstallBlock {
  notAComputer,
  noPackage,
  notInstalledBySetup,
  folderNotWritable,
  systemPackage,
  packageManager,
  diskImage,
  translocated,
}

/// Result of [AppUpdater.check].
sealed class UpdateEligibility {
  const UpdateEligibility();
}

/// Compatibility alias matching ZestSSH naming.
typedef InstallCheck = UpdateEligibility;

/// Installation is eligible for in-app updates.
class CanInstall extends UpdateEligibility {
  const CanInstall(this.target);
  final InstallTarget target;
}

/// Installation cannot self-update, with [reason] and optional [place].
class CannotInstall extends UpdateEligibility {
  const CannotInstall(this.reason, {this.place});
  final InstallBlock reason;
  final String? place;
}

/// Staged installer or helper command ready for [AppUpdater.launch].
class PreparedUpdate {
  const PreparedUpdate({
    required this.version,
    this.build,
    this.platform,
    required this.executable,
    required this.arguments,
    required this.logPath,
    this.staged,
    this.stagedDigest,
    this.waitsForSetupLog = false,
    this.checks = const [],
  });

  final String version;
  final int? build;
  final UpdatePlatform? platform;
  final String executable;
  final List<String> arguments;
  final String logPath;
  final String? staged;
  final String? stagedDigest;
  final List<({String path, String sha256, int size})> checks;
  final bool waitsForSetupLog;
}

/// Exception thrown when an update step fails.
class UpdateFailure implements Exception {
  const UpdateFailure(this.code, this.detail, [this.cause])
      : notAllowed = false;

  /// Windows declined or timed out UAC approval.
  const UpdateFailure.notAllowed(this.detail)
      : code = UpdateFailureCode.installFailed,
        cause = null,
        notAllowed = true;

  final UpdateFailureCode code;
  final String detail;
  final Object? cause;
  final bool notAllowed;

  @override
  String toString() => '${code.name}: $detail';
}

/// Exception thrown when the user cancels an active update operation.
class UpdateCancelled implements Exception {
  const UpdateCancelled();

  @override
  String toString() => 'The update was cancelled.';
}

/// Cancellation token for [AppUpdater.download] and [AppUpdater.launch].
class UpdateCancelToken {
  bool _cancelled = false;
  void Function()? _onCancel;

  bool get cancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _onCancel?.call();
  }
}

/// SharedPreferences key storing a pending update record across restarts.
const String kUpdatePendingKey = 'rsb_update_pending_v1';

/// Outcome of an update recorded by [UpdatePending.mark] on the previous run.
sealed class LastUpdate {
  const LastUpdate();
}

/// The update succeeded and the running app is now at or above the target.
class LastUpdateInstalled extends LastUpdate {
  const LastUpdateInstalled(this.version, {this.atQuit = false});
  final String version;
  final bool atQuit;
}

/// The app restarted on the old version; [log] holds the tail of the installer
/// or helper log if readable.
class LastUpdateNotInstalled extends LastUpdate {
  const LastUpdateNotInstalled(this.version, this.log, {this.atQuit = false});
  final String version;
  final String? log;
  final bool atQuit;
}

/// An at-quit update was deferred cleanly because the app was reopened.
class LastUpdatePutOff extends LastUpdate {
  const LastUpdatePutOff(this.version);
  final String version;
}

/// Tracks an update launched just before shutdown so the next launch can tell
/// whether it succeeded, failed (with log tail), or was deferred.
class UpdatePending {
  const UpdatePending({
    required this.version,
    this.build,
    required this.from,
    required this.logPath,
    this.atQuit = false,
  });

  final String version;
  final int? build;
  final String from;
  final String logPath;
  final bool atQuit;

  Map<String, Object?> toJson() => {
        'version': version,
        if (build != null) 'build': build,
        'from': from,
        'log': logPath,
        if (atQuit) 'atQuit': true,
      };

  static UpdatePending? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final version = raw['version'];
    final from = raw['from'];
    final log = raw['log'];
    if (version is! String ||
        version.isEmpty ||
        from is! String ||
        log is! String) {
      return null;
    }
    return UpdatePending(
      version: version,
      build: raw['build'] is int ? raw['build'] as int : null,
      from: from,
      logPath: log,
      atQuit: raw['atQuit'] == true,
    );
  }

  /// Persists [prepared] as pending in [prefs] before quitting.
  static Future<void> mark(
    SharedPreferences prefs,
    PreparedUpdate prepared, {
    required String from,
    bool atQuit = false,
  }) =>
      prefs.setString(
        kUpdatePendingKey,
        jsonEncode(
          UpdatePending(
            version: prepared.version,
            build: prepared.build,
            from: from,
            logPath: prepared.logPath,
            atQuit: atQuit,
          ).toJson(),
        ),
      );

  /// Clears any pending marker from [prefs].
  static Future<void> clear(SharedPreferences prefs) =>
      prefs.remove(kUpdatePendingKey);

  /// Reads and clears the pending update from [prefs], comparing against
  /// [runningVersion] and [runningBuild]. Returns null if none was pending.
  static Future<LastUpdate?> take(
    SharedPreferences prefs,
    String runningVersion, {
    int? runningBuild,
  }) async {
    final raw = prefs.getString(kUpdatePendingKey);
    if (raw == null) return null;
    await prefs.remove(kUpdatePendingKey);
    try {
      final pending = fromJson(jsonDecode(raw));
      if (pending == null) return null;
      if (compareReleases(
            runningVersion,
            runningBuild,
            pending.version,
            pending.build,
          ) >=
          0) {
        return LastUpdateInstalled(pending.version, atQuit: pending.atQuit);
      }
      if (pending.atQuit &&
          File(updateSkippedMarkerFor(pending.logPath)).existsSync()) {
        return LastUpdatePutOff(pending.version);
      }
      String? log;
      try {
        final lines = await File(pending.logPath).readAsLines();
        log = lines.skip(lines.length > 60 ? lines.length - 60 : 0).join('\n');
      } catch (_) {
        // Installer wrote no log or could not be read.
      }
      return LastUpdateNotInstalled(
        pending.version,
        log,
        atQuit: pending.atQuit,
      );
    } catch (_) {
      return null;
    }
  }
}

class _DigestSink implements Sink<crypto.Digest> {
  crypto.Digest? _value;
  crypto.Digest get value => _value!;

  @override
  void add(crypto.Digest data) => _value = data;

  @override
  void close() {}
}

Future<String> _newFolderBeside(
  String path,
  String prefix, {
  String suffix = '',
}) async {
  Directory? made;
  try {
    made = await Directory(p.dirname(path)).createTemp(prefix);
    if (!kIsWeb &&
        !Platform.isWindows &&
        FileStat.statSync(made.path).mode & 0x3f != 0) {
      throw FileSystemException(
        'Others can open the folder made for the new version',
        made.path,
      );
    }
    if (suffix.isNotEmpty) made = await made.rename('${made.path}$suffix');
    return made.path;
  } on FileSystemException catch (e) {
    try {
      if (made != null && await made.exists()) {
        await made.delete(recursive: true);
      }
    } on FileSystemException {
      // Best-effort cleanup.
    }
    throw UpdateFailure(
      UpdateFailureCode.installFailed,
      'No folder could be made for the new version beside this one: '
      '${e.message}',
      e,
    );
  }
}
