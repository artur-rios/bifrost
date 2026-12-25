import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Focus is shown in keyboard mode only: every test here runs in it.
void _keyboardMode() {
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
}

ThemeData _theme(Brightness b) => b == Brightness.dark
    ? BifrostTheme.dark(accent: BifrostAccents.heimdall, touchTargets: false)
    : BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: false);

// The overlay the design asks for: text at the focusOverlay opacity.
Color _overlay(Brightness b) => b == Brightness.dark
    ? const Color(0xFFFFFFFF).withValues(alpha: 0.37)
    : const Color(0xFF0A0A0A).withValues(alpha: 0.46);

Color _accent(Brightness b) =>
    b == Brightness.dark ? const Color(0xFF62B0FF) : const Color(0xFF1459B3);

Future<void> _pump(WidgetTester t, Widget child, Brightness b) async {
  _keyboardMode();
  await t.pumpWidget(
    MaterialApp(
      theme: _theme(b),
      home: Scaffold(body: Center(child: child)),
    ),
  );
  await t.pumpAndSettle();
}

/// Gives keyboard focus to the focus node that holds [inside].
Future<void> _focus(WidgetTester t, Finder inside) async {
  Focus.of(t.element(inside)).requestFocus();
  await t.pumpAndSettle();
}

/// Every canvas call [object] makes when it paints.
List<(Symbol, List<dynamic>)> _calls(WidgetTester t, Object object) {
  final calls = <(Symbol, List<dynamic>)>[];
  expect(
    object,
    paints..everything((method, args) {
      calls.add((method, args));
      return true;
    }),
  );
  return calls;
}

RenderObject _inkOf(WidgetTester t, Finder f) =>
    Material.of(t.element(f)) as RenderObject;

// An ink highlight fades its alpha in as a whole number of 255ths.
bool _near(Color a, Color b) =>
    (a.r - b.r).abs() < 0.002 &&
    (a.g - b.g).abs() < 0.002 &&
    (a.b - b.b).abs() < 0.002 &&
    (a.a - b.a).abs() <= 1 / 255 + 0.0001;

bool _paintsFill(List<(Symbol, List<dynamic>)> calls, Color c) => calls.any(
  (call) => call.$2.any(
    (a) => a is Paint && a.style == PaintingStyle.fill && _near(a.color, c),
  ),
);

/// The bounds of the stroked shapes painted in [color], [width] wide.
List<Rect> _strokes(
  List<(Symbol, List<dynamic>)> calls,
  Color color,
  double width,
) {
  final rects = <Rect>[];
  for (final (method, args) in calls) {
    final paint = args.whereType<Paint>().firstOrNull;
    if (paint == null ||
        paint.style != PaintingStyle.stroke ||
        !_near(paint.color, color) ||
        paint.strokeWidth != width) {
      continue;
    }
    if (method == #drawRRect) rects.add((args[0] as RRect).outerRect);
    if (method == #drawPath) rects.add((args[0] as Path).getBounds());
    if (method == #drawCircle) {
      rects.add(
        Rect.fromCircle(center: args[0] as Offset, radius: args[1] as double),
      );
    }
  }
  return rects;
}

/// True when [ring], the centre line of a stroke [width] wide, leaves a gap of
/// [gap] all round [inner].
bool _ringsAround(Rect ring, Rect inner, double width, double gap) {
  final edge = ring.deflate(width / 2);
  const e = 0.01;
  return edge.left <= inner.left - gap + e &&
      edge.top <= inner.top - gap + e &&
      edge.right >= inner.right + gap - e &&
      edge.bottom >= inner.bottom + gap - e;
}

void main() {
  for (final b in Brightness.values) {
    final mode = b == Brightness.dark ? 'Dark' : 'Light';

    group('In$mode', () {
      testWidgets('GivenACheckbox_WhenFocused_ThenItPaintsTheFocusOverlay', (
        t,
      ) async {
        for (final value in [false, true]) {
          await _pump(
            t,
            Checkbox(
              key: ValueKey(value),
              autofocus: true,
              value: value,
              onChanged: (_) {},
            ),
            b,
          );

          final calls = _calls(t, _inkOf(t, find.byType(Checkbox)));
          expect(_paintsFill(calls, _overlay(b)), isTrue, reason: '$value');
        }
      });

      testWidgets('GivenARadio_WhenFocused_ThenItPaintsTheFocusOverlay', (
        t,
      ) async {
        await _pump(
          t,
          RadioGroup<int>(
            groupValue: 1,
            onChanged: (_) {},
            child: const Radio<int>(value: 1, autofocus: true),
          ),
          b,
        );

        final calls = _calls(t, _inkOf(t, find.byType(Radio<int>)));
        expect(_paintsFill(calls, _overlay(b)), isTrue);
      });

      testWidgets(
        'GivenASlider_WhenItIsFocusedByKeyboard_ThenTheFocusRingShows',
        (t) async {
          final overlay = _theme(b).sliderTheme.overlayColor;
          final focused = WidgetStateProperty.resolveAs<Color?>(overlay, {
            WidgetState.focused,
          });
          expect(focused, _overlay(b));
          expect(
            WidgetStateProperty.resolveAs<Color?>(overlay, <WidgetState>{}),
            Colors.transparent,
          );

          await _pump(
            t,
            Slider(autofocus: true, value: 0.5, onChanged: (_) {}),
            b,
          );

          // The overlay circle around the thumb, in the focus overlay.
          final calls = _calls(t, t.renderObject(find.byType(Slider)));
          expect(_paintsFill(calls, _overlay(b)), isTrue);
        },
      );

      testWidgets('GivenASwitch_WhenFocused_ThenItPaintsTheFocusOverlay', (
        t,
      ) async {
        await _pump(
          t,
          Switch(autofocus: true, value: true, onChanged: (_) {}),
          b,
        );

        final calls = _calls(t, _inkOf(t, find.byType(Switch)));
        expect(_paintsFill(calls, _overlay(b)), isTrue);
      });

      testWidgets(
        'GivenANavigationBarDestination_WhenFocused_ThenItPaintsTheFocusOverlay',
        (t) async {
          await _pump(
            t,
            NavigationBar(
              selectedIndex: 0,
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.people), label: 'Users'),
              ],
            ),
            b,
          );
          await _focus(t, find.byIcon(Icons.people));

          final calls = _calls(t, find.byType(NavigationBar));
          expect(_paintsFill(calls, _overlay(b)), isTrue);
        },
      );

      for (final extended in [false, true]) {
        testWidgets(
          'GivenANavigationRailDestination_WhenFocusedExtended${extended}_'
          'ThenItPaintsTheFocusOverlay',
          (t) async {
            t.view.physicalSize = const Size(1200, 800);
            t.view.devicePixelRatio = 1;
            addTearDown(t.view.reset);
            await _pump(
              t,
              SizedBox(
                height: 400,
                child: NavigationRail(
                  extended: extended,
                  selectedIndex: 0,
                  labelType: extended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.people),
                      label: Text('Users'),
                    ),
                  ],
                ),
              ),
              b,
            );
            await _focus(t, find.byIcon(Icons.people));

            final calls = _calls(t, find.byType(NavigationRail));
            expect(_paintsFill(calls, _overlay(b)), isTrue);
          },
        );
      }

      testWidgets(
        'GivenATab_WhenFocused_ThenItPaintsTheFocusOverlayAndHoverKeepsHover',
        (t) async {
          await _pump(
            t,
            const DefaultTabController(
              length: 2,
              child: SizedBox(
                width: 400,
                child: TabBar(
                  tabs: [
                    Tab(text: 'One'),
                    Tab(text: 'Two'),
                  ],
                ),
              ),
            ),
            b,
          );
          await _focus(t, find.text('Two'));

          final calls = _calls(t, _inkOf(t, find.byType(TabBar)));
          expect(_paintsFill(calls, _overlay(b)), isTrue);

          final theme = _theme(b);
          final hover = theme.extension<BifrostColors>()!.hover;
          final overlay = theme.tabBarTheme.overlayColor!;
          expect(overlay.resolve({WidgetState.hovered}), hover);
          expect(overlay.resolve({WidgetState.pressed}), hover);
        },
      );

      testWidgets('GivenAMenuItem_WhenFocused_ThenItPaintsTheFocusOverlay', (
        t,
      ) async {
        await _pump(
          t,
          MenuItemButton(onPressed: () {}, child: const Text('Rename')),
          b,
        );
        await _focus(t, find.text('Rename'));

        final calls = _calls(t, find.byType(MenuItemButton));
        expect(_paintsFill(calls, _overlay(b)), isTrue);
      });

      testWidgets('GivenAListTile_WhenFocused_ThenItPaintsTheFocusOverlay', (
        t,
      ) async {
        await _pump(
          t,
          SizedBox(
            width: 300,
            child: ListTile(
              autofocus: true,
              title: const Text('Row'),
              onTap: () {},
            ),
          ),
          b,
        );

        final calls = _calls(t, _inkOf(t, find.byType(ListTile)));
        expect(_paintsFill(calls, _overlay(b)), isTrue);
      });

      testWidgets('GivenATableRow_WhenFocused_ThenItPaintsTheFocusOverlay', (
        t,
      ) async {
        await _pump(
          t,
          DataTable(
            columns: const [DataColumn(label: Text('Name'))],
            rows: [
              DataRow(cells: [DataCell(const Text('Ada'), onTap: () {})]),
            ],
          ),
          b,
        );
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.pump(const Duration(seconds: 1));

        final calls = _calls(t, _inkOf(t, find.text('Ada')));
        expect(_paintsFill(calls, _overlay(b)), isTrue);
      });

      final buttons = <String, Widget Function(bool)>{
        'FilledButton': (f) => FilledButton(
          autofocus: f,
          onPressed: () {},
          child: const Text('Save'),
        ),
        'TonalButton': (f) => FilledButton.tonal(
          autofocus: f,
          onPressed: () {},
          child: const Text('Save'),
        ),
        'ElevatedButton': (f) => ElevatedButton(
          autofocus: f,
          onPressed: () {},
          child: const Text('Save'),
        ),
        'OutlinedButton': (f) => OutlinedButton(
          autofocus: f,
          onPressed: () {},
          child: const Text('Save'),
        ),
        'TextButton': (f) => TextButton(
          autofocus: f,
          onPressed: () {},
          child: const Text('Save'),
        ),
        'IconButton': (f) => IconButton(
          autofocus: f,
          onPressed: () {},
          icon: const Icon(Icons.add),
        ),
        'FilledIconButton': (f) => IconButton.filled(
          autofocus: f,
          onPressed: () {},
          icon: const Icon(Icons.add),
        ),
        'FloatingActionButton': (f) => FloatingActionButton(
          autofocus: f,
          onPressed: () {},
          child: const Icon(Icons.add),
        ),
        'Chip': (f) => ActionChip(
          autofocus: f,
          onPressed: () {},
          label: const Text('Filter'),
        ),
      };

      for (final MapEntry(key: name, value: build) in buttons.entries) {
        testWidgets(
          'GivenA${name}_WhenFocused_ThenAnAccentRingIsPaintedOutsideIt'
          'AndItsSizeIsUnchanged',
          (t) async {
            Finder materialIn(Key key) => find
                .descendant(
                  of: find.byKey(key),
                  matching: find.byType(Material),
                )
                .first;
            const idleKey = ValueKey('idle');
            const focusedKey = ValueKey('focused');

            await _pump(t, KeyedSubtree(key: idleKey, child: build(false)), b);
            final unfocused = t.getSize(materialIn(idleKey));
            final idle = _calls(t, t.renderObject(materialIn(idleKey)));
            expect(_strokes(idle, _accent(b), 2), isEmpty);

            await _pump(
              t,
              KeyedSubtree(key: focusedKey, child: build(true)),
              b,
            );
            expect(t.getSize(materialIn(focusedKey)), unfocused);
            final calls = _calls(t, t.renderObject(materialIn(focusedKey)));
            final inner = Offset.zero & unfocused;
            final rings = _strokes(calls, _accent(b), 2);
            expect(rings, isNotEmpty);
            expect(rings.any((r) => _ringsAround(r, inner, 2, 2)), isTrue);
          },
        );
      }

      // The link button takes no focus node: the tests focus the one above its
      // label.
      Finder linkSurface() => find
          .descendant(
            of: find.byType(BifrostLinkButton),
            matching: find.byType(Material),
          )
          .first;

      testWidgets('GivenALinkButton_WhenFocusedByKeyboard_ThenAnAccentRingIsPaintedOutsideIt'
          'AndItsSizeIsUnchanged', (t) async {
        await _pump(
          t,
          BifrostLinkButton(onPressed: () {}, label: const Text('Change')),
          b,
        );
        final unfocused = t.getSize(linkSurface());
        final idle = _calls(t, t.renderObject(linkSurface()));
        expect(_strokes(idle, _accent(b), 2), isEmpty);

        await _focus(t, find.text('Change'));
        expect(t.getSize(linkSurface()), unfocused);
        final calls = _calls(t, t.renderObject(linkSurface()));
        final rings = _strokes(calls, _accent(b), 2);
        expect(rings, isNotEmpty);
        expect(
          rings.any((r) => _ringsAround(r, Offset.zero & unfocused, 2, 2)),
          isTrue,
        );
        // Focus fills nothing: the ring is the indicator.
        final fills = calls.where(
          (call) => call.$2.any(
            (a) => a is Paint && a.style == PaintingStyle.fill && a.color.a > 0,
          ),
        );
        expect(fills, isEmpty);
      });

      testWidgets(
        'GivenADisabledLinkButton_WhenFocusIsRequested_ThenNoRingIsPainted',
        (t) async {
          await _pump(
            t,
            const BifrostLinkButton(onPressed: null, label: Text('Change')),
            b,
          );
          await _focus(t, find.text('Change'));

          final calls = _calls(t, t.renderObject(linkSurface()));
          expect(_strokes(calls, _accent(b), 2), isEmpty);
        },
      );

      testWidgets(
        'GivenTheSelectedSegment_WhenFocused_ThenItsLabelAndIconAreTextOnTheOverlayWithoutTheTint',
        (t) async {
          await _pump(
            t,
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('One')),
                ButtonSegment(value: 2, label: Text('Two')),
              ],
              selected: const {1},
              onSelectionChanged: (_) {},
            ),
            b,
          );
          final colors = _theme(b).extension<BifrostColors>()!;
          Color? labelColour() => t
              .renderObject<RenderParagraph>(find.text('One'))
              .text
              .style
              ?.color;
          Color? iconColour() => t
              .renderObject<RenderParagraph>(
                find.descendant(
                  of: find.byIcon(Icons.check),
                  matching: find.byType(RichText),
                ),
              )
              .text
              .style
              ?.color;
          Color? fill() => t
              .widget<Material>(
                find
                    .ancestor(
                      of: find.text('One'),
                      matching: find.byType(Material),
                    )
                    .first,
              )
              .color;

          expect(labelColour(), colors.accent);
          expect(fill(), colors.accentTint);

          await _focus(t, find.text('One'));
          expect(labelColour(), colors.text);
          expect(iconColour(), colors.text);
          expect(fill(), Colors.transparent);
          final calls = _calls(t, find.byType(SegmentedButton<int>));
          expect(_paintsFill(calls, _overlay(b)), isTrue);

          await _focus(t, find.text('Two'));
          expect(labelColour(), colors.accent);
          expect(fill(), colors.accentTint);
        },
      );

      testWidgets(
        'GivenASegmentedButton_WhenASegmentIsFocused_ThenAnAccentRingIsPaintedOutsideItsOutline',
        (t) async {
          await _pump(
            t,
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('One')),
                ButtonSegment(value: 2, label: Text('Two')),
              ],
              selected: const {1},
              onSelectionChanged: (_) {},
            ),
            b,
          );
          final border = _theme(b).extension<BifrostColors>()!.fieldBorder;
          final idle = _calls(t, find.byType(SegmentedButton<int>));
          final outline = _strokes(idle, border, 1);
          expect(outline, hasLength(1));
          expect(_strokes(idle, _accent(b), 2), isEmpty);

          await _focus(t, find.text('Two'));

          final calls = _calls(t, find.byType(SegmentedButton<int>));
          final rings = _strokes(calls, _accent(b), 2);
          expect(rings, hasLength(1));
          expect(_ringsAround(rings.single, outline.single, 2, 2), isTrue);
          expect(_paintsFill(calls, _overlay(b)), isTrue);
        },
      );
    });
  }

  test('GivenTheTheme_WhenFocusColorIsRead_ThenItIsTheFocusOverlay', () {
    for (final b in Brightness.values) {
      expect(_theme(b).focusColor, _overlay(b));
    }
  });
}
