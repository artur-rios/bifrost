import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

/// flutter_test's `byTooltip` knows the Tooltip of `material.dart`, not the one
/// of `material_ui`, once the tooltip is excluded from semantics.
Finder _tooltip(String message) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == message,
);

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
    // System is selected: its glyph is filled, the others outlined.
    expect(find.byIcon(Icons.brightness_auto), findsOneWidget);
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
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
    expect(_tooltip('System'), findsNothing);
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
    expect(_tooltip('System'), findsOneWidget);
    expect(_tooltip('Light'), findsOneWidget);
    expect(_tooltip('Dark'), findsOneWidget);
    expect(find.bySemanticsLabel('Dark'), findsOneWidget);
    final data = t
        .getSemantics(find.bySemanticsLabel('Dark'))
        .getSemanticsData();
    expect(data.label, 'Dark');
    expect(data.tooltip, isEmpty);
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    await t.tap(find.byIcon(Icons.dark_mode_outlined));
    expect(changed, ThemeMode.dark);
    handle.dispose();
  });

  testWidgets('GivenEitherLayout_WhenChecked_ThenContrastAndTargetsPass', (
    t,
  ) async {
    for (final theme in [lightTheme(), darkTheme()]) {
      for (final (width, scale) in [(360.0, 1.0), (360.0, 2.0), (600.0, 1.0)]) {
        sizeWindow(t, width);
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

  testWidgets('GivenLongLabelsAcrossWidths_WhenRendered_ThenItNeverOverflows', (
    t,
  ) async {
    for (final scale in [1.0, 2.0]) {
      for (var width = 300.0; width <= 700; width += 20) {
        sizeWindow(t, width);

        await pumpBody(
          t,
          Align(
            alignment: Alignment.topLeft,
            child: BifrostThemeModeControl(
              value: ThemeMode.system,
              onChanged: (_) {},
              systemLabel: 'Automático do sistema',
              lightLabel: 'Claro',
              darkLabel: 'Escuro',
            ),
          ),
          textScale: scale,
        );

        expect(t.takeException(), isNull, reason: '$width x$scale');
        expect(
          t.getTopRight(find.byType(SegmentedButton<ThemeMode>)).dx,
          lessThanOrEqualTo(width + 0.01),
          reason: '$width x$scale',
        );
      }
    }
  });
}
