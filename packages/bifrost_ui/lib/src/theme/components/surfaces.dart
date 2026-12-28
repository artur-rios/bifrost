import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';
import '../bifrost_colors.dart';
import '../type_style.dart';
import 'constants.dart';
import 'focus_ring_border.dart';

/// Material's vertical padding of a one-line snack bar's message.
const double _snackBarLinePadding = 14;

/// The corner radius of a toast: half the height of a one-line toast, so that
/// one line is a pill and a toast that wraps is a rounded box whose text stays
/// clear of its corners (a stadium would clip it).
final double _toastRadius =
    (BifrostTypeScale.small.height + 2 * _snackBarLinePadding) / 2;

/// Material's own minimum width of a dialog, kept so a short confirmation
/// does not shrink to its title.
const double _dialogMinWidth = 280;

/// Themes the cards, the floating surfaces (dialog, sheet, menus, tooltip,
/// snack bar) and the dividers, scrollbars, progress indicators and badges.
ThemeData applySurfaces(
  ThemeData base,
  BifrostColors c, {
  required double control,
  required List<String> fontFamilyFallback,
}) {
  final dark = base.brightness == Brightness.dark;
  final small = bifrostTypeStyle(
    BifrostTypeScale.small,
    c.onInverse,
    fontFamilyFallback: fontFamilyFallback,
  );
  final headline = bifrostTypeStyle(
    BifrostTypeScale.headline,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );
  final body = bifrostTypeStyle(
    BifrostTypeScale.body,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );
  const transparent = Colors.transparent;

  // Floating things step one tone up in dark.
  final floating = dark ? c.surface : c.background;
  final dialogShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(BifrostRadius.dialog),
  );
  final menuShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(BifrostRadius.field),
    side: BorderSide(color: c.border),
  );

  return base.copyWith(
    cardTheme: CardThemeData(
      elevation: 0,
      color: dark ? c.surface : c.raised,
      surfaceTintColor: transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BifrostRadius.card),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: floating,
      surfaceTintColor: transparent,
      elevation: floatingElevation,
      shape: dialogShape,
      titleTextStyle: headline,
      contentTextStyle: body,
      constraints: const BoxConstraints(
        minWidth: _dialogMinWidth,
        maxWidth: BifrostSizes.dialogMax,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: floating,
      surfaceTintColor: transparent,
      modalBackgroundColor: floating,
      elevation: floatingElevation,
      showDragHandle: true,
      dragHandleColor: c.fieldBorder,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BifrostRadius.dialog),
        ),
      ),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(floating),
        surfaceTintColor: const WidgetStatePropertyAll(transparent),
        elevation: const WidgetStatePropertyAll(floatingElevation),
        shape: WidgetStatePropertyAll(menuShape),
      ),
    ),
    // Menu items are buttons, whose Material 3 overlay ignores focusColor.
    menuButtonTheme: MenuButtonThemeData(
      style: ButtonStyle(overlayColor: focusedOverlay(c.focusOverlay)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: floating,
      surfaceTintColor: transparent,
      elevation: floatingElevation,
      shape: menuShape,
      textStyle: body,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.inverse,
        borderRadius: BorderRadius.circular(BifrostRadius.field),
      ),
      textStyle: small,
      padding: const EdgeInsets.symmetric(
        horizontal: BifrostSpace.s12,
        vertical: BifrostSpace.s8,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.inverse,
      contentTextStyle: small,
      actionTextColor: c.onInverse,
      disabledActionTextColor: c.onInverse.withValues(
        alpha: disabledLabelOpacity,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_toastRadius),
      ),
      // The page's own margin, so that from medium up the toast sits inside
      // the content panel rather than on its edge.
      insetPadding: const EdgeInsets.all(BifrostSpace.s16),
      elevation: floatingElevation,
    ),
    dividerTheme: DividerThemeData(
      color: c.border,
      thickness: hairline,
      space: hairline,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(c.fieldBorder),
      radius: const Radius.circular(BifrostRadius.pill),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      // The line tone: a track in `raised` vanished on a card, which is
      // `raised` too.
      linearTrackColor: c.border,
      circularTrackColor: c.border,
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: c.accent,
      textColor: c.onAccent,
      textStyle: bifrostTypeStyle(
        BifrostTypeScale.label,
        c.onAccent,
        fontFamilyFallback: fontFamilyFallback,
      ),
    ),
  );
}
