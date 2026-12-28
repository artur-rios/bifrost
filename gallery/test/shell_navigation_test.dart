import 'package:bifrost_gallery/pages/shell.dart';
import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<BifrostDestination> _places = <BifrostDestination>[
  BifrostDestination(icon: Icons.palette_outlined, label: 'Foundations'),
  BifrostDestination(icon: Icons.touch_app_outlined, label: 'Actions'),
  BifrostDestination(icon: Icons.edit_note, label: 'Inputs'),
  BifrostDestination(icon: Icons.table_chart_outlined, label: 'Data'),
  BifrostDestination(icon: Icons.notifications_none, label: 'Feedback'),
  BifrostDestination(icon: Icons.dashboard_outlined, label: 'Shell'),
];

Future<void> _pump(WidgetTester t, Widget child) async {
  t.view.physicalSize = const Size(256, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: BifrostTheme.light(
        accent: BifrostAccents.heimdall,
        touchTargets: false,
      ),
      home: Scaffold(body: child),
    ),
  );
  await t.pumpAndSettle();
}

/// Two entries in a plain [Column], as an app may lay them out: no list
/// gives them a node of their own.
Widget _column({required ValueChanged<int> onTap}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    for (var i = 0; i < 2; i++)
      ShellNavigationEntry(
        place: _places[i],
        selected: i == 0,
        onTap: () => onTap(i),
      ),
  ],
);

void main() {
  testWidgets(
    'GivenEntriesInAPlainColumn_WhenReadByAScreenReader_ThenEachIsOneNodeThatIsAButtonAndSaysWhetherItIsSelected',
    (t) async {
      final handle = t.ensureSemantics();
      await _pump(t, _column(onTap: (_) {}));

      final first = t.getSemantics(find.text('Foundations'));
      final second = t.getSemantics(find.text('Actions'));
      expect(first, isNot(same(second)));
      // The icon and the label are read in the entry's node, not their own.
      expect(t.getSemantics(find.byIcon(Icons.palette_outlined)), same(first));
      expect(
        first,
        isSemantics(
          label: 'Foundations',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      expect(
        second,
        isSemantics(
          label: 'Actions',
          isButton: true,
          hasSelectedState: true,
          isSelected: false,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    },
  );

  testWidgets('GivenAnEntry_WhenTappedAnywhereInIts48PxRow_ThenItIsSelected', (
    t,
  ) async {
    final taps = <int>[];
    await _pump(t, _column(onTap: taps.add));

    final row = t.getRect(find.byType(InkWell).first);
    for (final point in <Offset>[
      row.topLeft + const Offset(1, 0.5),
      row.center,
      row.bottomRight - const Offset(1, 0.5),
    ]) {
      await t.tapAt(point);
      await t.pumpAndSettle();
    }

    expect(taps, <int>[0, 0, 0]);
  });

  testWidgets(
    'GivenAnEntry_WhenLaidOut_ThenItsRowIs48HighAndItsFillIs46InsideIt',
    (t) async {
      await _pump(t, _column(onTap: (_) {}));

      final row = t.getRect(find.byType(InkWell).first);
      final fill = t.getRect(
        find.descendant(
          of: find.byType(InkWell).first,
          matching: find.byType(Ink),
        ),
      );
      expect(row.height, BifrostSizes.minTarget);
      expect(fill.height, BifrostSizes.navItem);
      expect(fill.left, row.left);
      expect(fill.right, row.right);
      expect(fill.center, row.center);
      // The side margins are outside the row: a click there selects nothing.
      expect(row.left, BifrostSpace.s12);
      expect(256 - row.right, BifrostSpace.s12);
    },
  );

  testWidgets(
    'GivenTheGallerysNavigation_WhenBuilt_ThenItsSemanticChildCountIsThePlacesNotTheDivider',
    (t) async {
      await _pump(
        t,
        ShellNavigation(places: _places, selected: 0, onSelected: (_) {}),
      );

      expect(find.byType(Divider), findsOneWidget);
      final list = t.widget<ListView>(find.byType(ListView));
      expect(list.semanticChildCount, _places.length);
      final indexes = t
          .widgetList<IndexedSemantics>(find.byType(IndexedSemantics))
          .map((w) => w.index)
          .toList();
      expect(indexes, <int>[for (var i = 0; i < _places.length; i++) i]);
    },
  );
}
