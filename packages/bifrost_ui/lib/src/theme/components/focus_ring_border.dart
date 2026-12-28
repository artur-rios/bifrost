import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../../tokens.g.dart';
import 'control_border.dart';

/// A control's own [shape] and, when [ring] is given, a ring [ringWidth] wide
/// at [gap] outside it: the design's focus ring, drawn by the component's own
/// border so that no widget has to be wrapped.
///
/// The ring is painted outside the shape's rect and is not part of its
/// [dimensions], so a focused control keeps its size and its layout.
@immutable
class FocusRingBorder extends OutlinedBorder {
  const FocusRingBorder({
    required this.shape,
    this.ring,
    this.ringWidth = BifrostSizes.focusRing,
    this.gap = BifrostSizes.focusOffset,
  });

  final OutlinedBorder shape;

  /// The ring's colour; null paints none.
  final Color? ring;
  final double ringWidth;
  final double gap;

  @override
  BorderSide get side => shape.side;

  @override
  EdgeInsetsGeometry get dimensions => shape.dimensions;

  @override
  bool get preferPaintInterior => shape.preferPaintInterior;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      shape.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      shape.getOuterPath(rect, textDirection: textDirection);

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) {
    shape.paintInterior(canvas, rect, paint, textDirection: textDirection);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    shape.paint(canvas, rect, textDirection: textDirection);
    final ring = this.ring;
    if (ring == null || ringWidth <= 0) return;

    // The same shape around a rect [gap] larger, stroked outside its edge. A
    // stadium rounds itself to the larger rect; a control's rounded corners
    // grow by the gap, so that the ring stays [gap] away round them too.
    final around = switch (shape) {
      final ControlBorder control => control.around(gap),
      _ => shape,
    };
    around
        .copyWith(
          side: BorderSide(
            color: ring,
            width: ringWidth,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        )
        .paint(canvas, rect.inflate(gap), textDirection: textDirection);
  }

  @override
  FocusRingBorder copyWith({BorderSide? side}) {
    return FocusRingBorder(
      shape: shape.copyWith(side: side),
      ring: ring,
      ringWidth: ringWidth,
      gap: gap,
    );
  }

  @override
  ShapeBorder scale(double t) {
    return FocusRingBorder(
      shape: shape.scale(t) as OutlinedBorder,
      ring: ring,
      ringWidth: ringWidth * t,
      gap: gap * t,
    );
  }

  static FocusRingBorder? _from(ShapeBorder? border) => switch (border) {
    final FocusRingBorder b => b,
    final OutlinedBorder b => FocusRingBorder(shape: b),
    _ => null,
  };

  static FocusRingBorder _lerp(FocusRingBorder a, FocusRingBorder b, double t) {
    if (t == 0) return a;
    if (t == 1) return b;
    // A ring that appears or goes fades from or to its own colour, clear.
    final from = a.ring ?? b.ring?.withValues(alpha: 0);
    final to = b.ring ?? a.ring?.withValues(alpha: 0);

    return FocusRingBorder(
      shape: OutlinedBorder.lerp(a.shape, b.shape, t)!,
      ring: Color.lerp(from, to, t),
      ringWidth: lerpDouble(a.ringWidth, b.ringWidth, t)!,
      gap: lerpDouble(a.gap, b.gap, t)!,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    final from = _from(a);
    return from == null ? super.lerpFrom(a, t) : _lerp(from, this, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    final to = _from(b);
    return to == null ? super.lerpTo(b, t) : _lerp(this, to, t);
  }

  @override
  bool operator ==(Object other) {
    return other.runtimeType == runtimeType &&
        other is FocusRingBorder &&
        other.shape == shape &&
        other.ring == ring &&
        other.ringWidth == ringWidth &&
        other.gap == gap;
  }

  @override
  int get hashCode => Object.hash(shape, ring, ringWidth, gap);

  @override
  String toString() => 'FocusRingBorder($shape, ring: $ring)';
}

/// A [FocusRingBorder] that resolves itself per state: [shape] alone, and in
/// the focused state with a ring in [focusRing].
///
/// For the component themes whose shape is an [OutlinedBorder] that may be a
/// [WidgetStateProperty] (chips, the floating action button). Unlike
/// `WidgetStateOutlinedBorder.resolveWith`, which is a square-cornered
/// rectangle underneath, it is the shape itself, so a theme lerp (light to
/// dark) keeps the shape and the ring on focus at every step.
@immutable
class FocusRingStateBorder extends FocusRingBorder
    implements WidgetStateProperty<OutlinedBorder?> {
  const FocusRingStateBorder({
    required super.shape,
    required this.focusRing,
    super.ringWidth,
    super.gap,
  });

  /// The ring's colour in the focused state.
  final Color focusRing;

  @override
  OutlinedBorder resolve(Set<WidgetState> states) => FocusRingBorder(
    shape: shape,
    ring: states.contains(WidgetState.focused) ? focusRing : null,
    ringWidth: ringWidth,
    gap: gap,
  );

  @override
  FocusRingStateBorder copyWith({BorderSide? side}) {
    return FocusRingStateBorder(
      shape: shape.copyWith(side: side),
      focusRing: focusRing,
      ringWidth: ringWidth,
      gap: gap,
    );
  }

  @override
  ShapeBorder scale(double t) {
    return FocusRingStateBorder(
      shape: shape.scale(t) as OutlinedBorder,
      focusRing: focusRing,
      ringWidth: ringWidth * t,
      gap: gap * t,
    );
  }

  static FocusRingStateBorder _lerpStates(
    FocusRingStateBorder a,
    FocusRingStateBorder b,
    double t,
  ) {
    if (t == 0) return a;
    if (t == 1) return b;

    return FocusRingStateBorder(
      shape: OutlinedBorder.lerp(a.shape, b.shape, t)!,
      focusRing: Color.lerp(a.focusRing, b.focusRing, t)!,
      ringWidth: lerpDouble(a.ringWidth, b.ringWidth, t)!,
      gap: lerpDouble(a.gap, b.gap, t)!,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is FocusRingStateBorder
      ? _lerpStates(a, this, t)
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is FocusRingStateBorder ? _lerpStates(this, b, t) : super.lerpTo(b, t);

  @override
  bool operator ==(Object other) {
    return super == other &&
        other is FocusRingStateBorder &&
        other.focusRing == focusRing;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, focusRing);

  @override
  String toString() => 'FocusRingStateBorder($shape, focusRing: $focusRing)';
}

/// [shape] with no ring and, in the focused state, with a ring in [ring]:
/// the value of a component theme's state-dependent shape.
OutlinedBorder Function(Set<WidgetState>) ringWhenFocused(
  OutlinedBorder shape,
  Color ring,
) {
  final plain = FocusRingBorder(shape: shape);
  final ringed = FocusRingBorder(shape: shape, ring: ring);

  return (s) => s.contains(WidgetState.focused) ? ringed : plain;
}

/// [overlay] in the focused state (not while pressed), and [otherwise] in
/// the others: null leaves those to the component's defaults.
WidgetStateProperty<Color?> focusedOverlay(Color overlay, {Color? otherwise}) {
  return WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.focused) && !s.contains(WidgetState.pressed)
        ? overlay
        : otherwise,
  );
}
