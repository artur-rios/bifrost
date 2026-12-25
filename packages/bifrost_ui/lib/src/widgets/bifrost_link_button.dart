import 'dart:math' show max;

import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';

/// An inline action whose label starts at the leading edge of its own box:
/// "Change details" beside a heading, or a row of actions under a card, on
/// the keyline of the text around it. A [TextButton] there puts its label
/// inside its padding, 22 px in.
///
/// It is Material's [TextButton] ([TextButton.icon] with an [icon]), styled
/// from the theme's own text button: no horizontal padding, the label (or the
/// icon, then the label) aligned to the box's start, and the theme's label
/// style and foreground. Hover and press underline the label, in its own
/// colour; nothing is filled behind it or painted outside the box. Keyboard
/// focus draws the theme's focus ring around the box, as on the other
/// buttons: like theirs, it is painted outside the box, so leave it room.
/// Disabled, it takes the theme's disabled foreground, with no underline and
/// no ring.
///
/// The box is the tap target: at least 48 by 48 under the touch theme, and
/// as high as the theme's text button under the desktop one. All of it
/// taps; nothing outside it does.
///
/// A dialog's actions and a toolbar keep [TextButton]: their padding is part
/// of their layout.
class BifrostLinkButton extends StatelessWidget {
  const BifrostLinkButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
  });

  /// Null disables the button.
  final VoidCallback? onPressed;
  final Widget label;

  /// Leads the label, at the box's leading edge.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final style = _style(context);
    final icon = this.icon;

    return icon == null
        ? TextButton(onPressed: onPressed, style: style, child: label)
        : TextButton.icon(
            onPressed: onPressed,
            style: style,
            icon: icon,
            label: label,
          );
  }

  /// The parts of the theme's text-button style that change; the rest (the
  /// foreground, the shape that carries the focus ring, the tap-target
  /// size) comes from the theme.
  static ButtonStyle _style(BuildContext context) {
    final theme = TextButtonTheme.of(context).style;
    final minimum = theme?.minimumSize?.resolve(const <WidgetState>{});
    final fallbackLabel = Theme.of(context).textTheme.labelLarge;

    return ButtonStyle(
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      alignment: AlignmentDirectional.centerStart,
      // At least a target wide: a short label in a narrower surface would be
      // centred in the target's padding, away from the leading edge.
      minimumSize: minimum == null
          ? null
          : WidgetStatePropertyAll(
              Size(max(BifrostSizes.minTarget, minimum.width), minimum.height),
            ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      textStyle: WidgetStateProperty.resolveWith((states) {
        final label = theme?.textStyle?.resolve(states);
        final active =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        if (states.contains(WidgetState.disabled) || !active) return label;

        return (label ?? fallbackLabel ?? const TextStyle()).copyWith(
          decoration: TextDecoration.underline,
        );
      }),
    );
  }
}
