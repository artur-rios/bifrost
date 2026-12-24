import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'GivenHeimdallAccent_WhenLightThemeIsBuilt_ThenTheSchemeCarriesTheTokens',
    () {
      final t = BifrostTheme.light(accent: BifrostAccents.heimdall);

      expect(t.colorScheme.primary, const Color(0xFF1459B3));
      expect(t.colorScheme.onPrimary, const Color(0xFFFFFFFF));
      expect(t.colorScheme.surface, const Color(0xFFFFFFFF));
      expect(t.colorScheme.onSurfaceVariant, const Color(0xFF5C5C5C));
      expect(t.colorScheme.outline, const Color(0xFF858585));
      expect(t.colorScheme.surfaceTint, const Color(0x00000000));
      expect(t.useMaterial3, isTrue);
      expect(t.brightness, Brightness.light);
    },
  );

  test('GivenHeimdallAccent_WhenDarkThemeIsBuilt_ThenTheVividAccentCarriesNearBlackText', () {
    final t = BifrostTheme.dark(accent: BifrostAccents.heimdall);

    expect(t.colorScheme.primary, const Color(0xFF62B0FF));
    expect(t.colorScheme.onPrimary, const Color(0xFF0B0B0B));
    expect(t.scaffoldBackgroundColor, const Color(0xFF121212));
  });

  test('GivenATheme_WhenTheExtensionIsRead_ThenSemanticsAndGroundAreThere', () {
    final c = BifrostTheme.dark(accent: BifrostAccents.moneta)
        .extension<BifrostColors>()!;

    expect(c.ground, const Color(0xFF000000));
    expect(c.success, const Color(0xFF4CC38A));
    expect(c.accent, const Color(0xFF3DDC84));
  });

  test('GivenTheTextTheme_WhenRead_ThenDisplayAndBodyFollowTheScale', () {
    final tt = BifrostTheme.light(accent: BifrostAccents.heimdall).textTheme;

    expect(tt.displayLarge!.fontSize, 52);
    expect(tt.displayLarge!.fontWeight, FontWeight.w800);
    expect(tt.displayLarge!.height, closeTo(1, 0.001));
    expect(tt.displayMedium!.height, closeTo(42 / 40, 0.001));
    expect(tt.displaySmall!.fontSize, 34);
    expect(tt.displayLarge!.letterSpacing, closeTo(52 * -0.04, 0.001));
    expect(tt.bodyMedium!.fontSize, 15);
    expect(tt.bodyMedium!.height, closeTo(22 / 15, 0.001));
    expect(tt.bodyMedium!.fontFamily, 'packages/bifrost_ui/Geist');
    expect(tt.labelSmall!.letterSpacing, closeTo(12 * 0.07, 0.001));
    expect(tt.titleMedium!.fontSize, 15.5);
    expect(tt.labelLarge!.fontWeight, FontWeight.w700);
    expect(tt.bodySmall!.fontSize, 13.5);
  });

  test('GivenTheTextTheme_WhenRead_ThenTextUsesTheTextColour', () {
    final t = BifrostTheme.dark(accent: BifrostAccents.heimdall);

    expect(t.textTheme.bodyMedium!.color, const Color(0xFFFFFFFF));
  });

  test('GivenATheme_WhenTheFontFamilyIsRead_ThenItIsGeistFromThePackage', () {
    final t = BifrostTheme.light(accent: BifrostAccents.heimdall);

    expect(t.textTheme.bodyLarge!.fontFamily, 'packages/bifrost_ui/Geist');
  });

  test('GivenTouchTargetsTrueOrFalse_WhenThemesAreBuilt_ThenBothBuildOnAnyPlatform', () {
    for (final touch in [true, false]) {
      final light = BifrostTheme.light(
        accent: BifrostAccents.heimdall,
        touchTargets: touch,
      );
      final dark = BifrostTheme.dark(
        accent: BifrostAccents.heimdall,
        touchTargets: touch,
      );

      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
    }
  });

  test('GivenNoTouchTargetsArgument_WhenThemeIsBuilt_ThenItBuilds', () {
    final t = BifrostTheme.light(accent: BifrostAccents.mosaic);

    expect(t.extension<BifrostColors>(), isNotNull);
  });

  test('GivenEveryAccent_WhenEitherThemeIsBuilt_ThenInversePrimaryReads4Point5OnInverseSurface', () {
    double contrast(Color a, Color b) {
      final l1 = a.computeLuminance();
      final l2 = b.computeLuminance();
      final hi = l1 > l2 ? l1 : l2;
      final lo = l1 > l2 ? l2 : l1;
      return (hi + 0.05) / (lo + 0.05);
    }

    const accents = [
      BifrostAccents.heimdall,
      BifrostAccents.moneta,
      BifrostAccents.fortuna,
      BifrostAccents.cerberus,
      BifrostAccents.orpheus,
      BifrostAccents.alexandria,
      BifrostAccents.chimera,
      BifrostAccents.maestro,
      BifrostAccents.mosaic,
    ];
    for (final accent in accents) {
      for (final t in [
        BifrostTheme.light(accent: accent),
        BifrostTheme.dark(accent: accent),
      ]) {
        final ratio = contrast(
          t.colorScheme.inversePrimary,
          t.colorScheme.inverseSurface,
        );

        expect(ratio, greaterThanOrEqualTo(4.5));
      }
    }
  });

  test('GivenNoInversePrimary_WhenTheSchemeIsBuilt_ThenItIsOnInverse', () {
    final c = BifrostColors.resolve(
      brightness: Brightness.light,
      accent: BifrostAccents.heimdall,
    );

    expect(bifrostColorScheme(c, Brightness.light).inversePrimary, c.onInverse);
  });
}
