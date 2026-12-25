import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

Future<BuildContext> _context(WidgetTester t, {ThemeData? theme}) async {
  late BuildContext captured;
  await t.pumpWidget(
    MaterialApp(
      theme: theme ?? lightTheme(),
      home: Scaffold(
        body: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      ),
    ),
  );

  return captured;
}

void main() {
  testWidgets('GivenAMessage_WhenShown_ThenItIsInASnackBar', (t) async {
    sizeWindow(t, 400);
    final context = await _context(t);

    BifrostToast.show(context, 'Saved');
    await t.pump();

    expect(
      find.descendant(of: find.byType(SnackBar), matching: find.text('Saved')),
      findsOneWidget,
    );
  });

  testWidgets('GivenNeutral_WhenShown_ThenThereIsNoIcon', (t) async {
    sizeWindow(t, 400);
    final context = await _context(t);

    BifrostToast.show(context, 'Saved');
    await t.pump();

    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('GivenAnErrorTone_WhenShown_ThenTheErrorIconIsInOnInverse', (
    t,
  ) async {
    sizeWindow(t, 400);
    final context = await _context(t);

    BifrostToast.show(context, 'Failed', tone: BifrostTone.error);
    await t.pump();

    final icon = t.widget<Icon>(find.byIcon(Icons.error_outline));
    expect(icon.color, lightTheme().extension<BifrostColors>()!.onInverse);
  });

  testWidgets('GivenAnActionLabel_WhenTheActionIsTapped_ThenItCallsBack', (
    t,
  ) async {
    sizeWindow(t, 400);
    final context = await _context(t);
    var calls = 0;

    BifrostToast.show(
      context,
      'Deleted',
      actionLabel: 'Undo',
      onAction: () => calls++,
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 750));
    await t.tap(find.text('Undo'));

    expect(calls, 1);
  });

  testWidgets('GivenAnActionWithoutCallback_WhenTapped_ThenNothingThrows', (
    t,
  ) async {
    sizeWindow(t, 400);
    final context = await _context(t);

    BifrostToast.show(context, 'Deleted', actionLabel: 'Undo');
    await t.pump();
    await t.pump(const Duration(milliseconds: 750));
    await t.tap(find.text('Undo'));

    expect(t.takeException(), isNull);
  });

  testWidgets('GivenALongMessageAtDoubleText_WhenShown_ThenNoOverflow', (
    t,
  ) async {
    sizeWindow(t, 360);
    late BuildContext context;
    await t.pumpWidget(
      MaterialApp(
        theme: lightTheme(),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: app!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    BifrostToast.show(
      context,
      'A long message that wraps over several lines at double size',
      tone: BifrostTone.warning,
      actionLabel: 'Undo',
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 750));

    expect(t.takeException(), isNull);
  });
}
