import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';
import '../bifrost_colors.dart';
import '../type_style.dart';
import 'focus_ring_border.dart';

/// Height of the bottom navigation bar, from the mock stylesheet.
const double _navigationBarHeight = 64;

/// Themes the app bar, the navigation bar, rail and drawer, and the tabs.
ThemeData applyNavigation(
  ThemeData base,
  BifrostColors c, {
  required double control,
  required List<String> fontFamilyFallback,
}) {
  const transparent = Colors.transparent;
  final headline = bifrostTypeStyle(
    BifrostTypeScale.headline,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );
  final strong = bifrostTypeStyle(
    BifrostTypeScale.bodyStrong,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );
  final label = bifrostTypeStyle(
    BifrostTypeScale.navLabel,
    c.text,
    fontFamilyFallback: fontFamilyFallback,
  );

  // The ellipsis is a guard: a label longer than its destination ends there
  // instead of wrapping mid-word.
  TextStyle navLabel(Set<WidgetState> s) => label.copyWith(
    overflow: TextOverflow.ellipsis,
    color: s.contains(WidgetState.selected) ? c.text : c.muted,
  );

  IconThemeData navIcon(Set<WidgetState> s) => IconThemeData(
    color: s.contains(WidgetState.selected) ? c.accent : c.muted,
  );

  return base.copyWith(
    appBarTheme: AppBarThemeData(
      backgroundColor: c.background,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: transparent,
      centerTitle: false,
      titleTextStyle: headline,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: _navigationBarHeight,
      backgroundColor: c.background,
      surfaceTintColor: transparent,
      elevation: 0,
      indicatorColor: c.raised,
      overlayColor: focusedOverlay(c.focusOverlay),
      iconTheme: WidgetStateProperty.resolveWith(navIcon),
      labelTextStyle: WidgetStateProperty.resolveWith(navLabel),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.background,
      elevation: 0,
      indicatorColor: c.raised,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BifrostRadius.field),
      ),
      minExtendedWidth: BifrostSizes.sidebar,
      selectedIconTheme: IconThemeData(color: c.accent),
      unselectedIconTheme: IconThemeData(color: c.muted),
      selectedLabelTextStyle: strong,
      unselectedLabelTextStyle: strong.copyWith(color: c.muted),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: c.background,
      surfaceTintColor: transparent,
      elevation: 0,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: c.text,
      unselectedLabelColor: c.muted,
      labelStyle: strong,
      unselectedLabelStyle: strong,
      indicatorColor: c.accent,
      dividerColor: c.border,
      overlayColor: focusedOverlay(c.focusOverlay, otherwise: c.hover),
    ),
  );
}
