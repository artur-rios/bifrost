import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

const _long = 'A very long status label that cannot fit a phone at double size';

void main() {
  testWidgets('GivenEachTone_WhenRendered_ThenItShowsItsIconAndLabel', (
    t,
  ) async {
    sizeWindow(t, 400);
    final icons = {
      BifrostTone.success: Icons.check_circle_outline,
      BifrostTone.warning: Icons.warning_amber,
      BifrostTone.error: Icons.error_outline,
      BifrostTone.info: Icons.info_outline,
      BifrostTone.neutral: Icons.circle_outlined,
    };

    for (final tone in BifrostTone.values) {
      await pumpBody(t, BifrostStatusPill(label: tone.name, tone: tone));

      expect(find.text(tone.name), findsOneWidget);
      expect(find.byIcon(icons[tone]!), findsOneWidget);
    }
  });

  testWidgets('GivenAnIcon_WhenRendered_ThenItReplacesTheDefault', (t) async {
    sizeWindow(t, 400);

    await pumpBody(
      t,
      const BifrostStatusPill(
        label: 'Paid',
        tone: BifrostTone.success,
        icon: Icons.paid,
      ),
    );

    expect(find.byIcon(Icons.paid), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsNothing);
  });

  testWidgets('GivenSuccess_WhenRendered_ThenTextAndIconAreTheSuccessColour', (
    t,
  ) async {
    sizeWindow(t, 400);
    final success = lightTheme().extension<BifrostColors>()!.success;

    await pumpBody(
      t,
      const BifrostStatusPill(label: 'Paid', tone: BifrostTone.success),
    );

    expect(t.widget<Text>(find.text('Paid')).style?.color, success);
    expect(t.widget<Icon>(find.byType(Icon)).color, success);
  });

  testWidgets('GivenNeutral_WhenRendered_ThenItSitsOnTheContainerTone', (
    t,
  ) async {
    sizeWindow(t, 400);

    await pumpBody(t, const BifrostStatusPill(label: 'Draft'));

    final decoration =
        t
                .widget<DecoratedBox>(
                  find.descendant(
                    of: find.byType(BifrostStatusPill),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as ShapeDecoration;
    expect(
      decoration.color,
      lightTheme().extension<BifrostColors>()!.container,
    );
    expect(decoration.shape, isA<StadiumBorder>());
  });

  testWidgets('GivenTheNormalTextSize_WhenRendered_ThenItIs26High', (t) async {
    sizeWindow(t, 400);

    await pumpBody(t, const Center(child: BifrostStatusPill(label: 'Paid')));

    expect(t.getSize(find.byType(BifrostStatusPill)).height, 26);
  });

  testWidgets('GivenALongLabelAtDoubleText_WhenRendered_ThenItEllipsizes', (
    t,
  ) async {
    sizeWindow(t, 360);

    await pumpBody(
      t,
      const Row(
        children: [Expanded(child: BifrostStatusPill(label: _long))],
      ),
      textScale: 2,
    );

    expect(t.takeException(), isNull);
    expect(t.widget<Text>(find.text(_long)).overflow, TextOverflow.ellipsis);
    expect(t.getSize(find.byType(BifrostStatusPill)).height, greaterThan(26));
  });

  testWidgets('GivenAllTones_WhenChecked_ThenContrastPassesInBothThemes', (
    t,
  ) async {
    for (final theme in [lightTheme(), darkTheme()]) {
      sizeWindow(t, 400);
      final handle = t.ensureSemantics();

      await pumpBody(
        t,
        Column(
          children: [
            for (final tone in BifrostTone.values)
              BifrostStatusPill(label: tone.name, tone: tone),
          ],
        ),
        theme: theme,
      );

      await expectLater(t, meetsGuideline(textContrastGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    }
  });
}
