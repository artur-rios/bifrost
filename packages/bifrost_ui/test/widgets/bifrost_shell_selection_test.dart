import 'dart:ui' show Tristate;

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

const Key _moreKey = ValueKey('bifrost.more');
const Key _sheetKey = ValueKey('bifrost.moreSheet');

/// Destinations whose selected icon differs from the plain one, so that a
/// destination drawn as selected shows it.
List<BifrostDestination> _destinations(int count) => <BifrostDestination>[
  for (var i = 0; i < count; i++)
    BifrostDestination(
      icon: Icons.circle_outlined,
      selectedIcon: Icons.circle,
      label: 'Place $i',
      key: ValueKey('dest.$i'),
    ),
];

/// The compact bar, the collapsed rail and the sidebar.
const Map<String, Size> _layouts = <String, Size>{
  'CompactBar': Size(360, 760),
  'Rail': Size(800, 900),
  'Sidebar': Size(1440, 900),
};

Future<void> _pump(
  WidgetTester t,
  int count,
  int? selectedIndex, {
  ValueChanged<int>? onSelected,
}) async {
  await t.pumpWidget(
    MaterialApp(
      theme: lightTheme(),
      home: BifrostScaffold(
        destinations: _destinations(count),
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected ?? (_) {},
        body: const SizedBox.expand(),
      ),
    ),
  );
  await t.pumpAndSettle();
}

/// The labels of the semantics nodes announced as selected.
List<String> _announcedSelected(WidgetTester t) {
  final labels = <String>[];
  bool visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.flagsCollection.isSelected == Tristate.isTrue) {
      labels.add(data.label);
    }
    node.visitChildren(visit);
    return true;
  }

  visit(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return labels;
}

/// The indicators that show: drawn in a colour that is not transparent and
/// grown in.
int _indicatorsShown(WidgetTester t) => t
    .widgetList<NavigationIndicator>(find.byType(NavigationIndicator))
    .where(
      (indicator) =>
          indicator.animation.value > 0 && (indicator.color?.a ?? 1) > 0,
    )
    .length;

/// Whether every destination of the compact bar is drawn alike: the plain
/// icon in one colour, the label in one style.
void _expectBarDrawnUnselected(WidgetTester t, int shown) {
  expect(find.byIcon(Icons.circle), findsNothing, reason: 'a selected icon');
  final iconColors = <Color?>{
    for (final element in find.byIcon(Icons.circle_outlined).evaluate())
      IconTheme.of(element).color,
  };
  expect(iconColors, hasLength(1), reason: 'icon colours $iconColors');
  final labelStyles = <TextStyle?>{
    for (var i = 0; i < shown; i++)
      t.renderObject<RenderParagraph>(find.text('Place $i')).text.style,
  };
  expect(labelStyles, hasLength(1), reason: 'label styles $labelStyles');
  expect(_indicatorsShown(t), 0);
}

void main() {
  for (final MapEntry(key: layout, value: size) in _layouts.entries) {
    final compact = size.width < 600;

    group(layout, () {
      testWidgets(
        'GivenThreeDestinationsAndTheFirstSelectedIn${layout}_WhenRendered_ThenItIsShownAndAnnouncedAsSelected',
        (t) async {
          sizeWindow(t, size.width, size.height);
          final handle = t.ensureSemantics();
          await _pump(t, 3, 0);

          expect(find.byIcon(Icons.circle), findsOneWidget);
          expect(_indicatorsShown(t), 1);
          final announced = _announcedSelected(t);
          expect(announced, hasLength(1));
          expect(announced.single, contains('Place 0'));
          if (compact) {
            final bar = t.widget<NavigationBar>(find.byType(NavigationBar));
            expect(bar.selectedIndex, 0);
          } else {
            final rail = t.widget<NavigationRail>(find.byType(NavigationRail));
            expect(rail.selectedIndex, 0);
          }
          handle.dispose();
        },
      );

      testWidgets(
        'GivenThreeDestinationsAndNoneSelectedIn${layout}_WhenRendered_ThenNoneIsShownAsSelected',
        (t) async {
          sizeWindow(t, size.width, size.height);
          final handle = t.ensureSemantics();
          await _pump(t, 3, null);

          expect(t.takeException(), isNull);
          if (compact) {
            _expectBarDrawnUnselected(t, 3);
          } else {
            final rail = t.widget<NavigationRail>(find.byType(NavigationRail));
            expect(rail.selectedIndex, isNull);
            expect(find.byIcon(Icons.circle), findsNothing);
            expect(_indicatorsShown(t), 0);
            expect(_announcedSelected(t), isEmpty);
          }
          handle.dispose();
        },
      );

      testWidgets(
        'GivenThreeDestinationsAndNoneSelectedIn${layout}_WhenTheFirstIsTapped_ThenItIsReported',
        (t) async {
          sizeWindow(t, size.width, size.height);
          final chosen = <int>[];
          await _pump(t, 3, null, onSelected: chosen.add);

          await t.tap(find.text('Place 0'));
          await t.pumpAndSettle();

          expect(chosen, <int>[0]);
        },
      );

      testWidgets(
        'GivenSevenDestinationsAndNoneSelectedIn${layout}_WhenRendered_ThenNoDestinationIsShownOrAnnouncedAsSelected',
        (t) async {
          sizeWindow(t, size.width, size.height);
          final handle = t.ensureSemantics();
          await _pump(t, 7, null);

          expect(t.takeException(), isNull);
          expect(find.byIcon(Icons.circle), findsNothing);
          final announced = _announcedSelected(t);
          if (compact) {
            // More stands for the destinations not in the bar, as when the
            // selected one is in its sheet.
            final bar = t.widget<NavigationBar>(find.byType(NavigationBar));
            expect(bar.selectedIndex, 4);
            expect(_indicatorsShown(t), 1);
            expect(announced, hasLength(1));
            expect(announced.single, contains('More'));

            await t.tap(find.byKey(_moreKey));
            await t.pumpAndSettle();
            final tiles = t.widgetList<ListTile>(
              find.descendant(
                of: find.byKey(_sheetKey),
                matching: find.byType(ListTile),
              ),
            );
            expect(tiles, hasLength(3));
            expect(tiles.where((tile) => tile.selected), isEmpty);
            expect(find.byIcon(Icons.circle), findsNothing);
          } else {
            final rail = t.widget<NavigationRail>(find.byType(NavigationRail));
            expect(rail.selectedIndex, isNull);
            expect(_indicatorsShown(t), 0);
            expect(announced, isEmpty);
          }
          handle.dispose();
        },
      );
    });
  }

  // Material's NavigationBar (material_ui 1.14.0) must select one of its
  // destinations: with no More item the shell selects the first and draws it
  // as the others, but the bar still marks it selected for assistive
  // technology. Pinned so that a material_ui that accepts null is noticed.
  testWidgets(
    'GivenThreeDestinationsAndNoneSelectedInTheCompactBar_WhenSemanticsAreRead_ThenMaterialStillMarksTheFirstSelected',
    (t) async {
      sizeWindow(t, 360, 760);
      final handle = t.ensureSemantics();
      await _pump(t, 3, null);

      final announced = _announcedSelected(t);
      expect(announced, hasLength(1));
      expect(announced.single, contains('Place 0'));
      handle.dispose();
    },
  );

  testWidgets(
    'GivenSevenDestinationsAndTheFirstSelectedInTheCompactBar_WhenRendered_ThenItIsSelectedAndMoreIsNot',
    (t) async {
      sizeWindow(t, 360, 760);
      final handle = t.ensureSemantics();
      await _pump(t, 7, 0);

      final bar = t.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 0);
      final announced = _announcedSelected(t);
      expect(announced, hasLength(1));
      expect(announced.single, contains('Place 0'));
      handle.dispose();
    },
  );
}
