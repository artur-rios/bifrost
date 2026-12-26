import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

const Key _navigationKey = ValueKey('navigation');
const Key _bodyKey = ValueKey('body');
const Key _footerKey = ValueKey('footer');
const Key _brandKey = ValueKey('brand');

const double _gap = BifrostSizes.panelGap;

List<BifrostDestination> _destinations(int count) => <BifrostDestination>[
  for (var i = 0; i < count; i++)
    BifrostDestination(icon: Icons.circle_outlined, label: 'Place $i'),
];

void _window(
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

Future<void> _pump(
  WidgetTester t, {
  Widget navigation = const SizedBox.expand(key: _navigationKey),
  double navigationWidth = 256,
  Widget body = const SizedBox.expand(key: _bodyKey),
  PreferredSizeWidget? appBar,
  Widget? brand,
  Widget? footer,
  BifrostWindowClass? windowClass,
  ThemeMode themeMode = ThemeMode.light,
}) async {
  await t.pumpWidget(
    MaterialApp(
      theme: lightTheme(),
      darkTheme: darkTheme(),
      themeMode: themeMode,
      home: BifrostScaffold.withNavigation(
        navigation: navigation,
        navigationWidth: navigationWidth,
        appBar: appBar,
        brand: brand,
        footer: footer,
        windowClass: windowClass,
        body: body,
      ),
    ),
  );
  await t.pumpAndSettle();
}

/// The panel around [of]: the navigation's, the page's or the footer's.
Rect _panelOf(WidgetTester t, Finder of) =>
    t.getRect(find.ancestor(of: of, matching: find.byType(BifrostPanel)).first);

/// Checks the navigation's panel and the page's sit side by side, [width]
/// [navigationWidth] wide, a gap from each other and from the window's edges.
void _expectTwoPanels(
  WidgetTester t,
  Size window, {
  double navigationWidth = 256,
}) {
  final reason = 'at ${window.width.toInt()}x${window.height.toInt()}';
  final navigation = _panelOf(t, find.byKey(_navigationKey));
  final page = _panelOf(t, find.byKey(_bodyKey));
  expect(navigation.topLeft, const Offset(_gap, _gap), reason: reason);
  expect(navigation.width, navigationWidth, reason: reason);
  expect(page.left, _gap + navigationWidth + _gap, reason: reason);
  expect(page.top, _gap, reason: reason);
  expect(window.width - page.right, _gap, reason: reason);
  expect(window.height - navigation.bottom, _gap, reason: reason);
  expect(window.height - page.bottom, _gap, reason: reason);
  expect(find.byType(NavigationRail), findsNothing, reason: reason);
  expect(find.byType(NavigationBar), findsNothing, reason: reason);
}

/// Counts the times its State is created, and draws [child].
class _Counted extends StatefulWidget {
  const _Counted({required this.created, required this.child});

  final List<int> created;
  final Widget child;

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
  Widget build(BuildContext context) => widget.child;
}

/// A navigation that scrolls: [count] rows of [BifrostSizes.navItem].
Widget _list(int count) => ListView(
  key: _navigationKey,
  children: <Widget>[
    for (var i = 0; i < count; i++)
      SizedBox(height: BifrostSizes.navItem, child: Text('Entry $i')),
  ],
);

/// The style the engine is given for the status bar, sampled in its middle.
SystemUiOverlayStyle? _statusBarStyle(WidgetTester t, double statusBar) {
  final width = t.view.physicalSize.width / t.view.devicePixelRatio;

  return t.binding.renderViews.first.debugLayer!.find<SystemUiOverlayStyle>(
    Offset(width / 2, statusBar / 2),
  );
}

/// What a form's bar and title draw: the close icon's rect and colour and
/// the title's rect and style.
typedef _Drawn = (Rect?, Color?, Rect, TextStyle?);

/// Pumps a shell with its own navigation whose page bar has a Settings
/// action, opens a form titled 'Preferences' from that action when
/// [fromBar], else from a button in the body, and returns what it draws.
Future<_Drawn> _openForm(WidgetTester t, {required bool fromBar}) async {
  void open(BuildContext context) => showBifrostDialog<void>(
    context: context,
    title: 'Preferences',
    size: BifrostDialogSize.form,
    content: (_) => const Text('Fields'),
  );

  await t.pumpWidget(const SizedBox());
  await _pump(
    t,
    appBar: AppBar(
      title: const Text('Library'),
      actions: <Widget>[
        Builder(
          builder: (context) => IconButton(
            tooltip: 'Settings',
            onPressed: () => open(context),
            icon: const Icon(Icons.settings_outlined),
          ),
        ),
      ],
    ),
    body: Builder(
      builder: (context) =>
          TextButton(onPressed: () => open(context), child: const Text('open')),
    ),
  );
  await t.tap(fromBar ? find.byTooltip('Settings') : find.text('open'));
  await t.pumpAndSettle();

  final close = find.byIcon(Icons.close);
  final title = find.text('Preferences');
  final shown = close.evaluate().isNotEmpty;
  return (
    shown ? t.getRect(close) : null,
    shown
        ? t
              .widget<RichText>(
                find.descendant(of: close, matching: find.byType(RichText)),
              )
              .text
              .style
              ?.color
        : null,
    t.getRect(title),
    t.renderObject<RenderParagraph>(title).text.style,
  );
}

void main() {
  testWidgets(
    'GivenAnAppsOwnNavigation_WhenTheShellIsDrawnAt1440_ThenItIsAPanelOfTheGivenWidthBesideThePagePanel',
    (t) async {
      _window(t, 1440, 900);
      await _pump(t);

      _expectTwoPanels(t, const Size(1440, 900));
      final outer = t.widget<Scaffold>(find.byType(Scaffold).first);
      expect(
        outer.backgroundColor,
        BifrostColors.of(t.element(find.byKey(_bodyKey))).ground,
      );
      expect(find.byType(BifrostPanel), findsNWidgets(2));
    },
  );

  testWidgets(
    'GivenAnAppsOwnNavigation_WhenTheWindowIsMediumOrCompact_ThenTheLayoutIsTheSame',
    (t) async {
      for (final size in const <Size>[Size(768, 1024), Size(360, 760)]) {
        _window(t, size.width, size.height);
        await _pump(t);

        _expectTwoPanels(t, size);
      }
    },
  );

  testWidgets(
    'GivenABrand_WhenTheShellIsDrawn_ThenItHeadsTheNavigationPanelWhereTheStockSidebarsBrandSits',
    (t) async {
      _window(t, 1440, 900);
      const brand = SizedBox(key: _brandKey, height: 40);
      await t.pumpWidget(
        MaterialApp(
          theme: lightTheme(),
          home: BifrostScaffold(
            destinations: _destinations(3),
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            brand: brand,
            body: const SizedBox.expand(key: _bodyKey),
          ),
        ),
      );
      await t.pumpAndSettle();
      final stockBrand = t.getRect(find.byKey(_brandKey));
      final stockGroup = t.getRect(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      final railGap = stockGroup.top - stockBrand.bottom;

      BoxConstraints? given;
      await t.pumpWidget(const SizedBox());
      await _pump(
        t,
        brand: LayoutBuilder(
          builder: (context, constraints) {
            given = constraints;
            return brand;
          },
        ),
      );

      final ownBrand = t.getRect(find.byKey(_brandKey));
      final navigation = t.getRect(find.byKey(_navigationKey));
      final panel = _panelOf(t, find.byKey(_navigationKey));
      expect(ownBrand.top, stockBrand.top);
      expect(navigation.top - ownBrand.bottom, railGap);
      expect(ownBrand.left, panel.left);
      expect(ownBrand.height, 40);
      expect(given!.hasTightWidth, isTrue);
      expect(given!.maxWidth, 256);
      expect(given!.minHeight, 0);
      expect(navigation.bottom, panel.bottom);
    },
  );

  testWidgets(
    'GivenNoBrand_WhenTheShellIsDrawn_ThenTheNavigationStartsAtThePanelsTop',
    (t) async {
      _window(t, 1440, 900);
      await _pump(t);

      final panel = _panelOf(t, find.byKey(_navigationKey));
      expect(t.getRect(find.byKey(_navigationKey)), panel);
    },
  );

  testWidgets(
    'GivenABrandAboveANavigationLongerThanThePanel_WhenTheNavigationIsScrolled_ThenTheBrandStays',
    (t) async {
      _window(t, 1024, 640);
      await _pump(
        t,
        brand: const SizedBox(key: _brandKey, height: 40),
        navigation: _list(60),
      );
      final brand = t.getRect(find.byKey(_brandKey));
      expect(find.text('Entry 0'), findsOneWidget);

      await t.drag(find.byKey(_navigationKey), const Offset(0, -600));
      await t.pumpAndSettle();

      expect(find.text('Entry 0'), findsNothing);
      expect(t.getRect(find.byKey(_brandKey)), brand);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'GivenANavigationThatScrollsAndABodyWithAPrimaryList_WhenBothAreDrawn_ThenTheRoutesPrimaryControllerHasOnePosition',
    (t) async {
      _window(t, 1440, 900);
      await _pump(
        t,
        navigation: _list(60),
        body: ListView(
          key: _bodyKey,
          children: <Widget>[
            for (var i = 0; i < 60; i++)
              SizedBox(height: BifrostSizes.row, child: Text('Row $i')),
          ],
        ),
      );

      // Read where the body's list is built: the list itself hides the
      // controller from what it holds.
      final controller = PrimaryScrollController.of(
        t.element(find.byKey(_bodyKey)),
      );
      expect(controller.positions, hasLength(1));
      final body = t.state<ScrollableState>(
        find
            .descendant(
              of: find.byKey(_bodyKey),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(controller.position, same(body.position));
    },
  );

  testWidgets(
    'GivenAStatefulNavigationBodyAndFooter_WhenTheWindowCrossesEveryBoundary_ThenEachStateIsBuiltOnce',
    (t) async {
      final navigation = <int>[];
      final body = <int>[];
      final footer = <int>[];
      Future<void> pump() => _pump(
        t,
        navigation: _Counted(
          created: navigation,
          child: const SizedBox.expand(key: _navigationKey),
        ),
        body: _Counted(
          created: body,
          child: const SizedBox.expand(key: _bodyKey),
        ),
        footer: _Counted(
          created: footer,
          child: const SizedBox(key: _footerKey, height: 72),
        ),
      );
      _window(t, 1440, 900);
      await pump();
      final states = <State>[
        for (final state in t.stateList(find.byType(_Counted))) state,
      ];

      for (final width in <double>[1024, 768, 360, 1440]) {
        _window(t, width, 900);
        await pump();

        expect(t.takeException(), isNull, reason: 'at $width');
        expect(
          t.stateList(find.byType(_Counted)).toList(),
          states,
          reason: 'at $width',
        );
        _expectTwoPanels(t, Size(width, 900 - 72 - _gap));
      }
      expect(navigation, hasLength(1));
      expect(body, hasLength(1));
      expect(footer, hasLength(1));
    },
  );

  testWidgets(
    'GivenTheNavigationWidthChanges_WhenTheShellRebuilds_ThenThePanelFollowsAndTheStatesAreKept',
    (t) async {
      final navigation = <int>[];
      final body = <int>[];
      final footer = <int>[];
      _window(t, 1440, 900);
      State? first;

      for (final width in <double>[80, 96, 256]) {
        await _pump(
          t,
          navigationWidth: width,
          navigation: _Counted(
            created: navigation,
            child: const SizedBox.expand(key: _navigationKey),
          ),
          body: _Counted(
            created: body,
            child: const SizedBox.expand(key: _bodyKey),
          ),
          footer: _Counted(
            created: footer,
            child: const SizedBox(key: _footerKey, height: 72),
          ),
        );
        first ??= t.state(find.byType(_Counted).first);

        expect(t.takeException(), isNull, reason: 'at $width');
        expect(t.state(find.byType(_Counted).first), same(first));
        _expectTwoPanels(
          t,
          const Size(1440, 900 - 72 - _gap),
          navigationWidth: width,
        );
      }
      expect(navigation, hasLength(1));
      expect(body, hasLength(1));
      expect(footer, hasLength(1));
    },
  );

  testWidgets(
    'GivenAStatefulNavigationBodyAndFooter_WhenOnlyTheWindowClassArgumentChanges_ThenTheStatesAreKept',
    (t) async {
      final navigation = <int>[];
      final body = <int>[];
      final footer = <int>[];
      final seen = <BifrostWindowClass>[];
      _window(t, 1200, 900);
      List<State>? states;

      for (final given in <BifrostWindowClass?>[
        BifrostWindowClass.expanded,
        BifrostWindowClass.wide,
        null,
      ]) {
        await _pump(
          t,
          windowClass: given,
          navigation: _Counted(
            created: navigation,
            child: Builder(
              builder: (context) {
                seen.add(context.bifrostWindowClass);
                return const SizedBox.expand(key: _navigationKey);
              },
            ),
          ),
          body: _Counted(
            created: body,
            child: const SizedBox.expand(key: _bodyKey),
          ),
          footer: _Counted(
            created: footer,
            child: const SizedBox(key: _footerKey, height: 72),
          ),
        );
        states ??= t.stateList(find.byType(_Counted)).toList();

        final reason = 'with $given';
        expect(t.takeException(), isNull, reason: reason);
        expect(
          t.stateList(find.byType(_Counted)).toList(),
          states,
          reason: reason,
        );
        expect(seen.last, given ?? BifrostWindowClass.expanded, reason: reason);
        _expectTwoPanels(t, const Size(1200, 900 - 72 - _gap));
      }
      expect(states, hasLength(3));
      expect(navigation, hasLength(1));
      expect(body, hasLength(1));
      expect(footer, hasLength(1));
    },
  );

  testWidgets('GivenAnAppBar_WhenTheShellIsDrawn_ThenItIsThePagePanelsBar', (
    t,
  ) async {
    _window(t, 1440, 900);
    AppBar bar() => AppBar(title: const Text('Page'));
    await t.pumpWidget(
      MaterialApp(
        theme: lightTheme(),
        home: BifrostScaffold(
          destinations: _destinations(3),
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          appBar: bar(),
          body: const SizedBox.expand(key: _bodyKey),
        ),
      ),
    );
    await t.pumpAndSettle();
    final stockHeight = t.getSize(find.byType(AppBar)).height;
    final stockStyle = t
        .renderObject<RenderParagraph>(find.text('Page'))
        .text
        .style;

    await t.pumpWidget(const SizedBox());
    await _pump(t, appBar: bar());

    final appBar = t.getRect(find.byType(AppBar));
    final page = _panelOf(t, find.byKey(_bodyKey));
    final navigation = _panelOf(t, find.byKey(_navigationKey));
    expect(appBar.top, page.top);
    expect(appBar.left, page.left);
    expect(appBar.right, page.right);
    expect(appBar.left, greaterThan(navigation.right));
    expect(t.getRect(find.byKey(_bodyKey)).top, appBar.bottom);
    expect(appBar.height, stockHeight);
    expect(
      t.renderObject<RenderParagraph>(find.text('Page')).text.style,
      stockStyle,
    );
  });

  testWidgets(
    'GivenAFormOpenedFromThePageBarsAction_WhenTheShellHasItsOwnNavigation_ThenItsBarIsTheSameAsOneOpenedFromTheBody',
    (t) async {
      for (final width in <double>[360, 1280]) {
        _window(t, width, 800);

        final fromBody = await _openForm(t, fromBar: false);
        final fromBar = await _openForm(t, fromBar: true);

        final reason = 'at $width';
        if (width < BifrostBreakpoints.medium) {
          expect(fromBar.$1, isNotNull, reason: 'a full-screen form, $reason');
        }
        expect(fromBar.$1, fromBody.$1, reason: 'the close icon, $reason');
        expect(fromBar.$2, fromBody.$2, reason: "the close icon's colour");
        expect(fromBar.$3, fromBody.$3, reason: 'the title, $reason');
        expect(fromBar.$4, fromBody.$4, reason: "the title's style, $reason");
      }
    },
  );

  testWidgets(
    'GivenAFooter_WhenTheShellIsDrawn_ThenItIsAPanelAcrossBothPanelsUnderThem',
    (t) async {
      _window(t, 1440, 900);
      await _pump(t, footer: const SizedBox(key: _footerKey, height: 72));

      final footer = _panelOf(t, find.byKey(_footerKey));
      final navigation = _panelOf(t, find.byKey(_navigationKey));
      final page = _panelOf(t, find.byKey(_bodyKey));
      expect(find.byType(BifrostPanel), findsNWidgets(3));
      expect(t.getRect(find.byKey(_footerKey)), footer);
      expect(footer.left, navigation.left);
      expect(footer.right, page.right);
      expect(footer.top - navigation.bottom, _gap);
      expect(footer.top - page.bottom, _gap);
      expect(footer.left, _gap);
      expect(1440 - footer.right, _gap);
      expect(900 - footer.bottom, _gap);
    },
  );

  testWidgets('GivenAFooter_WhenAToastIsShown_ThenItFloatsAboveTheFooter', (
    t,
  ) async {
    _window(t, 1440, 900);
    await _pump(t, footer: const SizedBox(key: _footerKey, height: 72));

    BifrostToast.show(t.element(find.byKey(_bodyKey)), 'Saved');
    await t.pumpAndSettle();

    final toast = t.getRect(
      find
          .descendant(
            of: find.byType(SnackBar),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(
      toast.bottom,
      lessThanOrEqualTo(_panelOf(t, find.byKey(_footerKey)).top),
    );
  });

  testWidgets(
    'GivenTheShellsWindowClass_WhenNavigationBrandBodyAndFooterReadIt_ThenAllFourSeeIt',
    (t) async {
      final seen = <String, BifrostWindowClass>{};
      Widget reader(String part, {Key? key}) => Builder(
        builder: (context) {
          seen[part] = context.bifrostWindowClass;
          return SizedBox(key: key, height: 40);
        },
      );

      for (final (width, given, expected)
          in <(double, BifrostWindowClass?, BifrostWindowClass)>[
            (1440, null, BifrostWindowClass.wide),
            (700, BifrostWindowClass.expanded, BifrostWindowClass.expanded),
          ]) {
        seen.clear();
        _window(t, width, 900);
        await _pump(
          t,
          windowClass: given,
          navigation: reader('navigation', key: _navigationKey),
          brand: reader('brand'),
          body: reader('body', key: _bodyKey),
          footer: reader('footer'),
        );

        expect(seen, <String, BifrostWindowClass>{
          'navigation': expected,
          'brand': expected,
          'body': expected,
          'footer': expected,
        }, reason: 'at $width');
      }
    },
  );

  testWidgets(
    'GivenAnAppsOwnNavigationInDarkOverALightSystem_WhenDrawn_ThenTheStatusBarStyleIsTheOneOverTheDarkGround',
    (t) async {
      const statusBar = 24.0;
      expect(t.platformDispatcher.platformBrightness, Brightness.light);
      for (final width in <double>[360, 1440]) {
        _window(
          t,
          width,
          800,
          padding: const FakeViewPadding(top: statusBar, bottom: 16),
        );
        await _pump(
          t,
          themeMode: ThemeMode.dark,
          appBar: AppBar(title: const Text('Page')),
        );

        final ground = BifrostColors.of(t.element(find.byKey(_bodyKey))).ground;
        expect(ThemeData.estimateBrightnessForColor(ground), Brightness.dark);
        final style = _statusBarStyle(t, statusBar);
        final reason = 'at $width';
        expect(style, isNotNull, reason: reason);
        expect(style!.statusBarColor, const Color(0x00000000), reason: reason);
        expect(style.statusBarIconBrightness, Brightness.light, reason: reason);
        expect(style.statusBarBrightness, Brightness.dark, reason: reason);
        expect(style.systemNavigationBarColor, isNull, reason: reason);
      }
    },
  );

  testWidgets('GivenANavigationWidthOfZero_WhenConstructed_ThenItAsserts', (
    t,
  ) async {
    var width = 0.0;
    expect(
      () => BifrostScaffold.withNavigation(
        navigation: const SizedBox(),
        navigationWidth: width,
        body: const SizedBox(),
      ),
      throwsAssertionError,
    );
    width = double.infinity;
    expect(
      () => BifrostScaffold.withNavigation(
        navigation: const SizedBox(),
        navigationWidth: width,
        body: const SizedBox(),
      ),
      throwsAssertionError,
    );
  });
}
