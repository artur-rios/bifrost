import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// The shape of a control that can grow taller than one line: a button whose
/// label wraps, a segmented button whose segments are stacked.
///
/// One line high or less (at most twice [radius]) it is a stadium, drawn by
/// [StadiumBorder] itself, so a one-line control looks exactly as a stadium
/// does. Taller, it is a rounded rectangle that keeps corners of [radius]: a
/// wrapped button has the corners of the one-line buttons beside it, and a
/// tall control is never an oval.
///
/// A [StadiumBorder] alone rounds by half the shortest side, so a tall control
/// becomes an oval. A [RoundedRectangleBorder] with a radius as large as
/// `BifrostRadius.pill` does not help: a radius larger than half a side is
/// scaled down to fit, to half the shortest side, which is the stadium again.
/// The radius has to be half the one-line height.
@immutable
class ControlBorder extends OutlinedBorder {
  const ControlBorder({super.side, required this.radius});

  /// The corner radius of a control taller than one line: half the height of
  /// a one-line control.
  final double radius;

  /// The same shape around a rect [gap] larger on every side: corners [gap]
  /// rounder, so that a ring drawn with it runs at the same distance from the
  /// control all the way round.
  ControlBorder around(double gap) =>
      ControlBorder(side: side, radius: radius + gap);

  OutlinedBorder _shapeFor(Rect rect) => rect.shortestSide <= 2 * radius
      ? StadiumBorder(side: side)
      : RoundedRectangleBorder(
          side: side,
          borderRadius: BorderRadius.all(Radius.circular(radius)),
        );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  bool get preferPaintInterior => true;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _shapeFor(rect).getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _shapeFor(rect).getOuterPath(rect, textDirection: textDirection);

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) {
    _shapeFor(rect)
        .paintInterior(canvas, rect, paint, textDirection: textDirection);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    _shapeFor(rect).paint(canvas, rect, textDirection: textDirection);
  }

  @override
  ControlBorder copyWith({BorderSide? side}) =>
      ControlBorder(side: side ?? this.side, radius: radius);

  @override
  ShapeBorder scale(double t) =>
      ControlBorder(side: side.scale(t), radius: radius * t);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is ControlBorder
      ? ControlBorder(
          side: BorderSide.lerp(a.side, side, t),
          radius: lerpDouble(a.radius, radius, t)!,
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is ControlBorder
      ? ControlBorder(
          side: BorderSide.lerp(side, b.side, t),
          radius: lerpDouble(radius, b.radius, t)!,
        )
      : super.lerpTo(b, t);

  @override
  bool operator ==(Object other) {
    return other.runtimeType == runtimeType &&
        other is ControlBorder &&
        other.side == side &&
        other.radius == radius;
  }

  @override
  int get hashCode => Object.hash(side, radius);

  @override
  String toString() => 'ControlBorder($side, radius: $radius)';
}
