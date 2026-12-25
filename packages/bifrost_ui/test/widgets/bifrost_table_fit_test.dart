import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

/// Measured in the bundled fonts: the test font's square glyphs would make
/// every column far wider than an app's.
void main() {
  setUpAll(loadBifrostFonts);

  testWidgets(
    'GivenAFourColumnTableInA768Shell_WhenRendered_ThenItDoesNotScrollAndItsPillsAreInsideThePanel',
    (t) async {
      sizeWindow(t, 768, 1024);
      const rows = <(String, String, String, String)>[
        ('Subscription renewal', 'Ada Lovelace', r'$48.00', 'Paid'),
        ('Annual invoice', 'Edsger Dijkstra', r'$1,240.00', 'Scheduled'),
        ('Refund request', 'Barbara Liskov', r'$18.50', 'Pending'),
      ];

      await t.pumpWidget(
        MaterialApp(
          theme: lightTheme(),
          home: BifrostScaffold(
            destinations: const [
              BifrostDestination(icon: Icons.circle_outlined, label: 'One'),
              BifrostDestination(icon: Icons.square_outlined, label: 'Two'),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            appBar: AppBar(title: const Text('Invoices')),
            body: Builder(
              builder: (context) => SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: context.bifrostPageInset,
                ),
                child:
                    BifrostAdaptiveCollection<(String, String, String, String)>(
                      items: rows,
                      columns: [
                        BifrostColumn(
                          label: 'Name',
                          cell: (_, r) => Text(r.$1),
                        ),
                        BifrostColumn(
                          label: 'Owner',
                          cell: (_, r) => Text(r.$2),
                        ),
                        BifrostColumn(
                          label: 'Amount',
                          numeric: true,
                          cell: (_, r) => Text(r.$3),
                        ),
                        BifrostColumn(
                          label: 'Status',
                          cell: (_, r) => BifrostStatusPill(label: r.$4),
                        ),
                      ],
                      cardBuilder: (_, r) => Text(r.$1),
                    ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();

      // The table does not scroll sideways: it fits the room it is given.
      final scrollable = find.descendant(
        of: find.byType(
          BifrostAdaptiveCollection<(String, String, String, String)>,
        ),
        matching: find.byType(Scrollable),
      );
      final position = t.state<ScrollableState>(scrollable.first).position;
      expect(position.axis, Axis.horizontal);
      expect(position.maxScrollExtent, 0);
      // And the last column's pills are inside the panel that clips it.
      final panel = t.getRect(
        find.ancestor(
          of: find.byType(DataTable),
          matching: find.byType(BifrostPanel),
        ),
      );
      final pills = find.byType(BifrostStatusPill);
      expect(pills, findsNWidgets(3));
      for (var i = 0; i < 3; i++) {
        expect(t.getRect(pills.at(i)).right, lessThanOrEqualTo(panel.right));
      }
    },
  );
}
