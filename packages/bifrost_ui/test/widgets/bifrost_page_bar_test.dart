import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A window the page bar is compared in: the gallery's three sizes and a
/// short one, where the shell keeps the standard form.
typedef _Window = ({String name, double width, double height});

const List<_Window> _windows = <_Window>[
  (name: 'Compact360By760', width: 360, height: 760),
  (name: 'Medium768By1024', width: 768, height: 1024),
  (name: 'Wide1440By900', width: 1440, height: 900),
  (name: 'Short1440By500', width: 1440, height: 500),
];

const List<BifrostDestination> _destinations = <BifrostDestination>[
  BifrostDestination(icon: Icons.circle_outlined, label: 'One'),
  BifrostDestination(icon: Icons.square_outlined, label: 'Two'),
  BifrostDestination(icon: Icons.star_outline, label: 'Three'),
];

const Key _contentKey = ValueKey('content');

void _size(
  WidgetTester t,
  double width,
  double height, {
  FakeViewPadding padding = FakeViewPadding.zero,
  FakeViewPadding viewInsets = FakeViewPadding.zero,
}) {
  t.view.physicalSize = Size(width, height);
  t.view.devicePixelRatio = 1;
  t.view.padding = padding;
  t.view.viewInsets = viewInsets;
  addTearDown(t.view.reset);
}

AppBar _bar({
  String title = 'Title',
  double? toolbarHeight,
  bool tabs = false,
}) => AppBar(
  title: Text(title),
  toolbarHeight: toolbarHeight,
  actions: <Widget>[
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
  ],
  bottom: tabs
      ? const TabBar(
          tabs: <Widget>[
            Tab(text: 'One'),
            Tab(text: 'Two'),
          ],
        )
      : null,
);

/// A shell around [bar] and its content: the shell's own `appBar:`, or, when
/// [screenOwnsBar], a screen's [Scaffold] in the shell's body whose bar is
/// [bifrostPageBar] of the same [AppBar].
Widget _shell(
  AppBar Function() bar, {
  required bool screenOwnsBar,
  List<BifrostDestination> destinations = _destinations,
}) {
  const content = SizedBox.expand(key: _contentKey);

  return BifrostScaffold(
    destinations: destinations,
    selectedIndex: 0,
    onDestinationSelected: (_) {},
    appBar: screenOwnsBar ? null : bar(),
    body: screenOwnsBar
        ? Builder(
            builder: (context) =>
                Scaffold(appBar: bifrostPageBar(context, bar()), body: content),
          )
        : content,
  );
}

Widget _app(Widget home, {double textScale = 1}) => DefaultTabController(
  length: 2,
  child: MaterialApp(
    theme: BifrostTheme.light(
      accent: BifrostAccents.heimdall,
      touchTargets: true,
    ),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: home,
  ),
);

Future<void> _pump(WidgetTester t, Widget home, {double textScale = 1}) async {
  await t.pumpWidget(_app(home, textScale: textScale));
  await t.pumpAndSettle();
}

Finder _inBar(Finder f) =>
    find.descendant(of: find.byType(AppBar).last, matching: f);

/// Where the bar puts what the user sees: the toolbar row, the title, its
/// style, the leading and last action's glyphs and buttons, a tab bar, and
/// the top of the page's content.
typedef _Metrics = ({
  Rect toolbar,
  Rect title,
  TextStyle? titleStyle,
  Rect? leadingGlyph,
  Rect? leadingButton,
  Rect lastGlyph,
  Rect lastButton,
  Rect? tabs,
  double contentTop,
});

_Metrics _measure(WidgetTester t, {String title = 'Title'}) {
  Rect? maybe(Finder f) => f.evaluate().isEmpty ? null : t.getRect(f);
  final back = _inBar(find.byIcon(Icons.arrow_back));

  return (
    toolbar: t.getRect(_inBar(find.byType(NavigationToolbar))),
    title: t.getRect(_inBar(find.text(title))),
    titleStyle: t
        .renderObject<RenderParagraph>(_inBar(find.text(title)))
        .text
        .style,
    leadingGlyph: maybe(back),
    leadingButton: maybe(
      find.ancestor(of: back, matching: find.byType(IconButton)),
    ),
    lastGlyph: t.getRect(_inBar(find.byIcon(Icons.more_vert))),
    lastButton: t.getRect(
      find.ancestor(
        of: _inBar(find.byIcon(Icons.more_vert)),
        matching: find.byType(IconButton),
      ),
    ),
    tabs: maybe(_inBar(find.byType(TabBar))),
    contentTop: t.getRect(find.byKey(_contentKey).last).top,
  );
}

void _expectSame(_Metrics screen, _Metrics shell) {
  expect(screen.toolbar, shell.toolbar, reason: 'toolbar');
  expect(screen.title, shell.title, reason: 'title');
  expect(screen.titleStyle, shell.titleStyle, reason: 'title style');
  expect(screen.leadingGlyph, shell.leadingGlyph, reason: 'leading glyph');
  expect(screen.leadingButton, shell.leadingButton, reason: 'leading button');
  expect(screen.lastGlyph, shell.lastGlyph, reason: 'last glyph');
  expect(screen.lastButton, shell.lastButton, reason: 'last button');
  expect(screen.tabs, shell.tabs, reason: 'tab bar');
  expect(screen.contentTop, shell.contentTop, reason: 'content top');
}

/// Measures the shell drawing [bar] itself, then a screen owning it.
Future<(_Metrics, _Metrics)> _both(
  WidgetTester t,
  AppBar Function() bar, {
  double textScale = 1,
  List<BifrostDestination> destinations = _destinations,
}) async {
  await _pump(
    t,
    _shell(bar, screenOwnsBar: false, destinations: destinations),
    textScale: textScale,
  );
  final shell = _measure(t);
  await _pump(
    t,
    _shell(bar, screenOwnsBar: true, destinations: destinations),
    textScale: textScale,
  );

  return (_measure(t), shell);
}

void main() {
  for (final w in _windows) {
    group(w.name, () {
      testWidgets(
        'GivenAScreenThatOwnsItsBarInTheShellsBody_WhenRendered_ThenItsBarIsTheShells',
        (t) async {
          _size(t, w.width, w.height);
          final (screen, shell) = await _both(t, _bar);

          _expectSame(screen, shell);
        },
      );

      testWidgets(
        'GivenAPushedScreenThatOwnsItsBar_WhenTheBackButtonIsImplied_ThenItIsWhereTheShellPutsIt',
        (t) async {
          _size(t, w.width, w.height);
          Future<_Metrics> pushed({required bool screenOwnsBar}) async {
            await _pump(t, _shell(_bar, screenOwnsBar: false));
            t
                .state<NavigatorState>(find.byType(Navigator))
                .push(
                  MaterialPageRoute<void>(
                    builder: (_) => _shell(
                      () => _bar(title: 'Detail'),
                      screenOwnsBar: screenOwnsBar,
                    ),
                  ),
                );
            await t.pumpAndSettle();

            return _measure(t, title: 'Detail');
          }

          final shell = await pushed(screenOwnsBar: false);
          // A fresh tree, so that the second route is not the first's.
          await t.pumpWidget(const SizedBox());
          final screen = await pushed(screenOwnsBar: true);

          expect(shell.leadingGlyph, isNotNull);
          _expectSame(screen, shell);
        },
      );

      testWidgets(
        'GivenAScreenBarWithItsOwn72ToolbarAndTabs_WhenRendered_ThenItKeepsThemAsTheShellDoes',
        (t) async {
          _size(t, w.width, w.height);
          final (screen, shell) = await _both(
            t,
            () => _bar(toolbarHeight: 72, tabs: true),
          );

          expect(screen.toolbar.height, 72);
          expect(screen.tabs, isNotNull);
          _expectSame(screen, shell);
        },
      );
    });
  }

  for (final (width, height) in <(double, double)>[(360, 760), (1440, 900)]) {
    testWidgets(
      'GivenANavigatorAsTheShellsBodyAt${width.round()}_WhenAScreenIsPushedInsideIt_ThenItsImpliedBackButtonAndBarAreWhereTheShellPutsThem',
      (t) async {
        _size(t, width, height);
        // The shell's own bar on a pushed route: the reference.
        await _pump(t, _shell(_bar, screenOwnsBar: false));
        t
            .state<NavigatorState>(find.byType(Navigator))
            .push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    _shell(() => _bar(title: 'Detail'), screenOwnsBar: false),
              ),
            );
        await t.pumpAndSettle();
        final shell = _measure(t, title: 'Detail');

        // The consumer's shape: the shell's body is a navigator, each screen
        // a Scaffold of its own, the detail pushed inside it.
        const inner = ValueKey('inner');
        Widget screen(String title) => Builder(
          builder: (context) => Scaffold(
            appBar: bifrostPageBar(context, _bar(title: title)),
            body: const SizedBox.expand(key: _contentKey),
          ),
        );
        await t.pumpWidget(const SizedBox());
        await _pump(
          t,
          BifrostScaffold(
            destinations: _destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: Navigator(
              key: inner,
              onGenerateRoute: (_) =>
                  MaterialPageRoute<void>(builder: (_) => screen('Title')),
            ),
          ),
        );
        t
            .state<NavigatorState>(find.byKey(inner))
            .push(MaterialPageRoute<void>(builder: (_) => screen('Detail')));
        await t.pumpAndSettle();

        expect(shell.leadingGlyph, isNotNull);
        _expectSame(_measure(t, title: 'Detail'), shell);
      },
    );
  }

  group('safe-area insets', () {
    const notch = FakeViewPadding(left: 44, top: 24, right: 44, bottom: 20);

    for (final (width, height) in <(double, double)>[
      (560, 390),
      (844, 390),
      (360, 760),
      (1440, 900),
    ]) {
      testWidgets(
        'GivenANotchedWindow${width.round()}By${height.round()}_WhenAScreenOwnsItsBar_ThenTheInsetsAreCountedOnceAsInTheShell',
        (t) async {
          _size(t, width, height, padding: notch);
          final (screen, shell) = await _both(t, _bar);

          expect(screen.title.left, greaterThanOrEqualTo(44 + 16));
          _expectSame(screen, shell);
        },
      );
    }

    testWidgets(
      'GivenANotchedCompactWindowAndOneDestination_WhenAScreenOwnsItsBar_ThenTheInsetsAreCountedOnce',
      (t) async {
        _size(t, 560, 390, padding: notch);
        final (screen, shell) = await _both(
          t,
          _bar,
          destinations: _destinations.take(1).toList(),
        );

        _expectSame(screen, shell);
      },
    );
  });

  testWidgets(
    'GivenATallMediumWindowWithTheKeyboardUp_WhenAScreenOwnsItsBar_ThenItTakesTheShortFormAsTheShellDoes',
    (t) async {
      // 1024 less a 600 keyboard leaves 424, under the 480 of a short window.
      _size(t, 768, 1024, viewInsets: const FakeViewPadding(bottom: 600));
      final (screen, shell) = await _both(t, _bar);

      expect(
        shell.titleStyle?.fontSize,
        BifrostTypeScale.headline.size,
        reason: 'the shell keeps the standard form',
      );
      _expectSame(screen, shell);
    },
  );

  for (final width in <double>[800, 1200]) {
    testWidgets(
      'GivenA200PercentTextScaleAt${width.toInt()}_WhenAScreenOwnsItsBar_ThenTheDisplayTitleIsInsideTheToolbar',
      (t) async {
        _size(t, width, 800);
        final (screen, shell) = await _both(t, _bar, textScale: 2);

        expect(screen.toolbar.height, greaterThan(96));
        expect(screen.title.top, greaterThanOrEqualTo(screen.toolbar.top));
        expect(screen.title.bottom, lessThanOrEqualTo(screen.toolbar.bottom));
        _expectSame(screen, shell);
      },
    );
  }

  testWidgets(
    'GivenThePageBarAsTheShellsOwnAppBar_WhenRendered_ThenItIsLinedUpOnce',
    (t) async {
      _size(t, 1440, 900);
      await _pump(t, _shell(_bar, screenOwnsBar: false));
      final shell = _measure(t);
      await _pump(
        t,
        Builder(
          builder: (context) => BifrostScaffold(
            destinations: _destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            appBar: bifrostPageBar(context, _bar()),
            body: const SizedBox.expand(key: _contentKey),
          ),
        ),
      );

      _expectSame(_measure(t), shell);
    },
  );

  group('outside a shell', () {
    for (final (width, inset, height) in <(double, double, double)>[
      (360, 16, kToolbarHeight),
      (1440, 40, 96),
    ]) {
      testWidgets(
        'GivenABareMaterialAppAt${width.round()}_WhenAScreenOwnsItsBar_ThenItLaysOutOnThePageInsetOfTheWidth',
        (t) async {
          _size(t, width, 900);
          await _pump(
            t,
            Builder(
              builder: (context) => Scaffold(
                appBar: bifrostPageBar(context, _bar()),
                body: const SizedBox.expand(key: _contentKey),
              ),
            ),
          );

          expect(t.takeException(), isNull);
          final bar = _measure(t);
          expect(bar.title.left, inset);
          expect(width - bar.lastGlyph.right, inset);
          expect(bar.toolbar.height, height);
          expect(bar.contentTop, bar.toolbar.bottom);
        },
      );
    }
  });
}
