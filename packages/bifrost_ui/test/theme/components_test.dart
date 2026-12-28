import 'dart:math';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/src/theme/components/control_border.dart';
import 'package:bifrost_ui/src/theme/components/focus_ring_border.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

ThemeData _light({bool touch = false}) =>
    BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: touch);

ThemeData _dark({bool touch = false}) =>
    BifrostTheme.dark(accent: BifrostAccents.heimdall, touchTargets: touch);

Future<void> _pump(WidgetTester t, Widget child, {ThemeData? theme}) {
  return t.pumpWidget(
    MaterialApp(
      theme: theme ?? _light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

/// The light field outline tone (`fieldBorder`) against each tone a control
/// sits on: 3:1 or more on the panel tones, 2.90:1 on the container.
const Map<String, double> _lightOutlineRatios = <String, double>{
  'background': 3.69,
  'surface': 3.69,
  'raised': 3.24,
  'ground': 3.12,
  'container': 2.90,
};

Material _materialOf(WidgetTester t, Finder of) {
  return t.widget<Material>(
    find.descendant(of: of, matching: find.byType(Material)).first,
  );
}

/// A pill: a control's shape (a stadium one line high), inside the theme's
/// focus-ring border.
final Matcher _isPill = isA<FocusRingBorder>().having(
  (b) => b.shape,
  'shape',
  isA<ControlBorder>(),
);

InputBorder _borderOf(WidgetTester t) {
  final decorator = t.widget<InputDecorator>(find.byType(InputDecorator));
  return decorator.decoration.border ??
      Theme.of(t.element(find.byType(InputDecorator)))
          .inputDecorationTheme
          .border!;
}

Widget _everyControl() {
  return SingleChildScrollView(
    child: Column(
      children: [
        FilledButton(onPressed: () {}, child: const Text('Filled')),
        OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
        TextButton(onPressed: () {}, child: const Text('Text')),
        IconButton(
          onPressed: () {},
          tooltip: 'Add',
          icon: const Icon(Icons.add),
        ),
        const SizedBox(
          width: 300,
          child: TextField(decoration: InputDecoration(labelText: 'Name')),
        ),
        Semantics(
          label: 'Agree',
          child: Checkbox(value: true, onChanged: (_) {}),
        ),
        Semantics(
          label: 'Notify',
          child: Switch(value: true, onChanged: (_) {}),
        ),
        const SizedBox(
          width: 300,
          child: ListTile(title: Text('Row'), subtitle: Text('Detail')),
        ),
        const Chip(label: Text('Chip')),
      ],
    ),
  );
}

List<FadeTransition> _fadesAround(WidgetTester t, String text) {
  return find
      .ancestor(of: find.text(text), matching: find.byType(FadeTransition))
      .evaluate()
      .map((e) => e.widget as FadeTransition)
      .toList();
}

/// Pushes a route showing 'Second' and pumps to its first onstage frame.
Future<GlobalKey<NavigatorState>> _pushSecondRoute(
  WidgetTester t, {
  required bool reduced,
}) async {
  final navigator = GlobalKey<NavigatorState>();
  await t.pumpWidget(
    MaterialApp(
      navigatorKey: navigator,
      theme: _light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: child!,
      ),
      home: const Scaffold(body: Text('First')),
    ),
  );
  navigator.currentState!.push(
    MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('Second')),
    ),
  );
  await t.pump();
  await t.pump();
  return navigator;
}

void main() {
  testWidgets('GivenAFilledButton_WhenRenderedForMouse_ThenItIsAPillOf44', (
    t,
  ) async {
    await _pump(t, FilledButton(onPressed: () {}, child: const Text('Save')));

    final material = _materialOf(t, find.byType(FilledButton));
    expect(
      t
          .getSize(
            find.descendant(
              of: find.byType(FilledButton),
              matching: find.byType(Material),
            ),
          )
          .height,
      44,
    );
    expect(material.shape, _isPill);
    expect(material.color, const Color(0xFF1459B3));
  });

  testWidgets(
    'GivenATextField_WhenRendered_ThenItsFloatingLabelIsAtLeast12Pixels',
    (t) async {
      await _pump(
        t,
        const SizedBox(
          width: 300,
          child: TextField(decoration: InputDecoration(labelText: 'Name')),
        ),
      );

      final theme = Theme.of(t.element(find.byType(TextField)));

      // The label floats at three quarters of its style's size.
      expect(
        theme.inputDecorationTheme.floatingLabelStyle!.fontSize! * 0.75,
        greaterThanOrEqualTo(12),
      );
    },
  );

  double contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();

    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
  }

  for (final dark in [false, true]) {
    testWidgets('GivenATonalButton_WhenRendered${dark ? 'InDark' : 'InLight'}_'
        'ThenItIsAContainerPillWithReadableText', (t) async {
      final theme = dark ? _dark() : _light();
      final colors = theme.extension<BifrostColors>()!;
      await _pump(
        t,
        FilledButton.tonal(onPressed: () {}, child: const Text('Tonal')),
        theme: theme,
      );

      final material = _materialOf(t, find.byType(FilledButton));
      final label = t
          .renderObject<RenderParagraph>(find.text('Tonal'))
          .text
          .style!
          .color!;

      expect(material.color, colors.container);
      expect(label, colors.text);
      expect(contrast(material.color!, label), greaterThanOrEqualTo(4.5));
      expect(material.shape, _isPill);
      expect(
        t
            .getSize(
              find.descendant(
                of: find.byType(FilledButton),
                matching: find.byType(Material),
              ),
            )
            .height,
        44,
      );
    });
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'GivenALongNavigationLabel_WhenRenderedAtTextScale${scale.round()}_'
      'ThenItStaysOnOneLineAndNothingOverflows',
      (t) async {
        t.view.physicalSize = const Size(360, 760);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          MaterialApp(
            theme: _light(touch: true),
            builder: (context, app) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: app!,
            ),
            home: Scaffold(
              bottomNavigationBar: NavigationBar(
                selectedIndex: 0,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home),
                    label: 'Administration settings',
                  ),
                  NavigationDestination(icon: Icon(Icons.search), label: 'Two'),
                  NavigationDestination(icon: Icon(Icons.edit), label: 'Three'),
                  NavigationDestination(icon: Icon(Icons.star), label: 'Four'),
                  NavigationDestination(icon: Icon(Icons.info), label: 'Five'),
                ],
              ),
            ),
          ),
        );

        double height(String text) =>
            t.renderObject<RenderParagraph>(find.text(text)).size.height;

        expect(height('Administration settings'), height('Two'));
        expect(t.takeException(), isNull);
      },
    );
  }

  for (final dark in [false, true]) {
    final mode = dark ? 'Dark' : 'Light';
    final disabled = <WidgetState>{WidgetState.disabled};
    final disabledOn = <WidgetState>{
      WidgetState.disabled,
      WidgetState.selected,
    };
    final enabledOn = <WidgetState>{WidgetState.selected};

    test(
      'GivenADisabledOutlinedButton_WhenThemed${mode}_ThenItsBorderIsDimmed',
      () {
        final theme = dark ? _dark() : _light();
        final colors = theme.extension<BifrostColors>()!;
        final side = theme.outlinedButtonTheme.style!.side!.resolve(disabled)!;

        expect(side.color.a, closeTo(0.38, 0.001));
        expect(side.color.withValues(alpha: 1), colors.fieldBorder);
      },
    );

    test('GivenADisabledCheckbox_WhenThemed${mode}_ThenItReadsAsDisabled', () {
      final theme = dark ? _dark() : _light();
      final colors = theme.extension<BifrostColors>()!;
      final box = theme.checkboxTheme;

      // Off: the outline is dimmed. On: the fill is dimmed, not the accent.
      final off = box.side! as WidgetStateBorderSide;
      expect(off.resolve(disabled)!.color.a, closeTo(0.38, 0.001));
      expect(box.fillColor!.resolve(disabledOn)!.a, closeTo(0.38, 0.001));
      expect(
        box.fillColor!.resolve(disabledOn)!.withValues(alpha: 1),
        colors.text,
      );
      expect(box.fillColor!.resolve(enabledOn), colors.accent);
      expect(box.checkColor!.resolve(disabledOn), colors.background);
    });

    test('GivenADisabledRadio_WhenThemed${mode}_ThenItReadsAsDisabled', () {
      final theme = dark ? _dark() : _light();
      final colors = theme.extension<BifrostColors>()!;
      final fill = theme.radioTheme.fillColor!;

      expect(fill.resolve(disabled)!.a, closeTo(0.38, 0.001));
      expect(fill.resolve(disabledOn)!.a, closeTo(0.38, 0.001));
      expect(fill.resolve(disabledOn)!.withValues(alpha: 1), colors.text);
      expect(fill.resolve(enabledOn), colors.accent);
    });

    test('GivenADisabledSwitch_WhenThemed${mode}_ThenItReadsAsDisabled', () {
      final theme = dark ? _dark() : _light();
      final colors = theme.extension<BifrostColors>()!;
      final sw = theme.switchTheme;

      for (final states in [disabled, disabledOn]) {
        expect(sw.thumbColor!.resolve(states)!.a, closeTo(0.38, 0.001));
        expect(
          sw.thumbColor!.resolve(states)!.withValues(alpha: 1),
          colors.text,
        );
        expect(sw.trackColor!.resolve(states)!.a, closeTo(0.12, 0.001));
        expect(sw.trackOutlineColor!.resolve(states)!.a, closeTo(0.12, 0.001));
      }
      expect(sw.trackColor!.resolve(enabledOn), colors.accent);
    });
  }

  // The box a field's border is drawn in (a private Material widget).
  Finder borderBox() => find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == '_BorderContainer',
  );

  Widget select() => SizedBox(
    width: 300,
    child: DropdownButtonFormField<String>(
      initialValue: 'a',
      decoration: const InputDecoration(labelText: 'Plan'),
      items: const [DropdownMenuItem(value: 'a', child: Text('A'))],
      onChanged: (_) {},
    ),
  );

  for (final touch in [false, true]) {
    final control = touch ? 48.0 : 44.0;
    final mode = touch ? 'Touch' : 'Mouse';

    testWidgets(
      'GivenATextField_WhenRendered${mode}_ThenItsOutlineIsAsHighAsAControl',
      (t) async {
        await _pump(
          t,
          const SizedBox(
            width: 300,
            child: TextField(decoration: InputDecoration(labelText: 'Name')),
          ),
          theme: _light(touch: touch),
        );

        expect(t.getSize(borderBox()).height, control);
      },
    );

    testWidgets(
      'GivenATextFieldWithHelperOrError_WhenRendered${mode}_ThenTheOutlineKeepsItsHeight',
      (t) async {
        await _pump(
          t,
          const SizedBox(
            width: 300,
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: 'A',
                    helperText: 'Help',
                  ),
                ),
                TextField(
                  decoration: InputDecoration(labelText: 'B', errorText: 'Bad'),
                ),
              ],
            ),
          ),
          theme: _light(touch: touch),
        );

        for (final e in borderBox().evaluate()) {
          expect((e.renderObject! as RenderBox).size.height, control);
        }
        expect(borderBox(), findsNWidgets(2));
      },
    );

    testWidgets(
      'GivenASelect_WhenRendered${mode}_ThenItsOutlineIsAsHighAsAControl',
      (t) async {
        await _pump(t, select(), theme: _light(touch: touch));

        expect(t.getSize(borderBox()).height, control);
      },
    );
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'GivenASearchBar_WhenRenderedAtTextScale${scale.round()}_ThenItsHintIsCentredOnItsIcon',
      (t) async {
        await t.pumpWidget(
          MaterialApp(
            theme: _light(),
            builder: (context, app) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: app!,
            ),
            home: const Scaffold(
              body: Center(
                child: SizedBox(
                  width: 400,
                  child: SearchBar(
                    hintText: 'Search items',
                    leading: Icon(Icons.search),
                  ),
                ),
              ),
            ),
          ),
        );

        expect(
          t.getCenter(find.text('Search items')).dy,
          closeTo(t.getCenter(find.byIcon(Icons.search)).dy, 1.5),
        );
        // The bar is its 44 minimum, or the scaled line of the text when that is
        // higher (a 22 line at 2x is 44): it never doubles to 88.
        expect(t.getSize(find.byType(SearchBar)).height, closeTo(44, 1));
      },
    );
  }

  testWidgets(
    'GivenATextField_WhenRenderedAtTextScale2_ThenItGrowsAndKeepsItsText',
    (t) async {
      await t.pumpWidget(
        MaterialApp(
          theme: _light(),
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: app!,
          ),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: TextField(
                  controller: TextEditingController(text: 'Ada'),
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
              ),
            ),
          ),
        ),
      );

      final text = t.getSize(find.byType(EditableText));
      // 2 x the 24 line, in a box no lower than at scale 1.
      expect(text.height, closeTo(48, 1));
      expect(t.getSize(borderBox()).height, greaterThanOrEqualTo(text.height));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'GivenAFilledIconButton_WhenRenderedInLight_ThenItsIconIsOnAccent',
    (t) async {
      await _pump(
        t,
        IconButton.filled(
          onPressed: () {},
          tooltip: 'Edit',
          icon: const Icon(Icons.edit),
        ),
      );

      final icon = t.widget<RichText>(
        find.descendant(
          of: find.byType(IconButton),
          matching: find.byType(RichText),
        ),
      );

      expect(icon.text.style!.color, const Color(0xFFFFFFFF));
    },
  );

  testWidgets('GivenAFilledButton_WhenRenderedForTouch_ThenItIs48High', (
    t,
  ) async {
    await _pump(
      t,
      FilledButton(onPressed: () {}, child: const Text('Save')),
      theme: _light(touch: true),
    );

    expect(
      t
          .getSize(
            find.descendant(
              of: find.byType(FilledButton),
              matching: find.byType(Material),
            ),
          )
          .height,
      48,
    );
  });

  testWidgets(
    'GivenAFilledButton_WhenFocused_ThenItsRingIsTwoPixelsOfAccentTwoOutside',
    (t) async {
      await _pump(
        t,
        FilledButton(
          autofocus: true,
          onPressed: () {},
          child: const Text('Save'),
        ),
      );
      await t.pump();

      final shape = _materialOf(t, find.byType(FilledButton)).shape;
      expect(shape, _isPill);
      final ring = shape! as FocusRingBorder;
      expect(ring.ring, const Color(0xFF1459B3));
      expect(ring.ringWidth, 2);
      expect(ring.gap, 2);
    },
  );

  for (final selected in [false, true]) {
    testWidgets(
      'GivenAListTile_WhenRenderedSelected${selected}_ThenItsTextColoursFollowTheSpec',
      (t) async {
        await _pump(
          t,
          SizedBox(
            width: 300,
            child: ListTile(
              selected: selected,
              title: const Text('Title'),
              subtitle: const Text('Detail'),
            ),
          ),
        );

        Color colorOf(String text) {
          final paragraph = t.renderObject<RenderParagraph>(find.text(text));
          return paragraph.text.style!.color!;
        }

        expect(colorOf('Title'), const Color(0xFF0A0A0A));
        // Material gives a selected tile one colour for title and subtitle.
        expect(
          colorOf('Detail'),
          selected ? const Color(0xFF0A0A0A) : const Color(0xFF5C5C5C),
        );
      },
    );
  }

  testWidgets('GivenADenseListTile_WhenRendered_ThenItIsShorterThanARow', (
    t,
  ) async {
    await _pump(
      t,
      const SizedBox(
        width: 300,
        child: ListTile(dense: true, title: Text('Title')),
      ),
    );

    expect(t.getSize(find.byType(ListTile)).height, lessThan(60));
  });

  for (final dark in [false, true]) {
    testWidgets(
      'GivenAnErrorFilledButton_WhenRenderedInDark${dark}_ThenItKeepsTheErrorColours',
      (t) async {
        final theme = dark ? _dark() : _light();
        final scheme = theme.colorScheme;
        await _pump(
          t,
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () {},
            child: const Text('Delete'),
          ),
          theme: theme,
        );

        expect(
          _materialOf(t, find.byType(FilledButton)).color,
          dark ? const Color(0xFFF28B82) : const Color(0xFFB3261E),
        );
        final label = t.renderObject<RenderParagraph>(find.text('Delete'));
        expect(
          label.text.style!.color,
          dark ? const Color(0xFF1A0B0A) : const Color(0xFFFFFFFF),
        );
      },
    );
  }

  testWidgets(
    'GivenAnOutlinedButton_WhenRendered_ThenItHasAOnePixelFieldBorder',
    (t) async {
      await _pump(
        t,
        OutlinedButton(onPressed: () {}, child: const Text('Back')),
      );

      final shape = _materialOf(t, find.byType(OutlinedButton)).shape;
      expect(shape, _isPill);
      expect((shape! as OutlinedBorder).side.width, 1);
      expect((shape as OutlinedBorder).side.color, const Color(0xFF858585));
    },
  );

  testWidgets('GivenATextField_WhenFocused_ThenItsBorderIsTwoPixelsOfAccent', (
    t,
  ) async {
    await _pump(
      t,
      const SizedBox(
        width: 300,
        child: TextField(decoration: InputDecoration(labelText: 'Name')),
      ),
    );
    await t.tap(find.byType(TextField));
    await t.pump();

    final border = _borderOf(t);
    expect(border, isA<OutlineInputBorder>());
    final decorator = t.widget<InputDecorator>(find.byType(InputDecorator));
    expect(decorator.isFocused, isTrue);
    final focused =
        Theme.of(t.element(find.byType(InputDecorator)))
                .inputDecorationTheme
                .focusedBorder!
            as OutlineInputBorder;
    expect(focused.borderSide.width, 2);
    expect(focused.borderSide.color, const Color(0xFF1459B3));
    expect(focused.borderRadius, BorderRadius.circular(8));
  });

  testWidgets(
    'GivenATextField_WhenNotFocused_ThenItsBorderIsOnePixelOfFieldBorder',
    (t) async {
      await _pump(
        t,
        const SizedBox(
          width: 300,
          child: TextField(decoration: InputDecoration(labelText: 'Name')),
        ),
      );

      final enabled =
          Theme.of(t.element(find.byType(InputDecorator)))
                  .inputDecorationTheme
                  .enabledBorder!
              as OutlineInputBorder;
      expect(enabled.borderSide.width, 1);
      expect(enabled.borderSide.color, const Color(0xFF858585));
      expect(
        t.getSize(find.byType(InputDecorator)).height,
        greaterThanOrEqualTo(44),
      );
    },
  );

  testWidgets(
    'GivenATextFieldWithAnError_WhenRendered_ThenItsBorderIsTheErrorColour',
    (t) async {
      await _pump(
        t,
        const SizedBox(
          width: 300,
          child: TextField(
            decoration: InputDecoration(
              labelText: 'Name',
              errorText: 'Required',
            ),
          ),
        ),
      );

      final theme = Theme.of(t.element(find.byType(InputDecorator)));
      final error =
          theme.inputDecorationTheme.errorBorder! as OutlineInputBorder;
      final focusedError =
          theme.inputDecorationTheme.focusedErrorBorder! as OutlineInputBorder;
      expect(error.borderSide.color, const Color(0xFFB3261E));
      expect(error.borderSide.width, 1);
      expect(focusedError.borderSide.color, const Color(0xFFB3261E));
      expect(focusedError.borderSide.width, 2);
      expect(find.text('Required'), findsOneWidget);
    },
  );

  testWidgets('GivenASnackBar_WhenShown_ThenItFloatsAsAnInverseRoundedPill', (
    t,
  ) async {
    await _pump(
      t,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Saved'),
              action: SnackBarAction(label: 'Undo', onPressed: () {}),
            ),
          ),
          child: const Text('Show'),
        ),
      ),
    );
    await t.tap(find.text('Show'));
    await t.pumpAndSettle();

    final bar = t.widget<SnackBar>(find.byType(SnackBar));
    final theme = Theme.of(t.element(find.byType(SnackBar)));
    expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
    expect(theme.snackBarTheme.backgroundColor, const Color(0xFF161616));
    // A pill for one line (radius 24, half its 48), a rounded box when it
    // wraps: a stadium would clip a wrapped message.
    expect(
      theme.snackBarTheme.shape,
      const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
    );
    expect(theme.snackBarTheme.actionTextColor, const Color(0xFFFFFFFF));
    expect(bar.action, isNotNull);
  });

  testWidgets('GivenACard_WhenRenderedInLight_ThenItIsFlatRaisedAndRadius12', (
    t,
  ) async {
    await _pump(t, const Card(child: SizedBox(width: 100, height: 100)));

    final card = _materialOf(t, find.byType(Card));
    expect(card.elevation, 0);
    expect(card.color, const Color(0xFFF0F0F0));
    final shape = card.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(12));
    expect(shape.side, BorderSide.none);
  });

  testWidgets('GivenACard_WhenRenderedInDark_ThenItIsTheSurfaceColour', (
    t,
  ) async {
    await _pump(
      t,
      const Card(child: SizedBox(width: 100, height: 100)),
      theme: _dark(),
    );

    expect(_materialOf(t, find.byType(Card)).color, const Color(0xFF1B1B1B));
  });

  testWidgets('GivenADialog_WhenShown_ThenItIsAtMost560WideWithRadius16', (
    t,
  ) async {
    t.view.physicalSize = const Size(1440, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await _pump(
      t,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => const AlertDialog(
              title: Text('Delete'),
              content: SizedBox(width: 2000, child: Text('Sure?')),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();

    final material = _materialOf(t, find.byType(AlertDialog));
    expect(t.getSize(find.byWidget(material)).width, 560);
    expect(
      (material.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(16),
    );
    expect(material.color, const Color(0xFFFFFFFF));
  });

  testWidgets('GivenADialog_WhenShownInDark_ThenItIsOneToneUpOnSurface', (
    t,
  ) async {
    await _pump(
      t,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => const AlertDialog(title: Text('Delete')),
          ),
          child: const Text('Open'),
        ),
      ),
      theme: _dark(),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();

    expect(
      _materialOf(t, find.byType(AlertDialog)).color,
      const Color(0xFF1B1B1B),
    );
  });

  testWidgets('GivenAnAppBar_WhenRendered_ThenItIsFlatOnBackground', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: _light(),
        home: Scaffold(appBar: AppBar(title: const Text('Title'))),
      ),
    );

    final theme = Theme.of(t.element(find.byType(AppBar)));
    expect(theme.appBarTheme.backgroundColor, const Color(0xFFFFFFFF));
    expect(theme.appBarTheme.elevation, 0);
    expect(theme.appBarTheme.scrolledUnderElevation, 0);
    expect(theme.appBarTheme.centerTitle, isFalse);
  });

  testWidgets('GivenThePageTransitions_WhenRead_ThenEveryPlatformIsCovered', (
    t,
  ) async {
    final builders = _light().pageTransitionsTheme.builders;

    for (final platform in TargetPlatform.values) {
      expect(builders.containsKey(platform), isTrue, reason: '$platform');
    }
  });

  testWidgets(
    'GivenEveryControlInBothThemes_WhenChecked_ThenContrastAndTapTargetsPass',
    (t) async {
      for (final theme in [_light(touch: true), _dark(touch: true)]) {
        final handle = t.ensureSemantics();
        await t.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(body: Center(child: _everyControl())),
          ),
        );

        await expectLater(t, meetsGuideline(textContrastGuideline));
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      }
    },
  );

  testWidgets(
    'GivenReducedMotion_WhenARouteIsPushed_ThenItAppearsWithoutAFade',
    (t) async {
      await _pushSecondRoute(t, reduced: true);

      expect(find.text('Second'), findsOneWidget);
      expect(_fadesAround(t, 'Second'), isEmpty);
    },
  );

  testWidgets(
    'GivenNoReducedMotion_WhenARouteIsPushed_ThenItFadesThroughMidTransition',
    (t) async {
      await _pushSecondRoute(t, reduced: false);
      await t.pump(const Duration(milliseconds: 100));

      final fades = _fadesAround(t, 'Second');
      expect(fades, isNotEmpty);
      expect(fades.any((f) => f.opacity.value < 1), isTrue);
    },
  );

  testWidgets(
    'GivenA200PercentTextScale_WhenAButtonHasALongLabel_ThenNothingOverflows',
    (t) async {
      t.view.physicalSize = const Size(360, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: _light(touch: true),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: Column(
              children: [
                FilledButton(
                  onPressed: () {},
                  child: const Text('Save the changes you made'),
                ),
                OutlinedButton(
                  onPressed: () {},
                  child: const Text('Discard everything now'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(t.takeException(), isNull);
    },
  );

  test(
    'GivenTheThemes_WhenTheDataTableIsThemed_ThenItsColumnSpacingIsSpace24',
    () {
      expect(_light().dataTableTheme.columnSpacing, BifrostSpace.s24);
      expect(_dark().dataTableTheme.columnSpacing, BifrostSpace.s24);
    },
  );

  for (final (name, theme) in [('Light', _light()), ('Dark', _dark())]) {
    test(
      'GivenThe${name}Theme_WhenTheProgressIndicatorsAreThemed_ThenTheirTrackIsTheBorderToneUnlikeEverySurface',
      () {
        final c = theme.extension<BifrostColors>()!;
        final progress = theme.progressIndicatorTheme;
        expect(progress.linearTrackColor, c.border);
        expect(progress.circularTrackColor, c.border);
        for (final (tone, surface) in [
          ('background', c.background),
          ('surface', c.surface),
          ('raised', c.raised),
        ]) {
          expect(progress.linearTrackColor, isNot(surface), reason: tone);
        }
      },
    );
  }

  // Sliders: a Slider with no local SliderTheme of its own.
  const accents = <BifrostAccent>[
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
  final eitherTheme = <(String, ThemeData)>[
    ('Light', _light()),
    ('Dark', _dark()),
  ];

  test(
    'GivenEitherTheme_WhenASliderIsDrawn_ThenItsFilledPartAndThumbAreTheAccent',
    () {
      for (final (name, theme) in eitherTheme) {
        final slider = theme.sliderTheme;
        expect(
          slider.activeTrackColor,
          theme.colorScheme.primary,
          reason: name,
        );
        expect(slider.thumbColor, theme.colorScheme.primary, reason: name);
      }
    },
  );

  test('GivenEitherTheme_WhenASliderIsDrawn_ThenItIsMaterialsRoundThumbOnAThinTrackWithATooltipValue', () {
    for (final (name, theme) in eitherTheme) {
      final c = theme.extension<BifrostColors>()!;
      final slider = theme.sliderTheme;
      expect(slider.trackHeight, BifrostSizes.sliderTrack, reason: name);
      // Material's own classic shapes, whatever Slider.year2023 defaults to.
      expect(slider.trackShape, isA<RoundedRectSliderTrackShape>());
      expect(slider.thumbShape, isA<RoundSliderThumbShape>());
      expect(slider.overlayShape, isA<RoundSliderOverlayShape>());
      expect(slider.tickMarkShape, isA<RoundSliderTickMarkShape>());
      // The value shows as a tooltip does: text on the inverse surface.
      expect(
        slider.valueIndicatorShape,
        isA<RectangularSliderValueIndicatorShape>(),
      );
      expect(slider.valueIndicatorColor, c.inverse, reason: name);
      expect(
        slider.valueIndicatorTextStyle,
        theme.tooltipTheme.textStyle,
        reason: name,
      );
    }
  });

  test('GivenEitherTheme_WhenASliderIsDrawn_ThenItsPartsAreToldFromTheSurfaceAtThreeToOne', () {
    for (final accent in accents) {
      for (final theme in [
        BifrostTheme.light(accent: accent),
        BifrostTheme.dark(accent: accent),
      ]) {
        final c = theme.extension<BifrostColors>()!;
        final slider = theme.sliderTheme;
        final light = theme.brightness == Brightness.light;
        for (final (tone, surface) in [
          ('background', c.background),
          ('surface', c.surface),
          ('raised', c.raised),
          ('ground', c.ground),
          ('container', c.container),
        ]) {
          final reason = '${theme.brightness.name} $accent on $tone';
          expect(
            contrast(slider.activeTrackColor!, surface),
            greaterThanOrEqualTo(3),
            reason: reason,
          );
          expect(
            contrast(slider.thumbColor!, surface),
            greaterThanOrEqualTo(3),
            reason: reason,
          );
          final inactive = contrast(slider.inactiveTrackColor!, surface);
          if (light) {
            // The unfilled part is the field outline's tone, the neutral of
            // an unchecked checkbox's and radio's outline, so that every
            // unfilled control reads alike. A slider sits on a panel tone,
            // where it is 3:1 or more; on the light container it is 2.90:1,
            // as those outlines are.
            expect(
              inactive,
              closeTo(_lightOutlineRatios[tone]!, 0.005),
              reason: '$reason: the field outline tone, pinned',
            );
          } else {
            expect(inactive, greaterThanOrEqualTo(3), reason: reason);
          }
        }
      }
    }
  });

  test('GivenASliderWithASecondaryValue_WhenItIsDrawn_ThenTheSecondaryPartIsToldFromTheFillAndTheTrack', () {
    for (final accent in accents) {
      for (final theme in [
        BifrostTheme.light(accent: accent),
        BifrostTheme.dark(accent: accent),
      ]) {
        final slider = theme.sliderTheme;
        final reason = '${theme.brightness.name} $accent';
        final secondary = slider.secondaryActiveTrackColor!;
        final fill = slider.activeTrackColor!;
        final track = slider.inactiveTrackColor!;
        // Opaque, not Material's accent at an alpha over the track.
        expect(secondary.a, 1, reason: reason);
        // A tone between the two, in lightness too.
        final l = secondary.computeLuminance();
        final lo = min(fill.computeLuminance(), track.computeLuminance());
        final hi = max(fill.computeLuminance(), track.computeLuminance());
        expect(l, inExclusiveRange(lo, hi), reason: reason);
        // Halfway, as far from both as a tone between them can be: the
        // closest pair, the light fortuna fill, is 1.18:1.
        expect(
          contrast(secondary, fill),
          greaterThanOrEqualTo(1.15),
          reason: '$reason: from the fill',
        );
        expect(
          contrast(secondary, track),
          greaterThanOrEqualTo(1.15),
          reason: '$reason: from the track',
        );

        // Disabled, it sits between the dimmed fill and the faint track.
        final disabled = slider.disabledSecondaryActiveTrackColor!;
        expect(
          disabled.a,
          inExclusiveRange(
            slider.disabledInactiveTrackColor!.a,
            slider.disabledActiveTrackColor!.a,
          ),
          reason: reason,
        );
        expect(
          disabled.withValues(alpha: 1),
          slider.disabledActiveTrackColor!.withValues(alpha: 1),
          reason: reason,
        );
      }
    }
  });

  test('GivenADisabledSlider_WhenItIsDrawn_ThenItIsQuieterButVisible', () {
    for (final (name, theme) in eitherTheme) {
      final c = theme.extension<BifrostColors>()!;
      final slider = theme.sliderTheme;
      expect(slider.disabledThumbColor, isNotNull, reason: name);
      expect(slider.disabledThumbColor, isNot(slider.thumbColor), reason: name);
      expect(
        slider.disabledActiveTrackColor,
        isNot(slider.activeTrackColor),
        reason: name,
      );
      expect(
        slider.disabledInactiveTrackColor,
        isNot(slider.inactiveTrackColor),
        reason: name,
      );
      // The thumb stays opaque and 3:1 on the panel and the container.
      expect(slider.disabledThumbColor!.a, 1, reason: name);
      for (final surface in [c.background, c.container]) {
        expect(
          contrast(slider.disabledThumbColor!, surface),
          greaterThanOrEqualTo(3),
          reason: name,
        );
      }
    }
  });

  for (final touch in [false, true]) {
    testWidgets('GivenASlider_WhenItIsLaidOut_ThenItsTouchTargetIsAtLeast48High'
        '${touch ? 'ForTouch' : 'ForMouse'}', (t) async {
      final theme = _light(touch: touch);
      await _pump(t, Slider(value: 0.5, onChanged: (_) {}), theme: theme);

      // The overlay is the slider's target: its circle is minTarget wide.
      final overlay = theme.sliderTheme.overlayShape!.getPreferredSize(
        true,
        false,
      );
      expect(overlay.height, greaterThanOrEqualTo(BifrostSizes.minTarget));
      expect(
        t.getSize(find.byType(Slider)).height,
        greaterThanOrEqualTo(BifrostSizes.minTarget),
      );
    });
  }
}
