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
    if (MediaQuery.disableAnimationsOf(context)) {
      // The route's controller still runs [transitionDuration], which a
      // builder cannot read the context for: finish it once this frame is
      // drawn, so the page is in place without a visible transition.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // ignore: invalid_use_of_protected_member
        final controller = route.controller;
        if (controller != null && controller.isAnimating) {
          controller.value = controller.upperBound;
        }
      });
      return child;
    }
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: BifrostMotion.standard,
      ),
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
