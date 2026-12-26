import 'dart:async';
import 'dart:io';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:bifrost_ui/static.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

// 77 characters: two lines at 360 px and double text, with an action beside.
const _message =
    'The export of the audit logs failed because the server closed its connection.';

Future<BuildContext> _context(WidgetTester t, {double textScale = 1}) async {
  late BuildContext captured;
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

/// The snack bar's rounded rectangle, in global coordinates.
RRect _toastShape(WidgetTester t) {
  final material = find
      .descendant(of: find.byType(SnackBar), matching: find.byType(Material))
      .first;
  final shape = t.widget<Material>(material).shape! as RoundedRectangleBorder;
  return shape.borderRadius
      .resolve(TextDirection.ltr)
      .toRRect(t.getRect(material));
}

bool _inside(RRect shape, Rect r) =>
    shape.contains(r.topLeft + const Offset(0.01, 0.01)) &&
    shape.contains(r.topRight + const Offset(-0.01, 0.01)) &&
    shape.contains(r.bottomLeft + const Offset(0.01, -0.01)) &&
    shape.contains(r.bottomRight + const Offset(-0.01, -0.01));

/// A dialog whose Delete enables once the field reads "delete".
class _TypeToConfirm extends StatefulWidget {
  const _TypeToConfirm();

  @override
  State<_TypeToConfirm> createState() => _TypeToConfirmState();
}

class _TypeToConfirmState extends State<_TypeToConfirm> {
  var _typed = '';

  @override
  Widget build(BuildContext context) {
    return BifrostDialogLayout(
      title: 'Delete scope',
      size: BifrostDialogSize.confirmation,
      content: TextField(
        key: const ValueKey('word'),
        onChanged: (v) => setState(() => _typed = v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('delete'),
          onPressed: _typed == 'delete'
              ? () => Navigator.of(context).pop('deleted')
              : null,
          child: const Text('Delete'),
        ),
      ],
    );
  }
}

void main() {
  group('toast', () {
    testWidgets(
      'GivenALongToastWithAnActionAt360AndDoubleText_WhenShown_ThenTheTextAndTheActionAreInsideItsShape',
      (t) async {
        sizeWindow(t, 360);
        expect(_message.length, 77);
        final context = await _context(t, textScale: 2);

        BifrostToast.show(
          context,
          _message,
          actionLabel: 'Retry',
          onAction: () {},
        );
        await t.pumpAndSettle();

        final shape = _toastShape(t);
        expect(_inside(shape, t.getRect(find.text(_message))), isTrue);
        expect(_inside(shape, t.getRect(find.text('Retry'))), isTrue);
      },
    );

    testWidgets(
      'GivenAOneLineToast_WhenShown_ThenItIsAPillWhoseRadiusIsHalfItsHeight',
      (t) async {
        sizeWindow(t, 1440);
        final context = await _context(t);

        BifrostToast.show(
          context,
          'Saved',
          actionLabel: 'Undo',
          onAction: () {},
        );
        await t.pumpAndSettle();

        final shape = _toastShape(t);
        expect(shape.tlRadiusX, closeTo(shape.height / 2, 0.01));
      },
    );

    testWidgets(
      'GivenAWideWindow_WhenAToastIsShown_ThenItIsCappedAtTheDialogWidthAndCentred',
      (t) async {
        sizeWindow(t, 1440);
        final context = await _context(t);

        BifrostToast.show(context, 'Saved');
        await t.pumpAndSettle();

        final shape = _toastShape(t);
        expect(shape.width, BifrostSizes.dialogMax);
        expect(shape.center.dx, closeTo(720, 0.01));
      },
    );

    for (final width in [360.0, 1440.0]) {
      testWidgets(
        'GivenAWindow${width.round()}Wide_WhenAToastIsShown_ThenItKeepsSixteenFromTheEdges',
        (t) async {
          sizeWindow(t, width);
          final context = await _context(t);

          BifrostToast.show(context, 'Saved');
          await t.pumpAndSettle();

          final shape = _toastShape(t);
          final window = t.view.physicalSize / t.view.devicePixelRatio;
          expect(window.height - shape.bottom, BifrostSpace.s16);
          if (width < 600) expect(shape.left, BifrostSpace.s16);
        },
      );
    }

    testWidgets(
      'GivenACompactWindow_WhenAToastIsShown_ThenItKeepsTheMarginForm',
      (t) async {
        sizeWindow(t, 360);
        final context = await _context(t);

        BifrostToast.show(context, 'Saved');
        await t.pumpAndSettle();

        expect(t.widget<SnackBar>(find.byType(SnackBar)).width, isNull);
        expect(_toastShape(t).width, lessThan(360));
      },
    );
  });

  group('dialog route and layout', () {
    for (final (width, size, form) in [
      (1280.0, BifrostDialogSize.confirmation, 'alert'),
      (360.0, BifrostDialogSize.confirmation, 'sheet'),
      (360.0, BifrostDialogSize.form, 'full-screen form'),
    ]) {
      testWidgets(
        'GivenAStatefulDialogAs${form.replaceAll(' ', '')}_WhenTheWordIsTyped_ThenConfirmEnablesAndCompletes',
        (t) async {
          sizeWindow(t, width);
          final context = await _context(t);
          Object? result = 'pending';

          unawaited(
            showBifrostDialogRoute<String>(
              context: context,
              size: size,
              builder: (_) => size == BifrostDialogSize.form
                  ? const _FormVariant()
                  : const _TypeToConfirm(),
            ).then((v) => result = v),
          );
          await t.pumpAndSettle();

          switch (form) {
            case 'alert':
              expect(find.byType(AlertDialog), findsOneWidget);
            case 'sheet':
              expect(find.byType(BottomSheet), findsOneWidget);
            default:
              expect(find.byIcon(Icons.close), findsOneWidget);
          }
          FilledButton delete() =>
              t.widget<FilledButton>(find.byKey(const ValueKey('delete')));
          expect(delete().onPressed, isNull);

          await t.enterText(find.byKey(const ValueKey('word')), 'delete');
          await t.pump();
          expect(delete().onPressed, isNotNull);

          await t.tap(find.byKey(const ValueKey('delete')));
          await t.pumpAndSettle();
          expect(result, 'deleted');
        },
      );
    }

    testWidgets(
      'GivenACompactForm_WhenItHasActions_ThenEachFillsTheWidthAndThePrimaryIsLowest',
      (t) async {
        sizeWindow(t, 360);
        final context = await _context(t);

        unawaited(
          showBifrostDialog<void>(
            context: context,
            title: 'Edit',
            content: (_) => const Text('Form'),
            actions: (_) => [
              TextButton(onPressed: () {}, child: const Text('Cancel')),
              FilledButton(onPressed: () {}, child: const Text('Save')),
            ],
          ),
        );
        await t.pumpAndSettle();

        final cancel = t.getRect(find.widgetWithText(TextButton, 'Cancel'));
        final save = t.getRect(find.widgetWithText(FilledButton, 'Save'));
        expect(save.width, 360 - 2 * BifrostSpace.s16);
        expect(cancel.width, save.width);
        expect(save.top, greaterThan(cancel.bottom));
      },
    );

    testWidgets(
      'GivenALayoutWithAnExplicitClass_WhenBuilt_ThenItIsTheFormForThatClass',
      (t) async {
        sizeWindow(t, 1280);
        await pumpBody(
          t,
          const BifrostDialogLayout(
            title: 'Edit',
            content: Text('Form'),
            windowClass: BifrostWindowClass.compact,
            size: BifrostDialogSize.confirmation,
          ),
        );

        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Edit'), findsOneWidget);
        expect(find.text('Form'), findsOneWidget);
      },
    );
  });

  group('error state action', () {
    testWidgets('GivenAnAction_WhenRendered_ThenItReplacesTheRetryButton', (
      t,
    ) async {
      await pumpBody(
        t,
        BifrostErrorState(
          title: 'Could not load',
          onRetry: () {},
          action: const FilledButton(onPressed: null, child: Text('Retrying')),
        ),
      );

      expect(find.text('Retrying'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('GivenOnlyOnRetry_WhenRendered_ThenTheRetryButtonStays', (
      t,
    ) async {
      await pumpBody(
        t,
        BifrostErrorState(title: 'Could not load', onRetry: () {}),
      );

      expect(find.widgetWithText(FilledButton, 'Try again'), findsOneWidget);
    });
  });

  group('link button', () {
    testWidgets(
      'GivenTheLibrary_WhenALinkButtonIsBuiltWithALabelAndAnIcon_ThenItIsMaterialsTextButton',
      (t) async {
        var presses = 0;
        await pumpBody(
          t,
          Center(
            child: BifrostLinkButton(
              key: const ValueKey('link'),
              onPressed: () => presses++,
              icon: const Icon(Icons.edit),
              label: const Text('Change details'),
            ),
          ),
        );

        expect(
          find.descendant(
            of: find.byKey(const ValueKey('link')),
            matching: find.byWidgetPredicate((w) => w is TextButton),
          ),
          findsOneWidget,
        );
        await t.tap(find.text('Change details'));
        expect(presses, 1);
      },
    );
  });

  group('page bar', () {
    testWidgets(
      'GivenTheLibrary_WhenAScreenBuildsItsBarWithThePageBar_ThenItIsTheAppsAppBar',
      (t) async {
        var presses = 0;
        await pumpBody(
          t,
          Builder(
            builder: (context) => Scaffold(
              appBar: bifrostPageBar(
                context,
                AppBar(
                  title: const Text('Accounts'),
                  actions: <Widget>[
                    IconButton(
                      onPressed: () => presses++,
                      tooltip: 'Search',
                      icon: const Icon(Icons.search),
                    ),
                  ],
                ),
              ),
              body: const Text('content'),
            ),
          ),
        );

        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text('Accounts'),
          ),
          findsOneWidget,
        );
        await t.tap(find.byIcon(Icons.search));
        expect(presses, 1);
      },
    );
  });

  test(
    'GivenTheStaticLibrary_WhenImported_ThenItCarriesTheCssAndEveryAccent',
    () {
      expect(bifrostCss, contains('--bf-background'));
      expect(bifrostAccentCss.keys, hasLength(9));
    },
  );

  test(
    'GivenThePackageLicence_WhenRead_ThenItCarriesBifrostsAndBothFontLicences',
    () {
      final parts = File('LICENSE').readAsStringSync().split('\n${'-' * 80}\n');
      String body(String path) => File(path).readAsStringSync().trimRight();

      expect(parts, hasLength(3));
      expect(parts[0], 'bifrost_ui\n\n${body('../../LICENSE')}');
      expect(parts[1], 'Geist\n\n${body('fonts/OFL-Geist.txt')}');
      expect(
        parts[2].trimRight(),
        'JetBrains Mono\n\n${body('fonts/OFL-JetBrainsMono.txt')}',
      );
    },
  );
}

/// The form variant of the same dialog.
class _FormVariant extends StatefulWidget {
  const _FormVariant();

  @override
  State<_FormVariant> createState() => _FormVariantState();
}

class _FormVariantState extends State<_FormVariant> {
  var _typed = '';

  @override
  Widget build(BuildContext context) {
    return BifrostDialogLayout(
      title: 'Delete scope',
      content: TextField(
        key: const ValueKey('word'),
        onChanged: (v) => setState(() => _typed = v),
      ),
      actions: [
        FilledButton(
          key: const ValueKey('delete'),
          onPressed: _typed == 'delete'
              ? () => Navigator.of(context).pop('deleted')
              : null,
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
