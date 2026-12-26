import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

ThemeData _theme(bool touch) =>
    BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: touch);

/// The one-line height of a control under the theme of [touch].
double _control(bool touch) =>
    touch ? BifrostSizes.controlTouch : BifrostSizes.control;

/// A label that takes two lines in a button 160 px wide (three beside an
/// icon).
const String _twoLines = 'Export reports';

const String _oneLine = 'Save';

/// Each button the theme pads, with [label]: the label-only variants and the
/// icon-and-label one, which Material pads through the same style.
Map<String, Widget> _buttons(String label) => <String, Widget>{
  'filled': FilledButton(onPressed: () {}, child: Text(label)),
  'filled icon': FilledButton.icon(
    onPressed: () {},
    icon: const Icon(Icons.add),
    label: Text(label),
  ),
  'tonal': FilledButton.tonal(onPressed: () {}, child: Text(label)),
  'elevated': ElevatedButton(onPressed: () {}, child: Text(label)),
  'outlined': OutlinedButton(onPressed: () {}, child: Text(label)),
  'text': TextButton(onPressed: () {}, child: Text(label)),
};

/// The button's own box (its Material) and its label's.
(Rect, Rect) _boxes(WidgetTester t, String label) {
  final button = find.byWidgetPredicate((w) => w is ButtonStyleButton);
  final material = find
      .descendant(of: button, matching: find.byType(Material))
      .first;

  return (t.getRect(material), t.getRect(find.text(label)));
}

void main() {
  for (final touch in [true, false]) {
    final name = touch ? 'Touch' : 'Desktop';

    testWidgets('GivenATwoLineLabel_WhenDrawn${name}_'
        'ThenItHasRoomAboveAndBelow', (t) async {
      for (final MapEntry(key: what, value: button) in _buttons(
        _twoLines,
      ).entries) {
        await pumpBody(
          t,
          Center(child: SizedBox(width: 160, child: button)),
          theme: _theme(touch),
        );

        final (box, label) = _boxes(t, _twoLines);
        expect(
          label.height,
          greaterThanOrEqualTo(2 * BifrostTypeScale.button.height),
          reason: '$what wraps',
        );
        expect(
          label.top - box.top,
          greaterThanOrEqualTo(BifrostSpace.s8),
          reason: '$what top',
        );
        expect(
          box.bottom - label.bottom,
          greaterThanOrEqualTo(BifrostSpace.s8),
          reason: '$what bottom',
        );
      }
    });

    testWidgets('GivenAOneLineButton_WhenDrawn${name}_'
        'ThenItIsTheControlHeight', (t) async {
      for (final MapEntry(key: what, value: button) in _buttons(
        _oneLine,
      ).entries) {
        await pumpBody(t, Center(child: button), theme: _theme(touch));

        final (box, _) = _boxes(t, _oneLine);
        expect(box.height, _control(touch), reason: what);
      }
    });

    // One line plus the room is 22 x scale + 16: past the control's height
    // from about x1.45 (touch, 48) or x1.27 (desktop, 44). At x2 it is 60.
    testWidgets('GivenAOneLineButtonAtTextScale2_WhenDrawn${name}_'
        'ThenItIsItsLineAndTheRoomTall', (t) async {
      final line = 2 * BifrostTypeScale.button.height;
      for (final MapEntry(key: what, value: button) in _buttons(
        _oneLine,
      ).entries) {
        await pumpBody(
          t,
          Center(child: button),
          theme: _theme(touch),
          textScale: 2,
        );

        final (box, label) = _boxes(t, _oneLine);
        expect(label.height, line, reason: '$what is one line');
        expect(box.height, line + 2 * BifrostSpace.s8, reason: what);
        expect(box.height, greaterThan(_control(touch)), reason: what);
        expect(label.top - box.top, BifrostSpace.s8, reason: '$what top');
        expect(
          box.bottom - label.bottom,
          BifrostSpace.s8,
          reason: '$what bottom',
        );
      }
    });
  }
}
