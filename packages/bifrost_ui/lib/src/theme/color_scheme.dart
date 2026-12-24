import 'package:material_ui/material_ui.dart';

import 'bifrost_colors.dart';

/// The Material [ColorScheme] of [c]; Material widgets read their colours
/// from it, so it carries the Bifrost tokens and nothing derived from a seed.
ColorScheme bifrostColorScheme(BifrostColors c, Brightness b) {
  return ColorScheme(
    brightness: b,
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.accentTint,
    onPrimaryContainer: c.text,
    secondary: c.accent,
    onSecondary: c.onAccent,
    secondaryContainer: c.raised,
    onSecondaryContainer: c.text,
    tertiary: c.info,
    onTertiary: c.onInverse,
    tertiaryContainer: c.tint(c.info),
    onTertiaryContainer: c.text,
    error: c.error,
    onError: c.onError,
    errorContainer: c.tint(c.error),
    onErrorContainer: c.text,
    surface: c.background,
    onSurface: c.text,
    onSurfaceVariant: c.muted,
    surfaceDim: c.background,
    surfaceBright: c.background,
    surfaceContainerLowest: c.background,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.raised,
    surfaceContainerHighest: c.raised,
    outline: c.fieldBorder,
    outlineVariant: c.border,
    shadow: const Color(0xFF000000),
    scrim: const Color(0xFF000000),
    inverseSurface: c.inverse,
    onInverseSurface: c.onInverse,
    inversePrimary: c.accent,
    surfaceTint: const Color(0x00000000),
  );
}
