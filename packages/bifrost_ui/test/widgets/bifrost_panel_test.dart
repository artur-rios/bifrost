import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

const double _panelSize = 200;
const Color _overflowColor = Color(0xFF123456);

Future<void> _pumpPanel(
  WidgetTester t, {
  required bool floating,
  Widget child = const TextField(),
}) {
  return pumpBody(
    t,
    Center(
      child: SizedBox.square(
        dimension: _panelSize,
        child: BifrostPanel(floating: floating, child: child),
      ),
    ),
  );
}

/// The render objects from the field's up to the panel's own, by type.
List<Type> _renderChain(WidgetTester t) {
  final panel = t.renderObject(find.byType(BifrostPanel));
  final chain = <Type>[];
  RenderObject? node = t.renderObject(find.byType(TextField));
  while (node != null && !identical(node, panel)) {
    chain.add(node.runtimeType);
    node = node.parent;
  }
  expect(node, same(panel), reason: 'the field is not inside the panel');
  chain.add(panel.runtimeType);

  return chain;
}

/// The widgets from the field's element up to the panel's, by type.
List<Type> _elementChain(WidgetTester t) {
  final chain = <Type>[];
  t.element(find.byType(TextField)).visitAncestorElements((element) {
    chain.add(element.widget.runtimeType);
    return element.widget is! BifrostPanel;
  });

  return chain;
}

Material _material(WidgetTester t) => t.widget<Material>(
  find
      .descendant(
        of: find.byType(BifrostPanel),
        matching: find.byType(Material),
      )
      .first,
);

void main() {
  testWidgets(
    'GivenAPanelHoldingAField_WhenFloatingFlipsTrueFalseTrue_ThenTheFieldItsRenderObjectAndTheTreeAboveItAreKept',
    (t) async {
      await _pumpPanel(t, floating: true);
      final field = t.state(find.byType(TextField));
      final render = t.renderObject(find.byType(TextField));
      final renderChain = _renderChain(t);
      final elementChain = _elementChain(t);

      for (final floating in <bool>[false, true]) {
        await _pumpPanel(t, floating: floating);
        final reason = 'floating: $floating';

        expect(t.takeException(), isNull, reason: reason);
        expect(t.state(find.byType(TextField)), same(field), reason: reason);
        expect(
          t.renderObject(find.byType(TextField)),
          same(render),
          reason: reason,
        );
        expect(_renderChain(t), renderChain, reason: reason);
        expect(_elementChain(t), elementChain, reason: reason);
      }
    },
  );

  testWidgets(
    'GivenANonFloatingPanel_WhenPainted_ThenItsCornersAreSquareAndItDoesNotClip',
    (t) async {
      // A child that paints past the panel's edges, centred on it.
      await _pumpPanel(
        t,
        floating: false,
        child: const OverflowBox(
          maxWidth: _panelSize * 2,
          maxHeight: _panelSize * 2,
          child: ColoredBox(color: _overflowColor, child: SizedBox.expand()),
        ),
      );

      // As 0.1.0 drew it: no radius and no clip.
      final material = _material(t);
      expect(material.clipBehavior, Clip.none);
      final shape = material.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.zero);

      final panel = t.renderObject(find.byType(BifrostPanel));
      final background = BifrostColors.of(t.element(find.byType(BifrostPanel)))
          .background;
      expect(
        panel,
        paints..path(
          color: background,
          includes: const <Offset>[
            Offset(0.5, 0.5),
            Offset(_panelSize - 0.5, 0.5),
            Offset(0.5, _panelSize - 0.5),
            Offset(_panelSize - 0.5, _panelSize - 0.5),
          ],
        ),
      );
      // The child is drawn whole, past the panel's bounds on every side.
      expect(
        panel,
        paints..rect(
          rect: const Rect.fromLTWH(
            -_panelSize / 2,
            -_panelSize / 2,
            _panelSize * 2,
            _panelSize * 2,
          ),
          color: _overflowColor,
        ),
      );
      expect(panel, paintsExactlyCountTimes(#clipPath, 0));
      expect(panel, paintsExactlyCountTimes(#clipRRect, 0));
      expect(panel, paintsExactlyCountTimes(#clipRect, 0));
    },
  );

  testWidgets(
    'GivenAFloatingPanel_WhenPainted_ThenItsCornersAreRoundedAndItClips',
    (t) async {
      await _pumpPanel(t, floating: true);

      final material = _material(t);
      expect(material.clipBehavior, Clip.antiAlias);
      final shape = material.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(BifrostRadius.card));

      final panel = t.renderObject(find.byType(BifrostPanel));
      expect(
        panel,
        paints..path(
          includes: const <Offset>[Offset(_panelSize / 2, _panelSize / 2)],
          excludes: const <Offset>[Offset(0.5, 0.5)],
        ),
      );
      expect(panel, paints..clipPath());
    },
  );
}
