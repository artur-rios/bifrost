import 'dart:ui' as ui;

import 'package:bifrost_gallery/main.dart';
import 'package:bifrost_gallery/pages/shell.dart' show ShellNavigation;
import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart'
    show RenderRepaintBoundary, debugDisableShadows;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<(int, int)> _sizes = <(int, int)>[
  (360, 760),
  (768, 1024),
  (1440, 900),
];

/// The sizes of the overlay and focus goldens: the compact and the widest.
const List<(int, int)> _ends = <(int, int)>[(360, 760), (1440, 900)];

const List<ThemeMode> _modes = <ThemeMode>[ThemeMode.light, ThemeMode.dark];

String _title(String word) => word[0].toUpperCase() + word.substring(1);

/// Sizes the window, keeps the focus highlight in keyboard mode whatever the
/// test taps, and resets both after the test.
void _window(WidgetTester t, int width, int height) {
  t.view.physicalSize = Size(width.toDouble(), height.toDouble());
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

/// A golden test. flutter_test replaces every shadow with a solid outline
/// twice the elevation wide, which frames menus and toasts in black: the
/// goldens are for the eye, so they draw the shadows the user sees.
/// flutter_test checks the switch is back when the body ends.
void _golden(String description, Future<void> Function(WidgetTester) body) {
  testWidgets(description, (t) async {
    debugDisableShadows = false;
    try {
      await body(t);
    } finally {
      debugDisableShadows = true;
    }
  });
}

/// Decodes the images on screen (the brand's mark), which the fake clock of a
/// widget test never does by itself.
Future<void> _decodeImages(WidgetTester t) async {
  await t.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await t.pump();
}

/// Lets the focus, ripple and route transitions finish. The indeterminate
/// progress animates forever, so it never settles: a fixed time is
/// deterministic. Some animations (a toggle's focus fade) start on the frame
/// after the change and take their start time from the one after that, so
/// the time is spread over two frames.
Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _pumpGallery(
  WidgetTester t, {
  required ThemeMode mode,
  required String page,
  required int width,
  FocusNode? button,
  FocusNode? field,
  bool oneDestination = false,
  bool pageOwnsBar = false,
  bool footer = false,
  bool ownNavigation = false,
  bool heldDialogs = false,
  bool longTitle = false,
}) async {
  await t.pumpWidget(
    GalleryApp(
      themeMode: mode,
      accent: BifrostAccents.heimdall,
      page: page,
      touchTargets: width < 600,
      buttonFocus: button,
      fieldFocus: field,
      oneDestination: oneDestination,
      pageOwnsBar: pageOwnsBar,
      footer: footer,
      ownNavigation: ownNavigation,
      heldDialogs: heldDialogs,
      longTitle: longTitle,
    ),
  );
  await _decodeImages(t);
}

void main() {
  for (final page in galleryPages) {
    for (final mode in _modes) {
      for (final (width, height) in _sizes) {
        _golden(
          'Given${_title(page)}Page_WhenRendered${_title(mode.name)}At${width}_'
          'ThenItMatchesItsGolden',
          (t) async {
            _window(t, width, height);
            final button = FocusNode();
            final field = FocusNode();
            addTearDown(button.dispose);
            addTearDown(field.dispose);

            await _pumpGallery(
              t,
              mode: mode,
              page: page,
              width: width,
              button: button,
              field: field,
            );
            if (page == 'actions') button.requestFocus();
            if (page == 'inputs') field.requestFocus();
            await _settle(t);

            await expectLater(
              find.byType(GalleryApp),
              matchesGoldenFile('goldens/${page}_${mode.name}_$width.png'),
            );
          },
        );
      }
    }
  }

  // Overlays, opened the way a user opens them.
  const overlays = <(String, String, String)>[
    ('confirmation_dialog', 'feedback', 'Open dialog'),
    ('form_dialog', 'feedback', 'Open form'),
    ('toast', 'feedback', 'Show toast'),
    ('menu', 'actions', 'Export'),
  ];
  for (final (name, page, opener) in overlays) {
    for (final mode in _modes) {
      for (final (width, height) in _ends) {
        _golden('Given${_title(name.replaceAll('_', ' ')).replaceAll(' ', '')}'
            'Opened_WhenRendered${_title(mode.name)}At${width}_'
            'ThenItMatchesItsGolden', (t) async {
          _window(t, width, height);
          await _pumpGallery(t, mode: mode, page: page, width: width);

          await t.tap(find.text(opener));
          await _settle(t);

          await expectLater(
            find.byType(GalleryApp),
            matchesGoldenFile('goldens/${name}_${mode.name}_$width.png'),
          );
        });
      }
    }
  }

  // A dialog with no notice draws as before: the dialogs of the Feedback
  // page, opened with every new parameter at its default, match the goldens
  // they had in 0.2.0.
  _golden('GivenNoNotice_WhenADialogIsDrawn_ThenItIsAsBefore', (t) async {
    for (final name in const <String>['confirmation_dialog', 'form_dialog']) {
      for (final mode in _modes) {
        for (final (width, height) in _ends) {
          _window(t, width, height);
          await t.pumpWidget(const SizedBox());
          await _pumpGallery(t, mode: mode, page: 'feedback', width: width);

          await t.tap(
            find.text(name == 'form_dialog' ? 'Open form' : 'Open dialog'),
          );
          await _settle(t);

          final layout = t.widget<BifrostDialogLayout>(
            find.byType(BifrostDialogLayout),
          );
          expect(layout.notice, isNull);
          expect(layout.canClose, isTrue);
          await expectLater(
            find.byType(GalleryApp),
            matchesGoldenFile('goldens/${name}_${mode.name}_$width.png'),
          );
        }
      }
    }
  });

  // A form whose notice, a refusal with a link, stays above its actions
  // while its fields fill the dialog.
  for (final mode in _modes) {
    for (final (width, height) in _sizes) {
      _golden('GivenANoticeForm_WhenOpened${_title(mode.name)}At${width}_'
          'ThenItMatchesItsGolden', (t) async {
        _window(t, width, height);
        await _pumpGallery(
          t,
          mode: mode,
          page: 'feedback',
          width: width,
          heldDialogs: true,
        );

        await t.tap(find.text('Open form with notice'));
        await _settle(t);

        final settings = t.getRect(find.text('Open settings'));
        expect(settings.top, greaterThanOrEqualTo(0));
        expect(settings.bottom, lessThanOrEqualTo(height));
        await expectLater(
          find.byType(GalleryApp),
          matchesGoldenFile('goldens/dialog_notice_${mode.name}_$width.png'),
        );
      });
    }
  }

  // A confirmation whose barrier holds: a sheet with no drag handle, its
  // title clear of the rounded top edge.
  for (final mode in _modes) {
    _golden('GivenAHeldConfirmation_WhenOpened${_title(mode.name)}At360_'
        'ThenItMatchesItsGolden', (t) async {
      _window(t, 360, 760);
      await _pumpGallery(
        t,
        mode: mode,
        page: 'feedback',
        width: 360,
        heldDialogs: true,
      );

      await t.tap(find.text('Open held dialog'));
      await _settle(t);

      await expectLater(
        find.byType(GalleryApp),
        matchesGoldenFile(
          'goldens/confirmation_sheet_held_${mode.name}_360.png',
        ),
      );
    });
  }

  // The sliders, at the end of the Inputs page: under the first screen,
  // so the page is scrolled to them.
  for (final mode in _modes) {
    for (final (width, height) in _ends) {
      _golden('GivenTheSliders_WhenRendered${_title(mode.name)}At${width}_'
          'ThenTheyMatchTheirGolden', (t) async {
        _window(t, width, height);
        await _pumpGallery(t, mode: mode, page: 'inputs', width: width);

        await t.ensureVisible(find.text('Sliders'));
        await _settle(t);

        expect(find.byType(Slider), findsNWidgets(6));
        await expectLater(
          find.byType(GalleryApp),
          matchesGoldenFile('goldens/sliders_${mode.name}_$width.png'),
        );
      });
    }
  }

  // The controls taller than one line, at the end of the Actions page: two
  // buttons whose labels wrap and a vertical segmented button, their corners
  // those of a one-line control.
  for (final mode in _modes) {
    for (final (width, height) in _ends) {
      _golden('GivenControlsTallerThanOneLine_WhenRendered'
          '${_title(mode.name)}At${width}_ThenTheyMatchTheirGolden', (t) async {
        _window(t, width, height);
        await _pumpGallery(t, mode: mode, page: 'actions', width: width);

        await t.ensureVisible(find.text('Taller than one line'));
        await _settle(t);

        expect(
          find.byWidgetPredicate(
            (w) => w is SegmentedButton<String> && w.direction == Axis.vertical,
          ),
          findsOneWidget,
        );
        await expectLater(
          find.byType(GalleryApp),
          matchesGoldenFile('goldens/tall_controls_${mode.name}_$width.png'),
        );
      });
    }
  }

  for (final mode in _modes) {
    _golden('GivenOneDestination_WhenRendered${_title(mode.name)}At1440_'
        'ThenItMatchesItsGolden', (t) async {
      _window(t, 1440, 900);
      await _pumpGallery(
        t,
        mode: mode,
        page: 'shell',
        width: 1440,
        oneDestination: true,
      );
      await _settle(t);

      await expectLater(
        find.byType(GalleryApp),
        matchesGoldenFile(
          'goldens/shell_one_destination_${mode.name}_1440.png',
        ),
      );
    });
  }

  // The shell with a footer: above the bar in a compact window, a panel
  // under the rail and the content from medium up.
  for (final mode in _modes) {
    for (final (width, height) in _sizes) {
      _golden('GivenAFooter_WhenRendered${_title(mode.name)}At${width}_'
          'ThenItMatchesItsGolden', (t) async {
        _window(t, width, height);
        await _pumpGallery(
          t,
          mode: mode,
          page: 'shell',
          width: width,
          footer: true,
        );
        await _settle(t);

        await expectLater(
          find.byType(GalleryApp),
          matchesGoldenFile('goldens/shell_footer_${mode.name}_$width.png'),
        );
      });
    }
  }

  // A compact page whose title is too long for one line: it wraps onto a
  // second in the standard 56 px bar, beside the back button and two
  // actions.
  for (final mode in _modes) {
    _golden('GivenALongPageTitle_WhenRendered${_title(mode.name)}At360_'
        'ThenItTakesTwoLinesAndMatchesItsGolden', (t) async {
      _window(t, 360, 760);
      await _pumpGallery(
        t,
        mode: mode,
        page: 'shell',
        width: 360,
        longTitle: true,
      );
      await _settle(t);

      final title = find.descendant(
        of: find.byType(AppBar),
        matching: find.text('A long page title on two lines'),
      );
      final bar = t.getRect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(NavigationToolbar),
        ),
      );
      expect(bar.height, kToolbarHeight);
      expect(t.getRect(title).height, 2 * BifrostTypeScale.headline.height);
      await expectLater(
        find.byType(GalleryApp),
        matchesGoldenFile('goldens/shell_long_title_${mode.name}_360.png'),
      );
    });
  }

  // The shell with an app's own navigation, its brand and a footer: the same
  // floating layout at 768 as at 1440, no rail. None at 360: the shell is
  // for a window that is never compact.
  for (final mode in _modes) {
    for (final (width, height) in <(int, int)>[(768, 1024), (1440, 900)]) {
      _golden('GivenAnAppsOwnNavigation_WhenRendered${_title(mode.name)}'
          'At${width}_ThenItMatchesItsGolden', (t) async {
        _window(t, width, height);
        await _pumpGallery(
          t,
          mode: mode,
          page: 'shell',
          width: width,
          footer: true,
          ownNavigation: true,
        );
        await _settle(t);

        expect(find.byType(NavigationRail), findsNothing);
        expect(find.byType(ShellNavigation), findsOneWidget);
        await expectLater(
          find.byType(GalleryApp),
          matchesGoldenFile(
            'goldens/shell_own_navigation_${mode.name}_$width.png',
          ),
        );
      });
    }
  }

  // A screen that builds its own Scaffold in the shell's body, its bar from
  // bifrostPageBar, draws the shell's own app bar: it is held to the Shell
  // page's goldens. From medium up the panel's rounded corners differ by a
  // shade on a few dozen pixels, their antialiased edge painted twice (the
  // panel's scaffold and the screen's), well within the tolerance. Updating
  // goldens skips it, so that it never writes them. The bar's position is
  // guarded by bifrost_page_bar_test.dart; this comparison is a visual check
  // within the gallery's tolerance.
  for (final mode in _modes) {
    for (final (width, height) in _sizes) {
      _golden('GivenTheShellPageOwningItsBar_WhenRendered'
          '${_title(mode.name)}At${width}_ThenItMatchesTheShellPagesGolden', (
        t,
      ) async {
        if (autoUpdateGoldenFiles) return;
        _window(t, width, height);
        int scaffoldsAroundTheBar() => find
            .ancestor(of: find.byType(AppBar), matching: find.byType(Scaffold))
            .evaluate()
            .length;
        await _pumpGallery(t, mode: mode, page: 'shell', width: width);
        final shellOwned = scaffoldsAroundTheBar();
        await _pumpGallery(
          t,
          mode: mode,
          page: 'shell',
          width: width,
          pageOwnsBar: true,
        );
        await _settle(t);

        // The bar is the screen's: inside one more Scaffold than the shell's.
        expect(scaffoldsAroundTheBar(), shellOwned + 1);
        await expectLater(
          find.byType(GalleryApp),
          matchesGoldenFile('goldens/shell_${mode.name}_$width.png'),
          reason:
              'The reference is the Shell page as the shell draws its own '
              'bar (shell_${mode.name}_$width.png). --update-goldens does not '
              'rewrite it from this screen-owned drawing: this test is '
              'skipped then. Fix the drawing, or update the Shell page.',
        );
      });
    }
  }

  for (final mode in _modes) {
    for (final (width, height) in _ends) {
      _golden('GivenEachControlFocusedInTurn_WhenRendered${_title(mode.name)}'
          'At${width}_ThenTheStripMatchesItsGolden', (t) async {
        _window(t, width, height);
        final nodes = List<FocusNode>.generate(3, (_) => FocusNode());
        for (final node in nodes) {
          addTearDown(node.dispose);
        }
        await t.pumpWidget(
          _FocusStrip(mode: mode, touch: width < 600, nodes: nodes),
        );
        final strip = find.byKey(_FocusStrip.boundary);
        final origin = t.getTopLeft(strip);

        // Only one control holds the focus at a time: focus each in turn,
        // keep its cell, and put the cells together.
        final shots = <ui.Image>[];
        final cells = <Rect>[];
        for (var i = 0; i < _FocusStrip.cells; i++) {
          if (i < nodes.length) {
            nodes[i].requestFocus();
          } else {
            // The link button and the segmented button take no focus node:
            // the link is next in the traversal after the list tile, and the
            // selected (first) segment after the link.
            await t.sendKeyEvent(LogicalKeyboardKey.tab);
          }
          await _settle(t);
          final boundary = t.renderObject<RenderRepaintBoundary>(strip);
          shots.add((await t.runAsync(boundary.toImage))!);
          cells.add(t.getRect(find.byKey(ValueKey('cell$i'))).shift(-origin));
        }

        final size = t.getSize(strip);
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..drawImage(shots[0], Offset.zero, Paint());
        for (var i = 1; i < shots.length; i++) {
          canvas.drawImageRect(shots[i], cells[i], cells[i], Paint());
        }
        final picture = recorder.endRecording();
        final image = (await t.runAsync(
          () => picture.toImage(size.width.round(), size.height.round()),
        ))!;

        await expectLater(
          image,
          matchesGoldenFile('goldens/focus_strip_${mode.name}_$width.png'),
        );
      });
    }
  }

  // The link button's other states: hovered with a mouse under the desktop
  // theme, pressed with a finger under the touch one.
  for (final mode in _modes) {
    for (final state in <String>['hovered', 'pressed']) {
      _golden('GivenALinkButton${_title(state)}_WhenRendered'
          '${_title(mode.name)}_ThenItMatchesItsGolden', (t) async {
        _window(t, 360, 760);
        final touch = state == 'pressed';
        await t.pumpWidget(_LinkCell(mode: mode, touch: touch));
        final link = find.byType(BifrostLinkButton);

        TestGesture? finger;
        if (touch) {
          finger = await t.startGesture(t.getCenter(link));
        } else {
          final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
          addTearDown(mouse.removePointer);
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(t.getCenter(link));
        }
        await _settle(t);

        await expectLater(
          find.byKey(_LinkCell.boundary),
          matchesGoldenFile('goldens/link_button_${state}_${mode.name}.png'),
        );
        await finger?.up();
        await _settle(t);
      });
    }
  }
}

/// A link button alone, in a cell of the focus strip's size, on the page
/// background.
class _LinkCell extends StatelessWidget {
  const _LinkCell({required this.mode, required this.touch});

  final ThemeMode mode;
  final bool touch;

  static const Key boundary = ValueKey('link');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      theme: BifrostTheme.light(
        accent: BifrostAccents.heimdall,
        touchTargets: touch,
      ),
      darkTheme: BifrostTheme.dark(
        accent: BifrostAccents.heimdall,
        touchTargets: touch,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: boundary,
            child: Builder(
              builder: (context) => Material(
                color: BifrostColors.of(context).background,
                child: Padding(
                  padding: const EdgeInsets.all(
                    BifrostSpace.s8 + _FocusStrip._cellPadding,
                  ),
                  child: BifrostLinkButton(
                    onPressed: () {},
                    label: const Text('Change details'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A focused filled button, checkbox, list tile, link button and selected
/// segment, one cell each, on the page background.
class _FocusStrip extends StatelessWidget {
  const _FocusStrip({
    required this.mode,
    required this.touch,
    required this.nodes,
  });

  final ThemeMode mode;
  final bool touch;

  /// The focus nodes of the button, the checkbox and the list tile.
  final List<FocusNode> nodes;

  static const Key boundary = ValueKey('strip');
  static const int cells = 5;

  /// Room around a control for its ring, 2 px out and 2 px wide.
  static const double _cellPadding = BifrostSpace.s8;

  /// Width of the strip; no token for it.
  static const double _width = 360;

  @override
  Widget build(BuildContext context) {
    Widget cell(int i, Widget child) => Padding(
      key: ValueKey('cell$i'),
      padding: const EdgeInsets.all(_cellPadding),
      child: child,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      theme: BifrostTheme.light(
        accent: BifrostAccents.heimdall,
        touchTargets: touch,
      ),
      darkTheme: BifrostTheme.dark(
        accent: BifrostAccents.heimdall,
        touchTargets: touch,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: boundary,
            child: Builder(
              builder: (context) => Material(
                color: BifrostColors.of(context).background,
                child: SizedBox(
                  width: _width,
                  child: Padding(
                    padding: const EdgeInsets.all(BifrostSpace.s8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        cell(
                          0,
                          FilledButton(
                            focusNode: nodes[0],
                            onPressed: () {},
                            child: const Text('Save'),
                          ),
                        ),
                        cell(
                          1,
                          Checkbox(
                            focusNode: nodes[1],
                            value: true,
                            onChanged: (_) {},
                          ),
                        ),
                        cell(
                          2,
                          ListTile(
                            focusNode: nodes[2],
                            title: const Text('Notifications'),
                            subtitle: const Text('Email and push'),
                            onTap: () {},
                          ),
                        ),
                        cell(
                          3,
                          BifrostLinkButton(
                            onPressed: () {},
                            label: const Text('Change details'),
                          ),
                        ),
                        cell(
                          4,
                          SegmentedButton<String>(
                            segments: const <ButtonSegment<String>>[
                              ButtonSegment<String>(
                                value: 'day',
                                label: Text('Day'),
                              ),
                              ButtonSegment<String>(
                                value: 'week',
                                label: Text('Week'),
                              ),
                              ButtonSegment<String>(
                                value: 'month',
                                label: Text('Month'),
                              ),
                            ],
                            selected: const <String>{'day'},
                            onSelectionChanged: (_) {},
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
