import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/src/theme/components/focus_ring_border.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _focused = {WidgetState.focused};
const _idle = <WidgetState>{};

ThemeData _light() => BifrostTheme.light(accent: BifrostAccents.heimdall);
ThemeData _dark() => BifrostTheme.dark(accent: BifrostAccents.heimdall);

/// The border [shape] resolves to in [states], which must be a stadium or a
/// circle in a [FocusRingBorder], ringed exactly when focused.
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
        'filled': (mid.filledButtonTheme.style, StadiumBorder),
        'elevated': (mid.elevatedButtonTheme.style, StadiumBorder),
        'outlined': (mid.outlinedButtonTheme.style, StadiumBorder),
        'text': (mid.textButtonTheme.style, StadiumBorder),
        'icon': (mid.iconButtonTheme.style, CircleBorder),
        'segmented': (mid.segmentedButtonTheme.style, StadiumBorder),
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
