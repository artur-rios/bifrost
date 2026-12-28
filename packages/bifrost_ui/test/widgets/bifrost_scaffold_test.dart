import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _moreKey = ValueKey('bifrost.more');
const _sheetKey = ValueKey('bifrost.moreSheet');

List<BifrostDestination> _destinations(int count, {String prefix = 'Item'}) {
  return [
    for (var i = 0; i < count; i++)
      BifrostDestination(
        icon: Icons.circle_outlined,
        selectedIcon: Icons.circle,
        label: '$prefix $i',
        key: ValueKey('dest.$i'),
      ),
  ];
}

void _size(WidgetTester t, double width, [double height = 800]) {
  t.view.physicalSize = Size(width, height);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Future<void> _pump(
  WidgetTester t, {
  required List<BifrostDestination> destinations,
  int selectedIndex = 0,
  ValueChanged<int>? onSelected,
  PreferredSizeWidget? appBar,
  Widget? brand,
  BifrostWindowClass? windowClass,
  ThemeData? theme,
  double textScale = 1,
  int maxBarItems = 5,
}) async {
  await t.pumpWidget(
    MaterialApp(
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
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected ?? (_) {},
        appBar: appBar,
        brand: brand,
        windowClass: windowClass,
        maxBarItems: maxBarItems,
        body: const Text('content'),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'GivenCompactWidthAndFiveDestinations_WhenRendered_ThenAllFiveAreInTheBarWithoutMore',
    (t) async {
      _size(t, 400);

      await _pump(t, destinations: _destinations(5));

      expect(find.byType(NavigationDestination), findsNWidgets(5));
      expect(find.byKey(_moreKey), findsNothing);
      expect(find.text('More'), findsNothing);
      expect(find.byKey(const ValueKey('dest.4')), findsOneWidget);
    },
  );

  testWidgets(
    'GivenCompactWidthAndSixDestinations_WhenRendered_ThenFourAndMoreAreInTheBar',
    (t) async {
      _size(t, 400);

      await _pump(t, destinations: _destinations(6));

      expect(find.byType(NavigationDestination), findsNWidgets(5));
      expect(find.text('More'), findsOneWidget);
      expect(find.byKey(_moreKey), findsOneWidget);
      expect(find.text('Item 3'), findsOneWidget);
      expect(find.text('Item 4'), findsNothing);
    },
  );

  testWidgets(
    'GivenTheMoreSheet_WhenAHiddenDestinationIsChosen_ThenItsRealIndexIsReportedAndTheSheetCloses',
    (t) async {
      _size(t, 400);
      final chosen = <int>[];
      await _pump(t, destinations: _destinations(8), onSelected: chosen.add);

      await t.tap(find.byKey(_moreKey));
      await t.pumpAndSettle();

      expect(find.byKey(_sheetKey), findsOneWidget);
      final tiles = t.widgetList<ListTile>(
        find.descendant(
          of: find.byKey(_sheetKey),
          matching: find.byType(ListTile),
        ),
      );
      expect(tiles, hasLength(4));

      await t.tap(find.byKey(const ValueKey('dest.6')));
      await t.pumpAndSettle();

      expect(chosen, [6]);
      expect(find.byKey(_sheetKey), findsNothing);
    },
  );

  testWidgets(
    'GivenAHiddenDestinationSelected_WhenRendered_ThenMoreIsSelectedAndTheSheetMarksIt',
    (t) async {
      _size(t, 400);
      await _pump(t, destinations: _destinations(8), selectedIndex: 5);

      final bar = t.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 4);

      await t.tap(find.byKey(_moreKey));
      await t.pumpAndSettle();

      final selected = [
        for (final tile in t.widgetList<ListTile>(
          find.descendant(
            of: find.byKey(_sheetKey),
            matching: find.byType(ListTile),
          ),
        ))
          tile.selected,
      ];
      expect(selected, [false, true, false, false]);
    },
  );

  testWidgets('GivenAShortScreen_WhenTheMoreSheetOpens_ThenItScrolls', (
    t,
  ) async {
    _size(t, 400, 300);
    await _pump(t, destinations: _destinations(12));

    await t.tap(find.byKey(_moreKey));
    await t.pumpAndSettle();

    expect(t.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byKey(_sheetKey),
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );
  });

  // The line above the bar is checked on the rendered pixels in
  // bifrost_shell_test.dart.

  testWidgets(
    'GivenMediumWidth_WhenRendered_ThenACollapsedRailSitsInAFloatingPanel',
    (t) async {
      _size(t, 800);

      await _pump(t, destinations: _destinations(4));

      final rail = t.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isFalse);
      expect(rail.labelType, NavigationRailLabelType.all);
      expect(rail.scrollable, isTrue);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(BifrostPanel), findsNWidgets(2));
      expect(find.text('content'), findsOneWidget);
      final colors = BifrostColors.of(t.element(find.byType(NavigationRail)));
      final outer = t.widget<Scaffold>(find.byType(Scaffold).first);
      expect(outer.backgroundColor, colors.ground);
      expect(find.byKey(const ValueKey('dest.3')), findsOneWidget);
      expect(find.byKey(const ValueKey('dest.0')), findsOneWidget);
    },
  );

  testWidgets('GivenExpandedWidth_WhenRendered_ThenTheRailIsExtendedTo272', (
    t,
  ) async {
    _size(t, 1200);

    await _pump(t, destinations: _destinations(4), brand: const Text('Brand'));

    final rail = t.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
    expect(rail.labelType, NavigationRailLabelType.none);
    expect(t.getSize(find.byType(NavigationRail)).width, 272);
    expect(find.text('Brand'), findsOneWidget);
    expect(find.byType(BifrostPanel), findsNWidgets(2));
  });

  testWidgets('GivenOneDestination_WhenRendered_ThenThereIsNoNavigation', (
    t,
  ) async {
    for (final width in [400.0, 800.0, 1200.0]) {
      _size(t, width);

      await _pump(
        t,
        destinations: _destinations(1),
        appBar: AppBar(title: const Text('Title')),
      );

      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('content'), findsOneWidget);
    }
  });

  testWidgets(
    'GivenZeroDestinations_WhenRendered_ThenThereIsNoNavigationAndNoException',
    (t) async {
      _size(t, 800);

      await _pump(t, destinations: const []);

      expect(t.takeException(), isNull);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('content'), findsOneWidget);
    },
  );

  testWidgets(
    'GivenAnExplicitWindowClass_WhenTheWidthSaysOtherwise_ThenTheExplicitOneWins',
    (t) async {
      _size(t, 1024);

      await _pump(
        t,
        destinations: _destinations(3),
        windowClass: BifrostWindowClass.medium,
      );

      final rail = t.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isFalse);
    },
  );

  testWidgets(
    'GivenAThemeWithAnAppsFallbackFamilies_WhenTheCollapsedRailIsDrawn_ThenItsLabelsFallBackToThem',
    (t) async {
      _size(t, 1024);
      final theme = BifrostTheme.light(
        accent: BifrostAccents.heimdall,
        touchTargets: true,
        fontFamilyFallback: const <String>['Noto Color Emoji'],
      );

      await _pump(
        t,
        destinations: _destinations(3),
        windowClass: BifrostWindowClass.medium,
        theme: theme,
      );

      final label = t.widget<Text>(find.text('Item 1'));
      expect(
        label.style!.fontFamilyFallback,
        theme.textTheme.bodyMedium!.fontFamilyFallback,
      );
      expect(label.style!.fontFamilyFallback, contains('Noto Color Emoji'));
    },
  );

  testWidgets(
    'GivenTheDefaultTheme_WhenTheCollapsedRailIsDrawn_ThenItsLabelsFallBackToTheBundledMono',
    (t) async {
      _size(t, 1024);

      await _pump(
        t,
        destinations: _destinations(3),
        windowClass: BifrostWindowClass.medium,
      );

      final label = t.widget<Text>(find.text('Item 1'));
      expect(label.style!.fontFamilyFallback, <String>[
        'packages/bifrost_ui/JetBrains Mono',
      ]);
    },
  );

  testWidgets(
    'GivenExpandedWidth_WhenAnAppBarIsGiven_ThenItsTitleUsesTheDisplayStyle',
    (t) async {
      _size(t, 1200);

      await _pump(
        t,
        destinations: _destinations(3),
        appBar: AppBar(title: const Text('Title')),
      );

      final title = t.widget<RichText>(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(RichText),
        ),
      );
      expect(title.text.style?.fontSize, 52);
      expect(t.getSize(find.byType(AppBar)).height, 96);
    },
  );

  testWidgets(
    'GivenCompactWidth_WhenAnAppBarIsGiven_ThenItKeepsTheThemeStyle',
    (t) async {
      _size(t, 400);

      await _pump(
        t,
        destinations: _destinations(3),
        appBar: AppBar(title: const Text('Title')),
      );

      expect(t.getSize(find.byType(AppBar)).height, 56);
    },
  );

  testWidgets(
    'GivenEightLongLabelsAt200PercentText_WhenRenderedAt360And1024_ThenNothingOverflows',
    (t) async {
      for (final width in [360.0, 800.0, 1024.0]) {
        _size(t, width);

        await _pump(
          t,
          destinations: _destinations(
            8,
            prefix: 'A very long destination label number',
          ),
          appBar: AppBar(
            title: const Text('A very long title that cannot possibly fit'),
          ),
          brand: const Text('Brand'),
          textScale: 2,
        );
        if (width == 360) {
          await t.tap(find.byKey(_moreKey));
          await t.pumpAndSettle();
        }

        expect(t.takeException(), isNull, reason: 'width $width');
      }
    },
  );

  for (final width in [800.0, 1200.0]) {
    testWidgets(
      'GivenA200PercentTextScale_WhenTheDisplayTitleIsRenderedAt${width.toInt()}_ThenItIsInsideTheToolbar',
      (t) async {
        _size(t, width);

        await _pump(
          t,
          destinations: _destinations(3),
          appBar: AppBar(title: const Text('Title')),
          textScale: 2,
        );

        final bar = t.getRect(find.byType(AppBar));
        final title = t.getRect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byType(RichText),
          ),
        );
        expect(bar.height, greaterThan(96));
        expect(title.top, greaterThanOrEqualTo(bar.top));
        expect(title.bottom, lessThanOrEqualTo(bar.bottom));

        await _pump(
          t,
          destinations: _destinations(3),
          appBar: AppBar(title: const Text('Title')),
        );
        expect(t.getSize(find.byType(AppBar)).height, 96);
      },
    );
  }

  testWidgets(
    'GivenMaxBarItems3AndFiveDestinations_WhenRendered_ThenTwoAndMoreAreInTheBar',
    (t) async {
      _size(t, 400);
      final chosen = <int>[];
      await _pump(
        t,
        destinations: _destinations(5),
        onSelected: chosen.add,
        maxBarItems: 3,
      );

      expect(find.byType(NavigationDestination), findsNWidgets(3));
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsNothing);

      await t.tap(find.byKey(_moreKey));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('dest.3')));
      await t.pumpAndSettle();

      expect(chosen, [3]);
    },
  );

  testWidgets(
    'GivenMaxBarItems3AndAHiddenSelection_WhenRendered_ThenMoreIsSelected',
    (t) async {
      _size(t, 400);

      await _pump(
        t,
        destinations: _destinations(5),
        selectedIndex: 2,
        maxBarItems: 3,
      );

      final bar = t.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 2);
    },
  );

  testWidgets(
    'GivenMaxBarItems6_WhenSixOrSevenDestinationsAreGiven_ThenSixFitAndSevenOverflow',
    (t) async {
      _size(t, 400);

      await _pump(t, destinations: _destinations(6), maxBarItems: 6);
      expect(find.byType(NavigationDestination), findsNWidgets(6));
      expect(find.byKey(_moreKey), findsNothing);

      await _pump(t, destinations: _destinations(7), maxBarItems: 6);
      expect(find.byType(NavigationDestination), findsNWidgets(6));
      expect(find.byKey(_moreKey), findsOneWidget);
    },
  );

  test('GivenMaxBarItemsBelow2_WhenBuilt_ThenItAsserts', () {
    expect(
      () => BifrostScaffold(
        destinations: _destinations(3),
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: const SizedBox(),
        maxBarItems: 1,
      ),
      throwsAssertionError,
    );
  });

  testWidgets('GivenASelectedIndexOutOfRange_WhenRendered_ThenItAsserts', (
    t,
  ) async {
    _size(t, 400);

    await _pump(t, destinations: _destinations(3), selectedIndex: 3);

    expect(t.takeException(), isA<AssertionError>());
  });

  testWidgets(
    'GivenTheShellInBothThemes_WhenChecked_ThenTapTargetsAndContrastPass',
    (t) async {
      for (final theme in [
        BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: true),
        BifrostTheme.dark(accent: BifrostAccents.heimdall, touchTargets: true),
      ]) {
        for (final width in [400.0, 1200.0]) {
          _size(t, width);
          final handle = t.ensureSemantics();

          await _pump(
            t,
            destinations: _destinations(4),
            appBar: AppBar(title: const Text('Title')),
            theme: theme,
          );

          await expectLater(t, meetsGuideline(textContrastGuideline));
          await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        }
      }
    },
  );
}
