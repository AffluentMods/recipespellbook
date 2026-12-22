import 'package:flutter/material.dart';

/// Whether the device asks for less movement: "Remove animations" on Android
/// and the desktops, "Reduce Motion" on iOS and macOS. main.dart folds both
/// into [MediaQueryData.disableAnimations].
bool calmMotion(BuildContext context) => MediaQuery.disableAnimationsOf(context);

/// The platform's own page transition, or a plain fade where the device asks
/// for less movement. Swiping back still follows the finger.
class CalmPageTransitionsBuilder extends PageTransitionsBuilder {
  final PageTransitionsBuilder platform;
  const CalmPageTransitionsBuilder(this.platform);

  static final PageTransitionsTheme theme = PageTransitionsTheme(
    builders: {
      for (final MapEntry(:key, :value) in const PageTransitionsTheme().builders.entries)
        key: CalmPageTransitionsBuilder(value),
    },
  );

  @override
  Duration get transitionDuration => platform.transitionDuration;

  @override
  Duration get reverseTransitionDuration => platform.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition {
    final own = platform.delegatedTransition;
    if (own == null) return null;
    return (context, animation, secondaryAnimation, allowSnapshotting, child) => calmMotion(context)
        ? child
        : own(context, animation, secondaryAnimation, allowSnapshotting, child);
  }

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final calm = calmMotion(context) && !route.popGestureInProgress;
    // The fade is always there, so the page keeps its place in the tree when a
    // swipe begins.
    return FadeTransition(
      opacity: calm ? animation : kAlwaysCompleteAnimation,
      child: platform.buildTransitions(
        route,
        context,
        calm ? kAlwaysCompleteAnimation : animation,
        calm ? kAlwaysDismissedAnimation : secondaryAnimation,
        child,
      ),
    );
  }
}
