import 'dart:convert';
import 'dart:io';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/testing.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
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

Widget _app(
  Widget home, {
  double textScale = 1,
  double? letterSpacing,
  double? wordSpacing,
  ThemeData? theme,
}) => DefaultTabController(
  length: 2,
  child: MaterialApp(
    theme:
        theme ??
        BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: true),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale))
          .applyTextStyleOverrides(
            lineHeightScaleFactorOverride: null,
            letterSpacingOverride: letterSpacing,
            wordSpacingOverride: wordSpacing,
            paragraphSpacingOverride: null,
          ),
      child: child!,
    ),
    home: home,
  ),
);

Future<void> _pump(
  WidgetTester t,
  Widget home, {
  double textScale = 1,
  double? letterSpacing,
  double? wordSpacing,
  ThemeData? theme,
}) async {
  await t.pumpWidget(
    _app(
      home,
      textScale: textScale,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      theme: theme,
    ),
  );
  await t.pumpAndSettle();
}

/// Every field of [AppBar] that is a constructor argument, as the shell's
/// copy of an app's bar must carry it over.
final Map<String, Object? Function(AppBar)> _appBarArguments =
    <String, Object? Function(AppBar)>{
      'key': (b) => b.key,
      'leading': (b) => b.leading,
      'automaticallyImplyLeading': (b) => b.automaticallyImplyLeading,
      'title': (b) => b.title,
      'actions': (b) => b.actions,
      'automaticallyImplyActions': (b) => b.automaticallyImplyActions,
      'flexibleSpace': (b) => b.flexibleSpace,
      'bottom': (b) => b.bottom,
      'elevation': (b) => b.elevation,
      'scrolledUnderElevation': (b) => b.scrolledUnderElevation,
      'notificationPredicate': (b) => b.notificationPredicate,
      'shadowColor': (b) => b.shadowColor,
      'surfaceTintColor': (b) => b.surfaceTintColor,
      'shape': (b) => b.shape,
      'backgroundColor': (b) => b.backgroundColor,
      'foregroundColor': (b) => b.foregroundColor,
      'iconTheme': (b) => b.iconTheme,
      'actionsIconTheme': (b) => b.actionsIconTheme,
      'primary': (b) => b.primary,
      'centerTitle': (b) => b.centerTitle,
      'excludeHeaderSemantics': (b) => b.excludeHeaderSemantics,
      'titleSpacing': (b) => b.titleSpacing,
      'toolbarOpacity': (b) => b.toolbarOpacity,
      'bottomOpacity': (b) => b.bottomOpacity,
      'toolbarHeight': (b) => b.toolbarHeight,
      'leadingWidth': (b) => b.leadingWidth,
      'toolbarTextStyle': (b) => b.toolbarTextStyle,
      'titleTextStyle': (b) => b.titleTextStyle,
      'systemOverlayStyle': (b) => b.systemOverlayStyle,
      'forceMaterialTransparency': (b) => b.forceMaterialTransparency,
      'useDefaultSemanticsOrder': (b) => b.useDefaultSemanticsOrder,
      'clipBehavior': (b) => b.clipBehavior,
      'actionsPadding': (b) => b.actionsPadding,
      'animateColor': (b) => b.animateColor,
    };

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
  String title = 'Title',
}) async {
  await _pump(
    t,
    _shell(bar, screenOwnsBar: false, destinations: destinations),
    textScale: textScale,
  );
  final shell = _measure(t, title: title);
  await _pump(
    t,
    _shell(bar, screenOwnsBar: true, destinations: destinations),
    textScale: textScale,
  );

  return (_measure(t, title: title), shell);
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

  group('a display title that does not fit', () {
    setUpAll(loadBifrostFonts);

    // Widths in Geist, measured: 632 at 52, 487 at 40, 253 at 21.
    const twoFactor = 'Two-factor authentication';
    // 762 at 52, 586 at 40, 308 at 21.
    const installment = 'Record an installment purchase';
    // 1283 at 52, 987 at 40, 518 at 21.
    const household = 'Review every recurring commitment of the household';
    // 1013 at 21: too long even for the headline in a 1024 window.
    const tooLong =
        'Review every recurring commitment of the household budget for the '
        'whole year ahead and its categories';

    List<Widget> twoActions() => <Widget>[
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

    AppBar backBar(String title, {List<Widget>? actions}) => AppBar(
      leading: const BackButton(),
      title: Text(title),
      actions: actions,
    );

    Future<void> pumpBar(
      WidgetTester t,
      AppBar Function() bar, {
      bool screenOwnsBar = false,
      double textScale = 1,
      double? letterSpacing,
      double? wordSpacing,
      ThemeData? theme,
    }) => _pump(
      t,
      _shell(bar, screenOwnsBar: screenOwnsBar),
      textScale: textScale,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      theme: theme,
    );

    RenderParagraph title(WidgetTester t, String text) =>
        t.renderObject<RenderParagraph>(_inBar(find.text(text)));

    TextTheme textTheme(WidgetTester t) =>
        Theme.of(t.element(find.byType(BifrostScaffold))).textTheme;

    for (final screenOwnsBar in <bool>[false, true]) {
      final owner = screenOwnsBar ? 'AScreensBar' : 'TheShellsBar';

      testWidgets(
        'Given${owner}InA1024ExpandedWindowWithABackButton_WhenTheTitleIsTooWideAt52_ThenItIsDrawnWholeAt40',
        (t) async {
          _size(t, 1024, 768);
          await pumpBar(
            t,
            () => backBar(twoFactor),
            screenOwnsBar: screenOwnsBar,
          );

          expect(t.getRect(find.byType(AppBar).last).width, 728);
          final p = title(t, twoFactor);
          expect(p.didExceedMaxLines, isFalse);
          expect(p.text.style?.fontSize, BifrostTypeScale.displayMedium.size);
          expect(p.text.style, textTheme(t).displayMedium);
        },
      );
    }

    testWidgets(
      'GivenA1440WindowWithABackButton_WhenTheTitleFitsAt52_ThenItIsDrawnAt52AsBefore',
      (t) async {
        _size(t, 1440, 900);
        await pumpBar(t, () => backBar(twoFactor));

        expect(t.getRect(find.byType(AppBar).last).width, 1144);
        final p = title(t, twoFactor);
        expect(p.didExceedMaxLines, isFalse);
        expect(p.text.style, textTheme(t).displayLarge);
      },
    );

    testWidgets(
      'GivenA1024Window_WhenTheTitleFitsAtNeitherDisplaySize_ThenItIsTheHeadlineAndNotCut',
      (t) async {
        _size(t, 1024, 768);
        await pumpBar(t, () => backBar(household));

        final p = title(t, household);
        expect(p.didExceedMaxLines, isFalse);
        expect(p.text.style?.fontSize, BifrostTypeScale.headline.size);
        expect(p.text.style?.fontWeight, BifrostTypeScale.headline.weight);
        expect(
          p.text.style!.height! * p.text.style!.fontSize!,
          closeTo(BifrostTypeScale.headline.height, 0.001),
        );
      },
    );

    testWidgets(
      'GivenA1024Window_WhenTheTitleIsTooLongEvenForTheHeadline_ThenItIsOneHeadlineLineEndingInAnEllipsis',
      (t) async {
        _size(t, 1024, 768);
        await pumpBar(t, () => backBar(tooLong));

        final p = title(t, tooLong);
        expect(p.text.style?.fontSize, BifrostTypeScale.headline.size);
        expect(p.didExceedMaxLines, isTrue);
        expect(p.overflow, TextOverflow.ellipsis);
        expect(p.size.height, BifrostTypeScale.headline.height);
      },
    );

    testWidgets(
      'GivenAMediumWindow_WhenTheTitleIsTooWideAt40_ThenItStepsToTheHeadline',
      (t) async {
        _size(t, 768, 1024);
        await pumpBar(t, () => backBar(twoFactor));
        final fits = title(t, twoFactor);
        expect(fits.text.style, textTheme(t).displayMedium);
        expect(fits.didExceedMaxLines, isFalse);

        await pumpBar(t, () => backBar(installment));
        final stepped = title(t, installment);
        expect(stepped.text.style?.fontSize, BifrostTypeScale.headline.size);
        expect(stepped.didExceedMaxLines, isFalse);
      },
    );

    testWidgets(
      'GivenTwoActionsInA1104Window_WhenTheTitleFitsAt52WithoutThem_ThenItStepsTo40WithThem',
      (t) async {
        // Without actions the title has 680 of room, with them 96 less.
        _size(t, 1104, 800);
        await pumpBar(t, () => backBar(twoFactor));
        expect(
          title(t, twoFactor).text.style?.fontSize,
          BifrostTypeScale.displayExpanded.size,
        );

        await pumpBar(t, () => backBar(twoFactor, actions: twoActions()));
        final p = title(t, twoFactor);
        expect(p.text.style?.fontSize, BifrostTypeScale.displayMedium.size);
        expect(p.didExceedMaxLines, isFalse);
      },
    );

    for (final (width, height, size) in <(double, double, double)>[
      // 52 at 1.34 is 865 of 1016: it fits, though at 2.0 it would not.
      (1440, 900, BifrostTypeScale.displayExpanded.size),
      // 40 at 1.34 is 665 of 600: the headline, 349 at 1.34.
      (1024, 768, BifrostTypeScale.headline.size),
    ]) {
      testWidgets(
        'GivenATextScaleOf2At${width.round()}_WhenTheTitleIsMeasured_ThenItIsAtTheBarsClampAndNotCut',
        (t) async {
          _size(t, width, height);
          await pumpBar(t, () => backBar(twoFactor), textScale: 2);

          final p = title(t, twoFactor);
          expect(p.textScaler.scale(1), 1.34);
          expect(p.text.style?.fontSize, size);
          expect(p.didExceedMaxLines, isFalse);
        },
      );
    }

    testWidgets(
      'GivenAFadingToolbar_WhenTheTitleSteps_ThenItKeepsTheBarsFadedTitleColour',
      (t) async {
        _size(t, 1024, 768);
        AppBar faded(String text) => AppBar(
          leading: const BackButton(),
          title: Text(text),
          toolbarOpacity: 0.5,
        );
        await pumpBar(t, () => faded('Title'));
        final colour = title(t, 'Title').text.style?.color;
        expect(colour?.a, lessThan(1));

        await pumpBar(t, () => faded(twoFactor));
        final p = title(t, twoFactor);
        expect(p.text.style?.fontSize, BifrostTypeScale.displayMedium.size);
        expect(p.text.style?.color, colour);
      },
    );

    testWidgets(
      'GivenARichTextTitleOfTextSpans_WhenItIsTooWideAt52_ThenItStepsAsAPlainOneDoes',
      (t) async {
        _size(t, 1024, 768);
        await pumpBar(
          t,
          () => AppBar(
            leading: const BackButton(),
            title: const Text.rich(
              TextSpan(
                text: 'Two-factor ',
                children: <InlineSpan>[TextSpan(text: 'authentication')],
              ),
            ),
          ),
        );

        final p = title(t, twoFactor);
        expect(p.text.style?.fontSize, BifrostTypeScale.displayMedium.size);
        expect(p.didExceedMaxLines, isFalse);
      },
    );

    testWidgets(
      'GivenARichTextTitleHoldingAWidgetSpan_WhenItDoesNotFit_ThenItIsPassedThroughUntouched',
      (t) async {
        _size(t, 1024, 768);
        const own = Text.rich(
          TextSpan(
            text: twoFactor,
            children: <InlineSpan>[WidgetSpan(child: Icon(Icons.lock_outline))],
          ),
        );
        await pumpBar(t, () => AppBar(leading: const BackButton(), title: own));

        expect(t.widget<AppBar>(find.byType(AppBar).last).title, same(own));
      },
    );

    testWidgets(
      'GivenATitleThatIsNotAText_WhenItDoesNotFit_ThenItIsPassedThroughUntouched',
      (t) async {
        _size(t, 1024, 768);
        const own = Padding(padding: EdgeInsets.zero, child: Text(twoFactor));
        await pumpBar(t, () => AppBar(leading: const BackButton(), title: own));

        expect(t.widget<AppBar>(find.byType(AppBar).last).title, same(own));
        final p = title(t, twoFactor);
        expect(p.text.style, textTheme(t).displayLarge);
        expect(p.didExceedMaxLines, isTrue);
      },
    );

    testWidgets(
      'GivenABarWithItsOwnTitleTextStyle_WhenTheTitleDoesNotFit_ThenItKeepsThatStyleUntouched',
      (t) async {
        _size(t, 1024, 768);
        const own = Text(household);
        const style = TextStyle(fontSize: 30);
        await pumpBar(
          t,
          () => AppBar(
            leading: const BackButton(),
            title: own,
            titleTextStyle: style,
          ),
        );

        expect(t.widget<AppBar>(find.byType(AppBar).last).title, same(own));
        final p = title(t, household);
        expect(p.text.style?.fontSize, 30);
        expect(p.didExceedMaxLines, isTrue);
      },
    );

    testWidgets(
      'GivenAStepTitle_WhenComparedWithAFittingOne_ThenTheToolbarAndTheTitlesCentreAreTheSame',
      (t) async {
        _size(t, 1024, 768);
        ({Rect toolbar, Rect title, double contentTop}) measure(String text) =>
            (
              toolbar: t.getRect(_inBar(find.byType(NavigationToolbar))),
              title: t.getRect(_inBar(find.text(text))),
              contentTop: t.getRect(find.byKey(_contentKey).last).top,
            );
        await pumpBar(t, () => backBar('Title'));
        final fitting = measure('Title');

        for (final (text, size) in <(String, double)>[
          (twoFactor, BifrostTypeScale.displayMedium.size),
          (household, BifrostTypeScale.headline.size),
        ]) {
          await pumpBar(t, () => backBar(text));
          final stepped = measure(text);

          expect(title(t, text).text.style?.fontSize, size, reason: text);
          expect(stepped.toolbar, fitting.toolbar, reason: text);
          expect(stepped.toolbar.height, 96, reason: text);
          expect(
            stepped.title.center.dy,
            fitting.title.center.dy,
            reason: text,
          );
          expect(stepped.title.left, fitting.title.left, reason: text);
          expect(stepped.contentTop, fitting.contentTop, reason: text);
        }
      },
    );

    testWidgets(
      'GivenAStepTitle_WhenReadBySemantics_ThenItIsStillOneHeaderWithTheSameLabel',
      (t) async {
        final semantics = t.ensureSemantics();
        _size(t, 1024, 768);
        await pumpBar(t, () => backBar(twoFactor));

        expect(
          title(t, twoFactor).text.style?.fontSize,
          BifrostTypeScale.displayMedium.size,
        );
        final headers = find.semantics.byPredicate(
          (node) => node.getSemanticsData().flagsCollection.isHeader,
        );
        expect(headers, findsOne);
        expect(headers.evaluate().single.label, twoFactor);
        expect(find.semantics.byLabel(twoFactor), findsOne);
        semantics.dispose();
      },
    );

    testWidgets(
      'GivenAPinnedMaterialAppBar_WhenItsConstructorIsRead_ThenItsArgumentsAreTheOnesTheShellCopies',
      (t) async {
        // The package config pub writes for this package: a test isolate
        // cannot resolve a package: URI itself.
        final config = File('.dart_tool/package_config.json');
        expect(config.existsSync(), isTrue, reason: 'run from the package');
        final material =
            ((jsonDecode(config.readAsStringSync())
                        as Map<String, Object?>)['packages']!
                    as List<Object?>)
                .cast<Map<String, Object?>>()
                .singleWhere((p) => p['name'] == 'material_ui');
        final root = material['rootUri']! as String;
        final uri = config.absolute.uri
            .resolve(root.endsWith('/') ? root : '$root/')
            .resolve('${material['packageUri']}src/app_bar.dart');
        final source = File.fromUri(uri).readAsStringSync();
        final start = source.indexOf(RegExp(r'\n  (const )?AppBar\(\{'));
        expect(start, isNot(-1), reason: "AppBar's constructor is found");
        final end = source.indexOf('})', start);
        final arguments = RegExp(r'(?:this|super)\.(\w+)')
            .allMatches(source.substring(start, end))
            .map((m) => m.group(1)!)
            .toSet();

        expect(
          arguments,
          _appBarArguments.keys.toSet(),
          reason:
              "material_ui's AppBar constructor changed: re-read it and "
              'extend _copyAppBar in bifrost_scaffold.dart and '
              '_appBarArguments here to match',
        );
      },
    );

    for (final (name, letterSpacing, wordSpacing, text)
        in <(String, double?, double?, String)>[
          // 40 with 4 px letters is 627 of 600, though without it 487.
          ('ALetterSpacingOverride', 4, null, twoFactor),
          // 40 with 8 px words is 610 of 600, though without it 586.
          ('AWordSpacingOverride', null, 8, installment),
        ]) {
      testWidgets(
        'Given${name}At1024_WhenTheTitleIsMeasured_ThenItIsMeasuredAsDrawnAndNotCut',
        (t) async {
          _size(t, 1024, 768);
          await pumpBar(
            t,
            () => backBar(text),
            letterSpacing: letterSpacing,
            wordSpacing: wordSpacing,
          );

          final p = title(t, text);
          expect(p.text.style?.fontSize, BifrostTypeScale.headline.size);
          expect(p.didExceedMaxLines, isFalse);
        },
      );
    }

    testWidgets(
      'GivenAThemesTitleStyleThatInherits_WhenTheTitleStepsToIt_ThenItIsDrawnInTheBarsFamilyAtThatSize',
      (t) async {
        _size(t, 1024, 768);
        final base = BifrostTheme.light(
          accent: BifrostAccents.heimdall,
          touchTargets: true,
        );
        final theme = base.copyWith(
          appBarTheme: base.appBarTheme.copyWith(
            titleTextStyle: const TextStyle(fontSize: 18),
          ),
        );
        await pumpBar(t, () => backBar(household), theme: theme);

        final style = title(t, household).text.style!;
        expect(style.fontSize, 18);
        expect(style.fontFamily, textTheme(t).displayLarge!.fontFamily);
        expect(style.fontWeight, textTheme(t).displayLarge!.fontWeight);
        expect(title(t, household).didExceedMaxLines, isFalse);
      },
    );

    testWidgets(
      'GivenATitleWithTheDeprecatedTextScaleFactor_WhenItIsMeasured_ThenItIsAtThatFactorAndNotCut',
      (t) async {
        // 52 at 1.7 is 1075 of 1016; 40 at 1.7 is 827.
        _size(t, 1440, 900);
        await pumpBar(
          t,
          () => AppBar(
            leading: const BackButton(),
            // The deprecated factor is what is under test.
            // ignore: deprecated_member_use
            title: const Text(twoFactor, textScaleFactor: 1.7),
          ),
        );

        final p = title(t, twoFactor);
        expect(p.textScaler, const TextScaler.linear(1.7));
        expect(p.text.style?.fontSize, BifrostTypeScale.displayMedium.size);
        expect(p.didExceedMaxLines, isFalse);
      },
    );

    for (final (name, style) in <(String, TextStyle)>[
      ('ItsOwnFontSize', const TextStyle(fontSize: 30)),
      ('ACompleteStyle', const TextStyle(inherit: false, fontSize: 30)),
    ]) {
      testWidgets(
        'GivenATextTitleWith${name}_WhenItDoesNotFit_ThenItIsPassedThroughUntouched',
        (t) async {
          _size(t, 1024, 768);
          final own = Text(household, style: style);
          await pumpBar(
            t,
            () => AppBar(leading: const BackButton(), title: own),
          );

          expect(t.widget<AppBar>(find.byType(AppBar).last).title, same(own));
          expect(title(t, household).text.style?.fontSize, 30);
        },
      );
    }

    testWidgets(
      'GivenABarWithEveryArgumentSet_WhenTheShellRebuildsIt_ThenEveryArgumentIsCopied',
      (t) async {
        _size(t, 1440, 900);
        bool predicate(ScrollNotification _) => false;
        final original = AppBar(
          key: const ValueKey('bar'),
          leading: const BackButton(),
          automaticallyImplyLeading: false,
          title: const Text(twoFactor),
          actions: twoActions(),
          automaticallyImplyActions: false,
          flexibleSpace: const SizedBox(),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(8),
            child: SizedBox(height: 8),
          ),
          elevation: 2,
          scrolledUnderElevation: 3,
          notificationPredicate: predicate,
          shadowColor: const Color(0xFF000001),
          surfaceTintColor: const Color(0xFF000002),
          shape: const RoundedRectangleBorder(),
          backgroundColor: const Color(0xFF000003),
          foregroundColor: const Color(0xFF000004),
          iconTheme: const IconThemeData(size: 20),
          actionsIconTheme: const IconThemeData(size: 22),
          primary: false,
          centerTitle: true,
          excludeHeaderSemantics: true,
          titleSpacing: 4,
          toolbarOpacity: 0.5,
          bottomOpacity: 0.5,
          toolbarHeight: 80,
          leadingWidth: 40,
          toolbarTextStyle: const TextStyle(fontSize: 11),
          titleTextStyle: const TextStyle(fontSize: 13),
          systemOverlayStyle: SystemUiOverlayStyle.light,
          forceMaterialTransparency: true,
          useDefaultSemanticsOrder: false,
          clipBehavior: Clip.antiAlias,
          actionsPadding: const EdgeInsets.all(1),
          animateColor: true,
        );
        await pumpBar(t, () => original);

        final built = t.widget<AppBar>(find.byType(AppBar).last);
        expect(built, isNot(same(original)), reason: 'rebuilt');
        final defaults = AppBar();
        final fields = _appBarArguments;
        // Through equals: a function (the notification predicate) given to
        // expect directly would be taken for a predicate matcher.
        for (final MapEntry(key: name, value: field) in fields.entries) {
          expect(
            field(original),
            isNot(equals(field(defaults))),
            reason: '$name set',
          );
          expect(field(built), equals(field(original)), reason: name);
        }
        expect(built.preferredSize, original.preferredSize);
      },
    );

    for (final screenOwnsBar in <bool>[false, true]) {
      final owner = screenOwnsBar ? 'AScreensBar' : 'TheShellsBar';

      testWidgets(
        'Given${owner}AndAFocusedField_WhenTheWindowNarrowsAcrossTheStep_ThenTheBarTheTitleAndTheFieldKeepTheirState',
        (t) async {
          _size(t, 1439, 900);
          const field = ValueKey('field');
          Widget page() => Builder(
            builder: (context) {
              final bar = backBar(twoFactor);
              const body = Center(child: TextField(key: field));

              return BifrostScaffold(
                destinations: _destinations,
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                appBar: screenOwnsBar ? null : bar,
                body: screenOwnsBar
                    ? Builder(
                        builder: (context) => Scaffold(
                          appBar: bifrostPageBar(context, bar),
                          body: body,
                        ),
                      )
                    : body,
              );
            },
          );
          await _pump(t, page());
          await t.enterText(find.byKey(field), 'kept');
          await t.pump();
          expect(
            title(t, twoFactor).text.style?.fontSize,
            BifrostTypeScale.displayExpanded.size,
          );
          final barState = t.state(find.byType(AppBar).last);
          final titleElement = t.element(_inBar(find.text(twoFactor)));
          final fieldState = t.state<EditableTextState>(
            find.byType(EditableText),
          );

          _size(t, 1024, 900);
          await t.pumpAndSettle();

          expect(
            title(t, twoFactor).text.style?.fontSize,
            BifrostTypeScale.displayMedium.size,
          );
          expect(t.state(find.byType(AppBar).last), same(barState));
          expect(t.element(_inBar(find.text(twoFactor))), same(titleElement));
          final after = t.state<EditableTextState>(find.byType(EditableText));
          expect(after, same(fieldState));
          expect(after.textEditingValue.text, 'kept');
          expect(after.widget.focusNode.hasFocus, isTrue);
        },
      );
    }
  });

  group('a compact title that does not fit', () {
    setUpAll(loadBifrostFonts);

    // Widths at the headline (21 on 28), measured: 46, 174, 227, 266, 334.
    // At 360 the bar leaves its title 328 px, 280 beside a back button, 232
    // beside two actions and 184 beside both.
    const short = 'Title';
    const settings = 'Account settings';
    const monthly = 'Monthly commitments';
    const twoFactor = 'Two-factor authentication';
    const dotNet = 'Test .NET Projects with Coverage';
    // Four lines beside a back button.
    const household =
        'Review every recurring commitment of the household budget for the '
        'whole year ahead and its categories';
    final line = BifrostTypeScale.headline.height;

    List<Widget> twoActions() => <Widget>[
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

    AppBar backBar(
      Widget title, {
      List<Widget>? actions,
      double? toolbarHeight,
      TextStyle? titleTextStyle,
      bool tabs = false,
    }) => AppBar(
      leading: const BackButton(),
      title: title,
      actions: actions,
      toolbarHeight: toolbarHeight,
      titleTextStyle: titleTextStyle,
      bottom: tabs
          ? const TabBar(
              tabs: <Widget>[
                Tab(text: 'One'),
                Tab(text: 'Two'),
              ],
            )
          : null,
    );

    Future<void> pumpBar(
      WidgetTester t,
      AppBar Function() bar, {
      bool screenOwnsBar = false,
      double textScale = 1,
    }) => _pump(
      t,
      _shell(bar, screenOwnsBar: screenOwnsBar),
      textScale: textScale,
    );

    RenderParagraph paragraph(WidgetTester t, String text) =>
        t.renderObject<RenderParagraph>(_inBar(find.text(text)));

    Rect toolbar(WidgetTester t) =>
        t.getRect(_inBar(find.byType(NavigationToolbar)));

    double contentTop(WidgetTester t) =>
        t.getRect(find.byKey(_contentKey).last).top;

    /// The height of one line of the bar's title at [textScale], clamped as
    /// AppBar clamps it.
    double oneLine(WidgetTester t, double textScale) {
      final painter = TextPainter(
        text: TextSpan(
          text: short,
          style: Theme.of(t.element(find.byType(AppBar).last))
              .appBarTheme
              .titleTextStyle,
        ),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.linear(textScale).clamp(maxScaleFactor: 1.34),
      )..layout();
      final height = painter.height;
      painter.dispose();

      return height;
    }

    /// The title's rect is inside the toolbar's.
    void expectInside(WidgetTester t, String text) {
      final bar = toolbar(t);
      final title = t.getRect(_inBar(find.text(text)));
      expect(title.top, greaterThanOrEqualTo(bar.top), reason: 'top');
      expect(title.bottom, lessThanOrEqualTo(bar.bottom), reason: 'bottom');
      expect(title.left, greaterThanOrEqualTo(bar.left), reason: 'left');
      expect(title.right, lessThanOrEqualTo(bar.right), reason: 'right');
    }

    for (final screenOwnsBar in <bool>[false, true]) {
      final owner = screenOwnsBar ? 'AScreensBar' : 'TheShellsBar';

      testWidgets(
        'Given${owner}At360WithABackButton_WhenTheTitleNeedsTwoLines_ThenBothAreInsideA56Bar',
        (t) async {
          _size(t, 360, 760);
          await pumpBar(
            t,
            () => backBar(const Text(dotNet)),
            screenOwnsBar: screenOwnsBar,
          );

          final p = paragraph(t, dotNet);
          expect(p.didExceedMaxLines, isFalse, reason: 'no ellipsis');
          expect(p.size.height, 2 * line);
          expect(toolbar(t).height, kToolbarHeight);
          expectInside(t, dotNet);
          expect(contentTop(t), toolbar(t).bottom);
        },
      );

      testWidgets(
        'Given${owner}At360WithABackButton_WhenTheTitleNeedsFourLines_ThenItIsTwoEndingInAnEllipsis',
        (t) async {
          _size(t, 360, 760);
          await pumpBar(
            t,
            () => backBar(const Text(household)),
            screenOwnsBar: screenOwnsBar,
          );

          final p = paragraph(t, household);
          expect(p.didExceedMaxLines, isTrue);
          expect(p.overflow, TextOverflow.ellipsis);
          expect(p.size.height, 2 * line);
          expect(toolbar(t).height, kToolbarHeight);
          expectInside(t, household);
        },
      );

      for (final textScale in <double>[1, 1.3, 2]) {
        testWidgets(
          'Given${owner}At360AndText${textScale}x_WhenTheTitleFitsOneLine_ThenTheBarAndTitleAreAsBefore',
          (t) async {
            _size(t, 360, 760);
            await pumpBar(
              t,
              () => backBar(const Text(short), actions: twoActions()),
              screenOwnsBar: screenOwnsBar,
              textScale: textScale,
            );

            final scaled = oneLine(t, textScale);
            final title = t.getRect(_inBar(find.text(short)));
            expect(toolbar(t), const Rect.fromLTRB(4, 0, 356, kToolbarHeight));
            expect(title.left, 64);
            expect(title.height, closeTo(scaled, 0.001));
            expect(title.center.dy, closeTo(kToolbarHeight / 2, 0.001));
            expect(paragraph(t, short).didExceedMaxLines, isFalse);
            expect(contentTop(t), kToolbarHeight);
          },
        );
      }

      for (final textScale in <double>[1.3, 2]) {
        testWidgets(
          'Given${owner}At360AndText${textScale}x_WhenTheTitleWrapsOntoTwoLines_ThenTheBarGrowsByWhatTheyNeed',
          (t) async {
            _size(t, 360, 760);
            await pumpBar(
              t,
              () => backBar(
                const Text(twoFactor),
                actions: <Widget>[],
                tabs: true,
              ),
              screenOwnsBar: screenOwnsBar,
              textScale: textScale,
            );

            expect(t.takeException(), isNull);
            final lines = 2 * oneLine(t, textScale);
            final p = paragraph(t, twoFactor);
            expect(p.didExceedMaxLines, isFalse, reason: 'no ellipsis');
            expect(p.size.height, closeTo(lines, 0.001));
            final bar = toolbar(t);
            expect(bar.height, closeTo(lines, 0.001));
            expectInside(t, twoFactor);
            final back = t.getRect(_inBar(find.byType(BackButton)));
            expect(back.center.dy, closeTo(bar.center.dy, 0.001));
            final tabs = t.getRect(_inBar(find.byType(TabBar)));
            expect(tabs.top, bar.bottom, reason: 'the tabs under the row');
            expect(contentTop(t), tabs.bottom);
          },
        );
      }

      testWidgets(
        'Given${owner}At360AndText2xWithTwoActions_WhenTheTitleFitsBesideTheBackButtonAlone_ThenItWrapsAndTheBarGrows',
        (t) async {
          _size(t, 360, 760);
          // 233 at 1.34: one line in 280, two in 184.
          await pumpBar(
            t,
            () => backBar(const Text(settings)),
            screenOwnsBar: screenOwnsBar,
            textScale: 2,
          );
          expect(
            paragraph(t, settings).size.height,
            closeTo(oneLine(t, 2), 1e-3),
          );
          expect(toolbar(t).height, kToolbarHeight);

          await pumpBar(
            t,
            () => backBar(const Text(settings), actions: twoActions()),
            screenOwnsBar: screenOwnsBar,
            textScale: 2,
          );
          final p = paragraph(t, settings);
          expect(p.didExceedMaxLines, isFalse);
          expect(p.size.height, closeTo(2 * oneLine(t, 2), 0.001));
          final bar = toolbar(t);
          expect(bar.height, closeTo(2 * oneLine(t, 2), 0.001));
          expectInside(t, settings);
          final more = t.getRect(_inBar(find.byIcon(Icons.more_vert)));
          expect(more.center.dy, closeTo(bar.center.dy, 0.001));
          expect(contentTop(t), bar.bottom);
        },
      );

      testWidgets(
        'Given${owner}OnAPushedRouteAt360AndText2x_WhenTheBackButtonIsImplied_ThenItsRoomIsMeasuredAndTheBarGrows',
        (t) async {
          _size(t, 360, 760);
          // 304 at 1.34: one line in 328, two in 280.
          AppBar bar() => AppBar(title: const Text(monthly));
          await pumpBar(t, bar, screenOwnsBar: screenOwnsBar, textScale: 2);
          expect(toolbar(t).height, kToolbarHeight, reason: 'the root route');
          expect(paragraph(t, monthly).didExceedMaxLines, isFalse);

          t
              .state<NavigatorState>(find.byType(Navigator))
              .push(
                MaterialPageRoute<void>(
                  builder: (_) => _shell(bar, screenOwnsBar: screenOwnsBar),
                ),
              );
          await t.pumpAndSettle();

          expect(_inBar(find.byType(BackButton)), findsOne);
          final p = paragraph(t, monthly);
          expect(p.didExceedMaxLines, isFalse);
          expect(p.size.height, closeTo(2 * oneLine(t, 2), 0.001));
          expect(toolbar(t).height, closeTo(2 * oneLine(t, 2), 0.001));
          expectInside(t, monthly);
        },
      );
    }

    for (final textScale in <double>[1, 2]) {
      testWidgets(
        'GivenTheStockShellsBarAndAScreensAt360AndText${textScale}x_WhenTheTitleWraps_ThenTheyAreTheSame',
        (t) async {
          _size(t, 360, 760);
          final (screen, shell) = await _both(
            t,
            () => _bar(title: dotNet),
            textScale: textScale,
            title: dotNet,
          );

          expect(paragraph(t, dotNet).maxLines, 2);
          expect(shell.title.height, greaterThan(line * textScale));
          expect(shell.contentTop, shell.toolbar.bottom);
          _expectSame(screen, shell);
        },
      );
    }

    testWidgets(
      'GivenAShortLandscapeWindow_WhenTheTitleIsTooLongForOneLine_ThenItWrapsInTheStandardForm',
      (t) async {
        // 644 px of room in the panel beside the rail: two lines hold it.
        _size(t, 844, 390);
        await pumpBar(t, () => backBar(const Text(household)));

        final p = paragraph(t, household);
        expect(p.text.style?.fontSize, BifrostTypeScale.headline.size);
        expect(p.didExceedMaxLines, isFalse);
        expect(p.size.height, 2 * line);
        expect(toolbar(t).height, kToolbarHeight);
        expectInside(t, household);
      },
    );

    for (final (name, bar, dependsOnRoute)
        in <(String, AppBar Function(), bool)>[
          (
            'AnExplicitLeading',
            () => AppBar(leading: const BackButton(), title: const Text(short)),
            false,
          ),
          (
            'NoImpliedLeading',
            () => AppBar(
              automaticallyImplyLeading: false,
              title: const Text(short),
            ),
            false,
          ),
          // The probe's control: an implied back button is read from the route.
          ('AnImpliedLeading', () => AppBar(title: const Text(short)), true),
        ]) {
      testWidgets(
        'GivenABarWith${name}At360_WhenARouteIsPushedAboveIt_ThenItsCaller${dependsOnRoute ? 'IsRebuilt' : 'IsNotRebuilt'}',
        (t) async {
          _size(t, 360, 760);
          var builds = 0;
          await _pump(
            t,
            Builder(
              builder: (context) {
                builds++;

                return Scaffold(
                  appBar: bifrostPageBar(context, bar()),
                  body: const SizedBox.expand(key: _contentKey),
                );
              },
            ),
          );
          final before = builds;

          t
              .state<NavigatorState>(find.byType(Navigator))
              .push(
                MaterialPageRoute<void>(builder: (_) => const Placeholder()),
              );
          await t.pumpAndSettle();

          expect(builds > before, dependsOnRoute);
        },
      );
    }

    testWidgets(
      'GivenActionsNarrowerThanATargetAtText2x_WhenTheTitleFitsOneLine_ThenTheBarGrowsForTwoAndTheTitleIsOneLineInside',
      (t) async {
        // The estimate counts 48 px per action, 184 px of room, where the
        // title has 248: 233 px at 1.34 fit one line in the bar it grew.
        _size(t, 360, 760);
        await pumpBar(
          t,
          () => backBar(
            const Text(settings),
            actions: const <Widget>[
              SizedBox(width: 8),
              SizedBox.square(dimension: 24, child: CircleAvatar()),
            ],
          ),
          textScale: 2,
        );

        expect(t.takeException(), isNull);
        final p = paragraph(t, settings);
        expect(p.didExceedMaxLines, isFalse);
        expect(p.size.height, closeTo(oneLine(t, 2), 0.001));
        expect(toolbar(t).height, closeTo(2 * oneLine(t, 2), 0.001));
        expectInside(t, settings);
        expect(contentTop(t), toolbar(t).bottom);
      },
    );

    testWidgets(
      'GivenABarNarrowerThanTheWindowAtText2x_WhenItsTwoLinesWouldNotFitTheBar_ThenTheTitleIsOneLineCutAsBefore',
      (t) async {
        // The bar is measured before layout from the window (748 px of room
        // at 844), but drawn in the panel beside the rail (644): one line
        // there at 1.34 times, about 700 px, the bar does not hold two of.
        const review = 'Review every recurring commitment of the household';
        _size(t, 844, 390);
        await pumpBar(t, () => backBar(const Text(review)), textScale: 2);

        expect(t.takeException(), isNull);
        final p = paragraph(t, review);
        expect(p.didExceedMaxLines, isTrue);
        expect(p.size.height, closeTo(oneLine(t, 2), 0.001));
        expect(toolbar(t).height, kToolbarHeight);
        expectInside(t, review);
      },
    );

    testWidgets(
      'GivenAMediumWindow_WhenTheTitleIsTooLongEvenForTheHeadline_ThenItIsStillOneLineCutInA96Bar',
      (t) async {
        _size(t, 768, 1024);
        await pumpBar(t, () => backBar(const Text(household)));

        final p = paragraph(t, household);
        expect(p.text.style?.fontSize, BifrostTypeScale.headline.size);
        expect(p.didExceedMaxLines, isTrue);
        expect(p.size.height, line);
        expect(toolbar(t).height, 96);
      },
    );

    testWidgets(
      'GivenAWrappedTitle_WhenReadBySemantics_ThenItIsOneHeaderWithTheWholeLabel',
      (t) async {
        final semantics = t.ensureSemantics();
        _size(t, 360, 760);
        await pumpBar(t, () => backBar(const Text(household)));

        expect(paragraph(t, household).size.height, 2 * line);
        final headers = find.semantics.byPredicate(
          (node) => node.getSemanticsData().flagsCollection.isHeader,
        );
        expect(headers, findsOne);
        expect(headers.evaluate().single.label, household);
        semantics.dispose();
      },
    );

    final exclusions = <(String, AppBar Function())>[
      (
        'ATitleThatIsNotAText',
        () => backBar(
          const Padding(padding: EdgeInsets.zero, child: Text(household)),
        ),
      ),
      (
        'ARichTitleHoldingAWidgetSpan',
        () => backBar(
          const Text.rich(
            TextSpan(
              text: household,
              children: <InlineSpan>[
                WidgetSpan(child: Icon(Icons.lock_outline)),
              ],
            ),
          ),
        ),
      ),
      (
        'ATextWithItsOwnFontSize',
        () => backBar(const Text(household, style: TextStyle(fontSize: 18))),
      ),
      (
        'ATextWhoseStyleDoesNotInherit',
        () => backBar(
          const Text(
            household,
            style: TextStyle(inherit: false, fontSize: 21, height: 28 / 21),
          ),
        ),
      ),
      (
        'ATextWithItsOwnMaxLines',
        () => backBar(const Text(household, maxLines: 1)),
      ),
      (
        'ATextWithItsOwnOverflow',
        () => backBar(const Text(household, overflow: TextOverflow.fade)),
      ),
      (
        'ATextWithItsOwnSoftWrap',
        () => backBar(const Text(household, softWrap: false)),
      ),
      (
        'ABarWithItsOwnToolbarHeight',
        () => backBar(const Text(household), toolbarHeight: 64),
      ),
      (
        'ABarWithItsOwnTitleTextStyle',
        () => backBar(
          const Text(household),
          titleTextStyle: const TextStyle(fontSize: 21),
        ),
      ),
    ];
    for (final (name, bar) in exclusions) {
      testWidgets(
        'Given${name}At360_WhenItIsTooLongForOneLine_ThenItIsLeftAsBefore',
        (t) async {
          _size(t, 360, 760);
          final given = bar();
          await pumpBar(t, () => given, textScale: 2);

          final built = t.widget<AppBar>(find.byType(AppBar).last);
          expect(built.title, same(given.title));
          expect(built.toolbarHeight, given.toolbarHeight);
          expect(toolbar(t).height, given.toolbarHeight ?? kToolbarHeight);
          expect(
            find.descendant(
              of: _inBar(find.byType(NavigationToolbar)),
              matching: find.byWidgetPredicate(
                (w) => w is DefaultTextStyle && w.maxLines == 2,
              ),
            ),
            findsNothing,
          );
        },
      );
    }
  });
}
