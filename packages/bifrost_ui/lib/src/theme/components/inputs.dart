import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';
import '../bifrost_colors.dart';
import '../type_style.dart';
import 'constants.dart';
import 'focus_ring_border.dart';

/// Outline width of a checkbox box, from the mock stylesheet.
const double _checkboxOutline = 2;

/// Size of a field's label before it floats onto the outline and shrinks to
/// three quarters of it.
const double _floatingLabelSize = 16;

/// Themes the text fields, the select, the search bar, the checkbox, radio
/// and switch, and the slider.
ThemeData applyInputs(
  ThemeData base,
  BifrostColors c, {
  required double control,
  required List<String> fontFamilyFallback,
}) {
  final small = bifrostTypeStyle(
    BifrostTypeScale.small,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );
  final body = bifrostTypeStyle(
    BifrostTypeScale.body,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );
  // The label sits on the outline at three quarters of its size: 16 floats at
  // 12, the size of the label token (13.5 floated at 10, too small to read).
  final label = small.copyWith(
    color: c.muted,
    fontSize: _floatingLabelSize,
    fontWeight: FontWeight.w600,
  );
  final radius = BorderRadius.circular(BifrostRadius.field);

  OutlineInputBorder border(Color color, [double width = hairline]) {
    return OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  final focusWidth = BifrostSizes.focusRing;
  // The padding and a line of fieldLineHeight make the field [control] high.
  final vertical = (control - fieldLineHeight) / 2;

  final iconBox = BoxConstraints(
    minWidth: control,
    minHeight: control,
    maxHeight: control,
  );

  final inputTheme = InputDecorationTheme(
    // Dense lifts Material's own 48 minimum: the content padding sets the
    // height, so that a field is as high as a button.
    isDense: true,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    contentPadding: EdgeInsets.symmetric(
      horizontal: BifrostSpace.s16,
      vertical: vertical,
    ),
    border: border(c.fieldBorder),
    enabledBorder: border(c.fieldBorder),
    focusedBorder: border(c.accent, focusWidth),
    errorBorder: border(c.error),
    focusedErrorBorder: border(c.error, focusWidth),
    disabledBorder: border(c.border),
    labelStyle: label,
    floatingLabelStyle: label,
    // An icon, or an icon button, beside the text is never higher than the
    // control: a field with one is as high as a field without.
    prefixIconConstraints: iconBox,
    suffixIconConstraints: iconBox,
    hintStyle: body.copyWith(color: c.muted),
    helperStyle: small.copyWith(color: c.muted),
    errorStyle: small.copyWith(color: c.error),
  );

  // A disabled selection control: the text colour at the label's opacity, its
  // track at the fill's.
  final dimmed = c.text.withValues(alpha: disabledLabelOpacity);
  final faint = c.text.withValues(alpha: disabledFillOpacity);
  // Material 3's toggles ignore ThemeData.focusColor: the overlay is theirs.
  final focus = focusedOverlay(c.focusOverlay);
  // A slider's overlay is one colour per state: the focus overlay when it
  // has keyboard focus, the accent at the tint opacity under a pointer.
  final pointed = c.accent.withValues(alpha: bifrostTint);
  final sliderOverlay = WidgetStateColor.resolveWith((s) {
    if (s.contains(WidgetState.dragged)) return pointed;
    if (s.contains(WidgetState.focused)) return c.focusOverlay;
    if (s.contains(WidgetState.hovered)) return pointed;

    return Colors.transparent;
  });

  return base.copyWith(
    inputDecorationTheme: inputTheme,
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: inputTheme,
      textStyle: body,
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          base.brightness == Brightness.dark ? c.surface : c.background,
        ),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(floatingElevation),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: c.border),
          ),
        ),
      ),
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(c.container),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      constraints: BoxConstraints(minHeight: control),
      shape: WidgetStateProperty.resolveWith(
        (s) => StadiumBorder(
          side: s.contains(WidgetState.focused)
              ? BorderSide(color: c.accent, width: BifrostSizes.focusRing)
              : BorderSide(color: c.fieldBorder),
        ),
      ),
      textStyle: WidgetStatePropertyAll(body),
      hintStyle: WidgetStatePropertyAll(body.copyWith(color: c.muted)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: BifrostSpace.s16),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      overlayColor: focus,
      fillColor: WidgetStateProperty.resolveWith((s) {
        if (!s.contains(WidgetState.selected)) return null;

        return s.contains(WidgetState.disabled) ? dimmed : c.accent;
      }),
      checkColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled) ? c.background : c.onAccent,
      ),
      side: WidgetStateBorderSide.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) {
          return BorderSide(color: dimmed, width: _checkboxOutline);
        }

        return s.contains(WidgetState.selected)
            ? BorderSide(color: c.accent, width: _checkboxOutline)
            : BorderSide(color: c.fieldBorder, width: _checkboxOutline);
      }),
    ),
    radioTheme: RadioThemeData(
      overlayColor: focus,
      fillColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return dimmed;

        return s.contains(WidgetState.selected) ? c.accent : c.fieldBorder;
      }),
    ),
    // Material's classic slider, its shapes named so that it stays so
    // whatever the deprecated Slider.year2023 comes to default to: a round
    // thumb on a thin track with round ends.
    sliderTheme: SliderThemeData(
      trackHeight: BifrostSizes.sliderTrack,
      trackShape: const RoundedRectSliderTrackShape(),
      thumbShape: const RoundSliderThumbShape(),
      // The overlay is the slider's target, minTarget across.
      overlayShape: const RoundSliderOverlayShape(
        overlayRadius: BifrostSizes.minTarget / 2,
      ),
      tickMarkShape: const RoundSliderTickMarkShape(),
      activeTrackColor: c.accent,
      thumbColor: c.accent,
      // The field outline's tone, the unchecked checkbox's and radio's, so
      // every unfilled control reads alike: 3:1 or more on the panel tones a
      // slider sits on, 2.90:1 on the light container as those outlines are.
      inactiveTrackColor: c.fieldBorder,
      // A secondary value (a buffered range) is halfway between the unfilled
      // part and the fill: told from both, as far as a tone between them
      // can be. Disabled, it is halfway between the dimmed parts.
      secondaryActiveTrackColor: Color.lerp(c.fieldBorder, c.accent, 0.5),
      // The marks of divisions are cut out of the track.
      activeTickMarkColor: c.onAccent,
      inactiveTickMarkColor: c.background,
      disabledActiveTickMarkColor: c.background,
      disabledInactiveTickMarkColor: c.background,
      // Disabled, the thumb is muted, still 3:1 where the slider sits; the
      // track takes the dimmed toggles' opacities.
      disabledThumbColor: c.muted,
      disabledActiveTrackColor: dimmed,
      disabledInactiveTrackColor: faint,
      disabledSecondaryActiveTrackColor: Color.lerp(faint, dimmed, 0.5),
      overlayColor: sliderOverlay,
      // The value shows as a tooltip does.
      valueIndicatorShape: const RectangularSliderValueIndicatorShape(),
      valueIndicatorColor: c.inverse,
      valueIndicatorTextStyle: bifrostTypeStyle(
        BifrostTypeScale.small,
        c.onInverse,
        fontFamilyFallback: fontFamilyFallback,
      ),
    ),
    switchTheme: SwitchThemeData(
      overlayColor: focus,
      thumbColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return dimmed;

        // Off, the thumb is muted on the container track: the gate holds that
        // pair at 4.5:1, past the 3:1 a control part needs. fieldBorder would
        // fall under 3:1 on container in light.
        return s.contains(WidgetState.selected) ? c.onAccent : c.muted;
      }),
      trackColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return faint;

        return s.contains(WidgetState.selected) ? c.accent : c.container;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return faint;

        return s.contains(WidgetState.selected) ? c.accent : c.fieldBorder;
      }),
    ),
  );
}
