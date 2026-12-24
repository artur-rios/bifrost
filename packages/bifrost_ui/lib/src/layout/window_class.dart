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

/// The window class of the width the widget is laid out in.
extension BifrostWindowClassContext on BuildContext {
  BifrostWindowClass get bifrostWindowClass =>
      bifrostWindowClassFor(MediaQuery.sizeOf(this).width);
}
