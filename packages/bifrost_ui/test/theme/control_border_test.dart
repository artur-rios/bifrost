import 'package:bifrost_ui/src/theme/components/control_border.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _side = BorderSide(color: Color(0xFF858585));

void main() {
  test('GivenTwoEqualBorders_WhenCompared_ThenTheyAreEqualWithEqualHashes', () {
    const a = ControlBorder(radius: 24, side: _side);
    const b = ControlBorder(radius: 24, side: _side);

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(const ControlBorder(radius: 22, side: _side)));
    expect(a, isNot(const ControlBorder(radius: 24)));
    expect(a, isNot(const StadiumBorder(side: _side)));
  });

  test('GivenABorder_WhenCopiedWithASide_ThenTheRadiusIsKept', () {
    const a = ControlBorder(radius: 24);

    final copy = a.copyWith(side: _side);

    expect(copy, const ControlBorder(radius: 24, side: _side));
  });

  test('GivenABorder_WhenScaled_ThenRadiusAndSideScale', () {
    const a = ControlBorder(radius: 24, side: BorderSide(width: 2));

    final scaled = a.scale(2) as ControlBorder;

    expect(scaled.radius, 48);
    expect(scaled.side.width, 4);
  });

  test(
    'GivenTheTouchAndDesktopBorders_WhenLerpedHalfway_ThenTheRadiusIsHalfway',
    () {
      const touch = ControlBorder(radius: 24);
      const desktop = ControlBorder(radius: 22);

      expect(
        OutlinedBorder.lerp(touch, desktop, 0.5),
        const ControlBorder(radius: 23),
      );
      expect(OutlinedBorder.lerp(touch, desktop, 0), touch);
      expect(OutlinedBorder.lerp(touch, desktop, 1), desktop);
    },
  );

  test('GivenABorder_WhenItsDimensionsAreRead_ThenTheyAreTheSidesInset', () {
    const a = ControlBorder(radius: 24, side: BorderSide(width: 3));

    expect(a.dimensions, const EdgeInsets.all(3));
  });

  test('GivenARingAroundIt_WhenOutsetByTheGap_ThenItsRadiusGrowsByTheGap', () {
    const a = ControlBorder(radius: 24, side: _side);

    expect(a.around(2), const ControlBorder(radius: 26, side: _side));
  });
}
