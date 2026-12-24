import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../layout/window_class.dart';
import '../theme/bifrost_colors.dart';
import '../tokens.g.dart';
import 'bifrost_panel.dart';

/// Toolbar height of the app bar from medium windows up, whose title is a
/// display size.
const double _displayToolbarHeight = 96;

/// Vertical padding of a rail destination: the rail's own item is 44 high, and
/// two more each side reach the 48 a tap target needs.
const double _railDestinationPadding = 2;

/// Width of a collapsed rail, and of the icon column of an extended one, and the
/// gap after an extended label. The rail lays a label out unbounded, so it is
/// capped to the room there is and ends in an ellipsis instead of overflowing.
const double _railIconColumn = 72;
const double _railLabelGap = 16;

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

    // One destination is not navigation, and both Material controls assert on
    // fewer than two.
    if (destinations.length < 2) {
      return Scaffold(
        appBar: appBar,
        body: body,
        floatingActionButton: floatingActionButton,
      );
    }
    assert(
      selectedIndex >= 0 && selectedIndex < destinations.length,
      'selectedIndex $selectedIndex is outside the ${destinations.length} '
      'destinations',
    );
    if (windowClass == BifrostWindowClass.compact) {
      return _compact(context);
    }

    return _floating(context, windowClass);
  }

  Widget _compact(BuildContext context) {
    final overflows = destinations.length > maxBarItems;
    final shown = overflows ? maxBarItems - 1 : destinations.length;
    final hiddenSelected = overflows && selectedIndex >= shown;
    final border = BifrostColors.of(context).border;

    return Scaffold(
      appBar: appBar,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: DecoratedBox(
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

  Widget _floating(BuildContext context, BifrostWindowClass windowClass) {
    final colors = BifrostColors.of(context);
    final extended = windowClass != BifrostWindowClass.medium;

    return Scaffold(
      backgroundColor: colors.ground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(BifrostSizes.panelGap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              BifrostPanel(
                // A scrolling rail must not take the route's primary
                // controller: the body's list inherits it too, and a keyboard
                // scroll then finds two positions.
                child: PrimaryScrollController.none(
                  child: NavigationRail(
                    extended: extended,
                    // The class reads only the width, so a short window can
                    // leave less height than the destinations need.
                    scrollable: true,
                    // An extended rail shows its labels beside the icons.
                    labelType: extended
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    leading: extended ? brand : null,
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onDestinationSelected,
                    destinations: <NavigationRailDestination>[
                      for (final destination in destinations)
                        NavigationRailDestination(
                          icon: Icon(destination.icon, key: destination.key),
                          selectedIcon: Icon(
                            destination.selectedIcon ?? destination.icon,
                            key: destination.key,
                          ),
                          label: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: extended
                                  ? BifrostSizes.sidebar -
                                        _railIconColumn -
                                        _railLabelGap
                                  : _railIconColumn,
                            ),
                            child: Text(
                              destination.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: _railDestinationPadding,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: BifrostSizes.panelGap),
              Expanded(
                child: BifrostPanel(
                  child: Scaffold(
                    backgroundColor: colors.background,
                    appBar: appBar == null
                        ? null
                        : _displayAppBar(context, windowClass),
                    body: body,
                    floatingActionButton: floatingActionButton,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The app bar with a display title. The toolbar is 96 high at the normal
  /// text size and grows with the text scale: the title's scaled line height
  /// plus the room around it that the 96 has at scale 1.
  PreferredSizeWidget _displayAppBar(
    BuildContext context,
    BifrostWindowClass windowClass,
  ) {
    final style = _titleStyle(context, windowClass);
    final line = (style?.fontSize ?? 0) * (style?.height ?? 1);
    final scaled = MediaQuery.textScalerOf(context).scale(line);
    final toolbarHeight = max(
      _displayToolbarHeight,
      scaled + _displayToolbarHeight - line,
    );

    return _DisplayAppBar(
      appBar: appBar!,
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

/// Wraps an app bar so that its title is a display size and its toolbar
/// [toolbarHeight] high, and reports the height the [Scaffold] must reserve for
/// that. An [AppBar] that sets its own `toolbarHeight` or `titleTextStyle`
/// overrides this display treatment.
class _DisplayAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _DisplayAppBar({
    required this.appBar,
    required this.titleStyle,
    required this.toolbarHeight,
  });

  final PreferredSizeWidget appBar;
  final TextStyle? titleStyle;
  final double toolbarHeight;

  @override
  Size get preferredSize => Size.fromHeight(
    appBar.preferredSize.height - kToolbarHeight + toolbarHeight,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Theme(
      data: theme.copyWith(
        appBarTheme: theme.appBarTheme.copyWith(
          toolbarHeight: toolbarHeight,
          titleTextStyle: titleStyle,
        ),
      ),
      child: appBar,
    );
  }
}
