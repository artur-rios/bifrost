import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';
import '../bifrost_colors.dart';
import '../type_style.dart';
import 'constants.dart';

/// Horizontal padding of a button, from the mock stylesheet.
const double _buttonPadding = 22;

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
        ? c.text.withValues(alpha: disabledFillOpacity)
        : enabled;
  }

  Color disabledText(Set<WidgetState> s, Color enabled) {
    return s.contains(WidgetState.disabled)
        ? c.text.withValues(alpha: disabledLabelOpacity)
        : enabled;
  }

  final outlineSide = BorderSide(color: c.fieldBorder);
  final disabledSide = BorderSide(
    color: c.fieldBorder.withValues(alpha: disabledLabelOpacity),
  );

  // The outline of an outlined control: dimmed like its label when disabled.
  BorderSide outline(Set<WidgetState> s) {
    if (s.contains(WidgetState.disabled)) return disabledSide;
    if (s.contains(WidgetState.focused)) {
      return BorderSide(color: c.accent, width: BifrostSizes.focusRing);
    }

    return outlineSide;
  }

  return base.copyWith(
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(minimum),
        padding: const WidgetStatePropertyAll(padding),
        textStyle: WidgetStatePropertyAll(label),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStateProperty.resolveWith(filledPill),
        // Enabled, the colours come from the colour scheme, per variant:
        // accent on onAccent for the filled button, raised on text for the
        // tonal one. Forcing one pair here would paint both the same.
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.text.withValues(alpha: disabledFillOpacity)
              : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.text.withValues(alpha: disabledLabelOpacity)
              : null,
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
        side: WidgetStateProperty.resolveWith(outline),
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
        // Enabled, the icon keeps Material's own colour for its variant: muted
        // for a plain icon button, on the accent for a filled one. A single
        // colour here would paint the filled variant's icon dark on the accent.
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.text.withValues(alpha: disabledLabelOpacity)
              : null,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(minimum),
        textStyle: WidgetStatePropertyAll(label),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        side: WidgetStateProperty.resolveWith(outline),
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
