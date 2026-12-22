import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding, WidgetsBindingObserver;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/platform_utils.dart' show isMobile;
import '../utils/unit_conversion.dart';
import 'cooking_timer_alerts.dart';
import 'recipe_translation_service.dart';

/// What is being cooked and the timers that go with it, for the whole app:
/// they outlive the cooking mode screen.
final cookingServiceProvider = ChangeNotifierProvider<CookingService>((ref) => CookingService());

/// A recipe being cooked: where the cook is, and how it is read.
class CookingSession {
  CookingSession({
    required this.recipeId,
    this.title = '',
    this.scale = 1.0,
    this.conversion = UnitConversion.none,
    this.translation,
  });

  final String recipeId;
  String title;
  double scale;
  UnitConversion conversion;
  TranslatedRecipe? translation;
  int step = 0;
  final Set<String> checked = {};
  DateTime lastOpened = DateTime.now();
}

/// One running timer: what it is called, how long it was set for and the
/// moment it ends. Keeping the moment, not a countdown, lets time in the
/// background (a locked phone, another app) count.
class CookTimer {
  CookTimer({
    required this.id,
    required this.recipeId,
    required this.recipeTitle,
    required this.label,
    required this.totalSeconds,
    required this.endsAt,
  });

  final int id;
  final String recipeId;
  final String recipeTitle;
  final String label;
  final int totalSeconds;
  final DateTime endsAt;

  /// Whether the "ten seconds left" buzz was given.
  bool warned = false;

  int secondsLeft(DateTime now) {
    final ms = endsAt.difference(now).inMilliseconds;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }
}

class CookingService extends ChangeNotifier with WidgetsBindingObserver {
  CookingService() {
    WidgetsBinding.instance.addObserver(this);
  }

  /// Notification ids of cooking timers: this number up, one per timer. The
  /// first is picked at random, so a timer never takes over the alert of one
  /// set before the app was closed.
  static const _notificationBase = 7300000;
  int _serial = Random().nextInt(1000);

  /// A recipe nobody came back to for this long is no longer being cooked.
  static const _forgottenAfter = Duration(hours: 12);

  final List<CookingSession> _sessions = [];
  final List<CookTimer> _timers = [];
  final List<CookTimer> _finished = [];
  Timer? _ticker;
  bool _disposed = false;
  int _screens = 0;

  /// The recipes being cooked, in the order they were started.
  List<CookingSession> get sessions => List.unmodifiable(_sessions);

  /// The running timers, the next to ring first.
  List<CookTimer> get timers => [..._timers]..sort((a, b) => a.endsAt.compareTo(b.endsAt));

  List<CookTimer> timersOf(String recipeId) => [
        for (final t in _timers)
          if (t.recipeId == recipeId) t,
      ];

  CookingSession? sessionOf(String recipeId) =>
      _sessions.where((s) => s.recipeId == recipeId).firstOrNull;

  /// Whether cooking mode is on screen, which shows the timers itself.
  bool get onScreen => _screens > 0;

  void screenOpened() => _setScreens(_screens + 1);
  void screenClosed() => _setScreens(_screens - 1);

  void _setScreens(int count) {
    _screens = max(0, count);
    // Called while a screen is being built or taken down.
    scheduleMicrotask(_notify);
  }

  /// Start cooking [recipeId], or go on with it. What is given replaces what
  /// it was cooked with before; the step and the ticks stay.
  CookingSession open(
    String recipeId, {
    required double scale,
    required UnitConversion conversion,
    TranslatedRecipe? translation,
  }) {
    final now = DateTime.now();
    _sessions.removeWhere((s) =>
        s.recipeId != recipeId &&
        timersOf(s.recipeId).isEmpty &&
        now.difference(s.lastOpened) > _forgottenAfter);
    var session = sessionOf(recipeId);
    if (session != null &&
        timersOf(recipeId).isEmpty &&
        now.difference(session.lastOpened) > _forgottenAfter) {
      _sessions.remove(session);
      session = null;
    }
    if (session == null) _sessions.add(session = CookingSession(recipeId: recipeId));
    session
      ..scale = scale
      ..conversion = conversion
      ..translation = translation
      ..lastOpened = now;
    return session;
  }

  /// Cooking mode was left without finishing. A recipe that was only looked
  /// at, or read to its last step, is not being cooked any more.
  void leave(CookingSession session, {required int stepCount}) {
    final looked = session.step == 0 && session.checked.isEmpty;
    final through = session.step >= stepCount - 1;
    if ((looked || through) && timersOf(session.recipeId).isEmpty) _sessions.remove(session);
  }

  /// The recipe is done. Its timers go on: something may still be resting.
  void finish(String recipeId) {
    _sessions.removeWhere((s) => s.recipeId == recipeId);
    _notify();
  }

  /// Start a timer of [seconds] beside any already running. Completes once
  /// its alert is scheduled.
  Future<void> startTimer({
    required String recipeId,
    required String recipeTitle,
    required String label,
    required String alertTitle,
    required int seconds,
  }) async {
    if (seconds <= 0) return;
    final timer = CookTimer(
      id: _notificationBase + (_serial++ % 1000),
      recipeId: recipeId,
      recipeTitle: recipeTitle,
      label: label,
      totalSeconds: seconds,
      endsAt: DateTime.now().add(Duration(seconds: seconds)),
    );
    _alertTitle = alertTitle;
    _timers.add(timer);
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => tick());
    _notify();
    await _schedule(timer);
  }

  String _alertTitle = '';

  Future<void> _schedule(CookTimer timer) async {
    await CookingTimerAlerts.schedule(
      id: timer.id,
      at: timer.endsAt,
      title: _alertTitle,
      body: [if (timer.recipeTitle.isNotEmpty) timer.recipeTitle, timer.label].join(', '),
    );
    // Stopped or rung while the system was still being asked.
    if (!_timers.contains(timer)) await CookingTimerAlerts.cancel(timer.id);
  }

  /// Schedule the running timers again, after exact alarms were allowed.
  Future<void> rescheduleAlerts() async {
    for (final timer in [..._timers]) {
      if (_timers.contains(timer)) await _schedule(timer);
    }
  }

  void stopTimer(CookTimer timer) {
    CookingTimerAlerts.cancel(timer.id);
    _timers.remove(timer);
    _stopTickerWhenIdle();
    _notify();
  }

  /// The timers that rang since the last call, for whoever tells the cook.
  List<CookTimer> takeFinished() {
    final done = [..._finished];
    _finished.clear();
    return done;
  }

  /// Back on screen: catch up at once with what ran out meanwhile.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) tick();
  }

  /// Ring the timers that ran out. A phone that is not showing the app
  /// leaves that to the scheduled notification, and rings them here once it
  /// is back.
  @visibleForTesting
  void tick() {
    if (_timers.isEmpty) return;
    final now = DateTime.now();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final away = isMobile && lifecycle != null && lifecycle != AppLifecycleState.resumed;
    final done = <CookTimer>[];
    for (final t in _timers) {
      final left = t.secondsLeft(now);
      if (left <= 0) {
        if (!away) done.add(t);
      } else if (left <= 10 && !t.warned) {
        t.warned = true;
        HapticFeedback.mediumImpact();
      }
    }
    if (done.isNotEmpty) {
      _timers.removeWhere(done.contains);
      _finished.addAll(done);
      _stopTickerWhenIdle();
      for (final t in done) {
        // Rung here, on screen: take its notification back (also from the
        // notification shade, when it was shown while the app was away).
        CookingTimerAlerts.cancel(t.id);
      }
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.alert);
    }
    _notify();
  }

  void _stopTickerWhenIdle() {
    if (_timers.isNotEmpty) return;
    _ticker?.cancel();
    _ticker = null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }
}
