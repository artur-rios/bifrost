import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

const _longTitle = 'A rather long page title that has to wrap on a phone';

void main() {
  testWidgets('GivenATitle_WhenRendered_ThenItIsASemanticsHeader', (t) async {
    sizeWindow(t, 400);
    final handle = t.ensureSemantics();

    await pumpBody(t, const BifrostPageHeader(title: 'Users'));

    expect(
      t.getSemantics(find.text('Users')),
      matchesSemantics(label: 'Users', isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('GivenASubtitle_WhenRendered_ThenItIsShownInMuted', (t) async {
    sizeWindow(t, 400);

    await pumpBody(
      t,
      const BifrostPageHeader(title: 'Users', subtitle: 'Who can sign in'),
    );

    final style = t.widget<Text>(find.text('Who can sign in')).style;
    expect(style?.color, lightTheme().extension<BifrostColors>()!.muted);
  });

  testWidgets('GivenCompact_WhenRendered_ThenTheActionsSitBelowTheTitle', (
    t,
  ) async {
    sizeWindow(t, 360);

    await pumpBody(
      t,
      const BifrostPageHeader(title: 'Users', actions: [Text('Invite')]),
    );

    expect(
      t.getTopLeft(find.text('Invite')).dy,
      greaterThanOrEqualTo(t.getBottomLeft(find.text('Users')).dy),
    );
  });

  testWidgets('GivenExpanded_WhenRendered_ThenTheActionsSitRightOfTheTitle', (
    t,
  ) async {
    sizeWindow(t, 1280);

    await pumpBody(
      t,
      const BifrostPageHeader(title: 'Users', actions: [Text('Invite')]),
    );

    expect(
      t.getTopLeft(find.text('Invite')).dx,
      greaterThan(t.getTopRight(find.text('Users')).dx),
    );
    expect(t.getTopLeft(find.text('Invite')).dy, lessThan(60));
  });

  testWidgets('GivenEachWindowClass_WhenRendered_ThenTheTitleSizeFollowsIt', (
    t,
  ) async {
    for (final (width, size) in [
      (360.0, 34.0),
      (800.0, 40.0),
      (1280.0, 52.0),
    ]) {
      sizeWindow(t, width);

      await pumpBody(t, const BifrostPageHeader(title: 'Users'));

      expect(t.widget<Text>(find.text('Users')).style?.fontSize, size);
    }
  });

  testWidgets(
    'GivenALongTitleAndActionsAtDoubleText_WhenRendered_ThenNoOverflow',
    (t) async {
      for (final width in [360.0, 800.0]) {
        sizeWindow(t, width);

        await pumpBody(
          t,
          const SingleChildScrollView(
            child: BifrostPageHeader(
              title: _longTitle,
              subtitle: _longTitle,
              actions: [
                FilledButton(onPressed: null, child: Text(_longTitle)),
                OutlinedButton(onPressed: null, child: Text('Second action')),
              ],
            ),
          ),
          textScale: 2,
        );

        expect(t.takeException(), isNull);
      }
    },
  );
}
