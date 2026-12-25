import 'package:bifrost_ui/src/theme/components/focus_ring_border.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _accent = Color(0xFF1459B3);
const _side = BorderSide(color: Color(0xFF858585));

void main() {
  test('GivenTwoEqualBorders_WhenCompared_ThenTheyAreEqualWithEqualHashes', () {
    const a = FocusRingBorder(
      shape: StadiumBorder(side: _side),
      ring: _accent,
    );
    const b = FocusRingBorder(
      shape: StadiumBorder(side: _side),
      ring: _accent,
    );
    const other = FocusRingBorder(shape: StadiumBorder(side: _side));

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(other));
    expect(a, isNot(const StadiumBorder(side: _side)));
  });

  test('GivenARingedBorder_WhenCopiedWithASide_ThenTheRingIsKept', () {
    const a = FocusRingBorder(shape: StadiumBorder(), ring: _accent);

    final copy = a.copyWith(side: _side);

    expect(copy.side, _side);
    expect(copy.ring, _accent);
    expect(copy.shape, const StadiumBorder(side: _side));
  });

  test('GivenABorder_WhenItsDimensionsAreRead_ThenTheRingAddsNothing', () {
    const plain = StadiumBorder(side: _side);
    const ringed = FocusRingBorder(shape: plain, ring: _accent);

    expect(ringed.dimensions, plain.dimensions);
  });

  test('GivenABorder_WhenScaled_ThenShapeRingAndGapScale', () {
    const a = FocusRingBorder(
      shape: StadiumBorder(side: BorderSide(width: 2)),
      ring: _accent,
    );

    final scaled = a.scale(2) as FocusRingBorder;

    expect(scaled.shape.side.width, 4);
    expect(scaled.ringWidth, 4);
    expect(scaled.gap, 4);
    expect(scaled.ring, _accent);
  });

  test('GivenNoRingAndARing_WhenLerpedHalfway_ThenTheRingFadesIn', () {
    const from = FocusRingBorder(shape: StadiumBorder());
    const to = FocusRingBorder(shape: StadiumBorder(), ring: _accent);

    final mid = ShapeBorder.lerp(from, to, 0.5)! as FocusRingBorder;

    expect(mid.ring!.a, closeTo(0.5, 0.01));
    expect(mid.ring!.r, closeTo(_accent.r, 0.01));
    expect(ShapeBorder.lerp(from, to, 0), from);
    expect(ShapeBorder.lerp(from, to, 1), to);
  });

  test(
    'GivenAPlainStadium_WhenLerpedToARingedBorder_ThenTheResultIsARingedBorder',
    () {
      const to = FocusRingBorder(shape: StadiumBorder(), ring: _accent);

      final mid = ShapeBorder.lerp(const StadiumBorder(), to, 0.5);
      final back = ShapeBorder.lerp(to, const StadiumBorder(), 0.5);

      expect(mid, isA<FocusRingBorder>());
      expect(back, isA<FocusRingBorder>());
      expect((back! as FocusRingBorder).ring!.a, closeTo(0.5, 0.01));
    },
  );

  test('GivenAState_WhenTheThemeShapeIsResolved_ThenOnlyFocusAddsTheRing', () {
    final resolve = ringWhenFocused(const StadiumBorder(), _accent);

    expect((resolve({}) as FocusRingBorder).ring, isNull);
    expect((resolve({WidgetState.hovered}) as FocusRingBorder).ring, isNull);
    expect((resolve({WidgetState.focused}) as FocusRingBorder).ring, _accent);
    // The same instance each time, so a rebuilt control sees no change.
    expect(identical(resolve({}), resolve({})), isTrue);
  });

  test('GivenAState_WhenTheFocusedOverlayIsResolved_ThenOnlyFocusWithoutPressGetsIt', () {
    const overlay = Color(0x750A0A0A);
    const hover = Color(0xFFF6F6F6);
    final p = focusedOverlay(overlay, otherwise: hover);

    expect(p.resolve({WidgetState.focused}), overlay);
    expect(p.resolve({WidgetState.focused, WidgetState.pressed}), hover);
    expect(p.resolve({WidgetState.hovered}), hover);
    expect(focusedOverlay(overlay).resolve({WidgetState.hovered}), isNull);
  });
}
