import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';
import '../bifrost_colors.dart';
import '../type_style.dart';
import 'constants.dart';
import 'control_border.dart';
import 'focus_ring_border.dart';

/// Horizontal padding of a button, from the mock stylesheet.
const double _buttonPadding = 22;

/// Themes the buttons, the segmented button, the chips and the floating
/// action button.
ThemeData applyActions(
  ThemeData base,
  BifrostColors c, {
  required double control,
  required List<String> fontFamilyFallback,
}) {
  final label = bifrostTypeStyle(
    BifrostTypeScale.button,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );
  final small = bifrostTypeStyle(
    BifrostTypeScale.small,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );
  // Room above and below the label, so that a label that wraps or is set
  // large never touches the button's edge. One line (22 px) and the room
  // (16) stay under both control heights (44, 48), so a one-line button at
  // the default text size keeps its height: the minimum size decides it.
  const padding = EdgeInsets.symmetric(
    horizontal: _buttonPadding,
    vertical: BifrostSpace.s8,
  );
  final minimum = Size(0, control);

  // The buttons and the segmented button: a pill one line high, and corners
  // of half that height when the control grows taller (a wrapped label,
  // stacked segments), never an oval. Not BifrostRadius.pill: a radius past
  // half the shortest side is cut down to it, the oval again.
  final rounded = ControlBorder(radius: control / 2);
  // The focus ring is the component's own border, painted 2 px outside it:
  // in the accent, which an accent fill does not hide behind the gap.
  final controlShape = ringWhenFocused(rounded, c.accent);
  final circle = ringWhenFocused(const CircleBorder(), c.accent);
  // Chips and the floating action button take a border that resolves itself,
  // and keeps its stadium through a theme lerp. They stay stadiums: a chip's
  // label is one line, and the action button's size is fixed (a square one
  // is a circle).
  final ringedPill = FocusRingStateBorder(
    shape: const StadiumBorder(),
    focusRing: c.accent,
  );

  bool selectedUnfocused(Set<WidgetState> s) =>
      s.contains(WidgetState.selected) && !s.contains(WidgetState.focused);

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
  // Focus does not change it: the ring outside shows focus.
  BorderSide outline(Set<WidgetState> s) =>
      s.contains(WidgetState.disabled) ? disabledSide : outlineSide;

  return base.copyWith(
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(minimum),
        padding: const WidgetStatePropertyAll(padding),
        textStyle: WidgetStatePropertyAll(label),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStateProperty.resolveWith(controlShape),
        // Enabled, the colours come from the colour scheme, per variant:
        // accent on onAccent for the filled button, container on text for the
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
        shape: WidgetStateProperty.resolveWith(controlShape),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledFill(s, c.container),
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
        shape: WidgetStateProperty.resolveWith(controlShape),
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
        shape: WidgetStateProperty.resolveWith(controlShape),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledText(s, c.accent),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.square(control)),
        shape: WidgetStateProperty.resolveWith(circle),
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
        // The ring goes round the whole control; the focused segment shows
        // the focus overlay.
        shape: WidgetStateProperty.resolveWith(controlShape),
        side: WidgetStateProperty.resolveWith(outline),
        overlayColor: focusedOverlay(c.focusOverlay),
        // The selected segment shows its state by more than the faint tint:
        // its label and icon are the accent (gated on the tint at 4.5:1).
        // While it has the focus it is a focused segment like the others:
        // no tint, the overlay on the background and the label in text, the
        // gated pair (the accent on the overlay would fall under 3:1, and
        // text on the overlay over the tint under 4.5:1 for some accents).
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => selectedUnfocused(s) ? c.accentTint : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => disabledText(s, selectedUnfocused(s) ? c.accent : c.text),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: ringedPill,
      side: BorderSide(color: c.border),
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
      shape: ringedPill,
      extendedTextStyle: label,
    ),
  );
}
