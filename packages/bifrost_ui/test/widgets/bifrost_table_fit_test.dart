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
    'GivenAFourColumnTableInA768Shell_WhenRendered_ThenTheStatusPillIsInsideTheTable',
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

      // The table's box: the width the collection is given, past which the
      // table scrolls sideways and the panel clips its last column. The
      // table fits in it, and so do the last column's pills.
      final table = t.getRect(
        find.byType(
          BifrostAdaptiveCollection<(String, String, String, String)>,
        ),
      );
      for (final pill in find.byType(BifrostStatusPill).evaluate()) {
        expect(
          t.getRect(find.byWidget(pill.widget)).right,
          lessThanOrEqualTo(table.right),
        );
      }
      expect(
        t.getSize(find.byType(DataTable)).width,
        lessThanOrEqualTo(table.width),
      );
    },
  );
}
