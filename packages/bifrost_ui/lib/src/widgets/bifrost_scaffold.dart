import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../layout/window_class.dart';
import '../theme/bifrost_colors.dart';
import '../theme/type_style.dart';
import '../tokens.g.dart';
import 'bifrost_panel.dart';

/// Toolbar height of the app bar from medium windows up, whose title is a
/// display size.
const double _displayToolbarHeight = 96;

/// Vertical padding of a rail destination: the rail's own item is 44 high, and
/// two more each side reach the 48 a tap target needs.
const double _railDestinationPadding = 2;

/// Width of a collapsed rail (Material's default), whose labels sit under the
/// icons, and the room a label has there: the width less 4 either side.
const double _railCollapsedWidth = 80;
const double _railLabelWidth = 72;

/// The gap after the label of an extended rail; its label is laid out
/// unbounded, so it is capped to the room there is and ends in an ellipsis.
const double _railLabelGap = 16;

/// Lines a collapsed rail's label may take, and the largest text scale it is
/// drawn at: Material's own NavigationBar clamps its labels the same way.
const int _railLabelLines = 2;
const double _railLabelMaxScale = 1.3;

/// The largest text scale [AppBar] draws its title at.
const double _appBarTitleMaxScale = 1.34;

/// The size Material draws an app bar's icons at, and the room between an
/// icon button's edge and its glyph: the theme pads every target to
/// [BifrostSizes.minTarget].
const double _appBarIconSize = 24;
const double _glyphMargin = (BifrostSizes.minTarget - _appBarIconSize) / 2;

const Key _moreKey = ValueKey('bifrost.more');
const Key _moreSheetKey = ValueKey('bifrost.moreSheet');

/// One place of the app: an entry of the bottom bar, the rail or the More sheet.
class BifrostDestination {
  const BifrostDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.key,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  /// Put on the destination's widget, so that app tests keep finding it.
  final Key? key;
}

/// The shell every app delegates its scaffold to: a bottom bar in compact
/// windows, and from medium up a rail in a floating panel beside the content.
class BifrostScaffold extends StatelessWidget {
  const BifrostScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.appBar,
    this.brand,
    this.floatingActionButton,
    this.windowClass,
    this.moreLabel = 'More',
    this.moreIcon = Icons.more_horiz,
    this.maxBarItems = 5,
  }) : assert(maxBarItems >= 2, 'maxBarItems must be at least 2');

  final List<BifrostDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final PreferredSizeWidget? appBar;

  /// Leads the extended rail (expanded and wide windows).
  final Widget? brand;
  final Widget? floatingActionButton;

  /// Null reads the class from the width.
  final BifrostWindowClass? windowClass;
  final String moreLabel;
  final IconData moreIcon;
  final int maxBarItems;

  @override
  Widget build(BuildContext context) {
    final windowClass = this.windowClass ?? context.bifrostWindowClass;

    return BifrostWindowClassScope(
      windowClass: windowClass,
      child: Builder(builder: (context) => _shell(context, windowClass)),
    );
  }

  Widget _shell(BuildContext context, BifrostWindowClass windowClass) {
    // One destination is not navigation, and both Material controls assert on
    // fewer than two: the shell keeps its layout and leaves the rail or the
    // bar out.
    final navigates = destinations.length >= 2;
    if (navigates) {
      assert(
        selectedIndex >= 0 && selectedIndex < destinations.length,
        'selectedIndex $selectedIndex is outside the ${destinations.length} '
        'destinations',
      );
    }
    if (windowClass != BifrostWindowClass.compact) {
      return _floating(context, windowClass, rail: navigates);
    }
    if (!navigates) {
      return Scaffold(
        appBar: _shellAppBar(context, windowClass),
        body: SafeArea(child: body),
        floatingActionButton: floatingActionButton,
      );
    }

    return _compact(context, windowClass);
  }

  Widget _compact(BuildContext context, BifrostWindowClass windowClass) {
    final overflows = destinations.length > maxBarItems;
    final shown = overflows ? maxBarItems - 1 : destinations.length;
    final hiddenSelected = overflows && selectedIndex >= shown;
    final border = BifrostColors.of(context).border;

    return Scaffold(
      appBar: _shellAppBar(context, windowClass),
      // The bar keeps clear of the bottom of the window; the body of the rest.
      body: SafeArea(bottom: false, child: body),
      floatingActionButton: floatingActionButton,
      // The line is painted over the bar's top row: behind it, the bar's own
      // surface would hide it.
      bottomNavigationBar: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: border)),
        ),
        child: NavigationBar(
          selectedIndex: hiddenSelected ? shown : selectedIndex,
          onDestinationSelected: (index) {
            if (overflows && index == shown) {
              _openMore(context, shown);
            } else {
              onDestinationSelected(index);
            }
          },
          destinations: <Widget>[
            for (final destination in destinations.take(shown))
              NavigationDestination(
                key: destination.key,
                icon: Icon(destination.icon),
                selectedIcon: Icon(
                  destination.selectedIcon ?? destination.icon,
                ),
                label: destination.label,
              ),
            if (overflows)
              NavigationDestination(
                key: _moreKey,
                icon: Icon(moreIcon),
                label: moreLabel,
              ),
          ],
        ),
      ),
    );
  }

  void _openMore(BuildContext context, int firstHidden) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        key: _moreSheetKey,
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (var i = firstHidden; i < destinations.length; i++)
                ListTile(
                  key: destinations[i].key,
                  leading: Icon(
                    i == selectedIndex
                        ? destinations[i].selectedIcon ?? destinations[i].icon
                        : destinations[i].icon,
                  ),
                  title: Text(destinations[i].label),
                  selected: i == selectedIndex,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    onDestinationSelected(i);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _floating(
    BuildContext context,
    BifrostWindowClass windowClass, {
    required bool rail,
  }) {
    final colors = BifrostColors.of(context);
    final content = Expanded(
      child: BifrostPanel(
        child: Scaffold(
          backgroundColor: colors.background,
          appBar: _shellAppBar(context, windowClass),
          body: body,
          floatingActionButton: floatingActionButton,
        ),
      ),
    );

    return Scaffold(
      backgroundColor: colors.ground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(BifrostSizes.panelGap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (rail) ...<Widget>[
                _rail(context, windowClass != BifrostWindowClass.medium),
                const SizedBox(width: BifrostSizes.panelGap),
              ],
              content,
            ],
          ),
        ),
      ),
    );
  }

  Widget _rail(BuildContext context, bool extended) {
    return BifrostPanel(
      // A scrolling rail must not take the route's primary controller: the
      // body's list inherits it too, and a keyboard scroll then finds two
      // positions.
      child: PrimaryScrollController.none(
        child: NavigationRail(
          extended: extended,
          // The class reads only the width, so a short window can leave less
          // height than the destinations need.
          scrollable: true,
          // An extended rail shows its labels beside the icons.
          labelType: extended
              ? NavigationRailLabelType.none
              : NavigationRailLabelType.all,
          leading: extended && brand != null ? _brand(context) : null,
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          destinations: <NavigationRailDestination>[
            for (final destination in destinations)
              extended
                  ? _extendedDestination(destination)
                  : _collapsedDestination(context, destination),
          ],
        ),
      ),
    );
  }

  /// The brand at the start of the sidebar, where the icons start: the rail
  /// centres its leading widget otherwise.
  Widget _brand(BuildContext context) {
    final icon = IconTheme.of(context).size ?? 24;

    return SizedBox(
      width: BifrostSizes.sidebar,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: (_railCollapsedWidth - icon) / 2,
        ),
        child: Align(alignment: AlignmentDirectional.centerStart, child: brand),
      ),
    );
  }

  NavigationRailDestination _extendedDestination(
    BifrostDestination destination,
  ) {
    return NavigationRailDestination(
      icon: Icon(destination.icon, key: destination.key),
      selectedIcon: Icon(
        destination.selectedIcon ?? destination.icon,
        key: destination.key,
      ),
      label: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: BifrostSizes.sidebar - _railCollapsedWidth - _railLabelGap,
        ),
        child: Text(
          destination.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: _railDestinationPadding),
    );
  }

  /// A destination of the collapsed rail: the label under the icon in the
  /// navigation label style, on up to two centred lines, its text scale
  /// clamped; the full label is the icon's tooltip.
  NavigationRailDestination _collapsedDestination(
    BuildContext context,
    BifrostDestination destination,
  ) {
    Widget icon(IconData data) => Tooltip(
      message: destination.label,
      // The label is read already.
      excludeFromSemantics: true,
      child: Icon(data, key: destination.key),
    );

    return NavigationRailDestination(
      icon: icon(destination.icon),
      selectedIcon: icon(destination.selectedIcon ?? destination.icon),
      label: MediaQuery.withClampedTextScaling(
        maxScaleFactor: _railLabelMaxScale,
        child: SizedBox(
          width: _railLabelWidth,
          child: Text(
            destination.label,
            style: bifrostTypeStyle(BifrostTypeScale.navLabel, null),
            maxLines: _railLabelLines,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: _railDestinationPadding),
    );
  }

  /// The app's app bar as the shell draws it. Only an [AppBar] is restyled;
  /// any other widget is left as it is.
  ///
  /// In every form its title, leading icon and last action line up with the
  /// page inset of [windowClass] (see [_ShellAppBar]).
  ///
  /// From medium up the title is a display size. The toolbar is 96 high at
  /// the normal text size and grows as the title does: AppBar draws its title
  /// at most at 1.34 times, so the toolbar is the title's line at that scale
  /// plus the room around it that the 96 has at scale 1.
  ///
  /// A compact window keeps the standard form, the theme's toolbar height and
  /// headline title. So does a short window (a phone on its side, a tablet
  /// with the keyboard up), where the display form would leave the body a few
  /// dozen pixels: one whose visible height, the window's less the keyboard,
  /// is under [BifrostSizes.shortWindow].
  PreferredSizeWidget? _shellAppBar(
    BuildContext context,
    BifrostWindowClass windowClass,
  ) {
    final appBar = this.appBar;
    if (appBar is! AppBar) return appBar;
    final inset = bifrostPageInset(windowClass);
    final titleGap = windowClass == BifrostWindowClass.compact
        ? BifrostSpace.s16
        : BifrostSpace.s24;
    final visibleHeight =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    if (windowClass == BifrostWindowClass.compact ||
        visibleHeight < BifrostSizes.shortWindow) {
      return _ShellAppBar(appBar: appBar, inset: inset, titleGap: titleGap);
    }

    final style = _titleStyle(context, windowClass);
    final line = (style?.fontSize ?? 0) * (style?.height ?? 1);
    final scaled = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _appBarTitleMaxScale)
        .scale(line);
    final toolbarHeight = max(
      _displayToolbarHeight,
      scaled + _displayToolbarHeight - line,
    );

    return _ShellAppBar(
      appBar: appBar,
      inset: inset,
      titleGap: titleGap,
      titleStyle: style,
      toolbarHeight: toolbarHeight,
    );
  }

  TextStyle? _titleStyle(BuildContext context, BifrostWindowClass windowClass) {
    final text = Theme.of(context).textTheme;

    return windowClass == BifrostWindowClass.medium
        ? text.displayMedium
        : text.displayLarge;
  }
}

/// Wraps an [AppBar] so that its toolbar lines up with the page inset, through
/// the [AppBarTheme] it reads, and in the display form gives it a display
/// title and a toolbar [toolbarHeight] high, reporting the height the
/// [Scaffold] must reserve for that.
///
/// Without a leading widget the title starts at [inset]. With one, the
/// leading box is twice [inset] plus the 24 px icon wide, and [AppBar] centres
/// the icon in it, so the glyph starts at [inset]; the title starts
/// [titleGap] after the glyph. The last action's glyph ends at [inset] from
/// the other edge, and a long title ends before the actions, or at [inset]
/// from that edge without them. Every button keeps its full target.
///
/// An [AppBar] that sets its own `titleSpacing`, `leadingWidth`,
/// `actionsPadding`, `toolbarHeight` or `titleTextStyle` keeps that value.
class _ShellAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ShellAppBar({
    required this.appBar,
    required this.inset,
    required this.titleGap,
    this.titleStyle,
    this.toolbarHeight,
  });

  final AppBar appBar;

  /// The page inset of the window class: see [bifrostPageInset].
  final double inset;

  /// From the leading glyph's end to the title's start.
  final double titleGap;

  /// Null keeps the theme's: the standard form.
  final TextStyle? titleStyle;
  final double? toolbarHeight;

  @override
  Size get preferredSize {
    final height = toolbarHeight;
    if (height == null) return appBar.preferredSize;

    return Size.fromHeight(
      appBar.preferredSize.height - kToolbarHeight + height,
    );
  }

  /// Whether the app bar draws a leading widget: its own, or the drawer or
  /// back button [AppBar] implies, by the same rule [AppBar] follows.
  bool _hasLeading(BuildContext context) {
    if (appBar.leading != null) return true;
    if (!appBar.automaticallyImplyLeading) return false;
    if (Scaffold.maybeOf(context)?.hasDrawer ?? false) return true;

    return ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
  }

  /// Whether the app bar draws anything at its end: its actions, or the end
  /// drawer button [AppBar] implies.
  bool _hasTrailing(BuildContext context) {
    if (appBar.actions?.isNotEmpty ?? false) return true;

    return appBar.automaticallyImplyActions &&
        (Scaffold.maybeOf(context)?.hasEndDrawer ?? false);
  }

  /// Keeps a title without actions after it [inset] from the end edge, when
  /// the spacing that follows a leading widget leaves it less room: the
  /// toolbar keeps clear of the window's safe-area padding, so more padding
  /// at the end moves its end in and leaves the bar's background where it is.
  Widget _endRoom(BuildContext context, double titleSpacing, Widget child) {
    final room = inset - titleSpacing;
    if (room <= 0 ||
        !appBar.primary ||
        appBar.titleSpacing != null ||
        _hasTrailing(context)) {
      return child;
    }
    final media = MediaQuery.of(context);
    final end = switch (Directionality.of(context)) {
      TextDirection.ltr => EdgeInsets.only(right: room),
      TextDirection.rtl => EdgeInsets.only(left: room),
    };

    return MediaQuery(
      data: media.copyWith(padding: media.padding + end),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final leading = _hasLeading(context);
    // The title follows the leading box, so with a leading widget the spacing
    // is what is left of the gap once the box's room past the glyph is
    // counted; from medium up that is negative.
    final titleSpacing = leading ? titleGap - inset : inset;
    // A negative spacing also lets the title run that far past its end: the
    // actions take that room back, so a long title stops before them, and
    // without actions the toolbar's end moves in (see [_endRoom]).
    final actionsStart = max(0.0, -titleSpacing);

    return Theme(
      data: theme.copyWith(
        appBarTheme: theme.appBarTheme.copyWith(
          toolbarHeight: toolbarHeight,
          titleTextStyle: titleStyle,
          titleSpacing: titleSpacing,
          leadingWidth: 2 * inset + _appBarIconSize,
          actionsPadding: EdgeInsetsDirectional.only(
            start: actionsStart,
            end: inset - _glyphMargin,
          ),
        ),
      ),
      child: leading ? _endRoom(context, titleSpacing, appBar) : appBar,
    );
  }
}
