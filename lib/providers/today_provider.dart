import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// The clock behind [todayProvider], replaced in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Today, at midnight. Home and the planner watch it, so that an app left
/// open overnight moves on to the new day. [TodayKeeper] keeps it current.
final todayProvider = NotifierProvider<TodayNotifier, DateTime>(TodayNotifier.new);

class TodayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => _dayOf(ref.watch(clockProvider)());

  /// Reads the clock again; tells who watches only when the day changed.
  void refresh() {
    final day = _dayOf(ref.read(clockProvider)());
    if (day != state) state = day;
  }
}

/// Moves [todayProvider] on at midnight and when the app comes back to the
/// front. Sits above the app once.
class TodayKeeper extends ConsumerStatefulWidget {
  final Widget child;
  const TodayKeeper({super.key, required this.child});

  @override
  ConsumerState<TodayKeeper> createState() => _TodayKeeperState();
}

class _TodayKeeperState extends ConsumerState<TodayKeeper> with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _wait();
  }

  /// Until midnight, but never longer than a quarter of an hour: a computer
  /// that slept stops the timer, and the clock may be changed by hand.
  void _wait() {
    final now = ref.read(clockProvider)();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final left = midnight.difference(now) + const Duration(seconds: 1);
    const longest = Duration(minutes: 15);
    _timer?.cancel();
    _timer = Timer(left < longest ? left : longest, _check);
  }

  void _check() {
    if (!mounted) return;
    ref.read(todayProvider.notifier).refresh();
    _wait();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
