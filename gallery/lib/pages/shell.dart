import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

final String _gap = BifrostSizes.panelGap.round().toString();
final String _radius = BifrostRadius.card.round().toString();

class ShellPage extends StatelessWidget {
  const ShellPage({super.key, this.themeMode = ThemeMode.system});

  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    final windowClass = context.bifrostWindowClass;
    final text = Theme.of(context).textTheme;

    return GalleryPage(
      title: 'Page header',
      subtitle: 'Under the toolbar: the window, its panels and this header.',
      // The page under the app's toolbar starts at the page inset, where the
      // toolbar's leading icon does.
      pageInset: true,
      actions: <Widget>[
        OutlinedButton(onPressed: () {}, child: const Text('Secondary')),
        FilledButton(onPressed: () {}, child: const Text('Primary')),
      ],
      children: <Widget>[
        GallerySection(
          title: 'Window class',
          child: Text(
            'This window is ${windowClass.name}: '
            '${windowClass == BifrostWindowClass.compact ? 'edge to edge with a bottom bar' : 'floating panels on the ground, $_gap px apart'}.',
            style: text.bodyMedium,
          ),
        ),
        GallerySection(
          title: 'Theme mode',
          child: BifrostThemeModeControl(value: themeMode, onChanged: (_) {}),
        ),
        GallerySection(
          title: 'Panel',
          child: ColoredBox(
            color: BifrostColors.of(context).ground,
            child: Padding(
              padding: const EdgeInsets.all(BifrostSizes.panelGap),
              child: BifrostPanel(
                child: Padding(
                  padding: const EdgeInsets.all(BifrostSpace.s16),
                  child: Text(
                    'A floating panel on the ground: the background colour, '
                    'radius $_radius, $_gap px around it.',
                    style: text.bodyMedium,
                  ),
                ),
              ),
            ),
          ),
        ),
        GallerySection(
          title: 'Card',
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(BifrostSpace.s16),
              child: Text(
                'A flat card: radius $_radius and no shadow.',
                style: text.bodyMedium,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A bar the shell keeps under the page at every window size, as a music
/// player keeps its playback bar: a title and three icon buttons. Its
/// height is its own, and the shell's surface is behind it.
class ShellFooter extends StatelessWidget {
  const ShellFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      // The title starts at the page inset of the shell's window class.
      padding: EdgeInsetsDirectional.only(
        start: context.bifrostPageInset,
        end: BifrostSpace.s8,
        top: BifrostSpace.s8,
        bottom: BifrostSpace.s8,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              'Now playing',
              style: text.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            onPressed: () {},
            tooltip: 'Previous',
            icon: const Icon(Icons.skip_previous),
          ),
          IconButton(
            onPressed: () {},
            tooltip: 'Play',
            icon: const Icon(Icons.play_arrow),
          ),
          IconButton(
            onPressed: () {},
            tooltip: 'Next',
            icon: const Icon(Icons.skip_next),
          ),
        ],
      ),
    );
  }
}

/// The width the gallery gives its own navigation: an app's own number, as
/// its artwork is, which it passes to `BifrostScaffold.withNavigation`.
const double shellNavigationWidth = 256;

/// The inset of [ShellNavigation]'s icons from the panel's edge: where the
/// gallery starts its brand, so that the mark sits over them.
const double shellNavigationInset = BifrostSpace.s12 + BifrostSpace.s16;

/// A navigation an app draws itself, as a library app's left menu does: the
/// gallery's pages in two groups with a divider between them and a badge on
/// one entry, which a list of destinations cannot carry. Each entry is a
/// [ShellNavigationEntry]. The list counts its places for a screen reader,
/// not the divider.
class ShellNavigation extends StatelessWidget {
  const ShellNavigation({
    super.key,
    required this.places,
    required this.selected,
    required this.onSelected,
  });

  /// The gallery's pages, the stock shell's destinations.
  final List<BifrostDestination> places;
  final int selected;
  final ValueChanged<int> onSelected;

  /// The last place of the first group: the components, then the layout.
  static const int _firstGroupEnd = 4;

  /// The place with a badge, and its count.
  static const int _badged = 4;
  static const int _badgeCount = 3;

  @override
  Widget build(BuildContext context) {
    // Separated: the separators take no semantic index, and the list's
    // semantic child count is the places'.
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: BifrostSpace.s4),
      itemCount: places.length,
      separatorBuilder: (context, i) => i == _firstGroupEnd
          ? const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: BifrostSpace.s12,
                vertical: BifrostSpace.s8,
              ),
              child: Divider(),
            )
          : const SizedBox.shrink(),
      itemBuilder: (context, i) => ShellNavigationEntry(
        place: places[i],
        selected: i == selected,
        onTap: () => onSelected(i),
        badge: i == _badged ? Badge.count(count: _badgeCount) : null,
      ),
    );
  }
}

/// One entry of an app's own navigation: its icon and label beside it, and
/// a [badge] at its end when given.
///
/// The row is one [InkWell] [BifrostSizes.minTarget] high, the tap target,
/// the click cursor, the focus and its highlight, [BifrostSpace.s12] in from
/// the panel's sides. The selected entry's fill, [BifrostColors.container],
/// is [BifrostSizes.navItem] high inside it, an [Ink] so that the ink of a
/// tap shows on it. The icon and label take the rail's theme. It is one
/// node for a screen reader, a button that says whether it is selected,
/// wherever the app lays it out.
class ShellNavigationEntry extends StatelessWidget {
  const ShellNavigationEntry({
    super.key,
    required this.place,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final BifrostDestination place;
  final bool selected;
  final VoidCallback onTap;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final rail = NavigationRailTheme.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(BifrostRadius.field),
    );
    final badge = this.badge;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BifrostSpace.s12),
      child: Semantics(
        container: true,
        button: true,
        selected: selected,
        // Its own surface: the ink is painted, and clipped, with the entry
        // where a scrolling list puts it.
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            child: SizedBox(
              height: BifrostSizes.minTarget,
              child: Center(
                child: Ink(
                  height: BifrostSizes.navItem,
                  decoration: ShapeDecoration(
                    shape: shape,
                    color: selected
                        ? BifrostColors.of(context).container
                        : null,
                  ),
                  padding: const EdgeInsetsDirectional.only(
                    start: shellNavigationInset - BifrostSpace.s12,
                    end: BifrostSpace.s12,
                  ),
                  child: Row(
                    children: <Widget>[
                      IconTheme.merge(
                        data:
                            (selected
                                ? rail.selectedIconTheme
                                : rail.unselectedIconTheme) ??
                            const IconThemeData(),
                        child: Icon(
                          selected
                              ? place.selectedIcon ?? place.icon
                              : place.icon,
                        ),
                      ),
                      const SizedBox(width: BifrostSpace.s12),
                      Expanded(
                        child: Text(
                          place.label,
                          style: selected
                              ? rail.selectedLabelTextStyle
                              : rail.unselectedLabelTextStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ?badge,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
