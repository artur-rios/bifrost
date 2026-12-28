import 'dart:math';

import 'package:flutter/rendering.dart' show BoxParentData, RenderShiftedBox;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import '../layout/window_class.dart';
import '../theme/bifrost_colors.dart';
import '../theme/type_style.dart';
import '../tokens.g.dart';
import 'app_bar_title.dart';
import 'bifrost_panel.dart';
import 'page_bar_scope.dart';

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

/// The room Material's [NavigationRail] leaves above its leading widget and
/// under it: [BifrostScaffold.withNavigation] puts the brand where the stock
/// sidebar has it.
const double _railLeadingGap = 8;

/// The gap after the label of an extended rail; its label is laid out
/// unbounded, so it is capped to the room there is and ends in an ellipsis.
const double _railLabelGap = 16;

/// Lines a collapsed rail's label may take, and the largest text scale it is
/// drawn at: Material's own NavigationBar clamps its labels the same way.
const int _railLabelLines = 2;
const double _railLabelMaxScale = 1.3;

/// The size Material draws an app bar's icons at, and the room between an
/// icon button's edge and its glyph: the theme pads every target to
/// [BifrostSizes.minTarget].
const double _appBarIconSize = 24;
const double _glyphMargin = (BifrostSizes.minTarget - _appBarIconSize) / 2;

/// The app bar's leading box: one target wide, so that a leading widget
/// [AppBar] does not centre (an icon button inside a `Builder` or a
/// `Tooltip`) is not stretched past it.
const double _leadingWidth = BifrostSizes.minTarget;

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
/// An app whose navigation is a widget of its own, not a list of
/// destinations, takes [BifrostScaffold.withNavigation].
///
/// In the floating layout (from medium up, and at every class in
/// [BifrostScaffold.withNavigation]) there are two [Scaffold]s: the outer
/// one holds the rail's or the navigation's panel and the page's panel, the
/// inner one, in the page's panel, the app bar, the [body] and the floating
/// action button. `Scaffold.of` from the body reaches the inner one;
/// a snack bar (`BifrostToast` included) shows in the outer one: at the
/// bottom of the window, above the [footer] when there is one, centred on
/// the window rather than on the panel.
///
/// The [body] keeps its State when the window changes class (a phone turned
/// to its side): the shell moves it, under a key of its own, from one layout
/// to the other, so a field keeps its text and focus and a list its scroll
/// position. The [footer] is moved the same way, under a key of its own. The
/// app bar and the floating action button are rebuilt in the other layout,
/// so a stateful widget in them that must outlive the change needs the app's
/// own [GlobalKey].
class BifrostScaffold extends StatefulWidget {
  const BifrostScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.appBar,
    this.brand,
    this.floatingActionButton,
    this.footer,
    this.windowClass,
    this.moreLabel = 'More',
    this.moreIcon = Icons.more_horiz,
    this.maxBarItems = 5,
  }) : navigation = null,
       navigationWidth = null,
       assert(maxBarItems >= 2, 'maxBarItems must be at least 2');

  /// The shell around an app's own [navigation]: a list that grows, has
  /// groups or a divider, or entries with badges and menus of their own,
  /// which a list of [BifrostDestination]s cannot carry.
  ///
  /// At every window class, the compact one included, it is the floating
  /// layout: on the ground, a panel [navigationWidth] wide holding the
  /// [brand] (when given) and under it the [navigation], then the page's
  /// panel with the [appBar] and the [body], and the [footer] as a panel
  /// across both under them. There is no rail, no bottom bar and no More:
  /// the shell cannot fold a widget it knows nothing about into a bar, so
  /// this shell is for an app whose window is never compact (a desktop app
  /// with a minimum window size).
  ///
  /// The brand is laid out [navigationWidth] wide and as tall as it asks,
  /// where the stock sidebar's brand sits, and stays there while the
  /// navigation under it, which takes the rest of the panel's height,
  /// scrolls. The navigation reads the window class from the shell's scope
  /// (`context.bifrostWindowClass`), as the body and the footer do, and
  /// keeps its State when the window or [navigationWidth] changes.
  /// [destinations] is empty, [selectedIndex] null, and
  /// [onDestinationSelected] does nothing.
  const BifrostScaffold.withNavigation({
    super.key,
    required Widget this.navigation,
    required double this.navigationWidth,
    required this.body,
    this.appBar,
    this.brand,
    this.floatingActionButton,
    this.footer,
    this.windowClass,
  }) : destinations = const <BifrostDestination>[],
       selectedIndex = null,
       onDestinationSelected = _selectNothing,
       moreLabel = 'More',
       moreIcon = Icons.more_horiz,
       maxBarItems = 5,
       assert(
         navigationWidth > 0 && navigationWidth < double.infinity,
         'navigationWidth must be finite and above zero',
       );

  final List<BifrostDestination> destinations;

  /// The selected destination, or null for none: a screen that is under no
  /// destination (a form opened from one, say).
  ///
  /// With null the rail and the sidebar highlight nothing. The compact bar
  /// with a More item shows More selected, and its sheet marks no tile. The
  /// compact bar without one draws every destination unselected: Material's
  /// [NavigationBar] cannot select none, so it is given the first, which
  /// assistive technology still reads as selected. A non-null index must be
  /// inside [destinations].
  final int? selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final PreferredSizeWidget? appBar;

  /// Leads the extended rail (expanded and wide windows); in
  /// [BifrostScaffold.withNavigation], heads the navigation's panel at every
  /// window class.
  final Widget? brand;
  final Widget? floatingActionButton;

  /// A bar under the page at every window size (a playback bar, say), or
  /// null for none.
  ///
  /// In a compact window it spans the window above the navigation bar, a
  /// line of the border colour above it and another between it and the bar;
  /// the bar keeps clear of the bottom of the window, and without a bar
  /// (fewer than two destinations) the footer does. From medium up it is a
  /// floating panel of its own under the rail and the content, as wide as
  /// both, [BifrostSizes.panelGap] from them and from the window's edges.
  ///
  /// Its height is its own: in a compact window the body ends on its line,
  /// and from medium up the content panel ends [BifrostSizes.panelGap] above
  /// the footer's. It paints no background: the shell's surface is behind
  /// it, the bar's in a compact window and the panel's from medium up. Snack
  /// bars float above it. Its State is kept when the window changes class,
  /// as the [body]'s is, and it reads the shell's window class.
  final Widget? footer;

  /// Null reads the class from the width.
  final BifrostWindowClass? windowClass;
  final String moreLabel;
  final IconData moreIcon;
  final int maxBarItems;

  /// The app's own navigation, drawn in a panel [navigationWidth] wide
  /// beside the page: null unless built by [BifrostScaffold.withNavigation].
  final Widget? navigation;

  /// The width of the [navigation]'s panel: the app's to choose, as its
  /// navigation is. Null unless built by [BifrostScaffold.withNavigation].
  final double? navigationWidth;

  @override
  State<BifrostScaffold> createState() => _BifrostScaffoldState();

  /// The shell around [page], the [body] under the State's key, and [bottom],
  /// the [footer] under another.
  Widget _build(BuildContext context, Widget page, Widget? bottom) {
    final windowClass = this.windowClass ?? context.bifrostWindowClass;
    final shell = Builder(
      builder: (context) => _shell(context, windowClass, page, bottom),
    );

    return BifrostWindowClassScope(
      windowClass: windowClass,
      child: _statusBar(
        context,
        windowClass,
        // Read here, above the shell's scaffolds: a Scaffold takes the
        // keyboard out of its body's view insets. Only this builder follows
        // the keyboard; the shell is rebuilt when the reading changes.
        Builder(
          builder: (context) =>
              _ShortWindowScope(short: _isShortWindow(context), child: shell),
        ),
      ),
    );
  }

  /// Sets the status bar's style for the surface the shell draws under it:
  /// the ground in the floating layout (from medium up, and at every class
  /// with the app's own [navigation]), in the default shell's compact window
  /// the background when no [AppBar] of the shell's sets it (a screen's own
  /// bar starts below the status bar). The style is built as Material's [AppBar] builds its
  /// default for its background, but `AppBarTheme.systemOverlayStyle` is not
  /// read.
  ///
  /// The style is annotated over the status bar's strip alone, behind the
  /// shell. Flutter finds it before any region around the shell (around the
  /// `MaterialApp`, in its `builder`) and before a style set through
  /// `SystemChrome`, which then supply only the navigation bar's fields. A
  /// screen in the body cannot change it: the shell's [SafeArea] keeps the
  /// screen's bar and sized regions below the strip. Only an unsized region
  /// reaches it, and only in the default shell's compact window with no
  /// nested [Navigator] in between: the page panel's clip in the floating
  /// layout, and a nested navigator's overlay, cut it off. What still sets
  /// its own: the default shell's compact [appBar], which covers the strip,
  /// and a route above the shell, on the root navigator. Nothing is set for
  /// the navigation bar.
  Widget _statusBar(
    BuildContext context,
    BifrostWindowClass windowClass,
    Widget shell,
  ) {
    final colors = BifrostColors.of(context);
    // The shell with the app's own navigation floats at every class.
    final surface =
        navigation != null || windowClass != BifrostWindowClass.compact
        ? colors.ground
        : appBar is AppBar
        ? null
        : colors.background;

    // The Stack is always there, so that the shell keeps its place in the
    // tree whichever the surface.
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.paddingOf(context).top,
          child: surface == null
              ? const SizedBox.shrink()
              : AnnotatedRegion<SystemUiOverlayStyle>(
                  value: _statusBarStyleOver(surface),
                  child: const SizedBox.expand(),
                ),
        ),
        shell,
      ],
    );
  }

  Widget _shell(
    BuildContext context,
    BifrostWindowClass windowClass,
    Widget page,
    Widget? bottom,
  ) {
    final navigation = this.navigation;
    if (navigation != null) {
      return _floating(
        context,
        page,
        bottom,
        side: _navigationPanel(navigation),
      );
    }
    // One destination is not navigation, and both Material controls assert on
    // fewer than two: the shell keeps its layout and leaves the rail or the
    // bar out.
    final navigates = destinations.length >= 2;
    final selected = selectedIndex;
    if (navigates && selected != null) {
      assert(
        selected >= 0 && selected < destinations.length,
        'selectedIndex $selected is outside the ${destinations.length} '
        'destinations',
      );
    }
    if (windowClass != BifrostWindowClass.compact) {
      return _floating(
        context,
        page,
        bottom,
        side: navigates
            ? _rail(context, windowClass != BifrostWindowClass.medium)
            : null,
      );
    }
    if (!navigates) {
      return Scaffold(
        appBar: _shellAppBar(context),
        // A Scaffold takes the bottom padding out of its body's when it has
        // a bottom bar: the footer then keeps clear of the window's bottom.
        body: SafeArea(child: page),
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottom == null
            ? null
            : _compactFooter(context, bottom, aboveBar: false),
      );
    }

    return _compact(context, page, bottom);
  }

  /// The footer of a compact window: on the bar's surface, under a line of
  /// the border colour, clear of the sides of the window, and of its bottom
  /// unless it is [aboveBar], a bar that clears the bottom under it.
  Widget _compactFooter(
    BuildContext context,
    Widget bottom, {
    required bool aboveBar,
  }) {
    final colors = BifrostColors.of(context);
    final line = Border(top: BorderSide(color: colors.border));

    // A Material, not a colour: the footer's ink is drawn on it.
    return Material(
      color:
          NavigationBarTheme.of(context).backgroundColor ?? colors.background,
      // The footer starts under the line: painted over it, the line would
      // hide the footer's first row (a progress line, say).
      child: DecoratedBox(
        decoration: BoxDecoration(border: line),
        child: Padding(
          padding: line.dimensions,
          // Read inside the Scaffold's slot, whose padding has no top.
          child: Builder(
            builder: (context) => MediaQuery.removePadding(
              context: context,
              // The bar under it clears the bottom of the window.
              removeBottom: aboveBar,
              child: SafeArea(top: false, child: bottom),
            ),
          ),
        ),
      ),
    );
  }

  Widget _compact(BuildContext context, Widget page, Widget? bottom) {
    final overflows = destinations.length > maxBarItems;
    final shown = overflows ? maxBarItems - 1 : destinations.length;
    final selected = selectedIndex;
    // More stands for what is not in the bar: a destination in its sheet, or
    // none.
    final moreSelected = overflows && (selected == null || selected >= shown);
    // Material's NavigationBar must select one of its destinations. With no
    // More to stand for none, it is given the first, drawn as the others.
    final noneShown = selected == null && !overflows;
    final border = BifrostColors.of(context).border;

    // The line is painted over the bar's top row: behind it, the bar's own
    // surface would hide it.
    final bar = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: border)),
      ),
      child: _unselectedBar(
        context,
        apply: noneShown,
        child: NavigationBar(
          selectedIndex: moreSelected ? shown : selected ?? 0,
          indicatorColor: noneShown ? const Color(0x00000000) : null,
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
                  noneShown
                      ? destination.icon
                      : destination.selectedIcon ?? destination.icon,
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

    return Scaffold(
      appBar: _shellAppBar(context),
      // The bar keeps clear of the bottom of the window; the body of the rest.
      body: SafeArea(bottom: false, child: page),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottom == null
          ? bar
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _compactFooter(context, bottom, aboveBar: true),
                bar,
              ],
            ),
    );
  }

  /// When [apply], [child]'s bar resolves its icons and labels in the
  /// selected state as in the unselected one: the bar's own theme, read
  /// without the selected state.
  Widget _unselectedBar(
    BuildContext context, {
    required bool apply,
    required Widget child,
  }) {
    if (!apply) return child;
    final theme = NavigationBarTheme.of(context);
    WidgetStateProperty<T?>? unselected<T>(WidgetStateProperty<T?>? of) =>
        of == null
        ? null
        : WidgetStateProperty.resolveWith(
            (states) => of.resolve(
              states.difference(const <WidgetState>{WidgetState.selected}),
            ),
          );

    return NavigationBarTheme(
      data: theme.copyWith(
        iconTheme: unselected(theme.iconTheme),
        labelTextStyle: unselected(theme.labelTextStyle),
      ),
      child: child,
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

  /// The floating layout: [side] (the rail's panel or the navigation's, or
  /// none) and the page's panel on the ground, the footer [bottom] in a
  /// panel across both under them.
  Widget _floating(
    BuildContext context,
    Widget page,
    Widget? bottom, {
    required Widget? side,
  }) {
    final colors = BifrostColors.of(context);
    final content = Expanded(
      child: BifrostPanel(
        child: Scaffold(
          backgroundColor: colors.background,
          appBar: _shellAppBar(context),
          body: page,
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
              if (side != null) ...<Widget>[
                side,
                const SizedBox(width: BifrostSizes.panelGap),
              ],
              content,
            ],
          ),
        ),
      ),
      // The outer Scaffold shows the snack bars: they float above the
      // footer. It takes the bottom padding out of the body's, so the body's
      // gap is the one above the footer, which clears the window's bottom.
      // The gap under the footer is its own height up to the panel gap: a
      // footer that is there but takes no height takes no gap either.
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: BifrostSizes.panelGap,
                ),
                child: _GapUnder(
                  gap: BifrostSizes.panelGap,
                  child: BifrostPanel(child: bottom),
                ),
              ),
            ),
    );
  }

  /// The panel of the app's own [navigation], [navigationWidth] wide: the
  /// brand at its head, laid out that wide and as tall as it asks, where the
  /// rail puts its leading widget, and the navigation under it in the rest
  /// of the panel's height.
  Widget _navigationPanel(Widget navigation) {
    final brand = this.brand;

    return SizedBox(
      width: navigationWidth,
      child: BifrostPanel(
        // The app's navigation usually scrolls, and the body's list must
        // keep the route's primary controller to itself, as with the rail.
        child: PrimaryScrollController.none(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (brand != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: _railLeadingGap,
                  ),
                  child: brand,
                ),
              Expanded(child: navigation),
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
            // With the theme's fallback, which names an app's own families
            // when it gives some: this style's own would replace it.
            style: bifrostTypeStyle(
              BifrostTypeScale.navLabel,
              null,
              fontFamilyFallback:
                  Theme.of(context).textTheme.bodyMedium?.fontFamilyFallback ??
                  bifrostFontFallback,
            ),
            maxLines: _railLabelLines,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: _railDestinationPadding),
    );
  }

  /// The app's app bar as the shell draws it: [bifrostPageBar] of an
  /// [AppBar]; any other widget is left as it is.
  PreferredSizeWidget? _shellAppBar(BuildContext context) {
    final appBar = this.appBar;

    return appBar is AppBar ? bifrostPageBar(context, appBar) : appBar;
  }
}

/// Leaves under [child] a gap of its own height, up to [gap]: none under a
/// child that takes no height, and one that grows with a child animating in
/// until it is the full [gap].
class _GapUnder extends SingleChildRenderObjectWidget {
  const _GapUnder({required this.gap, required Widget super.child});

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGapUnder(gap);

  @override
  void updateRenderObject(BuildContext context, _RenderGapUnder renderObject) {
    renderObject.gap = gap;
  }
}

class _RenderGapUnder extends RenderShiftedBox {
  _RenderGapUnder(this._gap) : super(null);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  /// The child's room: the constraints less the full gap, as a padding of
  /// [gap] would leave it, so a child that fills it still has its gap.
  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      constraints.deflate(EdgeInsets.only(bottom: _gap));

  double _withGap(double height) => height + min(height, _gap);

  @override
  double computeMinIntrinsicWidth(double height) =>
      child?.getMinIntrinsicWidth(max(0, height - _gap)) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      child?.getMaxIntrinsicWidth(max(0, height - _gap)) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _withGap(child?.getMinIntrinsicHeight(width) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _withGap(child?.getMaxIntrinsicHeight(width) ?? 0);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final size = child.getDryLayout(_childConstraints(constraints));

    return constraints.constrain(Size(size.width, _withGap(size.height)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset.zero;
    size = constraints.constrain(
      Size(child.size.width, _withGap(child.size.height)),
    );
  }
}

/// What [BifrostScaffold.withNavigation] does when a destination is
/// selected: it has none.
void _selectNothing(int index) {}

class _BifrostScaffoldState extends State<BifrostScaffold> {
  /// The body's key. The compact layout and the panel's put the body at
  /// different depths; under this key it is moved between them, not rebuilt.
  /// One per State: two shells are alive while a route comes in.
  final GlobalKey _bodyKey = GlobalKey(debugLabel: 'BifrostScaffold.body');

  /// The footer's key, for the same reason.
  final GlobalKey _footerKey = GlobalKey(debugLabel: 'BifrostScaffold.footer');

  @override
  Widget build(BuildContext context) {
    final footer = widget.footer;

    return widget._build(
      context,
      KeyedSubtree(key: _bodyKey, child: widget.body),
      footer == null ? null : KeyedSubtree(key: _footerKey, child: footer),
    );
  }
}

/// The app bar of a page, as [BifrostScaffold] draws its own `appBar:`, for
/// a screen that builds its own [Scaffold] inside the shell's `body`:
///
/// ```dart
/// Scaffold(
///   appBar: bifrostPageBar(context, AppBar(title: const Text('Accounts'))),
///   body: const AccountList(),
/// )
/// ```
///
/// The shell calls it for its own `appBar:`, so the two draw the same bar.
/// [context] reads the window class from the nearest
/// [BifrostWindowClassScope] (the shell places one around its body), else
/// from the width.
///
/// In every form the title, the leading glyph and the last action's glyph
/// line up with the page inset of the window class (see
/// [bifrostPageInset]).
///
/// From medium up the title is a display size. The toolbar is 96 high at
/// the normal text size and grows as the title does: AppBar draws its title
/// at most at 1.34 times, so the toolbar is the title's line at that scale
/// plus the room around it that the 96 has at scale 1.
///
/// A [Text] title too wide for one line in the room the bar gives it steps
/// down, measured at that clamped scale: in the expanded and wide classes to
/// the medium display size, then, as in the medium class, to the standard
/// bar's title style (the theme's `appBarTheme.titleTextStyle`, the
/// headline), where a title that still does not fit is cut with an ellipsis
/// on its one line. The toolbar keeps its height and the title stays
/// centred in it. A title that is another widget (or a [Text.rich] holding
/// a [WidgetSpan]), a [Text] whose own style sets a font size or does not
/// inherit, and an [AppBar] with its own `titleTextStyle` are the app's to
/// fit, and are not stepped.
///
/// In every form the [AppBar] drawn is a copy of [appBar], with the same key
/// and arguments and the bar's metrics as its own arguments where [appBar]
/// sets none: finding it by identity no longer matches. The metrics are
/// arguments, not a [Theme] around the bar, so that a route opened from an
/// action, which captures the themes around that action, does not draw with
/// them.
///
/// A compact window keeps the standard form, the theme's toolbar height
/// (taller only for a title on two lines at a larger text size, below) and
/// headline title. So does a short window (a phone on its side, a tablet
/// with the keyboard up), where the display form would leave the body a few
/// dozen pixels: one whose visible height, the window's less the keyboard,
/// is under [BifrostSizes.shortWindow]. Below the shell that reading is the
/// shell's: a [Scaffold] takes the keyboard out of its body's view insets.
///
/// In the standard form a [Text] title too wide for one line in the room
/// the bar gives it wraps onto a second line before it is cut, and ends in
/// an ellipsis after the second. Two lines of the headline fill the 56 px
/// toolbar, so the toolbar keeps the theme's height and a title on one line
/// is drawn as before; only when the title's two lines are taller than the
/// toolbar (at a larger text size, measured at the clamped scale) does the
/// toolbar grow to hold them. Its height is read before layout, from the
/// window: its width less the safe area, the page inset, the leading box
/// (the implied back button included) and one target per action. A bar
/// narrower than that (beside the rail of a short window, say) keeps its
/// title on the lines its height holds.
///
/// The estimate can be too generous: a screen's own `Scaffold(drawer:)`
/// menu button, the end-drawer button [AppBar] adds when it has no
/// `actions`, and the sides a notched device's screen bar loses under the
/// shell's [SafeArea] are not counted, so at a larger text size such a
/// title stays on one line, cut as before. It can also be too cautious: an
/// action narrower than a target (a spacer, a small avatar) is counted as
/// one, so at a larger text size the bar may grow for two lines while the
/// title in fact fits one. Either way an app that needs the exact bar gives
/// the [AppBar] its own `toolbarHeight`, which is then left alone.
///
/// The exclusions of the display form
/// apply, and a [Text] that sets its own `maxLines`, `overflow` or
/// `softWrap`, and an [AppBar] with its own `toolbarHeight`, are not
/// wrapped either. The leading widget and the actions stay centred on the
/// grown toolbar, and a `bottom` stays under it.
///
/// An [AppBar] that sets its own `titleSpacing`, `leadingWidth`,
/// `actionsPadding`, `toolbarHeight` or `titleTextStyle` keeps that value,
/// and a `bottom` (a [TabBar]) is kept and moved in with the toolbar row.
PreferredSizeWidget bifrostPageBar(BuildContext context, AppBar appBar) {
  final windowClass = context.bifrostWindowClass;
  final inset = bifrostPageInset(windowClass);
  final short = _ShortWindowScope.maybeOf(context) ?? _isShortWindow(context);
  if (windowClass == BifrostWindowClass.compact || short) {
    return _ShellAppBar(
      appBar: appBar,
      inset: inset,
      toolbarHeight: _standardToolbarHeight(context, appBar, inset),
    );
  }

  final style = _displayTitleStyle(context, windowClass);
  // The toolbar keeps this height when the title steps down to a smaller
  // size: AppBar centres the smaller title where the large one was.
  final line = (style?.fontSize ?? 0) * (style?.height ?? 1);
  final scaled = MediaQuery.textScalerOf(context)
      .clamp(maxScaleFactor: appBarTitleMaxScale)
      .scale(line);
  final toolbarHeight = max(
    _displayToolbarHeight,
    scaled + _displayToolbarHeight - line,
  );

  return _ShellAppBar(
    appBar: appBar,
    inset: inset,
    titleStyle: style,
    smallerTitleStyles: _smallerTitleStyles(context, windowClass),
    toolbarHeight: toolbarHeight,
  );
}

/// The status bar's style over [surface], as Material's [AppBar] builds it
/// for its background under Material 3: transparent, icons of the other
/// brightness, and no navigation bar fields.
SystemUiOverlayStyle _statusBarStyleOver(Color surface) {
  final style = ThemeData.estimateBrightnessForColor(surface) == Brightness.dark
      ? SystemUiOverlayStyle.light
      : SystemUiOverlayStyle.dark;

  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarBrightness: style.statusBarBrightness,
    statusBarIconBrightness: style.statusBarIconBrightness,
    systemStatusBarContrastEnforced: style.systemStatusBarContrastEnforced,
  );
}

/// Whether the window's visible height, less the keyboard, is under
/// [BifrostSizes.shortWindow].
bool _isShortWindow(BuildContext context) =>
    MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom <
    BifrostSizes.shortWindow;

/// Publishes the shell's reading of a short window to its body, whose
/// [Scaffold]s no longer see the keyboard in their view insets, so that
/// [bifrostPageBar] called there takes the form the shell's own bar takes.
class _ShortWindowScope extends InheritedWidget {
  const _ShortWindowScope({required this.short, required super.child});

  final bool short;

  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShortWindowScope>()?.short;

  @override
  bool updateShouldNotify(_ShortWindowScope oldWidget) =>
      short != oldWidget.short;
}

TextStyle? _displayTitleStyle(
  BuildContext context,
  BifrostWindowClass windowClass,
) {
  final text = Theme.of(context).textTheme;

  return windowClass == BifrostWindowClass.medium
      ? text.displayMedium
      : text.displayLarge;
}

/// The styles a display title steps down through, in order, when it does not
/// fit on one line: the medium display size from the expanded class up, then
/// the standard bar's title style, the theme's headline.
List<TextStyle> _smallerTitleStyles(
  BuildContext context,
  BifrostWindowClass windowClass,
) {
  final theme = Theme.of(context);
  final medium = theme.textTheme.displayMedium;
  final standard =
      theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge;

  return <TextStyle>[
    if (windowClass != BifrostWindowClass.medium && medium != null) medium,
    ?standard,
  ];
}

/// The toolbar height of the standard form, read before layout as the
/// [Scaffold] needs it: null, the theme's, unless the title wraps (see
/// [_WrappingTitle]) onto lines taller than that, as two lines are at a
/// larger text size; then theirs. It is measured in the bar's title style,
/// at the text scale [AppBar] clamps its title to, in the room
/// [_standardTitleRoom] reads from the window.
double? _standardToolbarHeight(
  BuildContext context,
  AppBar appBar,
  double inset,
) {
  final title = _wrappableTitle(appBar);
  final style =
      AppBarTheme.of(context).titleTextStyle ??
      Theme.of(context).textTheme.titleLarge;
  if (title == null || style == null) return null;
  final height = AppBarTheme.of(context).toolbarHeight ?? kToolbarHeight;
  final painter = appBarTitlePainter(
    context,
    title,
    style,
    maxLines: appBarTitleMaxLines,
  );
  final needed = appBarToolbarHeightFor(
    painter,
    _standardTitleRoom(context, appBar, inset),
    height,
  );
  painter.dispose();

  return needed > height ? needed : null;
}

/// The width [AppBar] gives the standard form's title, read from the window
/// before layout: the window's width less its sides' safe area and the
/// shell's move to the page [inset] (both read by the bar's own [SafeArea],
/// so not with `primary: false`), the leading box (the app's leading widget,
/// or the back button [AppBar] implies on a pushed route), one target per
/// action, the padding after the actions and the title spacing on both
/// sides.
///
/// A bar narrower than the window (in the panel of a short window from
/// medium up, beside a drawer button, with an action wider than a target)
/// gives its title less: there [_WrappingTitle] wraps it only onto the
/// lines the bar's height holds.
double _standardTitleRoom(BuildContext context, AppBar appBar, double inset) {
  var width = MediaQuery.sizeOf(context).width;
  if (appBar.primary) {
    width -=
        MediaQuery.paddingOf(context).horizontal + 2 * (inset - _glyphMargin);
  }
  // The route is read only for an implied back button: a caller that reads
  // it is rebuilt whenever a route is pushed or popped over it.
  final leads =
      appBar.leading != null ||
      (appBar.automaticallyImplyLeading &&
          (ModalRoute.of(context)?.impliesAppBarDismissal ?? false));
  if (leads) {
    width -= appBar.leadingWidth ?? _leadingWidth;
  }
  final actions = appBar.actions;
  if (actions != null && actions.isNotEmpty) {
    width -=
        (appBar.actionsPadding ?? EdgeInsets.zero).horizontal +
        actions.length * BifrostSizes.minTarget;
  }

  return width - 2 * (appBar.titleSpacing ?? _glyphMargin);
}

/// The app bar's title when it is a [Text] whose text can be measured and
/// whose size is the bar's to give: the app bar keeps the shell's title
/// style, and the [Text]'s own style, if any, inherits and sets no font
/// size. Null for any other title, which is the app's to fit.
Text? _measurableTitle(AppBar appBar) {
  final title = appBar.title;
  final own = title is Text ? title.style : null;
  if (appBar.titleTextStyle != null ||
      title is! Text ||
      (own != null && (!own.inherit || own.fontSize != null)) ||
      !_canMeasure(title)) {
    return null;
  }

  return title;
}

/// The app bar's title when the standard form may wrap it: a measurable
/// [Text] (see [_measurableTitle]) that sets none of `maxLines`, `overflow`
/// and `softWrap`, in a bar that keeps the theme's toolbar height. Null
/// otherwise: the title is drawn as given.
Text? _wrappableTitle(AppBar appBar) {
  final title = _measurableTitle(appBar);
  if (title == null ||
      appBar.toolbarHeight != null ||
      title.maxLines != null ||
      title.overflow != null ||
      title.softWrap != null) {
    return null;
  }

  return title;
}

/// Wraps an [AppBar] so that its toolbar row lines up with the page inset,
/// and in the display form gives it a display title and a toolbar
/// [toolbarHeight] high, reporting the height the [Scaffold] must reserve.
/// In the standard form [toolbarHeight] is null, the theme's, unless the
/// title's two lines need a taller toolbar.
///
/// One rule in every form: the toolbar's metrics are a 48 px leading box, a
/// title spacing of 12 and no padding after the actions, so in the row an
/// icon's glyph starts 12 in, the title 12 in without a leading widget, and
/// the last action's glyph ends 12 before the end. The shell moves the whole
/// row in by the page inset less those 12, on both sides, through the
/// horizontal padding of the [MediaQuery] that the app bar's own [SafeArea]
/// reads, added to the device's own. The title, or the leading glyph, then
/// starts at the inset, the title 24 after a leading glyph, and the last
/// action's glyph ends at the inset. The bar's background still spans the
/// surface; a `bottom` (a [TabBar]) is moved in with the row, so its edges
/// sit 12 outside the page inset, where the leading button's box starts, not
/// on it. An app bar with `primary: false` reads no padding and
/// is left in Material's place.
///
/// An [AppBar] that sets its own `titleSpacing`, `leadingWidth`,
/// `actionsPadding`, `toolbarHeight` or `titleTextStyle` keeps that value;
/// the spacing values then apply within the moved row.
///
/// In the display form a [Text] title that does not fit on one line steps
/// down through [smallerTitleStyles]: the app bar is rebuilt with its title
/// wrapped in [_FittingTitle], which measures it in the room the bar gives
/// it. The rebuilt bar is the same [AppBar], with the same key, whichever
/// size the title takes, so nothing in it is remounted when the window
/// crosses a step. In the standard form a [Text] title is wrapped in
/// [_WrappingTitle] instead, which takes a second line when the title does
/// not fit on one.
class _ShellAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ShellAppBar({
    required this.appBar,
    required this.inset,
    this.titleStyle,
    this.smallerTitleStyles = const <TextStyle>[],
    this.toolbarHeight,
  });

  final AppBar appBar;

  /// The page inset of the window class: see [bifrostPageInset].
  final double inset;

  /// Null keeps the theme's: the standard form, whose title wraps.
  final TextStyle? titleStyle;

  /// What a display title that does not fit in [titleStyle] steps down to,
  /// in order; the last is cut with an ellipsis if it does not fit either.
  final List<TextStyle> smallerTitleStyles;
  final double? toolbarHeight;

  @override
  Size get preferredSize {
    final height = toolbarHeight;
    // An app bar's own toolbar height wins, and so does the size it reports.
    if (height == null || appBar.toolbarHeight != null) {
      return appBar.preferredSize;
    }

    return Size.fromHeight(
      appBar.preferredSize.height - kToolbarHeight + height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final shift = inset - _glyphMargin;

    // The bar's metrics are the copy's own arguments, not a Theme around it:
    // a dialog or a menu opened from an action captures the themes above
    // that action, and would draw its own app bar with them. Bifrost's own
    // routes are opened from outside the bar, past the themes Material's
    // AppBar puts around its actions.
    return PageBarScope(
      outside: context,
      child: MediaQuery(
        data: media.copyWith(
          padding: media.padding + EdgeInsets.symmetric(horizontal: shift),
        ),
        child: _copyAppBar(
          appBar,
          title: titleStyle == null ? _wrappingTitle(context) : _fittingTitle(),
          toolbarHeight: appBar.toolbarHeight ?? toolbarHeight,
          titleTextStyle: appBar.titleTextStyle ?? titleStyle,
          titleSpacing: appBar.titleSpacing ?? _glyphMargin,
          leadingWidth: appBar.leadingWidth ?? _leadingWidth,
          actionsPadding: appBar.actionsPadding ?? EdgeInsets.zero,
        ),
      ),
    );
  }

  /// The app bar's title in the display form, wrapped to step down when it
  /// is a measurable [Text] (see [_measurableTitle]). Any other title is
  /// the app's to fit, and is passed through as it is: stepping could not
  /// change its size.
  Widget? _fittingTitle() {
    final title = _measurableTitle(appBar);
    if (title == null) return appBar.title;

    return _FittingTitle(styles: smallerTitleStyles, child: title);
  }

  /// The app bar's title in the standard form, wrapped to take a second
  /// line when it is a [Text] the form may wrap (see [_wrappableTitle]).
  /// Any other title is passed through as it is.
  Widget? _wrappingTitle(BuildContext context) {
    final title = _wrappableTitle(appBar);
    if (title == null) return appBar.title;

    return _WrappingTitle(
      toolbarHeight:
          toolbarHeight ??
          AppBarTheme.of(context).toolbarHeight ??
          kToolbarHeight,
      child: title,
    );
  }
}

/// Whether [text] can be measured without laying out a widget: plain text,
/// or a [TextSpan] tree with no [WidgetSpan] in it.
bool _canMeasure(Text text) {
  var measurable = true;
  text.textSpan?.visitChildren((span) {
    measurable = span is! PlaceholderSpan;

    return measurable;
  });

  return measurable;
}

/// [appBar] with [title] and the toolbar's metrics in place of its own,
/// every other constructor argument copied, its key included, so that the
/// copy stands where the original would in the tree. [AppBar] has no
/// `copyWith`.
///
/// Written against the [AppBar] of material_ui 1.14.0 (whose constructor is
/// the same from 1.11.0): a release that adds an argument needs it here.
AppBar _copyAppBar(
  AppBar appBar, {
  required Widget? title,
  required double? toolbarHeight,
  required TextStyle? titleTextStyle,
  required double? titleSpacing,
  required double? leadingWidth,
  required EdgeInsetsGeometry? actionsPadding,
}) => AppBar(
  key: appBar.key,
  leading: appBar.leading,
  automaticallyImplyLeading: appBar.automaticallyImplyLeading,
  title: title,
  actions: appBar.actions,
  automaticallyImplyActions: appBar.automaticallyImplyActions,
  flexibleSpace: appBar.flexibleSpace,
  bottom: appBar.bottom,
  elevation: appBar.elevation,
  scrolledUnderElevation: appBar.scrolledUnderElevation,
  notificationPredicate: appBar.notificationPredicate,
  shadowColor: appBar.shadowColor,
  surfaceTintColor: appBar.surfaceTintColor,
  shape: appBar.shape,
  backgroundColor: appBar.backgroundColor,
  foregroundColor: appBar.foregroundColor,
  iconTheme: appBar.iconTheme,
  actionsIconTheme: appBar.actionsIconTheme,
  primary: appBar.primary,
  centerTitle: appBar.centerTitle,
  excludeHeaderSemantics: appBar.excludeHeaderSemantics,
  titleSpacing: titleSpacing,
  toolbarOpacity: appBar.toolbarOpacity,
  bottomOpacity: appBar.bottomOpacity,
  toolbarHeight: toolbarHeight,
  leadingWidth: leadingWidth,
  toolbarTextStyle: appBar.toolbarTextStyle,
  titleTextStyle: titleTextStyle,
  systemOverlayStyle: appBar.systemOverlayStyle,
  forceMaterialTransparency: appBar.forceMaterialTransparency,
  useDefaultSemanticsOrder: appBar.useDefaultSemanticsOrder,
  clipBehavior: appBar.clipBehavior,
  actionsPadding: actionsPadding,
  animateColor: appBar.animateColor,
);

/// An app bar's [Text] title that steps down to fit on one line.
///
/// It is the bar's title, so it is laid out in the room [AppBar] gives its
/// title: the bar less its leading widget, its actions and the spacing on
/// both sides. There it measures [child] in the style the bar gives it, then
/// in each of [styles], at the bar's text scale (clamped as [AppBar] clamps
/// it), and draws it in the first on which it fits; in the last, if none,
/// where the bar's ellipsis cuts it. A stepped title keeps the bar's colour.
///
/// It builds the same widgets whichever style it takes, so the title's
/// element is kept when the room changes.
class _FittingTitle extends StatelessWidget {
  const _FittingTitle({required this.styles, required this.child});

  final List<TextStyle> styles;
  final Text child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bar = DefaultTextStyle.of(context);
        TextStyle? fitting;
        // Null is the bar's own style, which then stays as it is.
        for (final step in <TextStyle?>[null, ...styles]) {
          fitting = step == null ? null : _inBarColour(step, bar.style);
          // Measured as drawn: the merge below of the step into the bar's
          // style, which a step that inherits takes its family from.
          final drawn = fitting == null ? bar.style : bar.style.merge(fitting);
          if (_fits(context, bar, drawn, constraints.maxWidth)) {
            break;
          }
        }

        return DefaultTextStyle.merge(style: fitting, child: child);
      },
    );
  }

  /// [step] in the colour of the bar's title style [bar], which carries the
  /// opacity a fading toolbar puts on it.
  static TextStyle _inBarColour(TextStyle step, TextStyle bar) =>
      bar.color == null || step.foreground != null
      ? step
      : step.copyWith(color: bar.color);

  /// Whether [child] fits on one line [width] wide in the default style
  /// [style], measured as [Text.build] draws it (see [appBarTitlePainter]).
  bool _fits(
    BuildContext context,
    DefaultTextStyle bar,
    TextStyle style,
    double width,
  ) {
    final painter = appBarTitlePainter(
      context,
      child,
      style,
      maxLines: 1,
      textWidthBasis: bar.textWidthBasis,
      textHeightBehavior: bar.textHeightBehavior,
    )..layout(maxWidth: width);
    final fits = !painter.didExceedMaxLines;
    painter.dispose();

    return fits;
  }
}

/// A standard-form app bar's [Text] title that wraps onto a second line
/// before it is cut, and ends in an ellipsis after the second.
///
/// It is the bar's title, so it is laid out in the room [AppBar] gives its
/// title. There it measures [child] as drawn, in the bar's title style and
/// text scale, and wraps it when it does not fit on one line and its lines
/// fit in [toolbarHeight], the bar's: two lines of the headline fill the
/// standard 56 px bar, and [bifrostPageBar] grows the bar for taller ones.
/// A title on one line is drawn as the bar draws it. In a bar narrower than
/// [bifrostPageBar] measured from the window, whose height holds one line
/// at a larger text size, the title stays on one line, cut as before.
///
/// It sits under a [LayoutBuilder], so an intrinsic or dry-layout query on
/// it would assert; nothing in [AppBar], [NavigationToolbar] or [Scaffold]
/// makes one.
///
/// It builds the same widgets whether it wraps or not, so the title's
/// element is kept when the room changes.
class _WrappingTitle extends StatelessWidget {
  const _WrappingTitle({required this.toolbarHeight, required this.child});

  final double toolbarHeight;
  final Text child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bar = DefaultTextStyle.of(context);
        final painter = appBarTitlePainter(
          context,
          child,
          bar.style,
          maxLines: appBarTitleMaxLines,
          textWidthBasis: bar.textWidthBasis,
          textHeightBehavior: bar.textHeightBehavior,
        );
        final fits =
            appBarToolbarHeightFor(
              painter,
              constraints.maxWidth,
              toolbarHeight,
            ) <=
            toolbarHeight;
        final wraps = fits && painter.computeLineMetrics().length > 1;
        painter.dispose();

        // Null keeps the bar's: one line, cut with an ellipsis.
        return DefaultTextStyle.merge(
          softWrap: wraps ? true : null,
          maxLines: wraps ? appBarTitleMaxLines : null,
          child: child,
        );
      },
    );
  }
}
