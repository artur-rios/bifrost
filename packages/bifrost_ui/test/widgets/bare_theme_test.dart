import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// An app's existing widget tests pump its widgets in a bare MaterialApp,
// without the Bifrost theme: the shared widgets must still build there.

void _size(WidgetTester t, double width, {double height = 800}) {
  t.view.physicalSize = Size(width, height);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Future<BuildContext> _pumpBare(
  WidgetTester t,
  Brightness brightness,
  Widget home,
) async {
  late BuildContext captured;
  await t.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Builder(
        builder: (context) {
          captured = context;
          return home;
        },
      ),
    ),
  );
  await t.pump();
  return captured;
}

Widget _page(Widget child) => Scaffold(body: Center(child: child));

class _Row {
  const _Row(this.name);
  final String name;
}

void main() {
  for (final brightness in Brightness.values) {
    final mode = brightness.name;

    group('in a bare $mode MaterialApp', () {
      for (final width in [360.0, 1200.0]) {
        testWidgets(
          'GivenAScaffoldAt${width.round()}_WhenPumped_ThenItBuildsWithoutAnException',
          (t) async {
            _size(t, width);
            await _pumpBare(
              t,
              brightness,
              BifrostScaffold(
                destinations: const [
                  BifrostDestination(icon: Icons.home, label: 'Home'),
                  BifrostDestination(icon: Icons.person, label: 'Users'),
                ],
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                appBar: AppBar(title: const Text('Title')),
                brand: const Text('Brand'),
                body: const Text('content'),
              ),
            );
            expect(t.takeException(), isNull);
            expect(find.text('content'), findsOneWidget);
          },
        );
      }

      testWidgets(
        'GivenThePageHeaderAndTheStates_WhenPumped_ThenTheyBuildWithoutAnException',
        (t) async {
          _size(t, 1200);
          await _pumpBare(
            t,
            brightness,
            _page(
              SingleChildScrollView(
                child: Column(
                  children: [
                    BifrostPageHeader(
                      title: 'Users',
                      subtitle: 'Everyone',
                      actions: [
                        FilledButton(
                          onPressed: () {},
                          child: const Text('Invite'),
                        ),
                      ],
                    ),
                    const BifrostEmptyState(
                      icon: Icons.inbox,
                      title: 'Nothing yet',
                      message: 'Add one.',
                    ),
                    BifrostErrorState(
                      title: 'Failed',
                      message: 'Try again.',
                      onRetry: () {},
                    ),
                    const BifrostLoadingState(label: 'Loading'),
                    const BifrostStatusPill(
                      label: 'Active',
                      tone: BifrostTone.success,
                    ),
                    BifrostThemeModeControl(
                      value: ThemeMode.system,
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          );
          expect(t.takeException(), isNull);
          expect(find.text('Users'), findsOneWidget);
        },
      );

      testWidgets(
        'GivenALinkButton_WhenPumpedAndHovered_ThenItBuildsWithItsLabelAtItsLeadingEdge',
        (t) async {
          _size(t, 1200);
          await _pumpBare(
            t,
            brightness,
            _page(
              BifrostLinkButton(onPressed: () {}, label: const Text('Edit')),
            ),
          );
          final button = find.byType(BifrostLinkButton);
          final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
          addTearDown(mouse.removePointer);
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(t.getCenter(button));
          await t.pumpAndSettle();

          expect(t.takeException(), isNull);
          expect(t.getTopLeft(find.text('Edit')).dx, t.getTopLeft(button).dx);
        },
      );

      testWidgets('GivenAToast_WhenShown_ThenItBuildsWithoutAnException', (
        t,
      ) async {
        _size(t, 1200);
        final context = await _pumpBare(t, brightness, _page(const SizedBox()));

        BifrostToast.show(
          context,
          'Saved',
          tone: BifrostTone.success,
          actionLabel: 'Undo',
          onAction: () {},
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(find.text('Saved'), findsOneWidget);
      });

      for (final width in [360.0, 1200.0]) {
        testWidgets(
          'GivenADialogAt${width.round()}_WhenShown_ThenItBuildsWithoutAnException',
          (t) async {
            _size(t, width);
            final context = await _pumpBare(
              t,
              brightness,
              _page(const SizedBox()),
            );

            for (final size in BifrostDialogSize.values) {
              unawaited(
                showBifrostDialog<void>(
                  context: context,
                  title: 'Delete?',
                  size: size,
                  content: (_) => const Text('Sure?'),
                  actions: (c) => [
                    TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              );
              await t.pumpAndSettle();
              expect(t.takeException(), isNull);
              expect(find.text('Sure?'), findsOneWidget);
              await t.tap(find.text('Cancel'));
              await t.pumpAndSettle();
            }
          },
        );

        testWidgets(
          'GivenACollectionAt${width.round()}_WhenPumped_ThenItBuildsWithoutAnException',
          (t) async {
            _size(t, width);
            await _pumpBare(
              t,
              brightness,
              Scaffold(
                body: SingleChildScrollView(
                  child: BifrostAdaptiveCollection<_Row>(
                    items: const [_Row('Ada'), _Row('Grace')],
                    columns: [
                      BifrostColumn(
                        label: 'Name',
                        cell: (context, r) => Text(r.name),
                      ),
                    ],
                    cardBuilder: (context, r) => Text(r.name),
                    onTap: (_) {},
                  ),
                ),
              ),
            );
            expect(t.takeException(), isNull);
            expect(find.text('Ada'), findsOneWidget);
          },
        );
      }

      testWidgets(
        'GivenNoBifrostTheme_WhenTheColoursAreRead_ThenTheyAreTheTokensOfTheBrightnessWithThePrimaryAsAccent',
        (t) async {
          final context = await _pumpBare(t, brightness, const SizedBox());
          final colors = BifrostColors.of(context);
          final scheme = Theme.of(context).colorScheme;
          final dark = brightness == Brightness.dark;
          final n = dark ? BifrostNeutrals.dark : BifrostNeutrals.light;

          expect(colors.background, n.background);
          expect(colors.ground, n.ground);
          expect(colors.text, n.text);
          expect(colors.muted, n.muted);
          expect(colors.border, n.border);
          expect(colors.accent, scheme.primary);
          expect(
            colors,
            BifrostColors.resolve(
              brightness: brightness,
              accent: BifrostAccent(
                light: scheme.primary,
                dark: scheme.primary,
              ),
            ),
          );
          expect(identical(BifrostColors.of(context), colors), isTrue);
        },
      );
    });
  }
}
