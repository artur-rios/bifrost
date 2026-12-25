import 'package:bifrost_gallery/main.dart';
import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester t, String page, double width) async {
  t.view.physicalSize = Size(width, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    GalleryApp(
      themeMode: ThemeMode.light,
      page: page,
      touchTargets: width < 600,
    ),
  );
  await t.pumpAndSettle();
}

/// The surface the page sits on: the content panel from medium up, the
/// window in a compact one.
Rect _surface(WidgetTester t, double width) {
  final panel = find.ancestor(
    of: find.byType(BifrostPageHeader),
    matching: find.byType(BifrostPanel),
  );

  return panel.evaluate().isEmpty
      ? Offset.zero & Size(width, 900)
      : t.getRect(panel);
}

void main() {
  for (final (width, inset) in [(360.0, 16.0), (768.0, 24.0), (1440.0, 40.0)]) {
    testWidgets(
      'GivenTheShellPageAt${width.round()}_WhenRendered_ThenItsContentStartsAtThePageInsetUnderTheToolbarsGlyph',
      (t) async {
        await _pump(t, 'shell', width);

        final header = t.getRect(find.byType(BifrostPageHeader));
        expect(header.left - _surface(t, width).left, inset);
        final glyph = t.getRect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byIcon(Icons.arrow_back),
          ),
        );
        expect(header.left, glyph.left);
      },
    );
  }

  testWidgets(
    'GivenAWindowWiderThanTheCap_WhenTheShellPageIsRendered_ThenTheCappedColumnStartsAtThePageInset',
    (t) async {
      await _pump(t, 'shell', 2400);

      final surface = _surface(t, 2400);
      expect(surface.width - 2 * 40, greaterThan(BifrostSizes.listMax));
      final header = t.getRect(find.byType(BifrostPageHeader));
      expect(header.left - surface.left, 40);
      expect(header.width, BifrostSizes.listMax);
    },
  );

  testWidgets(
    'GivenAWindowWiderThanTheCap_WhenTheDataPageIsRendered_ThenTheCappedColumnStartsAtTheStart',
    (t) async {
      await _pump(t, 'data', 2400);

      final surface = _surface(t, 2400);
      final header = t.getRect(find.byType(BifrostPageHeader));
      expect(header.left - surface.left, BifrostSpace.s32);
    },
  );
}
