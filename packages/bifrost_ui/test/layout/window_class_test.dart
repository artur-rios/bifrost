import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('GivenWidths_WhenClassified_ThenTheBoundariesAre600_1024_1440', () {
    expect(bifrostWindowClassFor(599), BifrostWindowClass.compact);
    expect(bifrostWindowClassFor(600), BifrostWindowClass.medium);
    expect(bifrostWindowClassFor(1023), BifrostWindowClass.medium);
    expect(bifrostWindowClassFor(1024), BifrostWindowClass.expanded);
    expect(bifrostWindowClassFor(1439), BifrostWindowClass.expanded);
    expect(bifrostWindowClassFor(1440), BifrostWindowClass.wide);
  });

  testWidgets('GivenAWindowWidth_WhenReadFromContext_ThenItIsClassified', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late BifrostWindowClass seen;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            seen = context.bifrostWindowClass;

            return const SizedBox();
          },
        ),
      ),
    );

    expect(seen, BifrostWindowClass.medium);
  });

  test('GivenEachWindowClass_WhenItsPageInsetIsRead_ThenItIs16_24_40_40', () {
    expect(bifrostPageInset(BifrostWindowClass.compact), 16);
    expect(bifrostPageInset(BifrostWindowClass.medium), 24);
    expect(bifrostPageInset(BifrostWindowClass.expanded), 40);
    expect(bifrostPageInset(BifrostWindowClass.wide), 40);
  });

  for (final (width, inset) in [(360.0, 16.0), (800.0, 24.0), (1200.0, 40.0)]) {
    testWidgets(
      'GivenA${width.round()}Window_WhenThePageInsetIsReadFromContext_ThenItIs${inset.round()}',
      (tester) async {
        tester.view.physicalSize = Size(width, 600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        late double seen;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                seen = context.bifrostPageInset;

                return const SizedBox();
              },
            ),
          ),
        );

        expect(seen, inset);
      },
    );
  }

  testWidgets(
    'GivenAScopeOfAnotherClass_WhenThePageInsetIsReadFromContext_ThenItFollowsTheScope',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late double seen;

      await tester.pumpWidget(
        MaterialApp(
          home: BifrostWindowClassScope(
            windowClass: BifrostWindowClass.compact,
            child: Builder(
              builder: (context) {
                seen = context.bifrostPageInset;

                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(seen, 16);
    },
  );
}
