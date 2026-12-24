import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';

/// The [TextStyle] of the type-scale entry [t], in [color].
TextStyle bifrostTypeStyle(BifrostTypeStyle t, Color color) {
  return TextStyle(
    fontFamily: BifrostFonts.sans,
    package: BifrostFonts.package,
    fontSize: t.size,
    height: t.height / t.size,
    fontWeight: t.weight,
    letterSpacing: t.tracking * t.size,
    color: color,
  );
}
