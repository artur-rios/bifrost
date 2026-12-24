import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A window the shell draws the app's [AppBar] in, and the page inset its
/// toolbar lines up with.
typedef _Window = ({String name, double width, double height, double inset});

const List<_Window> _windows = <_Window>[
  (name: 'Compact360', width: 360, height: 800, inset: 16),
  (name: 'Medium800', width: 800, height: 800, inset: 24),
  (name: 'Expanded1200', width: 1200, height: 800, inset: 40),
  (name: 'Wide1600', width: 1600, height: 900, inset: 40),
  (name: 'Short800By400', width: 800, height: 400, inset: 24),
];

const List<BifrostDestination> _destinations = <BifrostDestination>[
  BifrostDestination(icon: Icons.circle_outlined, label: 'One'),
  BifrostDestination(icon: Icons.square_outlined, label: 'Two'),
  BifrostDestination(icon: Icons.star_outline, label: 'Three'),
];

const String _longTitle =
    'A very long title that cannot fit in any of these toolbars at all, '
    'not even in the widest window the tests draw, so it ends in an ellipsis';

void _size(
  WidgetTester t,
  double width,
  double height, {
  FakeViewPadding padding = FakeViewPadding.zero,
}) {
  t.view.physicalSize = Size(width, height);
  t.view.devicePixelRatio = 1;
  t.view.padding = padding;
  addTearDown(t.view.reset);
}

Widget _app(
  PreferredSizeWidget appBar, {
  bool touch = true,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  List<BifrostDestination> destinations = _destinations,
  Widget body = const Text('content'),
}) => MaterialApp(
  theme: BifrostTheme.light(
    accent: BifrostAccents.heimdall,
    touchTargets: touch,
  ),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: BifrostScaffold(
    destinations: destinations,
    selectedIndex: 0,
    onDestinationSelected: (_) {},
    appBar: appBar,
    body: body,
  ),
);

Future<void> _pump(
  WidgetTester t,
  PreferredSizeWidget appBar, {
  bool touch = true,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  List<BifrostDestination> destinations = _destinations,
  Widget body = const Text('content'),
}) async {
  await t.pumpWidget(
    _app(
      appBar,
      touch: touch,
      direction: direction,
      textScale: textScale,
      destinations: destinations,
      body: body,
    ),
  );
  await t.pumpAndSettle();
}

/// The surface the toolbar sits on: the content panel from medium up, the
/// window in a compact one.
Rect _surface(WidgetTester t) {
  final panel = find.ancestor(
    of: find.byType(AppBar),
    matching: find.byType(BifrostPanel),
  );
  if (panel.evaluate().isNotEmpty) return t.getRect(panel);

  return Offset.zero & t.view.physicalSize / t.view.devicePixelRatio;
}

Finder _inBar(Finder f) =>
    find.descendant(of: find.byType(AppBar), matching: f);

/// The 24 px glyph of [icon] in the app bar, not its button's box.
Rect _glyph(WidgetTester t, IconData icon) =>
    t.getRect(_inBar(find.byIcon(icon)));

/// The [IconButton] that draws [icon]: its whole box, the highlight's.
Finder _button(IconData icon) =>
    find.ancestor(of: find.byIcon(icon), matching: find.byType(IconButton));

Rect _title(WidgetTester t, String title) =>
    t.getRect(_inBar(find.text(title)));

const List<IconData> _actionIcons = <IconData>[Icons.search, Icons.more_vert];

List<Widget> _actions() => <Widget>[
  IconButton(
    onPressed: () {},
    tooltip: 'Search',
    icon: const Icon(Icons.search),
  ),
  IconButton(
    onPressed: () {},
    tooltip: 'More',
    icon: const Icon(Icons.more_vert),
  ),
];

/// The leading widgets an app can give its app bar, each with the glyph it
/// draws.
final List<(String, Widget, IconData)> _leadings = <(String, Widget, IconData)>[
  (
    'IconButton',
    IconButton(
      onPressed: () {},
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back),
    ),
    Icons.arrow_back,
  ),
  ('BackButton', BackButton(onPressed: () {}), Icons.arrow_back),
  ('CloseButton', CloseButton(onPressed: () {}), Icons.close),
  ('DrawerButton', DrawerButton(onPressed: () {}), Icons.menu),
  (
    'IconButtonInABuilder',
    Builder(
      builder: (_) => IconButton(
        onPressed: () {},
        tooltip: 'Back',
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    Icons.arrow_back,
  ),
];

/// Checks the leading glyph [icon] is at [inset] from the surface's start
/// edge, its button no wider than a target, and the title [title] 12 to 36
/// after it.
void _expectLeading(
  WidgetTester t,
  IconData icon,
  double inset, {
  String title = 'Title',
}) {
  final surface = _surface(t);
  final glyph = _glyph(t, icon);
  expect(glyph.width, 24);
  expect(glyph.left - surface.left, inset, reason: 'glyph left');
  expect(t.getSize(_button(icon)).width, lessThanOrEqualTo(48));
  final gap = _title(t, title).left - glyph.right;
  expect(gap, inInclusiveRange(12, 36), reason: 'gap after the glyph');
}

/// Checks the last action's glyph ends at [inset] from the surface's end
/// edge and every action is a full target inside the surface.
void _expectActions(WidgetTester t, double inset, {bool touch = true}) {
  final surface = _surface(t);
  expect(surface.right - _glyph(t, Icons.more_vert).right, inset);
  for (final icon in _actionIcons) {
    final target = t.getRect(_button(icon));
    if (touch) {
      expect(target.size, const Size(48, 48), reason: '$icon');
    } else {
      expect(target.width, greaterThanOrEqualTo(BifrostSizes.control));
    }
    expect(target.left, greaterThanOrEqualTo(surface.left));
    expect(target.right, lessThanOrEqualTo(surface.right));
  }
}

void main() {
  for (final w in _windows) {
    group(w.name, () {
      testWidgets('GivenNoLeading_WhenRendered_ThenTheTitleIsAtThePageInset', (
        t,
      ) async {
        _size(t, w.width, w.height);
        await _pump(t, AppBar(title: const Text('Title')));

        expect(_title(t, 'Title').left - _surface(t).left, w.inset);
      });

      for (final (kind, leading, icon) in _leadings) {
        testWidgets(
          'GivenA${kind}Leading_WhenRendered_ThenItsGlyphIsAtThePageInsetAndTheTitleFollowsIt',
          (t) async {
            _size(t, w.width, w.height);
            await _pump(
              t,
              AppBar(leading: leading, title: const Text('Title')),
            );

            _expectLeading(t, icon, w.inset);
          },
        );
      }

      testWidgets(
        'GivenAPushedRoute_WhenTheBackButtonIsImplied_ThenItsGlyphIsAtThePageInset',
        (t) async {
          _size(t, w.width, w.height);
          await _pump(t, AppBar(title: const Text('Title')));
          t
              .state<NavigatorState>(find.byType(Navigator))
              .push(
                MaterialPageRoute<void>(
                  builder: (_) => BifrostScaffold(
                    destinations: _destinations,
                    selectedIndex: 0,
                    onDestinationSelected: (_) {},
                    appBar: AppBar(title: const Text('Detail')),
                    body: const Text('detail'),
                  ),
                ),
              );
          await t.pumpAndSettle();

          _expectLeading(t, Icons.arrow_back, w.inset, title: 'Detail');
        },
      );

      testWidgets(
        'GivenActions_WhenRendered_ThenTheLastGlyphEndsAtThePageInsetAndTheTargetsKeepTheirSize',
        (t) async {
          _size(t, w.width, w.height);
          await _pump(
            t,
            AppBar(
              leading: const BackButton(),
              title: const Text('Title'),
              actions: _actions(),
            ),
          );

          _expectActions(t, w.inset);
        },
      );

      testWidgets(
        'GivenALongTitleALeadingAndTwoActions_WhenRendered_ThenTheTitleIsEllipsizedBeforeTheFirstActionsGlyph',
        (t) async {
          _size(t, w.width, w.height);
          await _pump(
            t,
            AppBar(
              leading: const BackButton(),
              title: const Text(_longTitle),
              actions: _actions(),
            ),
          );

          final title = _title(t, _longTitle);
          expect(
            _glyph(t, Icons.search).left - title.right,
            greaterThanOrEqualTo(8),
          );
          expect(title.right, lessThanOrEqualTo(_surface(t).right));
          expect(
            t
                .renderObject<RenderParagraph>(_inBar(find.text(_longTitle)))
                .didExceedMaxLines,
            isTrue,
          );
        },
      );

      testWidgets(
        'GivenALongTitleALeadingAndNoActions_WhenRendered_ThenTheTitleEndsAtThePageInset',
        (t) async {
          _size(t, w.width, w.height);
          await _pump(
            t,
            AppBar(leading: const BackButton(), title: const Text(_longTitle)),
          );

          expect(
            _title(t, _longTitle).right,
            lessThanOrEqualTo(_surface(t).right - w.inset),
          );
        },
      );

      testWidgets(
        'GivenAnAppBarWithItsOwnSpacing_WhenRendered_ThenItKeepsItsValuesInTheMovedRow',
        (t) async {
          _size(t, w.width, w.height);
          await _pump(
            t,
            AppBar(
              leading: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.arrow_back),
              ),
              title: const Text('Title'),
              titleSpacing: 3,
              leadingWidth: 70,
              actionsPadding: const EdgeInsetsDirectional.only(end: 5),
              actions: _actions(),
            ),
          );

          final surface = _surface(t);
          final row = t.getRect(_inBar(find.byType(NavigationToolbar)));
          // The row moves in by the same amount on both sides.
          expect(row.left - surface.left, surface.right - row.right);
          // The bare IconButton is centred in the app's 70 px leading box.
          expect(_glyph(t, Icons.arrow_back).left - row.left, (70 - 24) / 2);
          expect(_title(t, 'Title').left - row.left, 70 + 3);
          expect(row.right - t.getRect(_button(Icons.more_vert)).right, 5);
        },
      );
    });
  }

  testWidgets(
    'GivenADesktopThemeAtExpandedWidth_WhenRendered_ThenTheGlyphsAreAtThePageInset',
    (t) async {
      _size(t, 1200, 800);
      await _pump(
        t,
        AppBar(
          leading: const BackButton(),
          title: const Text('Title'),
          actions: _actions(),
        ),
        touch: false,
      );

      _expectLeading(t, Icons.arrow_back, 40);
      _expectActions(t, 40, touch: false);
    },
  );

  for (final leading in [false, true]) {
    testWidgets(
      'GivenA134PercentTextScaleAtExpandedWidth${leading ? 'WithALeading' : ''}_WhenRendered_ThenTheToolbarIsOnThePageInset',
      (t) async {
        _size(t, 1200, 800);
        await _pump(
          t,
          AppBar(
            leading: leading ? const BackButton() : null,
            title: const Text('Title'),
            actions: _actions(),
          ),
          textScale: 1.34,
        );

        if (leading) {
          _expectLeading(t, Icons.arrow_back, 40);
        } else {
          expect(_title(t, 'Title').left - _surface(t).left, 40);
        }
        _expectActions(t, 40);
      },
    );
  }

  testWidgets(
    'GivenOneDestinationInACompactWindow_WhenRendered_ThenTheTitleIsAtThePageInset',
    (t) async {
      _size(t, 360, 800);
      await _pump(
        t,
        AppBar(title: const Text('Title')),
        destinations: _destinations.take(1).toList(),
      );

      expect(_title(t, 'Title').left, 16);
    },
  );

  testWidgets(
    'GivenACompactWindow_WhenRendered_ThenTheToolbarKeepsItsStandardHeightAndTitle',
    (t) async {
      _size(t, 360, 800);
      await _pump(
        t,
        AppBar(
          leading: const BackButton(),
          title: const Text('Title'),
          actions: _actions(),
        ),
      );

      final theme = BifrostTheme.light(
        accent: BifrostAccents.heimdall,
        touchTargets: true,
      );
      expect(
        t.getSize(find.byType(AppBar)).height,
        theme.appBarTheme.toolbarHeight ?? kToolbarHeight,
      );
      expect(
        t
            .renderObject<RenderParagraph>(_inBar(find.text('Title')))
            .text
            .style!
            .fontSize,
        BifrostTypeScale.headline.size,
      );
    },
  );

  group('a notched phone on its side', () {
    const notch = FakeViewPadding(left: 44, right: 44);

    testWidgets(
      'GivenACompactWindowWithA44Notch_WhenRendered_ThenTheTitleIsAtTheNotchPlusTheInset',
      (t) async {
        _size(t, 560, 390, padding: notch);
        await _pump(t, AppBar(title: const Text('Title'), actions: _actions()));

        expect(_title(t, 'Title').left, 44 + 16);
        expect(560 - _glyph(t, Icons.more_vert).right, 44 + 16);
      },
    );

    testWidgets(
      'GivenAShortMediumWindowWithA44Notch_WhenRendered_ThenTheTitleIsAtThePageInsetOfThePanel',
      (t) async {
        _size(t, 844, 390, padding: notch);
        await _pump(
          t,
          AppBar(leading: const BackButton(), title: const Text('Title')),
        );

        final surface = _surface(t);
        expect(surface.left, greaterThanOrEqualTo(44));
        _expectLeading(t, Icons.arrow_back, 24);
      },
    );
  });

  for (final w in _windows.where((w) => w.width >= 600 && w.height > 480)) {
    testWidgets(
      'GivenAnAppBarWithItsOwn72ToolbarIn${w.name}_WhenRendered_ThenTheScaffoldReserves72AndTheBodyStartsUnderIt',
      (t) async {
        _size(t, w.width, w.height);
        await _pump(
          t,
          AppBar(toolbarHeight: 72, title: const Text('Title')),
          body: const SizedBox.expand(key: ValueKey('body')),
        );

        final bar = t.getRect(find.byType(AppBar));
        expect(bar.height, 72);
        expect(t.getRect(find.byKey(const ValueKey('body'))).top, bar.bottom);
      },
    );
  }

  testWidgets(
    'GivenAnAppBarWithItsOwn72ToolbarAndATabBar_WhenRenderedExpanded_ThenTheScaffoldReservesBoth',
    (t) async {
      _size(t, 1200, 800);
      await t.pumpWidget(
        DefaultTabController(
          length: 2,
          child: _app(
            AppBar(
              toolbarHeight: 72,
              title: const Text('Title'),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'One'),
                  Tab(text: 'Two'),
                ],
              ),
            ),
            body: const SizedBox.expand(key: ValueKey('body')),
          ),
        ),
      );
      await t.pumpAndSettle();

      final bar = t.getRect(find.byType(AppBar));
      final tabs = t.getSize(find.byType(TabBar)).height;
      expect(bar.height, 72 + tabs);
      expect(t.getRect(find.byKey(const ValueKey('body'))).top, bar.bottom);
    },
  );

  testWidgets(
    'GivenAnAppBarThatIsNotAnAppBar_WhenRenderedAtEachWidth_ThenItSpansItsSurface',
    (t) async {
      for (final w in _windows) {
        _size(t, w.width, w.height);
        await _pump(
          t,
          const PreferredSize(
            preferredSize: Size.fromHeight(50),
            child: SizedBox.expand(key: ValueKey('custom')),
          ),
        );

        final custom = t.getRect(find.byKey(const ValueKey('custom')));
        final panel = find.ancestor(
          of: find.byKey(const ValueKey('custom')),
          matching: find.byType(BifrostPanel),
        );
        final surface = panel.evaluate().isEmpty
            ? Offset.zero & Size(w.width, w.height)
            : t.getRect(panel);
        expect(custom.left, surface.left, reason: w.name);
        expect(custom.right, surface.right, reason: w.name);
        expect(custom.height, 50, reason: w.name);
      }
    },
  );

  group('right to left at 1200', () {
    testWidgets(
      'GivenALeadingAndActions_WhenRendered_ThenTheToolbarIsTheMirrorImage',
      (t) async {
        _size(t, 1200, 800);
        await _pump(
          t,
          AppBar(
            leading: const BackButton(),
            title: const Text('Title'),
            actions: _actions(),
          ),
          direction: TextDirection.rtl,
        );

        final surface = _surface(t);
        final leading = _glyph(t, Icons.arrow_back);
        expect(surface.right - leading.right, 40);
        expect(
          t.getSize(_button(Icons.arrow_back)).width,
          lessThanOrEqualTo(48),
        );
        final gap = leading.left - _title(t, 'Title').right;
        expect(gap, inInclusiveRange(12, 36));
        expect(_glyph(t, Icons.more_vert).left - surface.left, 40);
        for (final icon in _actionIcons) {
          final target = t.getRect(_button(icon));
          expect(target.size, const Size(48, 48));
          expect(target.left, greaterThanOrEqualTo(surface.left));
          expect(target.right, lessThanOrEqualTo(surface.right));
        }
      },
    );

    testWidgets('GivenNoLeading_WhenRendered_ThenTheTitleEndsAtThePageInset', (
      t,
    ) async {
      _size(t, 1200, 800);
      await _pump(
        t,
        AppBar(title: const Text('Title')),
        direction: TextDirection.rtl,
      );

      expect(_surface(t).right - _title(t, 'Title').right, 40);
    });
  });
}
