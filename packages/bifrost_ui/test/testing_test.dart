import 'package:bifrost_ui/testing.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<double> _width(WidgetTester t, TextStyle style) async {
  await t.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Text('Bifrost', style: style)),
    ),
  );

  return t.getSize(find.text('Bifrost')).width;
}

void main() {
  testWidgets(
    'GivenTheManifest_WhenFontsAreLoaded_ThenTextInGeistHasGeistMetrics',
    (t) async {
      await t.runAsync(loadBifrostFonts);

      final geist = await _width(
        t,
        const TextStyle(
          fontFamily: 'Geist',
          package: 'bifrost_ui',
          fontSize: 40,
        ),
      );
      final ahem = await _width(
        t,
        const TextStyle(fontFamily: 'Ahem', fontSize: 40),
      );

      expect(ahem, closeTo(7 * 40, 0.01));
      expect((geist - ahem).abs(), greaterThan(1));
    },
  );

  testWidgets(
    'GivenFontsAreLoadedTwice_WhenMeasuringGeist_ThenTheWidthIsUnchanged',
    (t) async {
      await t.runAsync(loadBifrostFonts);
      const style = TextStyle(
        fontFamily: 'Geist',
        package: 'bifrost_ui',
        fontSize: 40,
      );
      final first = await _width(t, style);

      await t.runAsync(loadBifrostFonts);

      expect(await _width(t, style), first);
    },
  );

  test('GivenTheManifest_WhenItIsRead_ThenItListsGeist', () async {
    final manifest = await rootBundle.loadString('FontManifest.json');

    expect(manifest, contains('Geist'));
  });
}
