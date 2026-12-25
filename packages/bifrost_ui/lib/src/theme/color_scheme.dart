import 'package:material_ui/material_ui.dart';

import 'bifrost_colors.dart';

/// The Material [ColorScheme] of [c]; Material widgets read their colours
/// from it, so it carries the Bifrost tokens and nothing derived from a seed.
///
/// [inversePrimary] is drawn on `inverseSurface`, which has the opposite
/// brightness, so it defaults to [BifrostColors.onInverse]; pass the accent
/// of the opposite brightness to keep the accent there.
ColorScheme bifrostColorScheme(
  BifrostColors c,
  Brightness b, {
  Color? inversePrimary,
}) {
  return ColorScheme(
    brightness: b,
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.accentTint,
    onPrimaryContainer: c.text,
    secondary: c.accent,
    onSecondary: c.onAccent,
    secondaryContainer: c.container,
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
    // A card is `raised` in light: the containers drawn on it are one step
    // past it.
    surfaceContainerHigh: c.container,
    surfaceContainerHighest: c.container,
    outline: c.fieldBorder,
    outlineVariant: c.border,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: c.inverse,
    onInverseSurface: c.onInverse,
    inversePrimary: inversePrimary ?? c.onInverse,
    surfaceTint: Colors.transparent,
  );
}
