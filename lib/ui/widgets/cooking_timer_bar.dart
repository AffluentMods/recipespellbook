import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../router/router.dart' show rootNavigatorKey;
import '../../services/cooking_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/duration_format.dart' show formatCountdown;
import 'cooking_mode_screen.dart';

/// Tells the cook which timers rang.
Future<void> showTimersDone(BuildContext context, List<CookTimer> done) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('⏰ ${l10n.cookingTimerDone}'),
      content: Text([
        for (final t in done) [if (t.recipeTitle.isNotEmpty) t.recipeTitle, t.label].join(', '),
        l10n.cookingTimerFinished,
      ].join('\n')),
      actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.actionOk))],
    ),
  );
}

/// The app's pages with the running cooking timers under them, once cooking
/// mode was left. Rings the ones that run out.
class CookingTimerFrame extends ConsumerWidget {
  const CookingTimerFrame({super.key, required this.child});

  final Widget child;

  /// More timers than this are still one tap away, in cooking mode.
  static const _shown = 3;

  void _return(CookTimer timer, CookingService service) {
    final navigator = rootNavigatorKey.currentState;
    if (navigator == null) return;
    launchCookingModeOn(navigator, timer.recipeId, session: service.sessionOf(timer.recipeId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(cookingServiceProvider, (_, service) {
      if (service.onScreen) return;
      final done = service.takeFinished();
      if (done.isNotEmpty) showTimersDone(context, done);
    });
    final service = ref.watch(cookingServiceProvider);
    // While typing, the keyboard leaves no room to spare.
    final hidden = service.onScreen || MediaQuery.viewInsetsOf(context).bottom > 0;
    final timers = hidden ? const <CookTimer>[] : service.timers.take(_shown).toList();

    // The page keeps its place in the tree, and with it its state, whether
    // or not a bar is shown.
    return Column(
      children: [
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: timers.isNotEmpty,
            child: child,
          ),
        ),
        if (timers.isNotEmpty) _Bar(timers: timers, service: service, onReturn: (t) => _return(t, service)),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.timers, required this.service, required this.onReturn});

  final List<CookTimer> timers;
  final CookingService service;
  final ValueChanged<CookTimer> onReturn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    final now = DateTime.now();
    return Material(
      color: c.surfaceRaised,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: c.hairline))),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final t in timers)
                Row(
                  children: [
                    Expanded(
                      child: Tooltip(
                        message: l10n.cookingReturn,
                        child: InkWell(
                          onTap: () => onReturn(t),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                              child: Row(
                                children: [
                                  Icon(Icons.timer_outlined, size: 20, color: c.accentText),
                                  const SizedBox(width: Space.sm),
                                  Text(
                                    formatCountdown(t.secondsLeft(now)),
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: c.textPrimary,
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                  const SizedBox(width: Space.sm),
                                  Expanded(
                                    child: Text(
                                      [if (t.recipeTitle.isNotEmpty) t.recipeTitle, t.label].join(', '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 14.5, color: c.textSecondary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.stop_rounded, color: c.textPrimary),
                      tooltip: l10n.cookingStopTimer,
                      onPressed: () => service.stopTimer(t),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
