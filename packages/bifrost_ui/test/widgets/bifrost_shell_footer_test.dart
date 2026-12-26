import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

const Key _bodyKey = ValueKey('body');
const Key _footerKey = ValueKey('footer');

/// A compact window and the two floating forms: the collapsed rail and the
/// extended one.
const List<double> _widths = <double>[360, 800, 1280];

List<BifrostDestination> _destinations(int count) => <BifrostDestination>[
  for (var i = 0; i < count; i++)
    BifrostDestination(icon: Icons.circle_outlined, label: 'Place $i'),
];

void _window(
  WidgetTester t,
  double width, {
  double height = 800,
  FakeViewPadding padding = FakeViewPadding.zero,
}) {
  t.view.physicalSize = Size(width, height);
  t.view.devicePixelRatio = 1;
  t.view.padding = padding;
  addTearDown(t.view.reset);
}

/// A footer as an app writes one: [height] high, its width the shell's.
Widget _footer({double height = 72}) => SizedBox(
  key: _footerKey,
  height: height,
  child: const Align(
    alignment: AlignmentDirectional.centerStart,
    child: Text('Now playing'),
  ),
);

Future<void> _pump(
  WidgetTester t, {
  int destinations = 3,
  Widget? footer,
  BifrostWindowClass? windowClass,
}) async {
  await t.pumpWidget(
    MaterialApp(
      theme: lightTheme(),
      home: BifrostScaffold(
        destinations: _destinations(destinations),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        appBar: AppBar(title: const Text('Page')),
        windowClass: windowClass,
        footer: footer,
        body: const SizedBox.expand(key: _bodyKey),
      ),
    ),
  );
  await t.pumpAndSettle();
}

/// The panel around [of]: the footer's, the rail's or the content's.
Rect _panelOf(WidgetTester t, Finder of) =>
    t.getRect(find.ancestor(of: of, matching: find.byType(BifrostPanel)).first);

/// The line of the border colour over [of], nearest first: the compact
/// footer's above it, or the bar's.
Finder _lineOver(WidgetTester t, Finder of) {
  final colors = BifrostColors.of(t.element(of));
  return find
      .ancestor(
        of: of,
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              (w.decoration as BoxDecoration?)?.border ==
                  Border(top: BorderSide(color: colors.border)),
        ),
      )
      .first;
}

/// The top of the compact footer's slot: its line's.
double _compactFooterTop(WidgetTester t) =>
    t.getRect(_lineOver(t, find.byKey(_footerKey))).top;

/// The body sits on the footer: in a compact window on its line, from medium
/// up with the gap between the content panel and the footer's.
void _expectBodyOnFooter(WidgetTester t, double width) {
  final body = t.getRect(find.byKey(_bodyKey));
  final footer = t.getRect(find.byKey(_footerKey));
  final reason = 'at $width';
  if (width < BifrostBreakpoints.medium) {
    expect(body.bottom, _compactFooterTop(t), reason: reason);
    expect(footer.top, greaterThan(body.bottom), reason: reason);
  } else {
    final content = _panelOf(t, find.byKey(_bodyKey));
    final panel = _panelOf(t, find.byKey(_footerKey));
    expect(body.bottom, content.bottom, reason: reason);
    expect(panel.top - content.bottom, BifrostSizes.panelGap, reason: reason);
  }
}

/// Counts the times its State is created.
class _Counted extends StatefulWidget {
  const _Counted({required this.created});

  final List<int> created;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    widget.created.add(1);
  }

  @override
  Widget build(BuildContext context) =>
      const SizedBox(key: _footerKey, height: 72);
}

void main() {
  testWidgets(
    'GivenAFooter_WhenTheWindowIsCompact_ThenItSitsAboveTheNavigationBarAcrossTheWindow',
    (t) async {
      _window(t, 360);
      await _pump(t, footer: _footer());

      final footer = t.getRect(find.byKey(_footerKey));
      final bar = t.getRect(find.byType(NavigationBar));
      final body = t.getRect(find.byKey(_bodyKey));
      expect(footer.left, 0);
      expect(footer.right, 360);
      expect(footer.height, 72);
      expect(footer.bottom, bar.top);
      expect(body.bottom, _compactFooterTop(t));
    },
  );

  testWidgets(
    'GivenAFooter_WhenTheWindowIsCompact_ThenItIsOnTheBarsSurfaceWithALineAboveItAndAboveTheBar',
    (t) async {
      _window(t, 360);
      await _pump(t, footer: _footer());

      final footer = t.getRect(find.byKey(_footerKey));
      final bar = t.getRect(find.byType(NavigationBar));
      final footerLine = t.getRect(_lineOver(t, find.byKey(_footerKey)));
      final barLine = t.getRect(_lineOver(t, find.byType(NavigationBar)));
      expect(footerLine, isNot(barLine));
      // The footer's line is laid out above it, the bar's painted over its
      // top row as in a shell without a footer.
      expect(footerLine.top + const BorderSide().width, footer.top);
      expect(barLine.top, bar.top);
      expect(footerLine.bottom, barLine.top);
      final surface = t.widget<Material>(
        find
            .ancestor(
              of: find.byKey(_footerKey),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(
        surface.color,
        NavigationBarTheme.of(t.element(find.byType(NavigationBar)))
            .backgroundColor,
      );
    },
  );

  for (final destinations in <int>[3, 1]) {
    testWidgets('GivenAFooter_WhenTheWindowIsCompact_ThenItsFirstRowIsNotUnderTheShellsLine'
        '_With${destinations}Destinations', (t) async {
      _window(t, 360);
      await _pump(t, destinations: destinations, footer: _footer());

      final lineBottom = _compactFooterTop(t) + const BorderSide().width;
      expect(
        t.getRect(find.byKey(_footerKey)).top,
        greaterThanOrEqualTo(lineBottom),
      );
    });
  }

  testWidgets(
    'GivenAFooterAndABottomInset_WhenTheWindowIsCompact_ThenOnlyTheBarClearsIt',
    (t) async {
      _window(t, 360, padding: const FakeViewPadding(bottom: 24));
      await _pump(t, footer: _footer());

      final footer = t.getRect(find.byKey(_footerKey));
      final bar = t.getRect(find.byType(NavigationBar));
      expect(footer.height, 72);
      expect(footer.bottom, bar.top);
      expect(bar.bottom, 800);
      expect(MediaQuery.paddingOf(t.element(find.byKey(_footerKey))).bottom, 0);
    },
  );

  testWidgets(
    'GivenAFooter_WhenTheWindowIsCompactWithOneDestination_ThenItSitsAtTheBottomClearOfTheSystemInset',
    (t) async {
      _window(t, 360, padding: const FakeViewPadding(bottom: 24));
      await _pump(t, destinations: 1, footer: _footer());

      final footer = t.getRect(find.byKey(_footerKey));
      final body = t.getRect(find.byKey(_bodyKey));
      expect(find.byType(NavigationBar), findsNothing);
      expect(footer.left, 0);
      expect(footer.right, 360);
      expect(footer.bottom, 800 - 24);
      expect(body.bottom, _compactFooterTop(t));
    },
  );

  for (final width in <double>[800, 1280]) {
    testWidgets('GivenAFooter_WhenTheWindowIsMediumOrWider_ThenItIsAPanelUnderTheRailAndTheContent'
        '_At${width.toInt()}', (t) async {
      _window(t, width);
      await _pump(t, footer: _footer());

      final panel = _panelOf(t, find.byKey(_footerKey));
      final rail = _panelOf(t, find.byType(NavigationRail));
      final content = _panelOf(t, find.byKey(_bodyKey));
      expect(find.byType(BifrostPanel), findsNWidgets(3));
      expect(panel, isNot(content));
      expect(t.getRect(find.byKey(_footerKey)), panel);
      expect(panel.left, rail.left);
      expect(panel.right, content.right);
      expect(panel.top - rail.bottom, BifrostSizes.panelGap);
      expect(panel.top - content.bottom, BifrostSizes.panelGap);
      expect(panel.left, BifrostSizes.panelGap);
      expect(width - panel.right, BifrostSizes.panelGap);
      expect(800 - panel.bottom, BifrostSizes.panelGap);
    });

    testWidgets('GivenAFooterAndSystemInsets_WhenTheWindowIsMediumOrWider_ThenItsPanelClearsThemAsThePanelsDo'
        '_At${width.toInt()}', (t) async {
      _window(
        t,
        width,
        padding: const FakeViewPadding(left: 10, right: 12, bottom: 30),
      );
      await _pump(t, footer: _footer());

      final panel = _panelOf(t, find.byKey(_footerKey));
      final rail = _panelOf(t, find.byType(NavigationRail));
      final content = _panelOf(t, find.byKey(_bodyKey));
      expect(panel.left, rail.left);
      expect(panel.right, content.right);
      expect(panel.left, 10 + BifrostSizes.panelGap);
      expect(width - panel.right, 12 + BifrostSizes.panelGap);
      expect(800 - panel.bottom, 30 + BifrostSizes.panelGap);
      expect(panel.top - content.bottom, BifrostSizes.panelGap);
    });
  }

  for (final width in _widths) {
    testWidgets('GivenAFooter_WhenASnackBarIsShown_ThenItFloatsAboveTheFooter'
        '_At${width.toInt()}', (t) async {
      _window(t, width);
      await _pump(t, footer: _footer());

      ScaffoldMessenger.of(t.element(find.byKey(_bodyKey)))
          .showSnackBar(const SnackBar(content: Text('Saved')));
      await t.pumpAndSettle();

      final snackBar = t.getRect(find.byType(SnackBar));
      final footer = t.getRect(find.byKey(_footerKey));
      expect(snackBar.bottom, lessThanOrEqualTo(footer.top));
    });

    testWidgets(
      'GivenAFooter_WhenABifrostToastIsShown_ThenItFloatsAboveTheFooter'
      '_At${width.toInt()}',
      (t) async {
        _window(t, width);
        await _pump(t, footer: _footer());

        // The body's context reads the shell's window class, as an app's does.
        BifrostToast.show(t.element(find.byKey(_bodyKey)), 'Saved');
        await t.pumpAndSettle();

        // The toast's surface: the SnackBar spans the window around it.
        final toast = t.getRect(
          find
              .descendant(
                of: find.byType(SnackBar),
                matching: find.byType(Material),
              )
              .first,
        );
        // Clear of the footer's whole slot: its line in a compact window, its
        // panel from medium up.
        final footerTop = width < BifrostBreakpoints.medium
            ? _compactFooterTop(t)
            : _panelOf(t, find.byKey(_footerKey)).top;
        expect(toast.bottom, lessThanOrEqualTo(footerTop));
        if (width >= BifrostBreakpoints.medium) {
          // Width-limited and centred over the window, it still clears the
          // footer's panel.
          expect(toast.width, BifrostSizes.dialogMax);
        }
      },
    );

    testWidgets('GivenAFooterThatGrows_WhenItsHeightChanges_ThenTheBodyFollows'
        '_At${width.toInt()}', (t) async {
      _window(t, width);
      await _pump(t, footer: _footer());
      expect(t.getSize(find.byKey(_footerKey)).height, 72);
      _expectBodyOnFooter(t, width);

      await _pump(t, footer: _footer(height: 120));

      expect(t.takeException(), isNull);
      expect(t.getSize(find.byKey(_footerKey)).height, 120);
      _expectBodyOnFooter(t, width);
    });

    testWidgets('GivenNoFooter_WhenTheShellIsBuilt_ThenItIsTheSameTreeAsBefore'
        '_At${width.toInt()}', (t) async {
      _window(t, width);
      await _pump(t);

      final outer = t.widget<Scaffold>(find.byType(Scaffold).first);
      if (width < BifrostBreakpoints.medium) {
        expect(find.byType(BifrostPanel), findsNothing);
        expect(outer.bottomNavigationBar, isA<DecoratedBox>());
        expect(
          (outer.bottomNavigationBar! as DecoratedBox).child,
          isA<NavigationBar>(),
        );
      } else {
        expect(find.byType(BifrostPanel), findsNWidgets(2));
        expect(outer.bottomNavigationBar, isNull);
      }
    });
  }

  testWidgets(
    'GivenAFooter_WhenTheWindowCrossesTheCompactBoundary_ThenItsStateIsKept',
    (t) async {
      final created = <int>[];
      _window(t, 1280);
      await _pump(t, footer: _Counted(created: created));
      final state = t.state(find.byType(_Counted));

      for (final width in <double>[360, 1280]) {
        _window(t, width);
        await t.pumpAndSettle();

        expect(t.takeException(), isNull);
        expect(find.byKey(_footerKey), findsOneWidget);
        expect(t.state(find.byType(_Counted)), same(state));
      }
      expect(created, hasLength(1));
    },
  );

  testWidgets(
    'GivenAFooter_WhenTheKeyboardOpensInACompactWindow_ThenTheBodyShrinksAndNothingOverflows',
    (t) async {
      _window(t, 360, height: 640);
      await _pump(t, footer: _footer());
      final before = t.getRect(find.byKey(_bodyKey));
      final footerBefore = t.getRect(find.byKey(_footerKey));

      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();

      expect(t.takeException(), isNull);
      final body = t.getRect(find.byKey(_bodyKey));
      expect(body.height, lessThan(before.height));
      expect(body.bottom, lessThanOrEqualTo(640 - 300));
      // The footer stays with the bar, under the keyboard.
      expect(t.getRect(find.byKey(_footerKey)), footerBefore);
    },
  );

  testWidgets(
    'GivenTwoRoutesEachWithAShellAndAFooter_WhenOneIsPushedAndPoppedAcrossAResize_ThenNothingThrows',
    (t) async {
      _window(t, 360, height: 760);
      final navigator = GlobalKey<NavigatorState>();
      Widget shell(String title) => BifrostScaffold(
        destinations: _destinations(3),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        appBar: AppBar(title: Text(title)),
        footer: Text('$title footer'),
        body: const SizedBox.expand(),
      );
      await t.pumpWidget(
        MaterialApp(
          theme: lightTheme(),
          navigatorKey: navigator,
          home: shell('First'),
        ),
      );

      navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => shell('Second')),
      );
      // Both shells and both footers are built while the route comes in.
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      _window(t, 1440, height: 900);
      await t.pump(const Duration(milliseconds: 50));
      expect(t.takeException(), isNull);
      await t.pumpAndSettle();
      expect(find.text('Second footer'), findsOneWidget);

      navigator.currentState!.pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      _window(t, 360, height: 760);
      await t.pump(const Duration(milliseconds: 50));
      expect(t.takeException(), isNull);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.text('First footer'), findsOneWidget);
      expect(find.text('Second footer'), findsNothing);
    },
  );

  testWidgets(
    'GivenAnExplicitWindowClass_WhenTheFooterReadsTheClass_ThenItIsTheShells',
    (t) async {
      _window(t, 1280);
      await _pump(
        t,
        windowClass: BifrostWindowClass.medium,
        footer: Builder(
          builder: (context) => Text('${context.bifrostWindowClass}'),
        ),
      );

      expect(find.text('${BifrostWindowClass.medium}'), findsOneWidget);
    },
  );

  // A footer the app keeps mounted while it has nothing to show (a playback
  // bar with nothing loaded) takes no gap under it: the gap grows with it,
  // up to the panel gap. In both shells' floating layout.
  for (final own in <bool>[false, true]) {
    final shell = own ? 'WithItsOwnNavigation' : 'WithDestinations';

    Future<void> pumpAt1024(WidgetTester t, Widget footer) async {
      _window(t, 1024, height: 640);
      await t.pumpWidget(
        MaterialApp(
          theme: lightTheme(),
          home: own
              ? BifrostScaffold.withNavigation(
                  navigation: const SizedBox.expand(),
                  navigationWidth: 256,
                  appBar: AppBar(title: const Text('Page')),
                  footer: footer,
                  body: const SizedBox.expand(key: _bodyKey),
                )
              : BifrostScaffold(
                  destinations: _destinations(3),
                  selectedIndex: 0,
                  onDestinationSelected: (_) {},
                  appBar: AppBar(title: const Text('Page')),
                  footer: footer,
                  body: const SizedBox.expand(key: _bodyKey),
                ),
        ),
      );
      await t.pumpAndSettle();
    }

    /// The footer's panel, and the gap left under it.
    (Rect, double) footerPanel(WidgetTester t) {
      final panel = _panelOf(t, find.byKey(_footerKey));
      return (panel, 640 - panel.bottom);
    }

    testWidgets('GivenAFooterOfNoHeight_WhenTheShellIsDrawn_ThenThePanelsEndOneGapFromTheWindowsBottom'
        '_$shell', (t) async {
      await pumpAt1024(t, _footer(height: 0));

      final (panel, under) = footerPanel(t);
      expect(panel.height, 0);
      expect(under, 0);
      final content = _panelOf(t, find.byKey(_bodyKey));
      expect(640 - content.bottom, BifrostSizes.panelGap);
      for (final side in find.byType(BifrostPanel).evaluate()) {
        final rect = t.getRect(find.byWidget(side.widget));
        if (rect.height == 0) continue;
        expect(640 - rect.bottom, BifrostSizes.panelGap);
      }
    });

    testWidgets(
      'GivenAFooterShorterThanTheGap_WhenDrawn_ThenTheGapUnderItIsItsOwnHeight'
      '_$shell',
      (t) async {
        await pumpAt1024(t, _footer(height: 4));

        final (panel, under) = footerPanel(t);
        expect(panel.height, 4);
        expect(under, 4);
        final content = _panelOf(t, find.byKey(_bodyKey));
        expect(panel.top - content.bottom, BifrostSizes.panelGap);
      },
    );

    testWidgets(
      'GivenAFooterTallerThanTheGap_WhenDrawn_ThenTheGapUnderItIsThePanelGap'
      '_$shell',
      (t) async {
        for (final height in <double>[BifrostSizes.panelGap, 72]) {
          await pumpAt1024(t, _footer(height: height));

          final (panel, under) = footerPanel(t);
          expect(panel.height, height);
          expect(under, BifrostSizes.panelGap, reason: 'at $height');
        }
      },
    );

    testWidgets(
      'GivenAFooterThatGoesFromNothingToARow_WhenItGrows_ThenItsStateIsKept'
      '_$shell',
      (t) async {
        final created = <int>[];
        State? state;

        for (final height in <double>[0, 4, 72]) {
          await pumpAt1024(t, _Grown(created: created, height: height));
          state ??= t.state(find.byType(_Grown));

          expect(t.takeException(), isNull);
          expect(t.state(find.byType(_Grown)), same(state));
          final (panel, under) = footerPanel(t);
          expect(panel.height, height);
          expect(
            under,
            height < BifrostSizes.panelGap ? height : BifrostSizes.panelGap,
          );
        }
        expect(created, hasLength(1));
      },
    );
  }
}

/// A footer [height] high that counts the times its State is created.
class _Grown extends StatefulWidget {
  const _Grown({required this.created, required this.height});

  final List<int> created;
  final double height;

  @override
  State<_Grown> createState() => _GrownState();
}

class _GrownState extends State<_Grown> {
  @override
  void initState() {
    super.initState();
    widget.created.add(1);
  }

  @override
  Widget build(BuildContext context) =>
      SizedBox(key: _footerKey, height: widget.height);
}
