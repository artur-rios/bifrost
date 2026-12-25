import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

const _long = 'A long title that has to wrap on a phone at double the size';

/// Pumps an app with a button that opens the dialog and stores its result.
Future<void> _open(
  WidgetTester t, {
  required BifrostDialogSize size,
  double textScale = 1,
  WidgetBuilder? content,
  String title = 'Delete user',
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
              final result = await showBifrostDialog<String>(
                context: context,
                title: title,
                size: size,
                content: content ?? (_) => const Text('This cannot be undone'),
                actions: (context) => [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop('confirmed'),
                    child: const Text('Confirm'),
                  ),
                ],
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
}
