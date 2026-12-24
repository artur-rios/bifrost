import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('GivenTheControl_WhenRendered_ThenTheOrderIsSystemLightDark', (
    t,
  ) async {
    sizeWindow(t, 600);

    await pumpBody(
      t,
      BifrostThemeModeControl(value: ThemeMode.system, onChanged: (_) {}),
    );

    final button = t.widget<SegmentedButton<ThemeMode>>(
      find.byType(SegmentedButton<ThemeMode>),
    );
    expect(button.segments.map((s) => s.value), [
      ThemeMode.system,
      ThemeMode.light,
      ThemeMode.dark,
    ]);
    expect(
      t.getTopLeft(find.text('System')).dx,
      lessThan(t.getTopLeft(find.text('Light')).dx),
    );
    expect(
      t.getTopLeft(find.text('Light')).dx,
      lessThan(t.getTopLeft(find.text('Dark')).dx),
    );
    expect(find.byIcon(Icons.brightness_auto), findsOneWidget);
    expect(find.byIcon(Icons.light_mode), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
  });

  testWidgets('GivenAValue_WhenRendered_ThenThatSegmentIsSelected', (t) async {
    sizeWindow(t, 600);

    await pumpBody(
      t,
      BifrostThemeModeControl(value: ThemeMode.light, onChanged: (_) {}),
    );

    final button = t.widget<SegmentedButton<ThemeMode>>(
      find.byType(SegmentedButton<ThemeMode>),
    );
    expect(button.selected, {ThemeMode.light});
  });

  testWidgets('GivenTheControl_WhenDarkIsTapped_ThenOnChangedGetsDark', (
    t,
  ) async {
    sizeWindow(t, 600);
    ThemeMode? changed;

    await pumpBody(
      t,
      BifrostThemeModeControl(
        value: ThemeMode.system,
        onChanged: (mode) => changed = mode,
      ),
    );
    await t.tap(find.text('Dark'));

    expect(changed, ThemeMode.dark);
  });

  testWidgets('GivenCustomLabels_WhenRendered_ThenTheyAreShown', (t) async {
    sizeWindow(t, 600);

    await pumpBody(
      t,
      BifrostThemeModeControl(
        value: ThemeMode.system,
        onChanged: (_) {},
        systemLabel: 'Sistema',
        lightLabel: 'Claro',
        darkLabel: 'Escuro',
      ),
    );

    expect(find.text('Sistema'), findsOneWidget);
    expect(find.text('Claro'), findsOneWidget);
    expect(find.text('Escuro'), findsOneWidget);
    expect(find.text('Dark'), findsNothing);
  });

  testWidgets('GivenRoomForTheLabels_WhenRendered_ThenTheyAreShown', (t) async {
    sizeWindow(t, 600);

    await pumpBody(
      t,
      Align(
        alignment: Alignment.topLeft,
        child: BifrostThemeModeControl(
          value: ThemeMode.system,
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.text('System'), findsOneWidget);
    expect(find.byTooltip('System'), findsNothing);
  });

  testWidgets('GivenNoRoomForTheLabels_WhenRendered_ThenItIsIconOnly', (
    t,
  ) async {
    sizeWindow(t, 360);
    final handle = t.ensureSemantics();
    ThemeMode? changed;

    await pumpBody(
      t,
      Padding(
        padding: const EdgeInsets.all(16),
        child: BifrostThemeModeControl(
          value: ThemeMode.system,
          onChanged: (mode) => changed = mode,
        ),
      ),
      textScale: 2,
    );

    expect(t.takeException(), isNull);
    expect(find.text('System'), findsNothing);
    expect(find.byTooltip('System'), findsOneWidget);
    expect(find.byTooltip('Light'), findsOneWidget);
    expect(find.byTooltip('Dark'), findsOneWidget);
    expect(find.bySemanticsLabel('Dark'), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
    await t.tap(find.byIcon(Icons.dark_mode));
    expect(changed, ThemeMode.dark);
    handle.dispose();
  });

  testWidgets('GivenEitherLayout_WhenChecked_ThenContrastAndTargetsPass', (
    t,
  ) async {
    for (final theme in [lightTheme(), darkTheme()]) {
      for (final scale in [1.0, 2.0]) {
        sizeWindow(t, 360);
        final handle = t.ensureSemantics();

        await pumpBody(
          t,
          Padding(
            padding: const EdgeInsets.all(16),
            child: BifrostThemeModeControl(
              value: ThemeMode.light,
              onChanged: (_) {},
            ),
          ),
          theme: theme,
          textScale: scale,
        );

        expect(t.takeException(), isNull);
        await expectLater(t, meetsGuideline(textContrastGuideline));
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      }
    }
  });
}
