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

/// The opacity of the text colour used as the focus overlay of components
/// that draw no outline, so it passes 3:1 against its surface.
const double _focusOverlay = 0.16;

/// Builds the [ThemeData] of an app from its [BifrostAccent].
abstract final class BifrostTheme {
  static ThemeData light({required BifrostAccent accent, bool? touchTargets}) {
    return _build(Brightness.light, accent, _controlHeight(touchTargets));
  }

  static ThemeData dark({required BifrostAccent accent, bool? touchTargets}) {
    return _build(Brightness.dark, accent, _controlHeight(touchTargets));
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
      fontFamily: BifrostFonts.sans,
      package: BifrostFonts.package,
      textTheme: bifrostTextTheme(colors),
      extensions: [colors],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      splashFactory: InkRipple.splashFactory,
      focusColor: colors.text.withValues(alpha: _focusOverlay),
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
