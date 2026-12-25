import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('GivenTwoThemesOfDifferentAccents_WhenLerped_ThenTheExtensionLerpsWithoutThrowing', () {
    final a = BifrostColors.resolve(
      brightness: Brightness.light,
      accent: BifrostAccents.heimdall,
    );
    final b = BifrostColors.resolve(
      brightness: Brightness.dark,
      accent: BifrostAccents.moneta,
    );

    final mid = a.lerp(b, 0.5);

    expect(mid, isA<BifrostColors>());
    expect(a.lerp(b, 0).accent, a.accent);
    expect(a.lerp(b, 1).accent, b.accent);
    expect(a.lerp(null, 0.5), same(a));
  });

  test(
    'GivenALightTheme_WhenAColourIsTinted_ThenItIsBlendedOverTheBackground',
    () {
      final c = BifrostColors.resolve(
        brightness: Brightness.light,
        accent: BifrostAccents.heimdall,
      );

      final tinted = c.tint(const Color(0xFF000000));

      // 14% black over white: 255 * 0.86 = 219.3.
      expect(tinted.a, 1);
      expect((tinted.r * 255).round(), closeTo(219, 1));
      expect(c.accentTint, c.tint(c.accent));
    },
  );

  testWidgets('GivenAThemeWithoutTheExtension_WhenOfIsCalled_ThenItFallsBack', (
    tester,
  ) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(),
        home: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    );

    // An app's widget tests pump in a bare MaterialApp: of never throws, and
    // gives the light tokens with the scheme's primary as accent (the cases
    // are in test/widgets/bare_theme_test.dart).
    final colors = BifrostColors.of(captured);
    expect(colors.background, BifrostNeutrals.light.background);
    expect(colors.accent, ThemeData().colorScheme.primary);
  });

  testWidgets('GivenABifrostTheme_WhenOfIsCalled_ThenItReturnsTheExtension', (
    tester,
  ) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MaterialApp(
        theme: BifrostTheme.light(accent: BifrostAccents.heimdall),
        home: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(BifrostColors.of(captured).accent, const Color(0xFF1459B3));
  });
}
