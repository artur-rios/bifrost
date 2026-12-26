import 'dart:math';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/src/theme/components/focus_ring_border.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

// The touch theme (`touchTargets: true`) is the one of Android, iOS and the
// web; the desktop theme (`false`) the one of Windows, macOS and Linux. Each
// test names the one it pumps.
ThemeData _desktopTheme() =>
    BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: false);

const List<BifrostAccent> _accents = <BifrostAccent>[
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

final Finder _button = find.byType(BifrostLinkButton);

Future<void> _pump(
  WidgetTester t,
  Widget button, {
  ThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) async {
  await pumpBody(
    t,
    Directionality(
      textDirection: direction,
      child: Center(child: button),
    ),
    theme: theme,
  );
  await t.pumpAndSettle();
}

/// The WCAG contrast ratio of two opaque colours.
double _ratio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();

  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

TextStyle? _labelStyle(WidgetTester t, String label) =>
    t.renderObject<RenderParagraph>(find.text(label)).text.style;

/// The bounds, in the button's own coordinates, of every shape the button
/// paints in a colour that shows (text is drawn as paragraphs, not shapes).
List<Rect> _visibleShapes(WidgetTester t) {
  final shapes = <Rect>[];
  expect(
    t.renderObject(_button),
    paints..everything((method, args) {
      final paint = args.whereType<Paint>().firstOrNull;
      if (paint == null || paint.color.a == 0) return true;
      final first = args.isEmpty ? null : args.first;
      final bounds = switch (method) {
        #drawRect || #drawOval => first as Rect,
        #drawRRect => (first as RRect).outerRect,
        #drawDRRect => (first as RRect).outerRect,
        #drawPath => (first as Path).getBounds(),
        #drawCircle => Rect.fromCircle(
          center: first as Offset,
          radius: args[1] as double,
        ),
        #drawPaint => Rect.largest,
        _ => null,
      };
      if (bounds != null) shapes.add(bounds);
      return true;
    }),
  );
  return shapes;
}

/// The label's line box, in the button's own coordinates.
Rect _labelBox(WidgetTester t, String label) =>
    t.getRect(find.text(label)).shift(-t.getTopLeft(_button));

void _expectNothingPaintedOutside(WidgetTester t, Rect box, String state) {
  for (final shape in _visibleShapes(t)) {
    expect(
      box.inflate(0.5).contains(shape.topLeft) &&
          box.inflate(0.5).contains(shape.bottomRight),
      isTrue,
      reason: '$state: $shape is painted outside the label $box',
    );
  }
}

void main() {
  group('alignment', () {
    for (final direction in TextDirection.values) {
      for (final label in <String>['Go', 'Change details']) {
        testWidgets('GivenALinkButtonLabelled${label.replaceAll(' ', '')}'
            'In${direction.name.toUpperCase()}UnderTheTouchTheme_WhenLaidOut_'
            'ThenTheLabelStartsAtTheBoxsLeadingEdge', (t) async {
          await _pump(
            t,
            BifrostLinkButton(onPressed: () {}, label: Text(label)),
            direction: direction,
          );

          final box = t.getRect(_button);
          final text = t.getRect(find.text(label));
          if (direction == TextDirection.ltr) {
            expect(text.left, box.left);
          } else {
            expect(text.right, box.right);
          }
        });
      }

      testWidgets('GivenALinkButtonWithAnIcon'
          'In${direction.name.toUpperCase()}UnderTheTouchTheme_WhenLaidOut_'
          'ThenTheIconStartsAtTheBoxsLeadingEdgeAndTheLabelFollowsAfterAGap', (
        t,
      ) async {
        await _pump(
          t,
          BifrostLinkButton(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Add a member'),
          ),
          direction: direction,
        );

        final box = t.getRect(_button);
        final icon = t.getRect(find.byIcon(Icons.add));
        final text = t.getRect(find.text('Add a member'));
        if (direction == TextDirection.ltr) {
          expect(icon.left, box.left);
          expect(text.left, greaterThan(icon.right));
        } else {
          expect(icon.right, box.right);
          expect(text.right, lessThan(icon.left));
        }
      });
    }
  });

  group('tap target', () {
    testWidgets(
      'GivenAShortLabelUnderTheTouchTheme_WhenLaidOut_ThenTheBoxIsAtLeast48By48',
      (t) async {
        await _pump(
          t,
          BifrostLinkButton(onPressed: () {}, label: const Text('Go')),
        );

        final size = t.getSize(_button);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
        // The surface that draws the focus ring is the whole box, so the ring
        // goes round the box.
        final surface = find
            .descendant(of: _button, matching: find.byType(Material))
            .first;
        expect(t.getRect(surface), t.getRect(_button));
      },
    );

    testWidgets(
      'GivenTheDesktopTheme_WhenLaidOut_ThenTheBoxIsAsHighAsTheThemesTextButton',
      (t) async {
        await _pump(
          t,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              BifrostLinkButton(onPressed: () {}, label: const Text('Go')),
              TextButton(onPressed: () {}, child: const Text('Go')),
            ],
          ),
          theme: _desktopTheme(),
        );

        final size = t.getSize(_button);
        expect(size.height, t.getSize(find.byType(TextButton).last).height);
        expect(size.width, greaterThanOrEqualTo(48));
      },
    );

    for (final (name, theme) in <(String, ThemeData Function())>[
      ('Touch', lightTheme),
      ('Desktop', _desktopTheme),
    ]) {
      testWidgets(
        'GivenALinkButtonUnderThe${name}Theme_WhenTappedAtEachCornerOfItsBox_'
        'ThenEachTapPressesItAndATapOnePixelOutsideDoesNot',
        (t) async {
          var presses = 0;
          await _pump(
            t,
            BifrostLinkButton(
              onPressed: () => presses++,
              label: const Text('Change details'),
            ),
            theme: theme(),
          );
          final box = t.getRect(_button);

          final inside = box.deflate(1);
          for (final corner in <Offset>[
            inside.topLeft,
            inside.topRight,
            inside.bottomLeft,
            inside.bottomRight,
          ]) {
            await t.tapAt(corner);
            await t.pumpAndSettle();
          }
          expect(presses, 4);

          final outside = box.inflate(1);
          for (final point in <Offset>[
            outside.centerLeft,
            outside.centerRight,
            outside.topCenter,
            outside.bottomCenter,
            outside.topLeft,
            outside.bottomRight,
          ]) {
            await t.tapAt(point);
            await t.pumpAndSettle();
          }
          expect(presses, 4);
        },
      );
    }
  });

  group('states', () {
    testWidgets(
      'GivenALinkButtonUnderTheTouchTheme_WhenIdle_ThenItIsNotUnderlinedAndPaintsOnlyItsLabel',
      (t) async {
        await _pump(
          t,
          BifrostLinkButton(onPressed: () {}, label: const Text('Change')),
        );

        expect(
          _labelStyle(t, 'Change')?.decoration,
          isNot(TextDecoration.underline),
        );
        expect(_visibleShapes(t), isEmpty);
      },
    );

    testWidgets(
      'GivenALinkButtonUnderTheDesktopTheme_WhenHovered_ThenTheLabelIsUnderlinedAndNothingIsPaintedOutsideItsLine',
      (t) async {
        await _pump(
          t,
          BifrostLinkButton(onPressed: () {}, label: const Text('Change')),
          theme: _desktopTheme(),
        );
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(t.getCenter(_button));
        await t.pumpAndSettle();

        final style = _labelStyle(t, 'Change');
        expect(style?.decoration, TextDecoration.underline);
        // The line takes the label's own colour: it has no colour of its own
        // (a line is then drawn in the text's colour) or that same colour.
        expect(style?.color, isNotNull);
        expect(style?.decorationColor, anyOf(isNull, equals(style?.color)));
        _expectNothingPaintedOutside(t, _labelBox(t, 'Change'), 'hovered');
      },
    );

    testWidgets(
      'GivenALinkButtonUnderTheTouchTheme_WhenPressed_ThenTheLabelIsUnderlinedAndNothingIsPaintedOutsideItsLine',
      (t) async {
        await _pump(
          t,
          BifrostLinkButton(onPressed: () {}, label: const Text('Change')),
        );
        final finger = await t.startGesture(t.getCenter(_button));
        await t.pump(const Duration(milliseconds: 100));
        await t.pump(const Duration(milliseconds: 300));

        expect(_labelStyle(t, 'Change')?.decoration, TextDecoration.underline);
        _expectNothingPaintedOutside(t, _labelBox(t, 'Change'), 'pressed');

        await finger.up();
        await t.pumpAndSettle();
      },
    );

    testWidgets(
      'GivenADisabledLinkButtonUnderTheDesktopTheme_WhenHoveredAndTapped_ThenItIsInTheThemesDisabledColourWithNoUnderline',
      (t) async {
        await _pump(
          t,
          const BifrostLinkButton(onPressed: null, label: Text('Change')),
          theme: _desktopTheme(),
        );
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(t.getCenter(_button));
        await t.pumpAndSettle();
        await t.tap(_button, warnIfMissed: false);
        await t.pumpAndSettle();

        final disabled = _desktopTheme().textButtonTheme.style!.foregroundColor!
            .resolve(<WidgetState>{WidgetState.disabled});
        final style = _labelStyle(t, 'Change');
        expect(style?.color, disabled);
        expect(style?.decoration, isNot(TextDecoration.underline));
        expect(_visibleShapes(t), isEmpty);
        expect(t.takeException(), isNull);
      },
    );
  });

  group('semantics', () {
    testWidgets(
      'GivenAnEnabledLinkButton_WhenSemanticsAreRead_ThenItIsAnEnabledButtonWithItsLabel',
      (t) async {
        final handle = t.ensureSemantics();
        await _pump(
          t,
          BifrostLinkButton(onPressed: () {}, label: const Text('Change')),
        );

        expect(
          t.getSemantics(_button),
          isSemantics(
            label: 'Change',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets(
      'GivenADisabledLinkButton_WhenSemanticsAreRead_ThenItIsAButtonThatIsNotEnabled',
      (t) async {
        final handle = t.ensureSemantics();
        await _pump(
          t,
          const BifrostLinkButton(onPressed: null, label: Text('Change')),
        );

        expect(
          t.getSemantics(_button),
          isSemantics(
            label: 'Change',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
            hasTapAction: false,
          ),
        );
        handle.dispose();
      },
    );
  });

  group('layout', () {
    testWidgets(
      'GivenALabelLongerThanItsParentAtTextScale2_WhenLaidOut_ThenItStaysInsideTheBoxWithoutAnException',
      (t) async {
        await pumpBody(
          t,
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: BifrostLinkButton(
                onPressed: () {},
                label: const Text(
                  'Change the details of every member of the team',
                ),
              ),
            ),
          ),
          textScale: 2,
        );
        await t.pumpAndSettle();

        expect(t.takeException(), isNull);
        final box = t.getRect(find.byType(SizedBox).last);
        final button = t.getRect(_button);
        expect(button.width, lessThanOrEqualTo(box.width));
        final text = t.getRect(find.byType(Text).last);
        expect(text.left, greaterThanOrEqualTo(button.left));
        expect(text.right, lessThanOrEqualTo(button.right));
        expect(text.height, greaterThan(0));
      },
    );

    final shortButton = BifrostLinkButton(
      onPressed: () {},
      label: const Text('Go'),
    );
    for (final (name, build) in <(String, Widget Function())>[
      (
        'ARowWithAFollowingText',
        () => Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[shortButton, const Text('after')],
        ),
      ),
      (
        'AWrap',
        () => Wrap(children: <Widget>[shortButton, const Text('after')]),
      ),
      (
        'AListTileTrailing',
        () => ListTile(title: const Text('Row'), trailing: shortButton),
      ),
    ]) {
      testWidgets(
        'GivenALinkButtonIn${name}_WhenLaidOut_ThenThereIsNoExceptionAndTheBoxIsAtLeast48Wide',
        (t) async {
          await _pump(t, build());

          expect(t.takeException(), isNull);
          expect(t.getSize(_button).width, greaterThanOrEqualTo(48));
        },
      );
    }
  });

  group('contrast', () {
    for (final brightness in Brightness.values) {
      testWidgets(
        'GivenEveryAccentIn${brightness.name}_WhenALinkButtonIsDrawn_'
        'ThenItsLabelIsAtLeast4.5To1AndItsFocusRingAtLeast3To1AgainstBackgroundGroundAndContainer',
        (t) async {
          for (final accent in _accents) {
            final theme = brightness == Brightness.dark
                ? BifrostTheme.dark(accent: accent, touchTargets: true)
                : BifrostTheme.light(accent: accent, touchTargets: true);
            await _pump(
              t,
              BifrostLinkButton(onPressed: () {}, label: const Text('Change')),
              theme: theme,
            );

            final colors = theme.extension<BifrostColors>()!;
            final label = _labelStyle(t, 'Change')!.color!;
            expect(label, colors.accent);
            // The focus ring is the theme's, drawn in the accent: it must meet
            // 3:1 (WCAG 1.4.11) against the same three surfaces.
            final ring =
                (theme.textButtonTheme.style!.shape!.resolve(
                          const <WidgetState>{WidgetState.focused},
                        )!
                        as FocusRingBorder)
                    .ring!;
            for (final (name, tone) in <(String, Color)>[
              ('background', colors.background),
              ('ground', colors.ground),
              ('container', colors.container),
            ]) {
              expect(
                _ratio(label, tone),
                greaterThanOrEqualTo(4.5),
                reason: '$accent on $name',
              );
              expect(
                _ratio(ring, tone),
                greaterThanOrEqualTo(3),
                reason: '$accent focus ring on $name',
              );
            }
          }
        },
      );
    }
  });
}
