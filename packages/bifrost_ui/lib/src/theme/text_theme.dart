import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';
import 'bifrost_colors.dart';
import 'components/constants.dart';
import 'type_style.dart';

/// The Material [TextTheme] of the type scale, in the text colour of [c].
TextTheme bifrostTextTheme(BifrostColors c) {
  final headline = bifrostTypeStyle(BifrostTypeScale.headline, c.text);
  final title = bifrostTypeStyle(BifrostTypeScale.title, c.text);
  final body = bifrostTypeStyle(BifrostTypeScale.body, c.text);

  return TextTheme(
    displayLarge: bifrostTypeStyle(BifrostTypeScale.displayExpanded, c.text),
    displayMedium: bifrostTypeStyle(BifrostTypeScale.displayMedium, c.text),
    displaySmall: bifrostTypeStyle(BifrostTypeScale.displayCompact, c.text),
    headlineSmall: headline,
    titleLarge: headline,
    titleMedium: title,
    // The text of a field: its line is as high as a select's content.
    bodyLarge: body.copyWith(height: fieldLineHeight / body.fontSize!),
    bodyMedium: body,
    bodySmall: bifrostTypeStyle(BifrostTypeScale.small, c.text),
    labelLarge: bifrostTypeStyle(BifrostTypeScale.button, c.text),
    labelSmall: bifrostTypeStyle(BifrostTypeScale.label, c.text),
  );
}
