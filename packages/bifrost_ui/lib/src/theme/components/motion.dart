import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';

/// A fade-through of [BifrostMotion.slow]; instant when the platform asks
/// for reduced motion.
class _BifrostPageTransitionsBuilder extends PageTransitionsBuilder {
  const _BifrostPageTransitionsBuilder();

  @override
  Duration get transitionDuration => BifrostMotion.slow;

  @override
  Duration get reverseTransitionDuration => BifrostMotion.slow;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    // A tween drive adds no listener to the route's animation; a
    // CurvedAnimation made here would add one on every frame.
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: BifrostMotion.standard)),
      child: child,
    );
  }
}

/// Page transitions on every platform.
PageTransitionsTheme bifrostPageTransitions() {
  return PageTransitionsTheme(
    builders: {
      for (final platform in TargetPlatform.values)
        platform: const _BifrostPageTransitionsBuilder(),
    },
  );
}
