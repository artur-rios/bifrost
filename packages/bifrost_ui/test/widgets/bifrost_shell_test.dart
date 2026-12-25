import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/testing.dart';
import 'package:flutter/rendering.dart'
    show RenderParagraph, RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _boundary = ValueKey('boundary');

const _pilotLabels = [
  'Home',
  'Users',
  'Scopes',
  'Applications',
  'Audit log',
  'Erasure requests',
  'System settings',
  'Profile',
];

List<BifrostDestination> _destinations(int count) => [
  for (var i = 0; i < count; i++)
    BifrostDestination(icon: Icons.circle_outlined, label: 'Item $i'),
];

List<BifrostDestination> _pilot() => [
  for (final label in _pilotLabels)
    BifrostDestination(icon: Icons.circle_outlined, label: label),
];

void _size(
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

Future<void> _pump(
  WidgetTester t, {
  required List<BifrostDestination> destinations,
  Widget body = const Text('content'),
  PreferredSizeWidget? appBar,
  Widget? brand,
  BifrostWindowClass? windowClass,
  ThemeData? theme,
  double textScale = 1,
}) async {
  await t.pumpWidget(
    RepaintBoundary(
      key: _boundary,
      child: MaterialApp(
        theme:
            theme ??
            BifrostTheme.light(
              accent: BifrostAccents.heimdall,
              touchTargets: true,
            ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: BifrostScaffold(
          destinations: destinations,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          appBar: appBar,
          brand: brand,
          windowClass: windowClass,
          body: body,
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

/// The colour the app paints at [at], read from the rendered image.
Future<Color> _pixel(WidgetTester t, Offset at) async {
  final boundary = t.renderObject<RenderRepaintBoundary>(find.byKey(_boundary));
  final image = (await t.runAsync(boundary.toImage))!;
  final bytes = (await t.runAsync(image.toByteData))!;
  final i = (at.dy.floor() * image.width + at.dx.floor()) * 4;
  final color = Color.fromARGB(
    bytes.getUint8(i + 3),
    bytes.getUint8(i),
    bytes.getUint8(i + 1),
    bytes.getUint8(i + 2),
  );
  image.dispose();
  return color;
}

String _hex(Color c) => c.toARGB32().toRadixString(16);

void main() {
  group('the line above the bottom bar', () {
    for (final dark in [false, true]) {
      testWidgets(
        'GivenCompactWidth_WhenRendered${dark ? 'Dark' : 'Light'}_ThenALineOfBorderIsPaintedOnTheBarTop',
        (t) async {
          _size(t, 400);
          final theme = dark
              ? BifrostTheme.dark(accent: BifrostAccents.heimdall)
              : BifrostTheme.light(accent: BifrostAccents.heimdall);
          await _pump(t, destinations: _destinations(3), theme: theme);
          final colors = theme.extension<BifrostColors>()!;
          final bar = t.getRect(find.byType(NavigationBar));

          expect(
            _hex(await _pixel(t, Offset(2, bar.top))),
            _hex(colors.border),
          );
          expect(
            _hex(await _pixel(t, Offset(2, bar.top + 2))),
            _hex(colors.background),
          );
        },
      );
    }
  });

  group('one destination', () {
    for (final width in [800.0, 1440.0]) {
      testWidgets(
        'GivenOneDestinationAt${width.toInt()}_WhenRendered_ThenTheStageLayoutStaysWithoutARail',
        (t) async {
          _size(t, width);
          await _pump(
            t,
            destinations: _destinations(1),
            appBar: AppBar(title: const Text('Title')),
          );

          expect(find.byType(NavigationRail), findsNothing);
          expect(find.byType(NavigationBar), findsNothing);
          expect(find.byType(BifrostPanel), findsOneWidget);
          final colors = BifrostColors.of(t.element(find.text('content')));
          expect(
            t.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
            colors.ground,
          );
          expect(t.getSize(find.byType(AppBar)).height, 96);
          final title = t.renderObject<RenderParagraph>(find.text('Title'));
          expect(title.text.style!.fontSize, width == 800 ? 40 : 52);
          expect(
            t.getRect(find.byType(BifrostPanel)).left,
            BifrostSizes.panelGap,
          );
        },
      );
    }

    testWidgets(
      'GivenOneDestinationInACompactWindow_WhenRendered_ThenThereIsNoBarAndNoPanel',
      (t) async {
        _size(t, 400);
        await _pump(
          t,
          destinations: _destinations(1),
          appBar: AppBar(title: const Text('Title')),
        );

        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(BifrostPanel), findsNothing);
        expect(t.getSize(find.byType(AppBar)).height, 56);
        expect(find.text('content'), findsOneWidget);
      },
    );
  });

  group('safe areas', () {
    const padding = FakeViewPadding(left: 10, top: 24, right: 12, bottom: 30);

    testWidgets(
      'GivenACompactShellWithABar_WhenTheWindowHasPadding_ThenTheBodyClearsTheTopAndSides',
      (t) async {
        _size(t, 400, padding: padding);
        await _pump(t, destinations: _destinations(3));

        final body = t.getRect(find.text('content'));
        expect(body.top, greaterThanOrEqualTo(24));
        expect(body.left, greaterThanOrEqualTo(10));
      },
    );

    for (final width in [400.0, 800.0]) {
      testWidgets(
        'GivenOneDestinationAt${width.toInt()}_WhenTheWindowHasPadding_ThenTheBodyClearsEverySide',
        (t) async {
          _size(t, width, padding: padding);
          await _pump(
            t,
            destinations: _destinations(1),
            body: const Align(
              alignment: Alignment.bottomRight,
              child: Text('content'),
            ),
          );

          final body = t.getRect(find.text('content'));
          expect(body.bottom, lessThanOrEqualTo(800 - 30));
          expect(body.right, lessThanOrEqualTo(width - 12));
          await _pump(
            t,
            destinations: _destinations(1),
            body: const Text('content'),
          );
          final top = t.getRect(find.text('content'));
          expect(top.top, greaterThanOrEqualTo(24));
          expect(top.left, greaterThanOrEqualTo(10));
        },
      );
    }

    testWidgets(
      'GivenAFloatingShell_WhenTheWindowHasPadding_ThenTheBodyClearsIt',
      (t) async {
        _size(t, 1200, padding: padding);
        await _pump(t, destinations: _destinations(3));

        final body = t.getRect(find.text('content'));
        expect(body.top, greaterThanOrEqualTo(24));
      },
    );

    testWidgets(
      'GivenABodyThatHasItsOwnSafeArea_WhenTheWindowHasPadding_ThenThePaddingIsAppliedOnce',
      (t) async {
        _size(t, 400, padding: padding);
        await _pump(
          t,
          destinations: _destinations(3),
          body: const SafeArea(child: Text('content')),
        );

        final body = t.getRect(find.text('content'));
        expect(body.top, 24);
        expect(body.left, 10);
      },
    );
  });

  group('navigation labels', () {
    setUpAll(loadBifrostFonts);

    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'GivenThePilotsEightLabelsAt768_WhenRenderedAtTextScale${scale.toInt()}_'
        'ThenNoneIsCutAndEachHasATooltip',
        (t) async {
          _size(t, 768);
          await _pump(t, destinations: _pilot(), textScale: scale);

          expect(t.takeException(), isNull);
          for (final label in _pilotLabels) {
            final text = find.descendant(
              of: find.byType(NavigationRail),
              matching: find.text(label),
            );
            final p = t.renderObject<RenderParagraph>(text);
            expect(p.text.style!.fontSize, 12, reason: label);
            expect(p.text.style!.fontWeight, FontWeight.w600, reason: label);
            expect(p.maxLines, 2, reason: label);
            expect(p.textAlign, TextAlign.center, reason: label);
            expect(p.textScaler.scale(12), lessThanOrEqualTo(12 * 1.3 + 0.01));
            if (scale == 1) {
              expect(p.didExceedMaxLines, isFalse, reason: label);
            }
            expect(
              find.byWidgetPredicate((w) => w is Tooltip && w.message == label),
              findsWidgets,
              reason: label,
            );
          }
        },
      );
    }

    testWidgets(
      'GivenACompactShell_WhenRendered_ThenTheBarLabelsAreTheNavLabelStyle',
      (t) async {
        _size(t, 400);
        await _pump(t, destinations: _destinations(3));

        final p = t.renderObject<RenderParagraph>(find.text('Item 1'));
        expect(p.text.style!.fontSize, 12);
        expect(p.text.style!.fontWeight, FontWeight.w600);
        expect(p.text.style!.height! * 12, closeTo(16, 0.001));
      },
    );

    testWidgets(
      'GivenAnExtendedRail_WhenRendered_ThenItsLabelsStayBodyStrongOnOneLine',
      (t) async {
        _size(t, 1200);
        await _pump(t, destinations: _pilot());

        final p = t.renderObject<RenderParagraph>(
          find.text('Erasure requests'),
        );
        expect(p.text.style!.fontSize, 15);
        expect(p.maxLines, 1);
      },
    );
  });

  group('window class scope', () {
    testWidgets(
      'GivenAnExplicitWindowClass_WhenTheBodyReadsTheClass_ThenItIsTheShells',
      (t) async {
        _size(t, 1200);
        await _pump(
          t,
          destinations: _destinations(3),
          windowClass: BifrostWindowClass.medium,
          body: Builder(
            builder: (context) => Text('${context.bifrostWindowClass}'),
          ),
        );

        expect(find.text('${BifrostWindowClass.medium}'), findsOneWidget);
      },
    );

    testWidgets(
      'GivenAScopeThatDisagreesWithTheWidth_WhenAPageHeaderIsRendered_ThenItFollowsTheScope',
      (t) async {
        _size(t, 1200);
        await t.pumpWidget(
          MaterialApp(
            theme: BifrostTheme.light(accent: BifrostAccents.heimdall),
            home: const Scaffold(
              body: BifrostWindowClassScope(
                windowClass: BifrostWindowClass.compact,
                child: BifrostPageHeader(title: 'Users'),
              ),
            ),
          ),
        );

        final title = t.renderObject<RenderParagraph>(find.text('Users'));
        expect(title.text.style!.fontSize, 34);
      },
    );

    testWidgets(
      'GivenAScopeThatDisagreesWithTheWidth_WhenADialogIsShown_ThenItFollowsTheCallersScope',
      (t) async {
        _size(t, 1200);
        await t.pumpWidget(
          MaterialApp(
            theme: BifrostTheme.light(accent: BifrostAccents.heimdall),
            home: Scaffold(
              body: BifrostWindowClassScope(
                windowClass: BifrostWindowClass.compact,
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => unawaited(
                      showBifrostDialog<void>(
                        context: context,
                        title: 'Edit',
                        content: (_) => const Text('Form'),
                      ),
                    ),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.tap(find.text('open'));
        await t.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(find.byIcon(Icons.close), findsOneWidget);
      },
    );

    testWidgets(
      'GivenACollectionInACompactScope_WhenItHasNoClassOfItsOwn_ThenItIsCardsAndItsOwnClassWins',
      (t) async {
        _size(t, 1200);
        Widget collection([BifrostWindowClass? own]) =>
            BifrostAdaptiveCollection<String>(
              items: const ['a'],
              windowClass: own,
              columns: [BifrostColumn(label: 'Name', cell: (_, s) => Text(s))],
              cardBuilder: (_, s) => Text(s),
            );
        Future<void> pump(Widget child) => t.pumpWidget(
          MaterialApp(
            theme: BifrostTheme.light(accent: BifrostAccents.heimdall),
            home: Scaffold(
              body: BifrostWindowClassScope(
                windowClass: BifrostWindowClass.compact,
                child: child,
              ),
            ),
          ),
        );

        await pump(collection());
        expect(find.byType(DataTable), findsNothing);
        expect(find.byType(Card), findsOneWidget);

        await pump(collection(BifrostWindowClass.expanded));
        expect(find.byType(DataTable), findsOneWidget);
      },
    );

    testWidgets('GivenNoScope_WhenTheClassIsRead_ThenItIsTheWidths', (t) async {
      _size(t, 800);
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Text('${context.bifrostWindowClass}'),
          ),
        ),
      );

      expect(find.text('${BifrostWindowClass.medium}'), findsOneWidget);
      expect(
        BifrostWindowClassScope.maybeOf(t.element(find.byType(Text))),
        isNull,
      );
    });
  });

  group('display toolbar', () {
    testWidgets(
      'GivenA200PercentTextScale_WhenTheToolbarIsSized_ThenItGrowsByTheTitlesClampedFactor',
      (t) async {
        _size(t, 1200);
        await _pump(
          t,
          destinations: _destinations(3),
          appBar: AppBar(title: const Text('Title')),
          textScale: 2,
        );

        // A 52 line drawn at AppBar's 1.34 clamp, with the 44 the toolbar has
        // around it at scale 1.
        expect(
          t.getSize(find.byType(AppBar)).height,
          closeTo(96 - 52 + 52 * 1.34, 0.01),
        );
        final bar = t.getRect(find.byType(AppBar));
        final title = t.getRect(find.text('Title'));
        expect(title.top, greaterThanOrEqualTo(bar.top));
        expect(title.bottom, lessThanOrEqualTo(bar.bottom));
      },
    );

    // The standard form: what a compact window draws, the theme's own app
    // bar (Material's toolbar height and the headline title).
    final standardHeight =
        BifrostTheme.light(
          accent: BifrostAccents.heimdall,
          touchTargets: true,
        ).appBarTheme.toolbarHeight ??
        kToolbarHeight;
    final standardTitle = BifrostTypeScale.headline.size;

    double titleSize(WidgetTester t) => t
        .renderObject<RenderParagraph>(find.text('Title'))
        .text
        .style!
        .fontSize!;

    for (final (inset, why) in [
      (200.0, 'WithTheKeyboardUp'),
      (0.0, 'WithoutAnInset'),
    ]) {
      testWidgets(
        'GivenAn800By400Window${why}_WhenRendered_ThenTheAppBarIsInItsStandardForm',
        (t) async {
          _size(t, 800, height: 400);
          t.view.viewInsets = FakeViewPadding(bottom: inset);
          await _pump(
            t,
            destinations: _destinations(3),
            appBar: AppBar(title: const Text('Title')),
          );

          expect(t.getSize(find.byType(AppBar)).height, standardHeight);
          expect(titleSize(t), standardTitle);
          expect(find.byType(NavigationRail), findsOneWidget);
          expect(find.byType(BifrostPanel), findsWidgets);
        },
      );
    }

    testWidgets(
      'GivenAn800By600Window_WhenRendered_ThenTheAppBarIsInItsDisplayForm',
      (t) async {
        _size(t, 800, height: 600);
        await _pump(
          t,
          destinations: _destinations(3),
          appBar: AppBar(title: const Text('Title')),
        );

        expect(t.getSize(find.byType(AppBar)).height, 96);
        expect(titleSize(t), BifrostTypeScale.displayMedium.size);
      },
    );

    testWidgets(
      'GivenAn800By600Window_WhenTheKeyboardOpensAndCloses_ThenTheAppBarSwitchesForms',
      (t) async {
        _size(t, 800, height: 600);
        await _pump(
          t,
          destinations: _destinations(3),
          appBar: AppBar(title: const Text('Title')),
          body: const TextField(),
        );
        expect(t.getSize(find.byType(AppBar)).height, 96);

        t.view.viewInsets = const FakeViewPadding(bottom: 200);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(t.getSize(find.byType(AppBar)).height, standardHeight);
        expect(titleSize(t), standardTitle);

        t.view.resetViewInsets();
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(t.getSize(find.byType(AppBar)).height, 96);
      },
    );

    testWidgets(
      'GivenAnAppBarThatIsNotAnAppBar_WhenRenderedFromMediumUp_ThenItKeepsItsOwnHeight',
      (t) async {
        _size(t, 1200);
        await _pump(
          t,
          destinations: _destinations(3),
          appBar: const PreferredSize(
            preferredSize: Size.fromHeight(50),
            child: SizedBox.expand(key: ValueKey('custom')),
          ),
        );

        expect(t.getSize(find.byKey(const ValueKey('custom'))).height, 50);
      },
    );
  });

  testWidgets(
    'GivenAnExtendedRailWithABrand_WhenRendered_ThenTheBrandStartsWhereTheIconsDo',
    (t) async {
      _size(t, 1200);
      await _pump(
        t,
        destinations: _destinations(3),
        brand: const Text('Brand'),
      );

      expect(
        t.getRect(find.text('Brand')).left,
        t.getRect(find.byIcon(Icons.circle_outlined).first).left,
      );
    },
  );
}
