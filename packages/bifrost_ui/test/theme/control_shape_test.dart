import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/src/theme/components/focus_ring_border.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

ThemeData _theme({required bool dark, required bool touch}) => dark
    ? BifrostTheme.dark(accent: BifrostAccents.heimdall, touchTargets: touch)
    : BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: touch);

/// The one-line height of a control under the theme of [touch].
double _control(bool touch) =>
    touch ? BifrostSizes.controlTouch : BifrostSizes.control;

/// A label that takes three lines in a button 160 px wide.
const String _longLabel = 'Export every report of the year at once';

/// Points that tell a path's corners in [rect]: just inside the arc of a
/// corner of [radius], and just outside it. A larger radius (an oval) leaves
/// out the first, a square corner takes in the second.
Matcher _cornersOf(Rect rect, double radius) {
  final inside = <Offset>[];
  final outside = <Offset>[];
  for (final (corner, out) in <(Offset, Offset)>[
    (rect.topLeft, const Offset(-1, -1)),
    (rect.topRight, const Offset(1, -1)),
    (rect.bottomLeft, const Offset(-1, 1)),
    (rect.bottomRight, const Offset(1, 1)),
  ]) {
    final centre = corner - out * radius;
    final unit = out / sqrt2;
    inside.add(centre + unit * (radius - 1));
    outside.add(centre + unit * (radius + 1));
  }

  return isPathThat(includes: inside, excludes: outside);
}

Finder _materialIn(Finder button) =>
    find.descendant(of: button, matching: find.byType(Material)).first;

/// The outline a button's Material draws, in its own coordinates.
(Path, Rect) _outlineOf(WidgetTester t, Finder button) {
  final material = _materialIn(button);
  final rect = Offset.zero & t.getSize(material);

  return (t.widget<Material>(material).shape!.getOuterPath(rect), rect);
}

/// [border] painted on [rect], filled and stroked, in a canvas [rect] plus a
/// margin for the ring: its pixels.
Future<Uint8List> _pixels(ShapeBorder border, Rect rect) async {
  final canvasRect = rect.inflate(8);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..translate(-canvasRect.left, -canvasRect.top);
  border.paintInterior(canvas, rect, Paint()..color = const Color(0xFF336699));
  border.paint(canvas, rect);
  final image = recorder.endRecording().toImageSync(
    canvasRect.width.ceil(),
    canvasRect.height.ceil(),
  );
  final bytes = await image.toByteData();
  image.dispose();

  return bytes!.buffer.asUint8List();
}

class _BorderPainter extends CustomPainter {
  const _BorderPainter(this.border, this.rect);

  final ShapeBorder border;
  final Rect rect;

  @override
  void paint(Canvas canvas, Size size) => border.paint(canvas, rect);

  @override
  bool shouldRepaint(_BorderPainter old) => false;
}

void main() {
  for (final touch in [true, false]) {
    for (final dark in [false, true]) {
      final name = '${touch ? 'Touch' : 'Desktop'}${dark ? 'Dark' : 'Light'}';
      testWidgets('GivenAButtonWhoseLabelWraps_WhenDrawn${name}_'
          'ThenItsCornersKeepTheOneLineRadius', (t) async {
        final control = _control(touch);
        final buttons = <Type, Widget>{
          ElevatedButton: ElevatedButton(
            onPressed: () {},
            child: const Text(_longLabel),
          ),
          FilledButton: FilledButton(
            onPressed: () {},
            child: const Text(_longLabel),
          ),
          OutlinedButton: OutlinedButton(
            onPressed: () {},
            child: const Text(_longLabel),
          ),
          TextButton: TextButton(
            onPressed: () {},
            child: const Text(_longLabel),
          ),
        };

        for (final MapEntry(key: type, value: button) in buttons.entries) {
          await pumpBody(
            t,
            Center(child: SizedBox(width: 160, child: button)),
            theme: _theme(dark: dark, touch: touch),
          );

          final (outline, rect) = _outlineOf(t, find.byType(type));
          expect(rect.height, greaterThan(control), reason: '$type wraps');
          expect(outline, _cornersOf(rect, control / 2), reason: '$type');
        }
      });
    }
  }

  // At the default text size a one-line button is the control's height, a
  // stadium. At twice the size its line (44 px) and the room above and below
  // it (16) make it 60 px tall: it keeps the one-line radius as a wrapped
  // button does.
  for (final (scale, grows) in [(1.0, false), (2.0, true)]) {
    testWidgets('GivenAOneLineButtonAtTextScale${scale.toInt()}_WhenDrawn_'
        'ThenItsCornersAreTheOneLineRadius', (t) async {
      const control = BifrostSizes.controlTouch;
      await pumpBody(
        t,
        Center(
          child: FilledButton(onPressed: () {}, child: const Text('Save')),
        ),
        textScale: scale,
      );

      final (outline, rect) = _outlineOf(t, find.byType(FilledButton));
      expect(rect.height, grows ? greaterThan(control) : control);
      expect(outline, _cornersOf(rect, control / 2));
    });
  }

  for (final dark in [false, true]) {
    testWidgets('GivenAVerticalSegmentedButton_WhenDrawn'
        '${dark ? 'Dark' : 'Light'}_ThenItIsARoundedRectangleNotAnOval', (
      t,
    ) async {
      await pumpBody(
        t,
        Center(
          child: SegmentedButton<String>(
            direction: Axis.vertical,
            segments: const <ButtonSegment<String>>[
              ButtonSegment<String>(value: 'system', label: Text('System')),
              ButtonSegment<String>(value: 'light', label: Text('Light')),
              ButtonSegment<String>(value: 'dark', label: Text('Dark')),
            ],
            selected: const <String>{'system'},
            onSelectionChanged: (_) {},
          ),
        ),
        theme: _theme(dark: dark, touch: true),
      );

      const control = BifrostSizes.controlTouch;
      const radius = Radius.circular(control / 2);
      final segmented = find.byType(SegmentedButton<String>);
      expect(t.getSize(segmented).height, 3 * control);

      // The outline as drawn: Material keeps a tap-target padding above and
      // below it, inside the control's box.
      RRect? outline;
      expect(
        segmented,
        paints..something((method, arguments) {
          if (method != #drawDRRect) return false;
          outline = arguments[0] as RRect;

          return true;
        }),
      );
      final rect = outline!.outerRect;
      expect(rect.height, greaterThan(2 * control));
      expect(outline, RRect.fromRectAndRadius(rect, radius));

      // The shape the theme gives it, and the clip of the segments' fills
      // inside its 1 px outline: the selected first segment's tint follows
      // the rounded corners.
      final shape = Theme.of(t.element(segmented))
          .segmentedButtonTheme
          .style!
          .shape!
          .resolve(const <WidgetState>{})!;
      expect(shape.getOuterPath(rect), _cornersOf(rect, control / 2));
      expect(
        segmented,
        paints
          ..clipPath(pathMatcher: _cornersOf(rect.deflate(1), control / 2 - 1)),
      );
    });
  }

  for (final touch in [true, false]) {
    test('GivenAOneLineButton_WhenDrawn${touch ? 'Touch' : 'Desktop'}_'
        'ThenItsOutlineIsTheStadiumOfToday', () async {
      final control = _control(touch);
      final theme = _theme(dark: false, touch: touch);
      final accent = theme.extension<BifrostColors>()!.accent;
      final styles = <String, ButtonStyle>{
        'filled': theme.filledButtonTheme.style!,
        'elevated': theme.elevatedButtonTheme.style!,
        'outlined': theme.outlinedButtonTheme.style!,
        'text': theme.textButtonTheme.style!,
        'segmented': theme.segmentedButtonTheme.style!,
      };
      // A one-line button, a square one, and one under a compact density.
      final rects = <Rect>[
        Rect.fromLTWH(0, 0, 120, control),
        Rect.fromLTWH(0, 0, control, control),
        Rect.fromLTWH(0, 0, 120, control - 8),
      ];
      const side = BorderSide(color: Color(0xFF858585));

      for (final MapEntry(key: name, value: style) in styles.entries) {
        for (final focused in [false, true]) {
          final states = <WidgetState>{if (focused) WidgetState.focused};
          for (final withSide in [false, true]) {
            var shape = style.shape!.resolve(states)!;
            if (withSide) shape = shape.copyWith(side: side);
            final today = FocusRingBorder(
              shape: StadiumBorder(side: withSide ? side : BorderSide.none),
              ring: focused ? accent : null,
            );
            for (final rect in rects) {
              expect(
                await _pixels(shape, rect),
                await _pixels(today, rect),
                reason:
                    '$name ${focused ? 'focused' : 'idle'} '
                    '${withSide ? 'outlined' : 'filled'} ${rect.size}',
              );
            }
          }
        }
      }
    });
  }

  testWidgets('GivenATallFocusedButton_WhenItsRingIsDrawn_'
      'ThenTheRingFollowsItsCornersTwoPixelsOut', (t) async {
    final shape = lightTheme().filledButtonTheme.style!.shape!.resolve(
      const <WidgetState>{WidgetState.focused},
    )!;
    const rect = Rect.fromLTWH(10, 10, 160, 100);
    const radius = BifrostSizes.controlTouch / 2;
    const gap = BifrostSizes.focusOffset;
    const ring = BifrostSizes.focusRing;

    await t.pumpWidget(
      CustomPaint(
        size: const Size(200, 200),
        painter: _BorderPainter(shape, rect),
      ),
    );

    expect(
      find.byType(CustomPaint),
      paints..drrect(
        outer: RRect.fromRectAndRadius(
          rect.inflate(gap + ring),
          const Radius.circular(radius + gap + ring),
        ),
        inner: RRect.fromRectAndRadius(
          rect.inflate(gap),
          const Radius.circular(radius + gap),
        ),
      ),
    );
  });
}
