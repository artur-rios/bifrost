import 'package:bifrost_gallery/main.dart';
import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<(int, int)> _sizes = <(int, int)>[
  (360, 760),
  (768, 1024),
  (1440, 900),
];

String _title(String word) => word[0].toUpperCase() + word.substring(1);

void main() {
  for (final page in galleryPages) {
    for (final mode in const <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
      for (final (width, height) in _sizes) {
        testWidgets(
          'Given${_title(page)}Page_WhenRendered${_title(mode.name)}At${width}_'
          'ThenItMatchesItsGolden',
          (t) async {
            t.view.physicalSize = Size(width.toDouble(), height.toDouble());
            t.view.devicePixelRatio = 1;
            addTearDown(t.view.reset);
            FocusManager.instance.highlightStrategy =
                FocusHighlightStrategy.alwaysTraditional;
            addTearDown(
              () => FocusManager.instance.highlightStrategy =
                  FocusHighlightStrategy.automatic,
            );
            final button = FocusNode();
            final field = FocusNode();
            addTearDown(button.dispose);
            addTearDown(field.dispose);

            await t.pumpWidget(
              GalleryApp(
                themeMode: mode,
                accent: BifrostAccents.heimdall,
                page: page,
                touchTargets: width < 600,
                buttonFocus: button,
                fieldFocus: field,
              ),
            );
            if (page == 'actions') button.requestFocus();
            if (page == 'inputs') field.requestFocus();
            // The indeterminate progress animates forever, so it never settles: a
            // fixed time past the focus and ripple transitions is deterministic.
            await t.pump();
            await t.pump(const Duration(seconds: 1));

            await expectLater(
              find.byType(GalleryApp),
              matchesGoldenFile('goldens/${page}_${mode.name}_$width.png'),
            );
          },
        );
      }
    }
  }
}
