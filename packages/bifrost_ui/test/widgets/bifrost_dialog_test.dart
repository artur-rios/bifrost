import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/testing.dart';
import 'package:flutter/rendering.dart'
    show DebugSemanticsDumpOrder, RenderParagraph, SemanticsNode;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

const _long = 'A long title that has to wrap on a phone at double the size';

/// Fortuna's form title, which needs two lines at 360 px.
const _twoLines = 'New recurring commitment';

const _tooLong =
    'A title far too long for a full-screen form to show on two lines';

/// Pumps an app whose home holds a nested [Navigator] above a bar the outer
/// route draws, as a shell with its own navigator does, and returns a context
/// inside the nested navigator.
Future<BuildContext> _nested(WidgetTester t) async {
  late BuildContext inner;
  await t.pumpWidget(
    MaterialApp(
      theme: lightTheme(),
      home: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: Navigator(
                onGenerateRoute: (settings) => MaterialPageRoute<void>(
                  settings: settings,
                  builder: (context) {
                    inner = context;
                    return const SizedBox.expand();
                  },
                ),
              ),
            ),
            SizedBox(
              height: 80,
              child: TextButton(
                key: const Key('bar'),
                onPressed: () {},
                child: const Text('bar'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  return inner;
}

/// Opens a dialog of [size] from [context] that completes into [onResult].
void _show(
  BuildContext context, {
  required BifrostDialogSize size,
  bool? useRootNavigator,
  ValueSetter<Object?>? onResult,
}) {
  Widget confirm(BuildContext context) => TextButton(
    onPressed: () => Navigator.of(context).pop('confirmed'),
    child: const Text('Confirm'),
  );
  final result = useRootNavigator == null
      ? showBifrostDialog<String>(
          context: context,
          title: 'Delete user',
          size: size,
          content: (_) => const Text('This cannot be undone'),
          actions: (context) => [confirm(context)],
        )
      : showBifrostDialog<String>(
          context: context,
          title: 'Delete user',
          size: size,
          useRootNavigator: useRootNavigator,
          content: (_) => const Text('This cannot be undone'),
          actions: (context) => [confirm(context)],
        );
  unawaited(result.then((value) => onResult?.call(value)));
}

/// [size]'s name as a word of a test's name.
String _name(BifrostDialogSize size) => switch (size) {
  BifrostDialogSize.confirmation => 'Confirmation',
  BifrostDialogSize.form => 'Form',
};

/// The title's paragraph in the full-screen form's app bar.
RenderParagraph _titleParagraph(WidgetTester t, String title) =>
    t.renderObject<RenderParagraph>(
      find.descendant(of: find.byType(AppBar), matching: find.text(title)),
    );

/// Cerberus' sign-out question: three actions too long for one row.
const _signOut = ['Cancel', 'Remove from this device', 'Keep on this device'];

/// Two actions that share a row at the normal text size, and only just: the
/// row is as wide as the dialog allows at about twice the text size.
const _justFit = ['Cancel', 'Remove from this device'];

/// Dialog actions labelled [labels]: text buttons, the last (the primary) a
/// filled button, each found by its label as a key and focused through
/// [focusNodes] when given.
List<Widget> _actions(List<String> labels, [List<FocusNode>? focusNodes]) => [
  for (var i = 0; i < labels.length; i++)
    if (i == labels.length - 1)
      FilledButton(
        key: Key(labels[i]),
        focusNode: focusNodes?[i],
        onPressed: () {},
        child: Text(labels[i]),
      )
    else
      TextButton(
        key: Key(labels[i]),
        focusNode: focusNodes?[i],
        onPressed: () {},
        child: Text(labels[i]),
      ),
];

/// Opens, at [textScale], a centred confirmation with [labels] as its
/// actions: Bifrost's when [material] is false, else Material's own
/// [AlertDialog] as Bifrost drew it before its actions could stack full
/// width.
Future<void> _openActions(
  WidgetTester t,
  List<String> labels, {
  double textScale = 1,
  bool material = false,
  List<FocusNode>? focusNodes,
}) => _openDialog(
  t,
  () => _actions(labels, focusNodes),
  textScale: textScale,
  material: material,
);

/// Opens, at [textScale] and in [textDirection], a centred confirmation
/// with [actions] built afresh: Bifrost's when [material] is false, else a
/// plain [AlertDialog] with the same title and content.
Future<void> _openDialog(
  WidgetTester t,
  List<Widget> Function() actions, {
  double textScale = 1,
  bool material = false,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  // A fresh app, without the dialog an earlier call left open.
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(
    MaterialApp(
      theme: lightTheme(),
      builder: (context, app) => Directionality(
        textDirection: textDirection,
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => material
                ? showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Sign out'),
                      scrollable: true,
                      content: const Text('Keep this device signed in?'),
                      actions: actions(),
                    ),
                  )
                : showBifrostDialog<void>(
                    context: context,
                    title: 'Sign out',
                    size: BifrostDialogSize.confirmation,
                    content: (_) => const Text('Keep this device signed in?'),
                    actions: (_) => actions(),
                  ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

/// The rects of the actions labelled [labels], in their order.
List<Rect> _actionRects(WidgetTester t, List<String> labels) => [
  for (final label in labels) t.getRect(find.byKey(Key(label))),
];

/// Whether the actions labelled [labels] stand in one row.
bool _inARow(WidgetTester t, List<String> labels) {
  final rects = _actionRects(t, labels);
  return rects.every((rect) => rect.center.dy == rects.first.center.dy);
}

/// Pumps an app with a button that opens the dialog and stores its result.
Future<void> _open(
  WidgetTester t, {
  required BifrostDialogSize size,
  double textScale = 1,
  WidgetBuilder? content,
  String title = 'Delete user',
  bool? barrierDismissible,
  ValueSetter<Object?>? onResult,
}) async {
  await t.pumpWidget(
    MaterialApp(
      theme: lightTheme(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              Widget confirm(BuildContext context) => TextButton(
                onPressed: () => Navigator.of(context).pop('confirmed'),
                child: const Text('Confirm'),
              );
              final result = barrierDismissible == null
                  ? await showBifrostDialog<String>(
                      context: context,
                      title: title,
                      size: size,
                      content:
                          content ?? (_) => const Text('This cannot be undone'),
                      actions: (context) => [confirm(context)],
                    )
                  : await showBifrostDialog<String>(
                      context: context,
                      title: title,
                      size: size,
                      barrierDismissible: barrierDismissible,
                      content:
                          content ?? (_) => const Text('This cannot be undone'),
                      actions: (context) => [confirm(context)],
                    );
              onResult?.call(result);
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

void main() {
  group('a dialog opened from the page bar', _pageBarTests);

  testWidgets('GivenExpanded_WhenShown_ThenItIsAnAlertDialog', (t) async {
    sizeWindow(t, 1280);

    await _open(t, size: BifrostDialogSize.form);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Delete user'), findsOneWidget);
    expect(find.text('This cannot be undone'), findsOneWidget);
  });

  testWidgets('GivenMedium_WhenShownAsConfirmation_ThenItIsAnAlertDialog', (
    t,
  ) async {
    sizeWindow(t, 800);

    await _open(t, size: BifrostDialogSize.confirmation);

    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('GivenCompactForm_WhenShown_ThenItIsAFullScreenDialog', (
    t,
  ) async {
    sizeWindow(t, 360);

    await _open(t, size: BifrostDialogSize.form);

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    final dialog = t.widget<Dialog>(find.byType(Dialog));
    expect(dialog.insetPadding, EdgeInsets.zero);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Delete user'),
      ),
      findsOneWidget,
    );
    expect(t.getSize(find.byType(Dialog)), const Size(360, 800));
  });

  testWidgets('GivenCompactForm_WhenCloseIsTapped_ThenItCompletesWithNull', (
    t,
  ) async {
    sizeWindow(t, 360);
    Object? result = 'unset';

    await _open(
      t,
      size: BifrostDialogSize.form,
      onResult: (value) => result = value,
    );
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();

    expect(result, isNull);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('GivenCompactConfirmation_WhenShown_ThenItIsABottomSheet', (
    t,
  ) async {
    sizeWindow(t, 360);

    await _open(t, size: BifrostDialogSize.confirmation);

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Delete user'), findsOneWidget);
    expect(find.text('This cannot be undone'), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
  });

  testWidgets('GivenAnAction_WhenItPopsAValue_ThenTheFutureCompletesWithIt', (
    t,
  ) async {
    for (final (width, size) in [
      (1280.0, BifrostDialogSize.form),
      (360.0, BifrostDialogSize.form),
      (360.0, BifrostDialogSize.confirmation),
    ]) {
      sizeWindow(t, width);
      Object? result;

      await _open(t, size: size, onResult: (value) => result = value);
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();

      expect(result, 'confirmed', reason: '$width $size');
    }
  });

  testWidgets('GivenTallContentOnACompactForm_WhenShown_ThenItScrolls', (
    t,
  ) async {
    sizeWindow(t, 360, 600);

    await _open(
      t,
      size: BifrostDialogSize.form,
      content: (_) => const SizedBox(height: 2000, child: Text('tall')),
    );

    expect(t.takeException(), isNull);
    expect(find.text('Confirm'), findsOneWidget);
    final scrollable = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(Scrollable),
    );
    await t.drag(scrollable, const Offset(0, -300));
    expect(t.state<ScrollableState>(scrollable).position.pixels, 300);
  });

  testWidgets('GivenTallContentInAConfirmation_WhenShown_ThenItScrolls', (
    t,
  ) async {
    sizeWindow(t, 360, 600);

    await _open(
      t,
      size: BifrostDialogSize.confirmation,
      content: (_) => const SizedBox(height: 2000, child: Text('tall')),
    );

    expect(t.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );
  });

  testWidgets('GivenTallContentInAConfirmation_WhenShown_'
      'ThenItsActionsStayInTheWindow', (t) async {
    sizeWindow(t, 360, 600);

    await _open(
      t,
      size: BifrostDialogSize.confirmation,
      content: (_) => const SizedBox(height: 2000, child: Text('tall')),
    );

    expect(t.takeException(), isNull);
    expect(find.text('Confirm').hitTestable(), findsOneWidget);
    expect(t.getRect(find.text('Confirm')).bottom, lessThanOrEqualTo(600));
  });

  testWidgets('GivenTallContentInAnAlertDialog_WhenShown_ThenItScrolls', (
    t,
  ) async {
    sizeWindow(t, 1280, 400);

    await _open(
      t,
      size: BifrostDialogSize.form,
      content: (_) => const SizedBox(height: 2000, child: Text('tall')),
    );

    expect(t.takeException(), isNull);
  });

  testWidgets('GivenTheKeyboard_WhenAConfirmationIsShown_ThenItSitsAboveIt', (
    t,
  ) async {
    sizeWindow(t, 360, 800);
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(t.view.resetViewInsets);

    await _open(t, size: BifrostDialogSize.confirmation);

    expect(t.getBottomLeft(find.text('Confirm')).dy, lessThanOrEqualTo(500));
  });

  testWidgets('GivenTheKeyboard_WhenAFormIsShown_ThenTheActionsStayAboveIt', (
    t,
  ) async {
    sizeWindow(t, 360, 800);
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(t.view.resetViewInsets);

    await _open(t, size: BifrostDialogSize.form);

    expect(t.getBottomLeft(find.text('Confirm')).dy, lessThanOrEqualTo(500));
  });

  testWidgets(
    'GivenTheBottomSafeArea_WhenAConfirmationIsShown_ThenTheButtonClearsIt',
    (t) async {
      sizeWindow(t, 360, 800);
      t.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(t.view.resetPadding);

      await _open(t, size: BifrostDialogSize.confirmation);

      expect(
        t.getBottomLeft(find.byType(TextButton).last).dy,
        lessThanOrEqualTo(800 - 34),
      );
    },
  );

  testWidgets(
    'GivenTheBottomSafeArea_WhenAFormHasActions_ThenTheButtonClearsIt',
    (t) async {
      sizeWindow(t, 360, 800);
      t.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(t.view.resetPadding);

      await _open(t, size: BifrostDialogSize.form);

      expect(
        t.getBottomLeft(find.byType(TextButton).last).dy,
        lessThanOrEqualTo(800 - 34),
      );
    },
  );

  testWidgets(
    'GivenTheBottomSafeArea_WhenAFormHasNoActions_ThenTheContentEndsAboveIt',
    (t) async {
      sizeWindow(t, 360, 800);
      t.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(t.view.resetPadding);
      late BuildContext context;
      await t.pumpWidget(
        MaterialApp(
          theme: lightTheme(),
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );

      unawaited(
        showBifrostDialog<void>(
          context: context,
          title: 'Form',
          content: (_) => const Column(
            children: [
              SizedBox(height: 1500),
              Text('last', key: Key('last')),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.drag(find.byType(Scrollable).last, const Offset(0, -3000));
      await t.pumpAndSettle();

      expect(
        t.getBottomLeft(find.byKey(const Key('last'))).dy,
        lessThanOrEqualTo(800 - 34),
      );
    },
  );

  testWidgets('GivenALongTitleAtDoubleText_WhenShown_ThenNoOverflow', (
    t,
  ) async {
    for (final (width, size) in [
      (360.0, BifrostDialogSize.form),
      (360.0, BifrostDialogSize.confirmation),
      (800.0, BifrostDialogSize.form),
    ]) {
      sizeWindow(t, width);

      await _open(t, size: size, textScale: 2, title: _long);

      expect(t.takeException(), isNull, reason: '$width $size');
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
    }
  });

  for (final (width, size) in [
    (360.0, BifrostDialogSize.confirmation),
    (360.0, BifrostDialogSize.form),
    (1280.0, BifrostDialogSize.form),
  ]) {
    testWidgets(
      'GivenANestedNavigatorAt${width.round()}_WhenA${_name(size)}Opens_'
      'ThenItCoversTheOuterBar',
      (t) async {
        sizeWindow(t, width);
        final context = await _nested(t);

        _show(context, size: size);
        await t.pumpAndSettle();

        expect(find.byKey(const Key('bar')).hitTestable(), findsNothing);
      },
    );

    testWidgets(
      'GivenANestedNavigatorAt${width.round()}_WhenA${_name(size)}OpensOff'
      'TheRoot_ThenTheOuterBarStaysTappable',
      (t) async {
        sizeWindow(t, width);
        final context = await _nested(t);

        _show(context, size: size, useRootNavigator: false);
        await t.pumpAndSettle();

        expect(find.text('Confirm'), findsOneWidget);
        expect(find.byKey(const Key('bar')).hitTestable(), findsOneWidget);
      },
    );
  }

  testWidgets(
    'GivenANestedNavigator_WhenACompactConfirmationCloses_ThenItsResultIsKept',
    (t) async {
      sizeWindow(t, 360);
      final context = await _nested(t);
      Object? result = 'unset';

      _show(
        context,
        size: BifrostDialogSize.confirmation,
        onResult: (value) => result = value,
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
      expect(result, 'confirmed');

      _show(
        context,
        size: BifrostDialogSize.confirmation,
        onResult: (value) => result = value,
      );
      await t.pumpAndSettle();
      await t.tapAt(const Offset(180, 20));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(result, isNull);
    },
  );

  testWidgets(
    'GivenTheStatusBar_WhenATallConfirmationIsShown_ThenItStartsBelowIt',
    (t) async {
      sizeWindow(t, 360, 800);
      t.view.padding = const FakeViewPadding(top: 47);
      addTearDown(t.view.resetPadding);

      await _open(
        t,
        size: BifrostDialogSize.confirmation,
        content: (_) => const SizedBox(height: 2000, child: Text('tall')),
      );

      expect(t.takeException(), isNull);
      expect(
        t.getTopLeft(find.byType(BottomSheet)).dy,
        greaterThanOrEqualTo(47),
      );
    },
  );

  // Measured in the bundled fonts, where a label is as wide as an app's: the
  // test font's square glyphs are far wider.
  group('the actions of a centred dialog', () {
    setUpAll(loadBifrostFonts);

    testWidgets('GivenThreeLongActions_WhenTheDialogIsCentred_'
        'ThenTheyStackFullWidth', (t) async {
      sizeWindow(t, 1440, 900);

      await _openActions(t, _signOut);

      expect(t.takeException(), isNull);
      // The area AlertDialog gives its actions, inside its actions padding.
      final area = t.getRect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(OverflowBar),
        ),
      );
      final rects = _actionRects(t, _signOut);
      for (final (i, rect) in rects.indexed) {
        expect(rect.width, closeTo(area.width, 0.01), reason: _signOut[i]);
        expect(rect.left, closeTo(area.left, 0.01), reason: _signOut[i]);
        expect(rect.right, closeTo(area.right, 0.01), reason: _signOut[i]);
      }
      for (var i = 1; i < rects.length; i++) {
        expect(rects[i].top, greaterThan(rects[i - 1].top));
        expect(rects[i].top - rects[i - 1].bottom, closeTo(8, 0.01));
      }
    });

    testWidgets('GivenActionsThatFit_WhenTheDialogIsCentred_'
        'ThenTheyShareARowAtTheEnd', (t) async {
      sizeWindow(t, 1440, 900);

      await _openActions(t, _justFit);

      final rects = _actionRects(t, _justFit);
      expect(rects.first.center.dy, rects.last.center.dy);
      // Where Material's own row put it before the actions could stack.
      expect(rects.last.right, closeTo(884.23, 0.01));
      expect(rects.first.right + 8, closeTo(rects.last.left, 0.01));
    });

    testWidgets('GivenActionsThatJustFit_WhenTheTextGrows_ThenTheyStack', (
      t,
    ) async {
      sizeWindow(t, 1440, 900);

      // The smallest text size, in steps of 0.05, at which Material's own
      // row no longer holds the two actions.
      var stacksAt = 1.0;
      while (true) {
        await _openActions(t, _justFit, textScale: stacksAt, material: true);
        if (!_inARow(t, _justFit)) break;
        stacksAt += 0.05;
        expect(stacksAt, lessThan(3), reason: 'they never stacked');
      }

      // A step smaller they still fit, and share a row.
      await _openActions(t, _justFit, textScale: stacksAt - 0.05);
      expect(_inARow(t, _justFit), isTrue, reason: '${stacksAt - 0.05}');

      await _openActions(t, _justFit, textScale: stacksAt);
      expect(t.takeException(), isNull);
      final area = t.getRect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(OverflowBar),
        ),
      );
      final rects = _actionRects(t, _justFit);
      for (final rect in rects) {
        expect(rect.left, closeTo(area.left, 0.01), reason: '$stacksAt');
        expect(rect.right, closeTo(area.right, 0.01), reason: '$stacksAt');
      }
      expect(rects.last.top - rects.first.bottom, closeTo(8, 0.01));
    });

    testWidgets('GivenStackedActions_WhenTabIsPressed_'
        'ThenFocusFollowsTheirOrder', (t) async {
      sizeWindow(t, 1440, 900);
      final nodes = [
        for (final label in _signOut) FocusNode(debugLabel: label),
      ];
      for (final node in nodes) {
        addTearDown(node.dispose);
      }

      await _openActions(t, _signOut, focusNodes: nodes);

      for (final (i, node) in nodes.indexed) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        expect(node.hasPrimaryFocus, isTrue, reason: _signOut[i]);
      }
    });

    testWidgets('GivenActionsThatFit_WhenComparedWithMaterialsDialog_'
        'ThenTheirPlacesAreTheSame', (t) async {
      sizeWindow(t, 1440, 900);
      // Two actions, three short ones, and two of unequal heights: a text
      // button beside a filled one in a taller box.
      final cases = <(String, List<String>, List<Widget> Function())>[
        ('two', _justFit, () => _actions(_justFit)),
        (
          'three short',
          const ['Cancel', 'Save draft', 'Publish'],
          () => _actions(const ['Cancel', 'Save draft', 'Publish']),
        ),
        (
          'unequal heights',
          const ['Cancel', 'Continue'],
          () => [
            TextButton(
              key: const Key('Cancel'),
              onPressed: () {},
              child: const Text('Cancel'),
            ),
            Padding(
              key: const Key('Continue'),
              padding: const EdgeInsets.symmetric(vertical: BifrostSpace.s12),
              child: FilledButton(
                onPressed: () {},
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ];

      for (final (name, keys, actions) in cases) {
        // The largest text size, to 0.001, at which Material's own row still
        // holds the actions.
        var fits = 1.0;
        var overflows = 4.0;
        await _openDialog(t, actions, textScale: fits, material: true);
        expect(_inARow(t, keys), isTrue, reason: '$name at $fits');
        await _openDialog(t, actions, textScale: overflows, material: true);
        expect(_inARow(t, keys), isFalse, reason: '$name at $overflows');
        while (overflows - fits > 0.001) {
          final middle = (fits + overflows) / 2;
          await _openDialog(t, actions, textScale: middle, material: true);
          if (_inARow(t, keys)) {
            fits = middle;
          } else {
            overflows = middle;
          }
        }

        for (final direction in TextDirection.values) {
          for (final textScale in [1.0, 1.3, fits]) {
            final reason = '$name, ${direction.name}, text $textScale';
            await _openDialog(
              t,
              actions,
              textScale: textScale,
              textDirection: direction,
              material: true,
            );
            expect(_inARow(t, keys), isTrue, reason: reason);
            final materialDialog = t.getRect(find.byType(AlertDialog));
            final materialRects = _actionRects(t, keys);

            await _openDialog(
              t,
              actions,
              textScale: textScale,
              textDirection: direction,
            );
            expect(t.takeException(), isNull, reason: reason);
            final dialog = t.getRect(find.byType(AlertDialog));
            final rects = _actionRects(t, keys);
            for (final edge in <double Function(Rect)>[
              (r) => r.left,
              (r) => r.top,
              (r) => r.right,
              (r) => r.bottom,
            ]) {
              expect(
                edge(dialog),
                closeTo(edge(materialDialog), 0.01),
                reason: '$reason: the dialog',
              );
              for (final (i, rect) in rects.indexed) {
                expect(
                  edge(rect),
                  closeTo(edge(materialRects[i]), 0.01),
                  reason: '$reason: ${keys[i]}',
                );
              }
            }
          }
        }
      }
    });

    testWidgets('GivenActionsAtTheFitBoundary_WhenComparedWithMaterialsDialog_'
        'ThenBothStackTogether', (t) async {
      sizeWindow(t, 1440, 900);
      const keys = ['first', 'second'];
      const first = 200.0;
      List<Widget> Function() boxes(double second) =>
          () => [
            const SizedBox(key: Key('first'), width: first, height: 40),
            SizedBox(key: const Key('second'), width: second, height: 40),
          ];

      // The width of the actions' area once the dialog is as wide as it
      // gets.
      await _openDialog(t, boxes(1000), material: true);
      final area = t
          .getRect(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(OverflowBar),
            ),
          )
          .width;

      // The widest second action, to the logical pixel, that Material's own
      // row still holds beside the first: where the two and the spacing
      // fill the area exactly.
      var fits = 0.0;
      var overflows = area;
      await _openDialog(t, boxes(fits), material: true);
      expect(_inARow(t, keys), isTrue);
      await _openDialog(t, boxes(overflows), material: true);
      expect(_inARow(t, keys), isFalse);
      while (overflows - fits > 1) {
        final middle = ((fits + overflows) / 2).roundToDouble();
        await _openDialog(t, boxes(middle), material: true);
        if (_inARow(t, keys)) {
          fits = middle;
        } else {
          overflows = middle;
        }
      }

      for (final (second, inARow) in [(fits, true), (overflows, false)]) {
        await _openDialog(t, boxes(second), material: true);
        expect(_inARow(t, keys), inARow, reason: 'Material at $second');
        await _openDialog(t, boxes(second));
        expect(_inARow(t, keys), inARow, reason: 'Bifrost at $second');
      }
    });
  });

  // Measured in the bundled fonts, where a title wraps where an app's does:
  // the test font's square glyphs are far wider.
  group('the title of a full-screen form', () {
    setUpAll(loadBifrostFonts);

    testWidgets('GivenATitleTooWideForOneLine_WhenACompactFormIsShown_'
        'ThenItTakesTwoLines', (t) async {
      sizeWindow(t, 360);

      await _open(t, size: BifrostDialogSize.form, title: _twoLines);

      expect(t.takeException(), isNull);
      final paragraph = _titleParagraph(t, _twoLines);
      expect(paragraph.didExceedMaxLines, isFalse);
      // Two lines of the headline's 28 px.
      expect(paragraph.size.height, closeTo(56, 0.01));
      final bar = t.getRect(find.byType(AppBar));
      final title = t.getRect(find.text(_twoLines));
      expect(bar.height, 56);
      expect(title.top, greaterThanOrEqualTo(bar.top - 0.01));
      expect(title.bottom, lessThanOrEqualTo(bar.bottom + 0.01));
      // The close button stays centred on the bar, as with one line.
      expect(
        t.getCenter(find.byTooltip('Close')).dy,
        closeTo(bar.center.dy, 0.01),
      );
    });

    testWidgets('GivenATitleTooLongForTwoLines_WhenACompactFormIsShown_'
        'ThenItEndsInAnEllipsis', (t) async {
      sizeWindow(t, 360);

      await _open(t, size: BifrostDialogSize.form, title: _tooLong);

      expect(t.takeException(), isNull);
      final paragraph = _titleParagraph(t, _tooLong);
      expect(paragraph.maxLines, 2);
      expect(paragraph.overflow, TextOverflow.ellipsis);
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(paragraph.size.height, closeTo(56, 0.01));
      expect(t.getSize(find.byType(AppBar)).height, 56);
    });

    for (final textScale in [1.0, 2.0]) {
      testWidgets('GivenAShortTitleAtText${textScale}x_WhenACompactFormIsShown_'
          'ThenTheBarKeepsItsHeight', (t) async {
        sizeWindow(t, 360);

        await _open(t, size: BifrostDialogSize.form, textScale: textScale);

        expect(t.getSize(find.byType(AppBar)).height, 56);
        expect(
          t.getCenter(find.byTooltip('Close')).dy,
          t.getCenter(find.text('Delete user')).dy,
        );
      });
    }

    testWidgets(
      'GivenATwoLineTitleAtLargeText_WhenACompactFormIsShown_ThenTheBarHoldsIt',
      (t) async {
        sizeWindow(t, 360);

        await _open(
          t,
          size: BifrostDialogSize.form,
          title: _twoLines,
          textScale: 2,
        );

        expect(t.takeException(), isNull);
        final paragraph = _titleParagraph(t, _twoLines);
        expect(paragraph.didExceedMaxLines, isFalse);
        final bar = t.getRect(find.byType(AppBar));
        final title = t.getRect(find.text(_twoLines));
        // AppBar draws its title at 1.34 times at most: two lines of 28 px.
        expect(title.height, closeTo(2 * 28 * 1.34, 1));
        expect(title.top, greaterThanOrEqualTo(bar.top - 0.01));
        expect(title.bottom, lessThanOrEqualTo(bar.bottom + 0.01));
        // The close button stays centred on the bar.
        expect(
          t.getCenter(find.byTooltip('Close')).dy,
          closeTo(bar.center.dy, 0.01),
        );
      },
    );
  });

  group('a form that refuses to close', () {
    testWidgets('GivenAFullScreenFormUnderAPopScopeThatRefuses_'
        'WhenCloseIsTapped_ThenTheFormStaysAndTheScopeIsAsked', (t) async {
      sizeWindow(t, 360);
      final asked = <bool>[];
      Object? result = 'unset';

      await _openRoute(
        t,
        size: BifrostDialogSize.form,
        onResult: (value) => result = value,
        builder: (context) => PopScope<String>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) => asked.add(didPop),
          child: const BifrostDialogLayout(
            title: 'Edit tags',
            content: Text('Fields'),
          ),
        ),
      );
      await t.tap(find.byTooltip('Close'));
      await t.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(asked, [false]);
      expect(result, 'unset');
    });

    testWidgets('GivenAFullScreenFormUnderAPopScopeThatPopsWithAResult_'
        'WhenCloseIsTapped_ThenTheRouteCompletesWithWhatTheScopeGives', (
      t,
    ) async {
      sizeWindow(t, 360);
      Object? result = 'unset';

      await _openRoute(
        t,
        size: BifrostDialogSize.form,
        onResult: (value) => result = value,
        builder: (context) => PopScope<String>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) Navigator.pop(context, 'written 3');
          },
          child: const BifrostDialogLayout(
            title: 'Edit tags',
            content: Text('Fields'),
          ),
        ),
      );
      await t.tap(find.byTooltip('Close'));
      await t.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
      expect(result, 'written 3');
    });

    testWidgets('GivenAFullScreenFormThatCannotClose_WhenItIsDrawn_'
        'ThenItsCloseButtonIsDisabledAndATapDoesNothing', (t) async {
      sizeWindow(t, 360);
      final semantics = t.ensureSemantics();
      Object? result = 'unset';

      await _openRoute(
        t,
        size: BifrostDialogSize.form,
        onResult: (value) => result = value,
        builder: (context) => const BifrostDialogLayout(
          title: 'Edit tags',
          content: Text('Fields'),
          canClose: false,
        ),
      );

      final close = find.widgetWithIcon(IconButton, Icons.close);
      expect(t.widget<IconButton>(close).onPressed, isNull);
      expect(
        t.getSemantics(close),
        matchesSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          tooltip: 'Close',
        ),
      );
      await t.tap(close, warnIfMissed: false);
      await t.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(result, 'unset');
      semantics.dispose();
    });

    testWidgets('GivenTheFormCanCloseAgain_WhenItIsRebuilt_'
        'ThenTheButtonIsEnabled', (t) async {
      sizeWindow(t, 360);
      Object? result = 'unset';
      late StateSetter setBusy;
      var busy = true;

      await _openRoute(
        t,
        size: BifrostDialogSize.form,
        onResult: (value) => result = value,
        builder: (context) => StatefulBuilder(
          builder: (context, setState) {
            setBusy = setState;
            return BifrostDialogLayout(
              title: 'Edit tags',
              content: const Text('Fields'),
              canClose: !busy,
            );
          },
        ),
      );
      final close = find.widgetWithIcon(IconButton, Icons.close);
      expect(t.widget<IconButton>(close).onPressed, isNull);

      setBusy(() => busy = false);
      await t.pump();

      expect(t.widget<IconButton>(close).onPressed, isNotNull);
      await t.tap(close);
      await t.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(result, isNull);
    });

    for (final dismissible in [false, true]) {
      testWidgets(
        dismissible
            ? 'GivenTheDefault_WhenTheBarrierIsTappedOrTheSheetDragged_'
                  'ThenItClosesWithNull'
            : 'GivenBarrierDismissibleFalse_WhenTheBarrierIsTappedOrTheSheet'
                  'Dragged_ThenTheDialogStays',
        (t) async {
          for (final (width, size, dismiss) in _dismissals) {
            final reason = '$width $size $dismiss';
            sizeWindow(t, width);
            Object? result = 'unset';
            await t.pumpWidget(const SizedBox());

            await _open(
              t,
              size: size,
              barrierDismissible: dismissible ? null : false,
              onResult: (value) => result = value,
            );
            await dismiss(t);
            await t.pumpAndSettle();

            if (dismissible) {
              expect(find.text('Confirm'), findsNothing, reason: reason);
              expect(result, isNull, reason: reason);
            } else {
              expect(find.text('Confirm'), findsOneWidget, reason: reason);
              expect(result, 'unset', reason: reason);
            }
          }
        },
      );
    }

    for (final dismissible in [false, true]) {
      testWidgets(
        dismissible
            ? 'GivenTheDefault_WhenEscapeIsPressed_ThenItClosesWithNull'
            : 'GivenBarrierDismissibleFalse_WhenEscapeIsPressed_'
                  'ThenTheFormStays',
        (t) async {
          for (final (width, size) in [
            (1440.0, BifrostDialogSize.form),
            (360.0, BifrostDialogSize.form),
            (360.0, BifrostDialogSize.confirmation),
          ]) {
            final reason = '$width $size';
            sizeWindow(t, width);
            Object? result = 'unset';
            await t.pumpWidget(const SizedBox());

            await _open(
              t,
              size: size,
              barrierDismissible: dismissible ? null : false,
              onResult: (value) => result = value,
            );
            await t.sendKeyEvent(LogicalKeyboardKey.escape);
            await t.pumpAndSettle();

            if (dismissible) {
              expect(find.text('Confirm'), findsNothing, reason: reason);
              expect(result, isNull, reason: reason);
            } else {
              expect(find.text('Confirm'), findsOneWidget, reason: reason);
              expect(result, 'unset', reason: reason);
            }
          }
        },
      );
    }

    testWidgets('GivenBarrierDismissibleFalse_WhenACompactConfirmationIsShown_'
        'ThenItHasNoDragHandle', (t) async {
      sizeWindow(t, 360);

      await _open(t, size: BifrostDialogSize.confirmation);
      expect(
        t.widget<BottomSheet>(find.byType(BottomSheet)).showDragHandle,
        isTrue,
      );

      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
      await _open(
        t,
        size: BifrostDialogSize.confirmation,
        barrierDismissible: false,
      );
      final sheet = t.widget<BottomSheet>(find.byType(BottomSheet));
      expect(sheet.showDragHandle, isFalse);
      expect(sheet.enableDrag, isFalse);
    });

    for (final withNotice in [false, true]) {
      testWidgets('GivenASheetThatCannotBeDragged_WhenItIsShown_'
          'ThenItsTitleSitsInsideItsTopEdge'
          '${withNotice ? '_WithANotice' : ''}', (t) async {
        sizeWindow(t, 360, 640);

        await _openRoute(
          t,
          size: BifrostDialogSize.confirmation,
          barrierDismissible: false,
          builder: (context) => BifrostDialogLayout(
            title: 'Restore backup?',
            size: BifrostDialogSize.confirmation,
            content: const Text('This replaces the library.'),
            notice: withNotice ? const Text(_notice) : null,
          ),
        );

        final sheet = t.getRect(find.byType(BottomSheet));
        final title = t.getRect(find.text('Restore backup?'));
        expect(title.top - sheet.top, closeTo(BifrostSpace.s24, 0.01));
      });
    }

    testWidgets('GivenASheetThatCanBeDragged_WhenItIsShown_'
        'ThenItsTitleSitsUnderTheHandle', (t) async {
      sizeWindow(t, 360, 640);

      await _openRoute(
        t,
        size: BifrostDialogSize.confirmation,
        builder: (context) => const BifrostDialogLayout(
          title: 'Restore backup?',
          size: BifrostDialogSize.confirmation,
          content: Text('This replaces the library.'),
          notice: Text(_notice),
        ),
      );

      final sheet = t.getRect(find.byType(BottomSheet));
      final title = t.getRect(find.text('Restore backup?'));
      // Under the handle's 48 px band, as in 0.2.0.
      expect(title.top - sheet.top, closeTo(48, 0.01));
    });
  });

  group('a notice', () {
    for (final (width, size) in _toggleForms) {
      for (final appears in [true, false]) {
        testWidgets('GivenAFieldWithTypedTextAndFocus_'
            'WhenANotice${appears ? 'Appears' : 'Disappears'}_'
            'ThenTheTextTheFocusAndTheScrollOffsetAreKept'
            '_At${width.round()}${_name(size)}', (t) async {
          sizeWindow(t, width);
          final toggle = await _openToggling(
            t,
            size: size,
            withNotice: !appears,
          );
          await t.enterText(find.byKey(const Key('field')), 'Abbey Road');
          await t.pump();
          final scrollable = find
              .ancestor(
                of: find.byKey(const Key('field')),
                matching: find.byType(Scrollable),
              )
              .first;
          t.state<ScrollableState>(scrollable).position.jumpTo(20);
          await t.pump();
          final field = t.state<EditableTextState>(find.byType(EditableText));

          toggle(appears);
          await t.pumpAndSettle();

          expect(find.text(_notice), appears ? findsOneWidget : findsNothing);
          final after = t.state<EditableTextState>(find.byType(EditableText));
          expect(after, same(field));
          expect(after.textEditingValue.text, 'Abbey Road');
          expect(after.widget.focusNode.hasPrimaryFocus, isTrue);
          expect(t.state<ScrollableState>(scrollable).position.pixels, 20);
        });
      }

      testWidgets('GivenAFocusedAction_WhenANoticeAppears_'
          'ThenTheActionKeepsFocus_At${width.round()}${_name(size)}', (
        t,
      ) async {
        sizeWindow(t, width);
        final save = FocusNode(debugLabel: 'Save');
        addTearDown(save.dispose);
        final toggle = await _openToggling(
          t,
          size: size,
          withNotice: false,
          saveFocus: save,
        );
        save.requestFocus();
        await t.pump();
        final button = t.state(find.byKey(const Key('save')));

        toggle(true);
        await t.pumpAndSettle();

        expect(find.text(_notice), findsOneWidget);
        expect(t.state(find.byKey(const Key('save'))), same(button));
        expect(save.hasPrimaryFocus, isTrue);
      });
    }

    for (final (width, height, size) in _noticeWindows) {
      testWidgets('GivenANotice_WhenTheContentIsLongerThanTheWindow_'
          'ThenTheNoticeIsInsideTheWindowAboveTheActions'
          '_At${width.round()}x${height.round()}${_name(size)}', (t) async {
        sizeWindow(t, width, height);

        await _openNotice(t, size: size);

        expect(t.takeException(), isNull);
        final notice = t.getRect(find.text(_notice));
        final confirm = t.getRect(find.text('Confirm'));
        expect(notice.top, greaterThanOrEqualTo(0));
        expect(notice.bottom, lessThanOrEqualTo(confirm.top));
        expect(confirm.bottom, lessThanOrEqualTo(height));
        // At the content's keyline, and as wide as the content.
        final content = t.getRect(find.byKey(const Key('content')));
        expect(notice.left, closeTo(content.left, 0.01));
        expect(
          t.getRect(find.byKey(const Key('notice'))).width,
          closeTo(content.width, 0.01),
        );

        // The content scrolls under it; the notice stays.
        await t.drag(find.byKey(const Key('content')), const Offset(0, -300));
        await t.pumpAndSettle();
        expect(t.getRect(find.text(_notice)), notice);
      });
    }

    for (final (width, height, size) in _noticeWindows) {
      testWidgets('GivenALongNoticeAtDoubleText_WhenADialogIsShown_'
          'ThenItTakesAThirdOfTheRoomAndScrollsByItself'
          '_At${width.round()}x${height.round()}${_name(size)}', (t) async {
        sizeWindow(t, width, height);

        await _openNotice(t, size: size, textScale: 2, notice: _longNotice);

        expect(t.takeException(), isNull);
        // The room the dialog's body has: under the full-screen form's bar,
        // under the sheet's drag handle (its 48 px band), the whole window
        // for the centred dialog.
        final bar = find.byType(AppBar);
        final room = switch (size) {
          _ when width > 600 => height,
          BifrostDialogSize.form => height - t.getSize(bar).height,
          BifrostDialogSize.confirmation => height - 48,
        };
        final scrollable = _noticeScrollable();
        expect(t.getRect(scrollable).height, closeTo(room / 3, 0.01));
        expect(
          t.getRect(find.text('Confirm')).bottom,
          lessThanOrEqualTo(height),
        );
        expect(
          t.state<ScrollableState>(scrollable).position.maxScrollExtent,
          greaterThan(0),
        );
      });
    }

    for (final size in BifrostDialogSize.values) {
      testWidgets('GivenTheKeyboardUpWithLargeText_WhenAFormShowsANotice_'
          'ThenNothingOverflowsAndTheContentKeepsRoom_${_name(size)}', (
        t,
      ) async {
        sizeWindow(t, 360, 640);
        t.view.viewInsets = const FakeViewPadding(bottom: 270);
        addTearDown(t.view.resetViewInsets);

        await _openNotice(
          t,
          size: size,
          textScale: 2,
          notice: _longNotice,
          actions: const ['Cancel', 'Save'],
        );

        expect(t.takeException(), isNull);
        final content = find
            .ancestor(
              of: find.byKey(const Key('content')),
              matching: find.byType(Scrollable),
            )
            .first;
        expect(
          t.getSize(content).height,
          greaterThanOrEqualTo(2 * BifrostSizes.minTarget - 0.01),
        );
        // Everything stays above the keyboard.
        expect(t.getRect(find.text('Save')).bottom, lessThanOrEqualTo(370));
        final notice = t.getRect(_noticeScrollable());
        expect(notice.top, greaterThanOrEqualTo(t.getRect(content).bottom));
        expect(
          notice.bottom,
          lessThanOrEqualTo(t.getRect(find.text('Cancel')).top),
        );
      });
    }

    for (final (width, height, size) in _noticeWindows) {
      testWidgets('GivenANotice_WhenItIsShown_ThenItIsALiveRegion'
          '_At${width.round()}x${height.round()}${_name(size)}', (t) async {
        sizeWindow(t, width, height);
        final semantics = t.ensureSemantics();

        await _openNotice(t, size: size, short: true);

        expect(
          t.getSemantics(find.byKey(const Key('notice'))),
          isSemantics(label: _notice, isLiveRegion: true),
        );
        semantics.dispose();
      });
    }

    testWidgets('GivenANotice_WhenTheDialogIsCentred_'
        'ThenItIsAsWideAsWithout', (t) async {
      sizeWindow(t, 1440, 900);
      Future<double> width({required bool withNotice}) async {
        await _openRoute(
          t,
          size: BifrostDialogSize.form,
          builder: (context) => BifrostDialogLayout(
            title: 'Edit tags',
            content: const Text('Fields'),
            notice: withNotice ? Text(_longNotice) : null,
            actions: [TextButton(onPressed: () {}, child: const Text('Save'))],
          ),
        );
        // The dialog's surface, inside the window AlertDialog fills.
        return t
            .getSize(
              find
                  .descendant(
                    of: find.byType(AlertDialog),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .width;
      }

      final without = await width(withNotice: false);
      final with_ = await width(withNotice: true);

      expect(with_, without, reason: "$without");
      expect(without, lessThan(BifrostSizes.dialogMax));
      expect(t.takeException(), isNull);
    });

    testWidgets('GivenAShortNoticeAtDoubleText_WhenADialogIsShown_'
        'ThenItTakesOnlyItsOwnHeight', (t) async {
      sizeWindow(t, 360, 640);

      // One line in the test font and in the bundled ones alike.
      await _openNotice(
        t,
        size: BifrostDialogSize.form,
        textScale: 2,
        notice: 'Read only',
      );

      final box = t.getRect(_noticeScrollable());
      expect(
        box.height,
        closeTo(t.getRect(find.byKey(const Key('notice'))).height, 0.01),
      );
      expect(box.height, lessThan(640 / 3));
    });

    for (final (width, height, size) in _noticeWindows) {
      testWidgets('GivenANotice_WhenTheDialogIsRead_'
          'ThenItComesAfterTheContentAndBeforeTheActions'
          '_At${width.round()}x${height.round()}${_name(size)}', (t) async {
        sizeWindow(t, width, height);
        final semantics = t.ensureSemantics();

        await _openNotice(t, size: size, short: true);

        final labels = _readingOrder(t);
        final content = labels.indexOf('Fields');
        final notice = labels.indexOf(_notice);
        final confirm = labels.indexOf('Confirm');
        expect(content, isNonNegative, reason: '$labels');
        expect(notice, greaterThan(content), reason: '$labels');
        expect(confirm, greaterThan(notice), reason: '$labels');
        semantics.dispose();
      });
    }
  });
}

/// The windows and forms a notice is checked in: the full-screen form and
/// the sheet of a phone, and the centred dialog of a laptop.
const _noticeWindows = <(double, double, BifrostDialogSize)>[
  (360, 640, BifrostDialogSize.form),
  (360, 640, BifrostDialogSize.confirmation),
  (1280, 720, BifrostDialogSize.form),
];

const _notice = 'Orpheus is not allowed to change these files';

final _longNotice = List.filled(12, _notice).join('. ');

/// Opens, at [textScale], a dialog of [size] whose content is taller than
/// any window (one line when [short]), with [notice] pinned above its one
/// action.
Future<void> _openNotice(
  WidgetTester t, {
  required BifrostDialogSize size,
  double textScale = 1,
  String notice = _notice,
  bool short = false,
  List<String> actions = const ['Confirm'],
}) => _openRoute(
  t,
  size: size,
  textScale: textScale,
  builder: (context) => BifrostDialogLayout(
    title: 'Edit tags',
    size: size,
    content: SizedBox(
      key: const Key('content'),
      height: short ? null : 2000,
      child: const Align(
        alignment: AlignmentDirectional.topStart,
        child: Text('Fields'),
      ),
    ),
    notice: Text(notice, key: const Key('notice')),
    actions: [
      for (final label in actions)
        TextButton(onPressed: () => Navigator.pop(context), child: Text(label)),
    ],
  ),
);

/// The scroll view nearest the notice: its own, when it is pinned.
Finder _noticeScrollable() => find
    .ancestor(
      of: find.byKey(const Key('notice')),
      matching: find.byType(Scrollable),
    )
    .first;

/// The labels of the semantics tree, in the order a screen reader reads
/// them.
List<String> _readingOrder(WidgetTester t) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    for (final child in node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    )) {
      visit(child);
    }
  }

  visit(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return labels;
}

/// The ways a dialog is dismissed: a tap outside the centred dialog, and a
/// tap on the barrier above a compact sheet and a drag down of it.
final _dismissals =
    <(double, BifrostDialogSize, Future<void> Function(WidgetTester))>[
      (1440, BifrostDialogSize.form, (t) => t.tapAt(const Offset(20, 20))),
      (
        360,
        BifrostDialogSize.confirmation,
        (t) => t.tapAt(const Offset(180, 20)),
      ),
      (
        360,
        BifrostDialogSize.confirmation,
        (t) => t.drag(find.byType(BottomSheet), const Offset(0, 500)),
      ),
    ];

/// The forms a notice comes and goes in: the full-screen form and the sheet
/// of a phone, and the centred dialog of a laptop.
const _toggleForms = <(double, BifrostDialogSize)>[
  (360, BifrostDialogSize.form),
  (360, BifrostDialogSize.confirmation),
  (1440, BifrostDialogSize.form),
];

/// Opens a dialog of [size] whose content is an uncontrolled field above a
/// tall box, with a Save action focused through [saveFocus], and a notice
/// when [withNotice]. Returns what shows or hides the notice.
Future<void Function(bool)> _openToggling(
  WidgetTester t, {
  required BifrostDialogSize size,
  required bool withNotice,
  FocusNode? saveFocus,
}) async {
  var notice = withNotice;
  late StateSetter setState;
  await _openRoute(
    t,
    size: size,
    builder: (context) => StatefulBuilder(
      builder: (context, set) {
        setState = set;
        return BifrostDialogLayout(
          title: 'Edit tags',
          size: size,
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(key: Key('field')),
              SizedBox(height: 2000),
            ],
          ),
          notice: notice ? const Text(_notice) : null,
          actions: [
            FilledButton(
              key: const Key('save'),
              focusNode: saveFocus,
              onPressed: () {},
              child: const Text('Save'),
            ),
          ],
        );
      },
    ),
  );
  return (bool shown) => setState(() => notice = shown);
}

/// Pumps an app with a button that opens [builder] in a
/// [showBifrostDialogRoute] of [size] and stores its result.
Future<void> _openRoute(
  WidgetTester t, {
  required BifrostDialogSize size,
  required WidgetBuilder builder,
  double textScale = 1,
  bool barrierDismissible = true,
  ValueSetter<Object?>? onResult,
}) async {
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(
    MaterialApp(
      theme: lightTheme(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final result = await showBifrostDialogRoute<String>(
                context: context,
                size: size,
                barrierDismissible: barrierDismissible,
                builder: builder,
              );
              onResult?.call(result);
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

/// Two places of a shell, for a page bar's tests.
const _places = <BifrostDestination>[
  BifrostDestination(icon: Icons.home_outlined, label: 'Home'),
  BifrostDestination(icon: Icons.settings_outlined, label: 'Settings'),
];

/// What a dialog's bar and title draw: the close icon's rect and colour
/// (none in a centred dialog) and the title's rect and style.
typedef _Drawn = (Rect?, Color?, Rect, TextStyle?);

/// Pumps a shell whose page bar has a Settings action, opens a dialog of
/// [size] titled 'Preferences' from that action when [fromBar], else from a
/// button in the page's body, and returns what its bar and title draw.
Future<_Drawn> _openFromShell(
  WidgetTester t, {
  required BifrostDialogSize size,
  required bool fromBar,
}) async {
  void open(BuildContext context) => showBifrostDialog<void>(
    context: context,
    title: 'Preferences',
    size: size,
    content: (_) => const Text('Fields'),
  );

  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(
    MaterialApp(
      theme: lightTheme(),
      home: BifrostScaffold(
        destinations: _places,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        appBar: AppBar(
          title: const Text('Library'),
          actions: [
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Settings',
                onPressed: () => open(context),
                icon: const Icon(Icons.settings_outlined),
              ),
            ),
          ],
        ),
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => open(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await t.tap(fromBar ? find.byTooltip('Settings') : find.text('open'));
  await t.pumpAndSettle();

  final close = find.byIcon(Icons.close);
  final title = find.text('Preferences');
  final closeIcon = close.evaluate().isEmpty
      ? null
      : t.widget<RichText>(
          find.descendant(of: close, matching: find.byType(RichText)),
        );
  return (
    close.evaluate().isEmpty ? null : t.getRect(close),
    closeIcon?.text.style?.color,
    t.getRect(title),
    t.renderObject<RenderParagraph>(title).text.style,
  );
}

void _pageBarTests() {
  testWidgets('GivenAnAppsOwnDialogOpenedFromAPageBarsAction_WhenItIsBuilt_'
      'ThenItSeesTheAppsAppBarTheme', (t) async {
    sizeWindow(t, 1280);
    AppBarThemeData? seen;
    void open(BuildContext context) => showDialog<void>(
      context: context,
      builder: (context) {
        seen = Theme.of(context).appBarTheme;
        return const SizedBox();
      },
    );
    await t.pumpWidget(
      MaterialApp(
        theme: lightTheme(),
        home: BifrostScaffold(
          destinations: _places,
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          appBar: AppBar(
            title: const Text('Library'),
            actions: [
              Builder(
                builder: (context) => IconButton(
                  tooltip: 'Settings',
                  onPressed: () => open(context),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ),
            ],
          ),
          body: const SizedBox(),
        ),
      ),
    );

    await t.tap(find.byTooltip('Settings'));
    await t.pumpAndSettle();

    expect(seen, lightTheme().appBarTheme);
  });

  for (final (width, size) in [
    (360.0, BifrostDialogSize.form),
    (360.0, BifrostDialogSize.confirmation),
    (1280.0, BifrostDialogSize.form),
  ]) {
    testWidgets(
      width < 600 && size == BifrostDialogSize.form
          ? 'GivenAFormOpenedFromAPageBarsAction_WhenItIsDrawnInACompactWindow_'
                'ThenItsBarIsTheSameAsOneOpenedFromTheBody'
          : 'GivenA${_name(size)}OpenedFromAPageBarsActionAt${width.round()}_'
                'WhenItIsDrawn_ThenItIsTheSameAsOneOpenedFromTheBody',
      (t) async {
        sizeWindow(t, width);

        final fromBody = await _openFromShell(t, size: size, fromBar: false);
        final fromBar = await _openFromShell(t, size: size, fromBar: true);

        expect(fromBar.$1, fromBody.$1, reason: 'the close icon');
        expect(fromBar.$2, fromBody.$2, reason: "the close icon's colour");
        expect(fromBar.$3, fromBody.$3, reason: 'the title');
        expect(fromBar.$4, fromBody.$4, reason: "the title's style");
      },
    );
  }
}
