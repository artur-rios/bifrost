import 'package:material_ui/material_ui.dart';

/// Marks the subtree of a page bar ([bifrostPageBar]) and keeps the context
/// just outside it, for a route opened from one of the bar's actions.
///
/// A route captures the themes between its caller and its navigator, and
/// Material's [AppBar] wraps its actions in an [IconButtonTheme], an
/// [IconTheme] and a [DefaultTextStyle] of the bar's own. A dialog opened
/// from an action would draw its own app bar with them. Bifrost's routes are
/// opened from [outside] instead, which sees every theme the page does and
/// none of the bar's. Not exported: the package's own.
class PageBarScope extends InheritedWidget {
  const PageBarScope({super.key, required this.outside, required super.child});

  /// The context just outside the bar.
  final BuildContext outside;

  /// The context just outside the page bar [context] is in, if any.
  static BuildContext? outsideOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PageBarScope>()?.outside;

  @override
  bool updateShouldNotify(PageBarScope oldWidget) =>
      outside != oldWidget.outside;
}
