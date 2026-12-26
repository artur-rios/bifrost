import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/src/theme/components/control_border.dart';
import 'package:bifrost_ui/src/theme/components/focus_ring_border.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _focused = {WidgetState.focused};
const _idle = <WidgetState>{};

ThemeData _light() => BifrostTheme.light(accent: BifrostAccents.heimdall);
ThemeData _dark() => BifrostTheme.dark(accent: BifrostAccents.heimdall);

/// The border [shape] resolves to in [states], which must be an [inner]
/// shape (a control's, a stadium or a circle) in a [FocusRingBorder], ringed
/// exactly when focused.
void _expectRingShape(
  Object? shape,
  Set<WidgetState> states,
  Type inner,
  String what,
) {
  final resolved = WidgetStateProperty.resolveAs<ShapeBorder?>(
    shape as ShapeBorder?,
    states,
  );
  expect(resolved, isA<FocusRingBorder>(), reason: '$what $states');
  final ring = resolved! as FocusRingBorder;
  expect(ring.shape.runtimeType, inner, reason: '$what $states');
  expect(
    ring.ring != null,
    states.contains(WidgetState.focused),
    reason: '$what $states',
  );
}

OutlinedBorder? _styleShape(ButtonStyle? style, Set<WidgetState> states) =>
    style!.shape!.resolve(states);

void main() {
  group('theme lerp keeps the text styles', () {
    ThemeData touch(Brightness b, bool on) => b == Brightness.light
        ? BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: on)
        : BifrostTheme.dark(accent: BifrostAccents.heimdall, touchTargets: on);

    for (final (name, from, to) in [
      (
        'LightAndDark',
        touch(Brightness.light, true),
        touch(Brightness.dark, true),
      ),
      (
        'LightTouchAndLightDesktop',
        touch(Brightness.light, true),
        touch(Brightness.light, false),
      ),
      (
        'DarkTouchAndDarkDesktop',
        touch(Brightness.dark, true),
        touch(Brightness.dark, false),
      ),
    ]) {
      test('GivenThe${name}Themes_WhenLerpedAtEveryStep_ThenNothingThrows', () {
        for (final step in [0.0, 0.25, 0.5, 0.75, 1.0]) {
          expect(() => ThemeData.lerp(from, to, step), returnsNormally);
        }
      });
    }

    for (final (name, theme) in [('Light', _light()), ('Dark', _dark())]) {
      testWidgets(
        'GivenThe${name}Theme_WhenItsTextStylesAreReadInAnApp_ThenTheyAreAllCompleteAndTheTitlesInterpolate',
        (t) async {
          late ThemeData seen;
          await t.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Builder(
                builder: (context) {
                  seen = Theme.of(context);

                  return const SizedBox();
                },
              ),
            ),
          );

          // Theme.of merges the text theme into the locale's geometry, which
          // makes every slot a complete style (inherit: false); the component
          // themes' styles must be complete too, or a lerp between the two
          // asserts.
          final text = seen.textTheme;
          final styles = <String, TextStyle?>{
            'displayLarge': text.displayLarge,
            'displayMedium': text.displayMedium,
            'displaySmall': text.displaySmall,
            'headlineSmall': text.headlineSmall,
            'titleLarge': text.titleLarge,
            'titleMedium': text.titleMedium,
            'bodyLarge': text.bodyLarge,
            'bodyMedium': text.bodyMedium,
            'bodySmall': text.bodySmall,
            'labelLarge': text.labelLarge,
            'labelSmall': text.labelSmall,
            'appBar title': seen.appBarTheme.titleTextStyle,
            'dialog title': seen.dialogTheme.titleTextStyle,
            'list tile title': seen.listTileTheme.titleTextStyle,
            'data table heading': seen.dataTableTheme.headingTextStyle,
            'input label': seen.inputDecorationTheme.labelStyle,
          };
          for (final MapEntry(key: slot, value: style) in styles.entries) {
            expect(style, isNotNull, reason: slot);
            expect(style!.inherit, isFalse, reason: slot);
          }
          // The shell swaps the app bar's title between these.
          final titles = [
            seen.appBarTheme.titleTextStyle,
            text.displayMedium,
            text.displayLarge,
          ];
          for (final a in titles) {
            for (final b in titles) {
              expect(() => TextStyle.lerp(a, b, 0.5), returnsNormally);
            }
          }
        },
      );
    }
  });

  group('theme lerp keeps the shapes', () {
    test('GivenTheLightAndDarkThemes_WhenLerpedHalfway_ThenChipAndFabAreStadiumsThatRingWhenFocused', () {
      final mid = ThemeData.lerp(_light(), _dark(), 0.5);
      for (final states in [_idle, _focused]) {
        _expectRingShape(mid.chipTheme.shape, states, StadiumBorder, 'chip');
        _expectRingShape(
          mid.floatingActionButtonTheme.shape,
          states,
          StadiumBorder,
          'fab',
        );
      }
    });

    test('GivenTheLightAndDarkThemes_WhenLerpedHalfway_ThenEveryButtonStyleShapeStillRingsWhenFocused', () {
      final mid = ThemeData.lerp(_light(), _dark(), 0.5);
      final styles = <String, (ButtonStyle?, Type)>{
        'filled': (mid.filledButtonTheme.style, ControlBorder),
        'elevated': (mid.elevatedButtonTheme.style, ControlBorder),
        'outlined': (mid.outlinedButtonTheme.style, ControlBorder),
        'text': (mid.textButtonTheme.style, ControlBorder),
        'icon': (mid.iconButtonTheme.style, CircleBorder),
        'segmented': (mid.segmentedButtonTheme.style, ControlBorder),
      };
      for (final MapEntry(key: name, value: (style, inner)) in styles.entries) {
        for (final states in [_idle, _focused]) {
          _expectRingShape(_styleShape(style, states), states, inner, name);
        }
      }
    });

    testWidgets(
      'GivenAChipAndAFab_WhenTheThemeModeChanges_ThenTheyStayStadiumsMidAnimation',
      (t) async {
        Widget app(ThemeMode mode) => MaterialApp(
          theme: _light(),
          darkTheme: _dark(),
          themeMode: mode,
          home: Scaffold(
            body: Center(
              child: ActionChip(label: const Text('Chip'), onPressed: () {}),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {},
              child: const Icon(Icons.add),
            ),
          ),
        );
        ShapeBorder? shapeIn(Type type) => t
            .widget<Material>(
              find
                  .descendant(
                    of: find.byType(type),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .shape;

        await t.pumpWidget(app(ThemeMode.light));
        await t.pumpWidget(app(ThemeMode.dark));
        await t.pump(const Duration(milliseconds: 100));

        for (final type in [ActionChip, FloatingActionButton]) {
          final shape = shapeIn(type);
          expect(shape, isA<FocusRingBorder>(), reason: '$type: $shape');
          expect(
            (shape! as FocusRingBorder).shape,
            isA<StadiumBorder>(),
            reason: '$type',
          );
        }
        await t.pumpAndSettle();
      },
    );
  });

  group('theme cache and the platform', () {
    test('GivenTwoTouchPlatforms_WhenTheThemeIsAskedOnEach_ThenEachGetsATheme'
        'OfItsOwnPlatform', () {
      try {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        final android = _light();
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        final ios = _light();

        expect(android.platform, TargetPlatform.android);
        expect(ios.platform, TargetPlatform.iOS);
        expect(identical(android, ios), isFalse);
        expect(identical(_light(), ios), isTrue);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });
}
