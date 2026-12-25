import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';
import 'bifrost_colors.dart';
import 'components/constants.dart';
import 'type_style.dart';

/// The Material [TextTheme] of the type scale, in the text colour of [c].
TextTheme bifrostTextTheme(BifrostColors c) {
  TextStyle style(BifrostTypeStyle t) => bifrostTypeStyle(t, c.text);
  final headline = style(BifrostTypeScale.headline);
  final body = style(BifrostTypeScale.body);
  final small = style(BifrostTypeScale.small);

  // All fifteen slots, so that no Material default size or weight shows
  // through: the scale has one headline, so the four headline-sized slots
  // share it.
  return TextTheme(
    displayLarge: style(BifrostTypeScale.displayExpanded),
    displayMedium: style(BifrostTypeScale.displayMedium),
    displaySmall: style(BifrostTypeScale.displayCompact),
    headlineLarge: headline,
    headlineMedium: headline,
    headlineSmall: headline,
    titleLarge: headline,
    titleMedium: style(BifrostTypeScale.title),
    titleSmall: style(BifrostTypeScale.bodyStrong),
    // The text of a field: its line is as high as a select's content.
    bodyLarge: body.copyWith(height: fieldLineHeight / body.fontSize!),
    bodyMedium: body,
    bodySmall: small,
    labelLarge: style(BifrostTypeScale.button),
    labelMedium: small.copyWith(fontWeight: BifrostTypeScale.bodyStrong.weight),
    labelSmall: style(BifrostTypeScale.label),
  );
}
