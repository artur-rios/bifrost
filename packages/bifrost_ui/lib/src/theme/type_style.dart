import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';

/// The bundled family a glyph missing from a style's own is drawn from,
/// named as a [TextStyle] of the package names it.
const List<String> bifrostFontFallback = <String>[BifrostFonts.mono];

/// The [TextStyle] of the type-scale entry [t] in the bundled [family]
/// (Geist unless given), in [color]; without one it takes the ambient colour.
///
/// With a colour the style is complete (`inherit: false`), like every slot of
/// the text theme that `Theme.of` returns: it merges the theme's text theme
/// into the locale's geometry, whose styles are complete. A component theme
/// built from this style and a text-theme slot then interpolate, as the
/// shell's app bar title does between the headline and the display sizes;
/// `TextStyle.lerp` asserts on two styles with different `inherit` values.
/// Without a colour the style inherits, to take the ambient one.
///
/// A glyph Geist lacks (✓, ⋮, ✕) is drawn from the bundled JetBrains Mono,
/// its fallback, before the platform's fonts: on the web Flutter would
/// otherwise fetch a fallback font from a CDN.
///
/// A complete style also carries what the locale's geometry and Material's
/// typography would give it, the alphabetic baseline and no decoration:
/// Material's widgets read them (an input decorator needs the baseline).
TextStyle bifrostTypeStyle(
  BifrostTypeStyle t,
  Color? color, {
  String family = BifrostFonts.sans,
}) {
  final complete = color != null;

  return TextStyle(
    inherit: !complete,
    textBaseline: complete ? TextBaseline.alphabetic : null,
    decoration: complete ? TextDecoration.none : null,
    fontFamily: family,
    // Prefixed with the package, as the family is.
    fontFamilyFallback: bifrostFontFallback,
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
