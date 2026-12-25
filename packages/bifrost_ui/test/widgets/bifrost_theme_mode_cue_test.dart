import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

/// The glyph of each mode when its segment is selected, and when it is not:
/// the selected segment is told apart by a filled glyph, not by colour alone.
const Map<ThemeMode, (IconData, IconData)> _glyphs = {
  ThemeMode.system: (Icons.brightness_auto, Icons.brightness_auto_outlined),
  ThemeMode.light: (Icons.light_mode, Icons.light_mode_outlined),
  ThemeMode.dark: (Icons.dark_mode, Icons.dark_mode_outlined),
};

final Map<String, ThemeData Function()> _themes = {
  'Light': lightTheme,
  'Dark': darkTheme,
};

/// Labelled at 600; icon-only at 360 (Ahem's wide glyphs do not fit there).
const Map<String, double> _layouts = {'Labelled': 600, 'IconOnly': 360};

Future<void> _pump(
  WidgetTester t,
  ThemeData theme,
  double width,
  ThemeMode value,
) async {
  sizeWindow(t, width);
  await pumpBody(
    t,
    Padding(
      padding: const EdgeInsets.all(16),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: BifrostThemeModeControl(value: value, onChanged: (_) {}),
      ),
    ),
    theme: theme,
  );
}

/// The glyph drawn in the segment of [mode].
IconData _glyphOf(WidgetTester t, ThemeMode mode) {
  final (filled, outlined) = _glyphs[mode]!;
  final hasFilled = find.byIcon(filled).evaluate().isNotEmpty;
  final hasOutlined = find.byIcon(outlined).evaluate().isNotEmpty;
  expect(hasFilled != hasOutlined, isTrue, reason: '$mode draws one glyph');

  return hasFilled ? filled : outlined;
}

void main() {
  for (final MapEntry(key: themeName, value: theme) in _themes.entries) {
    for (final MapEntry(key: layout, value: width) in _layouts.entries) {
      testWidgets('GivenEachValue_WhenRendered$themeName$layout'
          '_ThenOnlyTheSelectedSegmentDrawsItsFilledGlyph', (t) async {
        for (final value in ThemeMode.values) {
          await _pump(t, theme(), width, value);

          expect(
            find.text('Light').evaluate().isNotEmpty,
            layout == 'Labelled',
          );
          var filledCount = 0;
          for (final mode in ThemeMode.values) {
            final (filled, outlined) = _glyphs[mode]!;
            final glyph = _glyphOf(t, mode);
            expect(
              glyph,
              mode == value ? filled : outlined,
              reason: '$mode with $value selected',
            );
            if (glyph == filled) filledCount++;
          }
          expect(filledCount, 1, reason: '$value selected');
        }
      });

      testWidgets('GivenFocusOnTheSelectedSegment_WhenRendered$themeName$layout'
          '_ThenItStillDrawsItsFilledGlyph', (t) async {
        await _pump(t, theme(), width, ThemeMode.light);

        // Tab until the primary focus is the Light segment's.
        bool lightFocused() {
          final focused = FocusManager.instance.primaryFocus?.context;
          if (focused == null) return false;

          return find
              .descendant(
                of: find.byElementPredicate((e) => e == focused),
                matching: find.byIcon(Icons.light_mode),
              )
              .evaluate()
              .isNotEmpty;
        }

        for (var i = 0; i < 6 && !lightFocused(); i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pump();
        }
        expect(lightFocused(), isTrue);
        await t.pumpAndSettle();

        expect(find.byIcon(Icons.light_mode), findsOneWidget);
        expect(find.byIcon(Icons.light_mode_outlined), findsNothing);
        expect(find.byIcon(Icons.brightness_auto_outlined), findsOneWidget);
        expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
      });
    }

    testWidgets(
      'GivenEitherLayout_WhenRendered${themeName}_ThenItsWidthIsAsBeforeTheCue',
      (t) async {
        // Measured before the filled glyphs were added (Ahem fonts).
        for (final (width, scale, expected) in [
          (360.0, 1.0, 192.0),
          (360.0, 2.0, 192.0),
          (600.0, 1.0, 432.0),
        ]) {
          sizeWindow(t, width);
          await pumpBody(
            t,
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: BifrostThemeModeControl(
                  value: ThemeMode.light,
                  onChanged: (_) {},
                ),
              ),
            ),
            theme: theme(),
            textScale: scale,
          );

          expect(
            t.getSize(find.byType(SegmentedButton<ThemeMode>)),
            Size(expected, 48),
            reason: '$width x$scale',
          );
        }
      },
    );
  }
}
