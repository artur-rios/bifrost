import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';
import 'bifrost_colors.dart';

TextStyle _style(BifrostTypeStyle t, Color color) {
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

/// The Material [TextTheme] of the type scale, in the text colour of [c].
TextTheme bifrostTextTheme(BifrostColors c) {
  final headline = _style(BifrostTypeScale.headline, c.text);
  final title = _style(BifrostTypeScale.title, c.text);
  final body = _style(BifrostTypeScale.body, c.text);

  return TextTheme(
    displayLarge: _style(BifrostTypeScale.displayExpanded, c.text),
    displayMedium: _style(BifrostTypeScale.displayMedium, c.text),
    displaySmall: _style(BifrostTypeScale.displayCompact, c.text),
    headlineSmall: headline,
    titleLarge: headline,
    titleMedium: title,
    bodyLarge: body,
    bodyMedium: body,
    bodySmall: _style(BifrostTypeScale.small, c.text),
    labelLarge: _style(BifrostTypeScale.button, c.text),
    labelSmall: _style(BifrostTypeScale.label, c.text),
  );
}
