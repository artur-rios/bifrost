import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';
import '../bifrost_colors.dart';
import '../type_style.dart';
import 'constants.dart';

/// Outline width of a checkbox box, from the mock stylesheet.
const double _checkboxOutline = 2;

/// Height of the content of a select: Material's dense menu item, a little
/// taller than a line of text. The padding is sized to it, and a text field,
/// whose line is shorter, gets the rest from its minimum height.
const double _selectContent = 24;

/// Size of a field's label before it floats onto the outline and shrinks to
/// three quarters of it.
const double _floatingLabelSize = 16;

/// Themes the text fields, the select, the search bar and the checkbox,
/// radio and switch.
ThemeData applyInputs(
  ThemeData base,
  BifrostColors c, {
  required double control,
}) {
  final small = bifrostTypeStyle(BifrostTypeScale.small, c.text);
  final body = bifrostTypeStyle(BifrostTypeScale.body, c.text);
  // The label sits on the outline at three quarters of its size: 16 floats at
  // 12, the size of the label token (13.5 floated at 10, too small to read).
  final label = small.copyWith(
    color: c.muted,
    fontSize: _floatingLabelSize,
    fontWeight: FontWeight.w600,
  );
  final radius = BorderRadius.circular(BifrostRadius.field);
  TextStyle barLine(TextStyle style) => style.copyWith(
    height: control / style.fontSize!,
    leadingDistribution: TextLeadingDistribution.even,
  );

  OutlineInputBorder border(Color color, [double width = hairline]) {
    return OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  final focusWidth = BifrostSizes.focusRing;
  // The content padding makes the field at least [control] high.
  final vertical = (control - _selectContent) / 2;

  final inputTheme = InputDecorationTheme(
    // Dense lifts Material's own 48 minimum: the content padding sets the
    // height, so that a field is as high as a button.
    isDense: true,
    floatingLabelBehavior: FloatingLabelBehavior.always,
    contentPadding: EdgeInsets.symmetric(
      horizontal: BifrostSpace.s16,
      vertical: vertical,
    ),
    constraints: BoxConstraints(minHeight: control),
    border: border(c.fieldBorder),
    enabledBorder: border(c.fieldBorder),
    focusedBorder: border(c.accent, focusWidth),
    errorBorder: border(c.error),
    focusedErrorBorder: border(c.error, focusWidth),
    disabledBorder: border(c.border),
    labelStyle: label,
    floatingLabelStyle: label,
    hintStyle: body.copyWith(color: c.muted),
    helperStyle: small.copyWith(color: c.muted),
    errorStyle: small.copyWith(color: c.error),
  );

  // A disabled selection control: the text colour at the label's opacity, its
  // track at the fill's.
  final dimmed = c.text.withValues(alpha: disabledLabelOpacity);
  final faint = c.text.withValues(alpha: disabledFillOpacity);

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
      backgroundColor: WidgetStatePropertyAll(c.raised),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      shape: WidgetStateProperty.resolveWith(
        (s) => StadiumBorder(
          side: s.contains(WidgetState.focused)
              ? BorderSide(color: c.accent, width: BifrostSizes.focusRing)
              : BorderSide(color: c.fieldBorder),
        ),
      ),
      // The search bar's inner field ignores the content padding and is as
      // high as the minimum height above, with its text at the top. A line
      // as high as the bar, its leading split evenly, centres the text.
      textStyle: WidgetStatePropertyAll(barLine(body)),
      hintStyle: WidgetStatePropertyAll(barLine(body.copyWith(color: c.muted))),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: BifrostSpace.s16),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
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
      fillColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return dimmed;

        return s.contains(WidgetState.selected) ? c.accent : c.fieldBorder;
      }),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return dimmed;

        return s.contains(WidgetState.selected) ? c.onAccent : c.fieldBorder;
      }),
      trackColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return faint;

        return s.contains(WidgetState.selected) ? c.accent : c.raised;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return faint;

        return s.contains(WidgetState.selected) ? c.accent : c.fieldBorder;
      }),
    ),
  );
}
