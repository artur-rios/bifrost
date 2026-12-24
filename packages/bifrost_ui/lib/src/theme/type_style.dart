import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';

/// The [TextStyle] of the type-scale entry [t] in the bundled [family]
/// (Geist unless given), in [color]; without one it takes the ambient colour.
TextStyle bifrostTypeStyle(
  BifrostTypeStyle t,
  Color? color, {
  String family = BifrostFonts.sans,
}) {
  return TextStyle(
    fontFamily: family,
    package: BifrostFonts.package,
    fontSize: t.size,
    height: t.height / t.size,
    fontWeight: t.weight,
    letterSpacing: t.tracking * t.size,
    color: color,
    // Centred in its line box, as Material's own text theme is: a style used
    // outside a Theme sits where the same style inside one does.
    leadingDistribution: TextLeadingDistribution.even,
  );
}
