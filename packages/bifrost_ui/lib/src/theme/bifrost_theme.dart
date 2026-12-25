import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';
import 'bifrost_colors.dart';
import 'color_scheme.dart';
import 'components/actions.dart';
import 'components/data.dart';
import 'components/inputs.dart';
import 'components/motion.dart';
import 'components/navigation.dart';
import 'components/surfaces.dart';
import 'text_theme.dart';
import 'type_style.dart';

/// Builds the [ThemeData] of an app from its [BifrostAccent].
///
/// The same arguments return the same instance: an app that asks for its theme
/// in a `build` method hands [MaterialApp] an identical theme on every rebuild,
/// so the theme does not animate and nothing that depends on it rebuilds.
abstract final class BifrostTheme {
  static final Map<
    (Brightness, BifrostAccent, double, TargetPlatform),
    ThemeData
  >
  _cache = <(Brightness, BifrostAccent, double, TargetPlatform), ThemeData>{};

  static ThemeData light({required BifrostAccent accent, bool? touchTargets}) {
    return _cached(Brightness.light, accent, _controlHeight(touchTargets));
  }

  static ThemeData dark({required BifrostAccent accent, bool? touchTargets}) {
    return _cached(Brightness.dark, accent, _controlHeight(touchTargets));
  }

  // Every argument of the factories is in the key: the brightness, the
  // accent and the control height that touchTargets resolves to. So is the
  // platform, which ThemeData freezes when it is built (it changes only when
  // a test overrides it).
  static ThemeData _cached(
    Brightness brightness,
    BifrostAccent accent,
    double controlHeight,
  ) {
    return _cache.putIfAbsent((
      brightness,
      accent,
      controlHeight,
      defaultTargetPlatform,
    ), () => _build(brightness, accent, controlHeight));
  }

  /// Touch targets are the default on the web and on phones.
  static bool _defaultTouchTargets() {
    return kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// The height the component themes size a control to.
  static double _controlHeight(bool? touchTargets) {
    return (touchTargets ?? _defaultTouchTargets())
        ? BifrostSizes.controlTouch
        : BifrostSizes.control;
  }

  static ThemeData _build(
    Brightness brightness,
    BifrostAccent accent,
    double controlHeight,
  ) {
    final colors = BifrostColors.resolve(
      brightness: brightness,
      accent: accent,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: bifrostColorScheme(
        colors,
        brightness,
        inversePrimary: accent.of(
          brightness == Brightness.dark ? Brightness.light : Brightness.dark,
        ),
      ),
      scaffoldBackgroundColor: colors.background,
      dividerColor: colors.border,
      fontFamily: BifrostFonts.sans,
      // Material's own text themes (primaryTextTheme) fall back as the
      // type scale's styles do.
      fontFamilyFallback: bifrostFontFallback,
      package: BifrostFonts.package,
      textTheme: bifrostTextTheme(colors),
      extensions: [colors],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      focusColor: colors.focusOverlay,
      pageTransitionsTheme: bifrostPageTransitions(),
    );
    var themed = base;
    for (final apply in [
      applyActions,
      applyInputs,
      applySurfaces,
      applyNavigation,
      applyData,
    ]) {
      themed = apply(themed, colors, control: controlHeight);
    }
    return themed;
  }
}
