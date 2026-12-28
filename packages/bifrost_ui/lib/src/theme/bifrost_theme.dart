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
    (Brightness, BifrostAccent, double, TargetPlatform, _Families),
    ThemeData
  >
  _cache =
      <
        (Brightness, BifrostAccent, double, TargetPlatform, _Families),
        ThemeData
      >{};

  /// The light theme of [accent].
  ///
  /// [fontFamilyFallback] names an app's own families, used exactly as given
  /// (a family of its `pubspec.yaml`, or a platform's), for the glyphs
  /// neither Bifrost font has:
  /// every text style of the theme falls back to them after Bifrost's own
  /// JetBrains Mono (an app's emoji font on the web, where a glyph found in
  /// no font is fetched from a CDN).
  static ThemeData light({
    required BifrostAccent accent,
    bool? touchTargets,
    List<String> fontFamilyFallback = const <String>[],
  }) {
    return _cached(
      Brightness.light,
      accent,
      _controlHeight(touchTargets),
      fontFamilyFallback,
    );
  }

  /// The dark theme of [accent]; [fontFamilyFallback] as in [light].
  static ThemeData dark({
    required BifrostAccent accent,
    bool? touchTargets,
    List<String> fontFamilyFallback = const <String>[],
  }) {
    return _cached(
      Brightness.dark,
      accent,
      _controlHeight(touchTargets),
      fontFamilyFallback,
    );
  }

  // Every argument of the factories is in the key: the brightness, the
  // accent, the control height that touchTargets resolves to and the app's
  // fallback families, compared by value. So is the platform, which
  // ThemeData freezes when it is built (it changes only when a test
  // overrides it).
  static ThemeData _cached(
    Brightness brightness,
    BifrostAccent accent,
    double controlHeight,
    List<String> families,
  ) {
    final fallback = _Families(families);

    return _cache.putIfAbsent((
      brightness,
      accent,
      controlHeight,
      defaultTargetPlatform,
      fallback,
    ), () => _build(brightness, accent, controlHeight, fallback.families));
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
    List<String> families,
  ) {
    final fallback = bifrostFontFallbackWith(families);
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
      // Named in full, with no package, as the type scale's styles name it.
      fontFamily: 'packages/${BifrostFonts.package}/${BifrostFonts.sans}',
      // Material's own text themes (primaryTextTheme) fall back as the
      // type scale's styles do.
      fontFamilyFallback: fallback,
      textTheme: bifrostTextTheme(colors).apply(fontFamilyFallback: fallback),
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
      themed = apply(
        themed,
        colors,
        control: controlHeight,
        fontFamilyFallback: fallback,
      );
    }
    return themed;
  }
}

/// An app's fallback families as a key of the cache: equal lists are one key.
/// It keeps a copy, so a list the app changes later changes neither.
final class _Families {
  _Families(List<String> families)
    : families = List<String>.unmodifiable(families);

  final List<String> families;

  @override
  bool operator ==(Object other) =>
      other is _Families && listEquals(other.families, families);

  @override
  int get hashCode => Object.hashAll(families);
}
