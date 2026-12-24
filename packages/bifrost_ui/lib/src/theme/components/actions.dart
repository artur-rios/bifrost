import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';
import '../bifrost_colors.dart';
import '../type_style.dart';

/// Horizontal padding of a button, from the mock stylesheet.
const double _buttonPadding = 22;

/// The opacity of a disabled control's fill and of its label.
const double _disabledFill = 0.12;
const double _disabledLabel = 0.38;

/// Themes the buttons, the segmented button, the chips and the floating
/// action button.
ThemeData applyActions(
  ThemeData base,
  BifrostColors c, {
  required double control,
}) {
  final label = bifrostTypeStyle(BifrostTypeScale.button, c.text);
  final small = bifrostTypeStyle(BifrostTypeScale.small, c.text);
  const padding = EdgeInsets.symmetric(horizontal: _buttonPadding);
  final minimum = Size(0, control);

  // The focus ring is the component's own border: Material cannot offset an
  // outline from a button.
  OutlinedBorder pillWith(Set<WidgetState> s, Color ring) {
    if (s.contains(WidgetState.focused)) {
      return StadiumBorder(
        side: BorderSide(color: ring, width: BifrostSizes.focusRing),
      );
    }
    return const StadiumBorder();
  }

  OutlinedBorder pill(Set<WidgetState> s) => pillWith(s, c.accent);

  // Accent on an accent fill would be invisible: the filled button's ring is
  // the text colour.
  OutlinedBorder filledPill(Set<WidgetState> s) => pillWith(s, c.text);

  Color? disabledFill(Set<WidgetState> s, Color enabled) {
    return s.contains(WidgetState.disabled)
        ? c.text.withValues(alpha: _disabledFill)
        : enabled;
  }

  Color disabledText(Set<WidgetState> s, Color enabled) {
    return s.contains(WidgetState.disabled)
        ? c.text.withValues(alpha: _disabledLabel)
        : enabled;
  }

  final outlineSide = BorderSide(color: c.fieldBorder);

  return base.copyWith(
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(minimum),
        padding: const WidgetStatePropertyAll(padding),
        textStyle: WidgetStatePropertyAll(label),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStateProperty.resolveWith(filledPill),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledFill(s, c.accent),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledText(s, c.onAccent),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(minimum),
        padding: const WidgetStatePropertyAll(padding),
        textStyle: WidgetStatePropertyAll(label),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStateProperty.resolveWith(pill),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledFill(s, c.raised),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledText(s, c.text),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(minimum),
        padding: const WidgetStatePropertyAll(padding),
        textStyle: WidgetStatePropertyAll(label),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? BorderSide(color: c.accent, width: BifrostSizes.focusRing)
              : outlineSide,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledText(s, c.text),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(minimum),
        padding: const WidgetStatePropertyAll(padding),
        textStyle: WidgetStatePropertyAll(label),
        shape: WidgetStateProperty.resolveWith(pill),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledText(s, c.accent),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.square(control)),
        shape: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? CircleBorder(
                  side: BorderSide(
                    color: c.accent,
                    width: BifrostSizes.focusRing,
                  ),
                )
              : const CircleBorder(),
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledText(s, c.text),
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(minimum),
        textStyle: WidgetStatePropertyAll(label),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        side: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? BorderSide(color: c.accent, width: BifrostSizes.focusRing)
              : outlineSide,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? c.accentTint
              : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledText(s, c.text),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: WidgetStateBorderSide.resolveWith(
        (s) => s.contains(WidgetState.focused)
            ? BorderSide(color: c.accent, width: BifrostSizes.focusRing)
            : BorderSide(color: c.border),
      ),
      backgroundColor: Colors.transparent,
      selectedColor: c.accentTint,
      disabledColor: Colors.transparent,
      labelStyle: small,
      iconTheme: IconThemeData(color: c.muted),
      padding: const EdgeInsets.symmetric(horizontal: BifrostSpace.s4),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.accent,
      foregroundColor: c.onAccent,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: const StadiumBorder(),
      extendedTextStyle: label,
    ),
  );
}
