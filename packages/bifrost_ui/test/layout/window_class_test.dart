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
}
