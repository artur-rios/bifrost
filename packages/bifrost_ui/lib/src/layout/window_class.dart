import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';

/// The width class of a window, from the breakpoints of the design system.
enum BifrostWindowClass { compact, medium, expanded, wide }

/// Classifies a window [width]: under 600 is compact, under 1024 medium, under
/// 1440 expanded, and anything wider is wide.
BifrostWindowClass bifrostWindowClassFor(double width) {
  if (width < BifrostBreakpoints.medium) return BifrostWindowClass.compact;
  if (width < BifrostBreakpoints.expanded) return BifrostWindowClass.medium;
  if (width < BifrostBreakpoints.wide) return BifrostWindowClass.expanded;

  return BifrostWindowClass.wide;
}

/// The horizontal padding of a page's content in a window of [windowClass]:
/// [BifrostSizes.pageInsetCompact], [BifrostSizes.pageInsetMedium], and
/// [BifrostSizes.pageInsetExpanded] for the expanded and wide classes.
/// [BifrostScaffold] lines the app bar's title, leading icon and last action
/// up with it.
double bifrostPageInset(BifrostWindowClass windowClass) =>
    _pageInset(windowClass);

// The extension's getter of the same name hides the function inside it.
double _pageInset(BifrostWindowClass windowClass) => switch (windowClass) {
  BifrostWindowClass.compact => BifrostSizes.pageInsetCompact,
  BifrostWindowClass.medium => BifrostSizes.pageInsetMedium,
  BifrostWindowClass.expanded ||
  BifrostWindowClass.wide => BifrostSizes.pageInsetExpanded,
};

/// Publishes the window class that the widgets below lay themselves out for.
///
/// [BifrostScaffold] places one around its content with the class it resolved,
/// so the page header, the dialog and the adaptive collection agree with the
/// shell when an app keeps boundaries of its own. An app without the scaffold
/// can place one itself.
class BifrostWindowClassScope extends InheritedWidget {
  const BifrostWindowClassScope({
    super.key,
    required this.windowClass,
    required super.child,
  });

  final BifrostWindowClass windowClass;

  /// The class of the nearest scope above [context], or null without one.
  static BifrostWindowClass? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<BifrostWindowClassScope>()
      ?.windowClass;

  @override
  bool updateShouldNotify(BifrostWindowClassScope oldWidget) =>
      windowClass != oldWidget.windowClass;
}

/// The window class the widget is laid out for.
extension BifrostWindowClassContext on BuildContext {
  /// The class of the nearest [BifrostWindowClassScope], else the class of the
  /// window's width.
  BifrostWindowClass get bifrostWindowClass =>
      BifrostWindowClassScope.maybeOf(this) ??
      bifrostWindowClassFor(MediaQuery.sizeOf(this).width);

  /// The horizontal padding of a page's content in the class
  /// [bifrostWindowClass] reads: see [bifrostPageInset].
  double get bifrostPageInset => _pageInset(bifrostWindowClass);
}
