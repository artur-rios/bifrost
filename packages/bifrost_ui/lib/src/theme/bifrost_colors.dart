import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';

/// The colours of one Bifrost theme: the neutrals of the brightness, its
/// semantic colours and the accent of the app.
@immutable
class BifrostColors extends ThemeExtension<BifrostColors> {
  const BifrostColors({
    required this.ground,
    required this.background,
    required this.surface,
    required this.raised,
    required this.hover,
    required this.container,
    required this.border,
    required this.fieldBorder,
    required this.text,
    required this.muted,
    required this.inverse,
    required this.onInverse,
    required this.accent,
    required this.onAccent,
    required this.accentTint,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.onError,
    required this.focusOverlay,
  });

  /// Resolves the tokens of [brightness] for the app's [accent].
  factory BifrostColors.resolve({
    required Brightness brightness,
    required BifrostAccent accent,
  }) {
    final dark = brightness == Brightness.dark;
    final n = dark ? BifrostNeutrals.dark : BifrostNeutrals.light;
    final s = dark ? BifrostSemantics.dark : BifrostSemantics.light;
    final accentColor = accent.of(brightness);

    return BifrostColors(
      ground: n.ground,
      background: n.background,
      surface: n.surface,
      raised: n.raised,
      hover: n.hover,
      container: n.container,
      border: n.border,
      fieldBorder: n.fieldBorder,
      text: n.text,
      muted: n.muted,
      inverse: n.inverse,
      onInverse: n.onInverse,
      accent: accentColor,
      onAccent: dark ? BifrostOnAccent.dark : BifrostOnAccent.light,
      accentTint: _tintOver(n.background, accentColor),
      success: s.success,
      warning: s.warning,
      error: s.error,
      info: s.info,
      onError: s.onError,
      focusOverlay: n.text.withValues(
        alpha: dark ? BifrostFocusOverlay.dark : BifrostFocusOverlay.light,
      ),
    );
  }

  /// The colours of the [BifrostTheme] above [context].
  ///
  /// Never throws. Under a theme that is not a Bifrost one (an app's widget
  /// test that pumps a widget in a bare `MaterialApp`), it returns the tokens
  /// of the ambient brightness with the ambient `colorScheme.primary` as the
  /// accent, so the shared widgets build there; they look right only under
  /// [BifrostTheme].
  static BifrostColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<BifrostColors>() ??
        _fallback.putIfAbsent(
          (theme.brightness, theme.colorScheme.primary),
          () => BifrostColors.resolve(
            brightness: theme.brightness,
            accent: BifrostAccent(
              light: theme.colorScheme.primary,
              dark: theme.colorScheme.primary,
            ),
          ),
        );
  }

  /// The colours [of] gives without a Bifrost theme, one per brightness and
  /// primary colour, so that a call on every build stays a lookup.
  static final Map<(Brightness, Color), BifrostColors> _fallback =
      <(Brightness, Color), BifrostColors>{};

  final Color ground;
  final Color background;
  final Color surface;
  final Color raised;
  final Color hover;

  /// A fill that sits on a card: the tonal button, the container roles of
  /// the colour scheme, a neutral pill, a selected row. One step past the
  /// card's tone, so it shows on a card and on the page alike.
  final Color container;
  final Color border;
  final Color fieldBorder;
  final Color text;
  final Color muted;
  final Color inverse;
  final Color onInverse;
  final Color accent;
  final Color onAccent;
  final Color accentTint;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color onError;

  /// The overlay of a focused control that draws no ring (list tiles,
  /// toggles, navigation items, rows): the text colour at the opacity that
  /// passes 3:1 against background, surface and ground.
  final Color focusOverlay;

  /// [c] at the tint opacity over [background].
  Color tint(Color c) => _tintOver(background, c);

  static Color _tintOver(Color background, Color c) =>
      Color.alphaBlend(c.withValues(alpha: bifrostTint), background);

  List<Color> get _all => <Color>[
    ground,
    background,
    surface,
    raised,
    hover,
    container,
    border,
    fieldBorder,
    text,
    muted,
    inverse,
    onInverse,
    accent,
    onAccent,
    accentTint,
    success,
    warning,
    error,
    info,
    onError,
    focusOverlay,
  ];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BifrostColors) return false;
    final a = _all;
    final b = other._all;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  BifrostColors copyWith({
    Color? ground,
    Color? background,
    Color? surface,
    Color? raised,
    Color? hover,
    Color? container,
    Color? border,
    Color? fieldBorder,
    Color? text,
    Color? muted,
    Color? inverse,
    Color? onInverse,
    Color? accent,
    Color? onAccent,
    Color? accentTint,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
    Color? onError,
    Color? focusOverlay,
  }) {
    return BifrostColors(
      ground: ground ?? this.ground,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      raised: raised ?? this.raised,
      hover: hover ?? this.hover,
      container: container ?? this.container,
      border: border ?? this.border,
      fieldBorder: fieldBorder ?? this.fieldBorder,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      inverse: inverse ?? this.inverse,
      onInverse: onInverse ?? this.onInverse,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentTint: accentTint ?? this.accentTint,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
      onError: onError ?? this.onError,
      focusOverlay: focusOverlay ?? this.focusOverlay,
    );
  }

  @override
  BifrostColors lerp(ThemeExtension<BifrostColors>? other, double t) {
    if (other is! BifrostColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return BifrostColors(
      ground: mix(ground, other.ground),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      raised: mix(raised, other.raised),
      hover: mix(hover, other.hover),
      container: mix(container, other.container),
      border: mix(border, other.border),
      fieldBorder: mix(fieldBorder, other.fieldBorder),
      text: mix(text, other.text),
      muted: mix(muted, other.muted),
      inverse: mix(inverse, other.inverse),
      onInverse: mix(onInverse, other.onInverse),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentTint: mix(accentTint, other.accentTint),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      error: mix(error, other.error),
      info: mix(info, other.info),
      onError: mix(onError, other.onError),
      focusOverlay: mix(focusOverlay, other.focusOverlay),
    );
  }
}
