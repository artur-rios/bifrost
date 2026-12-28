import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The bundled mono as a fallback family names it: a package's family is
/// registered under `packages/<package>/<family>`.
const String _mono = 'packages/${BifrostFonts.package}/${BifrostFonts.mono}';

const double _size = 40;

/// Glyphs Geist lacks and JetBrains Mono has (read from the fonts' cmaps).
const List<String> _lacking = <String>['✓', '⋮', '✕'];

final List<(String, ThemeData)> _themes = <(String, ThemeData)>[
  ('Light', BifrostTheme.light(accent: BifrostAccents.heimdall)),
  ('Dark', BifrostTheme.dark(accent: BifrostAccents.heimdall)),
];

Future<double> _width(WidgetTester t, String text, TextStyle style) async {
  await t.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Text(text, style: style)),
    ),
  );

  return t.getSize(find.text(text)).width;
}

List<TextStyle?> _slots(TextTheme theme) => <TextStyle?>[
  theme.displayLarge,
  theme.displayMedium,
  theme.displaySmall,
  theme.headlineLarge,
  theme.headlineMedium,
  theme.headlineSmall,
  theme.titleLarge,
  theme.titleMedium,
  theme.titleSmall,
  theme.bodyLarge,
  theme.bodyMedium,
  theme.bodySmall,
  theme.labelLarge,
  theme.labelMedium,
  theme.labelSmall,
];

void main() {
  for (final glyph in _lacking) {
    final code = glyph.codeUnitAt(0).toRadixString(16).toUpperCase();
    testWidgets('GivenTextWithAGlyphGeistLacks_WhenItIsDrawnWithTheBundledFonts_ThenItIsDrawnFromTheMonoNotAsABox'
        '_U$code', (t) async {
      await t.runAsync(loadBifrostFonts);
      final body = _themes.first.$2.textTheme.bodyMedium!.copyWith(
        fontSize: _size,
      );

      final themed = await _width(t, glyph, body);
      final mono = await _width(
        t,
        glyph,
        const TextStyle(
          fontFamily: BifrostFonts.mono,
          package: BifrostFonts.package,
          fontSize: _size,
        ),
      );
      // The box a test font draws for any glyph, a square of the font size.
      final box = await _width(
        t,
        glyph,
        const TextStyle(fontFamily: 'Ahem', fontSize: _size),
      );

      expect(themed, mono);
      expect(box, closeTo(_size, 0.01));
      expect(themed, isNot(closeTo(box, 0.5)));
    });
  }

  test(
    'GivenEitherTheme_WhenAnyTextStyleIsRead_ThenItFallsBackToTheBundledMono',
    () {
      final styles = <String, TextStyle?>{
        'BifrostTextStyles.mono': BifrostTextStyles.mono,
        'BifrostTextStyles.bodyStrong': BifrostTextStyles.bodyStrong,
      };
      for (final (name, theme) in _themes) {
        final text = _slots(theme.textTheme);
        final primary = _slots(theme.primaryTextTheme);
        for (var i = 0; i < text.length; i++) {
          styles['$name textTheme $i'] = text[i];
          styles['$name primaryTextTheme $i'] = primary[i];
        }
        // Component themes build their styles from the same function.
        styles['$name tooltip'] = theme.tooltipTheme.textStyle;
        styles['$name snack bar'] = theme.snackBarTheme.contentTextStyle;
        styles['$name field label'] = theme.inputDecorationTheme.labelStyle;
        styles['$name app bar title'] = theme.appBarTheme.titleTextStyle;
      }

      for (final MapEntry(key: name, value: style) in styles.entries) {
        expect(style, isNotNull, reason: name);
        expect(style!.fontFamilyFallback, <String>[_mono], reason: name);
      }
    },
  );
}
