// © 2026 Affluent Labs LLC. All rights reserved.

import 'dart:async';
import 'dart:convert' show jsonDecode;
import 'dart:io' show Directory, Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/app_updater.dart';
import '../services/background_update.dart';
import '../services/update_check_service.dart';
import 'settings_provider.dart' show appVersionProvider;

/// SharedPreferences keys owned by the desktop updater.
const kUpdateCheckEnabledKey = 'rsb_update_check_enabled';
const kUpdateDismissedVersionKey = 'rsb_update_dismissed_version';
const kUpdateLastCheckMsKey = 'rsb_update_last_check_ms';
const kUpdateAutoInstallKey = 'rsb_update_auto_install';
const kUpdatePillHiddenOnKey = 'rsb_update_pill_hidden_on';
const kUpdateAutoFailedKey = 'rsb_update_auto_failed';
const kUpdateBackgroundDownloadKey = 'rsb_update_background_download';

/// Minimum interval between automatic manifest checks (across launches and
/// while the app stays open).
const Duration kMinUpdateCheckInterval = Duration(hours: 6);

/// Shortest delay before a scheduled follow-up check so clock changes never
/// create a tight loop.
const Duration kLeastUpdateCheckWait = Duration(minutes: 1);

bool get _isFlutterTest =>
    !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

/// Clock used by the automatic update throttle. Tests can override it.
final updateClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Accessor for [SharedPreferences]. Tests use [SharedPreferences.setMockInitialValues].
final updatePrefsProvider = Provider<Future<SharedPreferences> Function()>(
  (ref) => SharedPreferences.getInstance,
);

/// Whether this build supports in-app desktop updates (desktop non-Store).
/// Tests override this to test desktop vs mobile/Store behavior.
final inAppUpdateSupportedProvider = Provider<bool>(
  (ref) => UpdateCheckService.manualCheckSupported,
);

/// Whether background timers and automatic network checks are allowed to run.
/// Disabled by default under `FLUTTER_TEST` so unrelated widget tests never
/// spawn real network calls or pending 6-hour timers; updater tests override
/// this to `true` alongside a mocked [updateCheckServiceProvider].
final updateAutoCheckAllowedProvider = Provider<bool>(
  (ref) => ref.watch(inAppUpdateSupportedProvider) && !_isFlutterTest,
);

/// This copy's build number (e.g. 79 for 2.8.0+79), or null if unavailable.
final appBuildNumberProvider = FutureProvider<int?>((ref) async {
  try {
    return int.tryParse((await PackageInfo.fromPlatform()).buildNumber.trim());
  } catch (_) {
    return null;
  }
});

/// Canonical running release key (`version+build`), or null while loading.
final runningReleaseProvider = Provider<String?>((ref) {
  final version = ref.watch(appVersionProvider);
  final build = ref.watch(appBuildNumberProvider);
  if (!version.hasValue || build.isLoading) return null;
  return releaseKey(version.requireValue, build.valueOrNull);
});

/// Service that checks the signed update manifest.
final updateCheckServiceProvider = Provider<UpdateCheckService>((ref) {
  final service = UpdateCheckService();
  ref.onDispose(service.dispose);
  return service;
});

/// Core desktop updater engine. Tests can override with a fake/mock.
final appUpdaterProvider = Provider<AppUpdater>((ref) => AppUpdater());

/// Persisted release key whose previous automatic install failed, so we offer
/// it manually instead of retrying in a loop on every launch.
final autoFailedReleaseProvider =
    NotifierProvider<AutoFailedReleaseNotifier, String?>(
  AutoFailedReleaseNotifier.new,
);

class AutoFailedReleaseNotifier extends Notifier<String?> {
  bool _mutated = false;

  @override
  String? build() {
    _mutated = false;
    _load();
    return null;
  }

  Future<void> _load() async {
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      final saved = prefs.getString(kUpdateAutoFailedKey);
      if (!_mutated && saved != null) state = saved;
    } catch (_) {}
  }

  Future<void> set(String? key) async {
    _mutated = true;
    state = key;
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      if (key == null) {
        await prefs.remove(kUpdateAutoFailedKey);
      } else {
        await prefs.setString(kUpdateAutoFailedKey, key);
      }
    } catch (_) {}
  }
}

/// Whether automatic update checks are enabled (default true, persisted).
final updateCheckEnabledProvider =
    NotifierProvider<UpdateCheckEnabledNotifier, bool>(
  UpdateCheckEnabledNotifier.new,
);

class UpdateCheckEnabledNotifier extends Notifier<bool> {
  bool _mutated = false;
  bool _disposed = false;

  @override
  bool build() {
    _mutated = false;
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _load();
    return true;
  }

  Future<void> _load() async {
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      final saved = prefs.getBool(kUpdateCheckEnabledKey);
      if (!_disposed && !_mutated && saved != null) {
        state = saved;
        if (!saved) {
          unawaited(ref.read(backgroundUpdateProvider.notifier).turnOff());
        }
      }
    } catch (_) {}
  }

  Future<void> set(bool value) async {
    _mutated = true;
    state = value;
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      await prefs.setBool(kUpdateCheckEnabledKey, value);
    } catch (_) {}
    if (!value) {
      ref.read(updateBannerProvider.notifier).clear();
      ref.read(availableUpdateProvider.notifier).set(null);
      unawaited(ref.read(backgroundUpdateProvider.notifier).turnOff());
    } else if (ref.read(backgroundDownloadEnabledProvider)) {
      unawaited(ref.read(backgroundUpdateProvider.notifier).turnOn());
    }
  }
}

/// Whether new releases download quietly in the background and install when
/// closing the app (default true, persisted).
final backgroundDownloadEnabledProvider =
    NotifierProvider<BackgroundDownloadEnabledNotifier, bool>(
  BackgroundDownloadEnabledNotifier.new,
);

class BackgroundDownloadEnabledNotifier extends Notifier<bool> {
  bool _mutated = false;
  bool _disposed = false;

  @override
  bool build() {
    _mutated = false;
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _load();
    return true;
  }

  Future<void> _load() async {
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      final saved = prefs.getBool(kUpdateBackgroundDownloadKey);
      if (!_disposed && !_mutated && saved != null) {
        state = saved;
        if (!saved) {
          unawaited(ref.read(backgroundUpdateProvider.notifier).turnOff());
        }
      }
    } catch (_) {}
  }

  Future<void> set(bool value) async {
    _mutated = true;
    state = value;
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      await prefs.setBool(kUpdateBackgroundDownloadKey, value);
    } catch (_) {}
    final background = ref.read(backgroundUpdateProvider.notifier);
    if (value) {
      await background.turnOn();
    } else {
      await background.turnOff();
    }
  }
}

/// Whether available updates start installing automatically on launch
/// (default false, persisted).
final autoUpdateProvider = NotifierProvider<AutoUpdateNotifier, bool>(
  AutoUpdateNotifier.new,
);

class AutoUpdateNotifier extends Notifier<bool> {
  bool _mutated = false;

  @override
  bool build() {
    _mutated = false;
    _load();
    return false;
  }

  Future<void> _load() async {
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      final saved = prefs.getBool(kUpdateAutoInstallKey);
      if (!_mutated && saved != null) state = saved;
    } catch (_) {}
  }

  Future<void> set(bool value) async {
    _mutated = true;
    state = value;
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      await prefs.setBool(kUpdateAutoInstallKey, value);
    } catch (_) {}
  }
}

/// The running release key on which the user chose "Ignore update", or null.
/// Keeps the title-bar pill and banner hidden until this copy is updated
/// (except for critical releases).
final updatePillHiddenOnProvider =
    NotifierProvider<UpdatePillHiddenOnNotifier, String?>(
  UpdatePillHiddenOnNotifier.new,
);

class UpdatePillHiddenOnNotifier extends Notifier<String?> {
  bool _mutated = false;

  @override
  String? build() {
    _mutated = false;
    _load();
    return null;
  }

  Future<void> _load() async {
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      final saved = prefs.getString(kUpdatePillHiddenOnKey);
      if (!_mutated && saved != null) state = saved;
    } catch (_) {}
  }

  Future<void> hideUntilUpdated() async {
    _mutated = true;
    String version;
    int? build;
    try {
      version = await ref.read(appVersionProvider.future);
    } catch (_) {
      version = '';
    }
    try {
      build = await ref.read(appBuildNumberProvider.future);
    } catch (_) {
      build = null;
    }
    final running = version.isEmpty ? 'unknown' : releaseKey(version, build);
    state = running;
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      await prefs.setString(kUpdatePillHiddenOnKey, running);
    } catch (_) {}
  }
}

/// Whether [info] should install automatically on launch.
bool installsItself(Ref ref, UpdateInfo info) {
  if (!ref.read(autoUpdateProvider) || !ref.read(updateCheckEnabledProvider)) {
    return false;
  }
  if (ref.read(autoFailedReleaseProvider) ==
      releaseKey(info.version, info.build)) {
    return false;
  }
  return ref.read(appUpdaterProvider).check(info) is CanInstall;
}

/// Latest known available update, independent of banner dismissal.
final availableUpdateProvider =
    NotifierProvider<AvailableUpdateNotifier, UpdateInfo?>(
  AvailableUpdateNotifier.new,
);

class AvailableUpdateNotifier extends Notifier<UpdateInfo?> {
  @override
  UpdateInfo? build() => null;

  void set(UpdateInfo? info) => state = info;
}

/// Release queued to start installing automatically right after launch.
/// The desktop shell opens [UpdateDialog] with `autoStart: true` and resets
/// this back to null.
final autoUpdateStartProvider =
    NotifierProvider<AutoUpdateStartNotifier, UpdateInfo?>(
  AutoUpdateStartNotifier.new,
);

class AutoUpdateStartNotifier extends Notifier<UpdateInfo?> {
  @override
  UpdateInfo? build() => null;

  void set(UpdateInfo? info) => state = info;
}

/// Whether the title-bar pill and shell banner stay hidden for the known
/// release (auto-installing, actively downloading/preparing in the background,
/// or ignored on this running release unless critical).
final updateNoticeHiddenProvider = Provider<bool>((ref) {
  final info = ref.watch(availableUpdateProvider);
  if (info == null) return false;
  ref.watch(autoUpdateProvider);
  ref.watch(updateCheckEnabledProvider);
  ref.watch(autoFailedReleaseProvider);
  if (installsItself(ref, info)) return true;

  final background = ref.watch(backgroundUpdateProvider);
  if ((background is BackgroundDownloading ||
          background is BackgroundPreparing) &&
      sameRelease(background.info!, info)) {
    return true;
  }
  if (info.critical) return false;

  final hiddenOn = ref.watch(updatePillHiddenOnProvider);
  if (hiddenOn == null) return false;
  final running = ref.watch(runningReleaseProvider);
  return running == null || running == hiddenOn;
});

/// Background updater instance on desktop non-Store builds. Null on mobile,
/// web, Store builds, and by default under `FLUTTER_TEST` (overridable).
final backgroundUpdaterProvider = Provider<BackgroundUpdater?>((ref) {
  if (!ref.watch(inAppUpdateSupportedProvider) || _isFlutterTest) return null;
  final updater = BackgroundUpdater(
    root: () async => Directory(
      p.join((await getApplicationSupportDirectory()).path, 'updates'),
    ),
    makeUpdater: (root) => AppUpdater(tempRoot: root),
    running: () async => (
      version: await ref.read(appVersionProvider.future),
      build: await ref.read(appBuildNumberProvider.future),
    ),
  );
  ref.onDispose(updater.dispose);
  return updater;
});

/// Live state of background update downloading/staging.
final backgroundUpdateProvider =
    NotifierProvider<BackgroundUpdateNotifier, BackgroundUpdateState>(
  BackgroundUpdateNotifier.new,
);

class BackgroundUpdateNotifier extends Notifier<BackgroundUpdateState> {
  BackgroundUpdater? _updater;
  Object? _life;

  @override
  BackgroundUpdateState build() {
    final updater = _updater = ref.watch(backgroundUpdaterProvider);
    if (updater == null) return const BackgroundIdle();

    void heard() {
      state = updater.state.value;
      final info = state.info;
      if (state is BackgroundReady &&
          info != null &&
          ref.read(availableUpdateProvider) == null) {
        ref.read(availableUpdateProvider.notifier).set(info);
      }
    }

    updater.state.addListener(heard);
    QuitUpdate.apply = _applyAtQuit;
    final life = _life = Object();
    ref.onDispose(() {
      updater.state.removeListener(heard);
      if (QuitUpdate.apply == _applyAtQuit) QuitUpdate.apply = null;
      if (identical(_life, life)) _life = null;
    });
    if (_on) unawaited(turnOn());
    return updater.state.value;
  }

  bool get _on =>
      ref.read(backgroundDownloadEnabledProvider) &&
      ref.read(updateCheckEnabledProvider);

  Future<bool> _persistedEnabled() async {
    if (!_on) return false;
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      final checkOn = prefs.getBool(kUpdateCheckEnabledKey) ?? true;
      final bgOn = prefs.getBool(kUpdateBackgroundDownloadKey) ?? true;
      return checkOn && bgOn && _on;
    } catch (_) {
      return _on;
    }
  }

  /// Restores any previously staged update and downloads the known release.
  Future<void> turnOn() async {
    final updater = _updater;
    final life = _life;
    if (updater == null || !_on) return;
    if (!await _persistedEnabled() || !identical(_life, life)) return;
    // Read any prior installer log before background restore sweeps old dirs.
    try {
      await ref.read(lastUpdateProvider.future);
    } catch (_) {}
    if (!identical(_life, life) || !await _persistedEnabled()) return;
    await updater.start();
    if (!identical(_life, life) || !await _persistedEnabled()) return;
    final known = ref.read(availableUpdateProvider);
    if (known != null) await updater.found(known);
  }

  Future<void> turnOff() async => _updater?.turnOff();

  Future<void> found(UpdateInfo info) async {
    final updater = _updater;
    final life = _life;
    if (updater == null || !_on) return;
    if (!await _persistedEnabled() || !identical(_life, life)) return;
    await updater.found(info);
  }

  bool takesQuietly(UpdateInfo info) {
    if (_updater == null || !_on || info.package == null) return false;
    return ref.read(appUpdaterProvider).check(info) is CanInstall;
  }

  PreparedUpdate? preparedFor(UpdateInfo info, UpdateThen then) =>
      _updater?.preparedFor(info, then);

  Future<void> pause() async => _updater?.pause();
  void resume() => _updater?.resume();
  void handedOver(bool handed) => _updater?.handedOver(handed);

  Future<bool> _applyAtQuit() async {
    final updater = _updater;
    if (updater == null || !_on) return false;
    final prefs = await ref.read(updatePrefsProvider)();
    if (!(prefs.getBool(kUpdateCheckEnabledKey) ?? true) ||
        !(prefs.getBool(kUpdateBackgroundDownloadKey) ?? true) ||
        !_on) {
      return false;
    }
    final from = ref.read(appVersionProvider).valueOrNull ?? '';
    return updater.applyAtQuit(
      note: (prepared) =>
          UpdatePending.mark(prefs, prepared, from: from, atQuit: true),
      unnote: () => UpdatePending.clear(prefs),
    );
  }
}

/// Update banner state: holds a non-dismissed [UpdateInfo] when an update is
/// available, or null when hidden/up to date.
final updateBannerProvider =
    NotifierProvider<UpdateBannerNotifier, UpdateInfo?>(
  UpdateBannerNotifier.new,
);

class UpdateBannerNotifier extends Notifier<UpdateInfo?> {
  bool _kicked = false;
  Timer? _next;
  bool _paused = false;
  bool _gone = false;

  @override
  UpdateInfo? build() {
    _gone = false;
    ref.onDispose(() {
      _gone = true;
      _next?.cancel();
      _next = null;
    });
    ref.onCancel(() {
      _paused = true;
      _next?.cancel();
      _next = null;
    });
    ref.onResume(() {
      _paused = false;
      _scheduleNext();
    });

    if (ref.watch(updateAutoCheckAllowedProvider)) {
      if (_kicked) {
        _scheduleNext();
      } else {
        unawaited(_maybeCheck());
      }
    }
    return null;
  }

  Future<void> _maybeCheck() async {
    if (_kicked) return;
    _kicked = true;
    await _check(atStart: true);
  }

  Future<void> _check({bool atStart = false}) async {
    try {
      await _checkOnce(atStart: atStart);
    } finally {
      _scheduleNext();
    }
  }

  Future<void> _checkOnce({bool atStart = false}) async {
    if (!ref.read(updateAutoCheckAllowedProvider)) return;
    final prefs = await ref.read(updatePrefsProvider)();
    if (_gone) return;
    if (!(prefs.getBool(kUpdateCheckEnabledKey) ?? true)) return;

    final now = ref.read(updateClockProvider);
    final lastMs = prefs.getInt(kUpdateLastCheckMsKey) ?? 0;
    final nowMs = now().millisecondsSinceEpoch;
    final autoOn = prefs.getBool(kUpdateAutoInstallKey) ?? false;
    final installNow = atStart && autoOn;
    if (!installNow &&
        nowMs - lastMs < kMinUpdateCheckInterval.inMilliseconds) {
      return;
    }

    final info = await ref.read(updateCheckServiceProvider).check();
    if (_gone) return;
    await prefs.setInt(kUpdateLastCheckMsKey, now().millisecondsSinceEpoch);
    if (_gone || info == null) return;

    ref.read(availableUpdateProvider.notifier).set(info);

    final autoFailed = prefs.getString(kUpdateAutoFailedKey);
    final canAutoInstall = installNow &&
        prefs.getString(kUpdatePendingKey) == null &&
        autoFailed != releaseKey(info.version, info.build) &&
        ref.read(appUpdaterProvider).check(info) is CanInstall;
    if (canAutoInstall) {
      ref.read(autoUpdateStartProvider.notifier).set(info);
      return;
    }

    final backgroundEnabled =
        prefs.getBool(kUpdateBackgroundDownloadKey) ?? true;
    if (backgroundEnabled) {
      unawaited(ref.read(backgroundUpdateProvider.notifier).found(info));
    }

    if (prefs.getString(kUpdateDismissedVersionKey) == info.version) return;

    final shown = state;
    if (shown != null &&
        shown.version == info.version &&
        shown.build == info.build) {
      return;
    }
    state = info;
  }

  void _scheduleNext() {
    _next?.cancel();
    _next = null;
    if (_gone || _paused) return;
    if (!ref.read(updateAutoCheckAllowedProvider)) return;
    if (!ref.read(updateCheckServiceProvider).checksForUpdates) return;

    unawaited(_scheduleNextAsync());
  }

  Future<void> _scheduleNextAsync() async {
    final prefs = await ref.read(updatePrefsProvider)();
    if (_gone || _paused) return;
    var wait = kMinUpdateCheckInterval;
    if (prefs.getBool(kUpdateCheckEnabledKey) ?? true) {
      final lastMs = prefs.getInt(kUpdateLastCheckMsKey) ?? 0;
      final dueMs = lastMs +
          kMinUpdateCheckInterval.inMilliseconds -
          ref.read(updateClockProvider)().millisecondsSinceEpoch;
      wait = Duration(
        milliseconds: dueMs.clamp(
          kLeastUpdateCheckWait.inMilliseconds,
          kMinUpdateCheckInterval.inMilliseconds,
        ),
      );
    }
    _next?.cancel();
    _next = Timer(wait, () {
      _next = null;
      unawaited(_check());
    });
  }

  /// Manual check triggered by the user or right before starting a download.
  /// Runs immediately regardless of throttle or the auto-check toggle.
  Future<UpdateCheckOutcome> checkNow() async {
    final outcome = await ref.read(updateCheckServiceProvider).checkNow();
    if (_gone) return outcome;
    switch (outcome) {
      case UpdateAvailable(:final info):
        ref.read(availableUpdateProvider.notifier).set(info);
        if (state != null) state = info;
        if (ref.read(backgroundDownloadEnabledProvider)) {
          unawaited(ref.read(backgroundUpdateProvider.notifier).found(info));
        }
      case UpdateCheckUpToDate():
        ref.read(availableUpdateProvider.notifier).set(null);
        state = null;
      case UpdateCheckFailed():
        return outcome;
    }
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      await prefs.setInt(
        kUpdateLastCheckMsKey,
        ref.read(updateClockProvider)().millisecondsSinceEpoch,
      );
    } catch (_) {}
    return outcome;
  }

  /// Dismisses the banner for this version so it stays hidden until a newer
  /// release ships.
  Future<void> dismiss() async {
    final info = state;
    if (info == null) return;
    state = null;
    try {
      final prefs = await ref.read(updatePrefsProvider)();
      await prefs.setString(kUpdateDismissedVersionKey, info.version);
    } catch (_) {}
  }

  /// Clears the banner without recording a dismissal (e.g. when checks are
  /// turned off in Settings).
  void clear() => state = null;
}

/// Bridge called on normal desktop window close so a staged background update
/// hands off cleanly before the window destroys.
abstract final class QuitUpdate {
  static Future<bool> Function()? apply;

  static const Duration limit = Duration(seconds: 8);

  static Future<void> run() async {
    final a = apply;
    if (a == null) return;
    try {
      await a().timeout(limit);
    } catch (_) {}
  }
}

/// Bridge set by the desktop shell so [UpdateDialog] can launch the installer
/// and then quit cleanly without re-prompting.
abstract final class UpdateRestart {
  static Future<bool> Function(Future<void> Function() launch)? endApp;
}

/// Reads once at startup whether an update launched before this start
/// succeeded, failed (with log tail), or was deferred cleanly.
final lastUpdateProvider = FutureProvider<LastUpdate?>((ref) async {
  if (!ref.watch(inAppUpdateSupportedProvider)) return null;
  final running = await ref
      .read(appVersionProvider.future)
      .catchError((_) => '');
  if (running.isEmpty) return null;
  int? build;
  try {
    build = await ref.read(appBuildNumberProvider.future);
  } catch (_) {
    build = null;
  }
  final prefs = await ref.read(updatePrefsProvider)();
  final raw = prefs.getString(kUpdatePendingKey);
  if (raw == null) return null;
  UpdatePending? pending;
  try {
    pending = UpdatePending.fromJson(jsonDecode(raw));
  } catch (_) {}
  final result = await UpdatePending.take(
    prefs,
    running,
    runningBuild: build,
  );
  if (result is LastUpdateNotInstalled) {
    // Prevent auto-update from retrying the failed release on every launch.
    await ref
        .read(autoFailedReleaseProvider.notifier)
        .set(releaseKey(result.version, pending?.build));
  }
  return result;
});
