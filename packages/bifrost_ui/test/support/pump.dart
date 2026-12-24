import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

ThemeData lightTheme() =>
    BifrostTheme.light(accent: BifrostAccents.heimdall, touchTargets: true);

ThemeData darkTheme() =>
    BifrostTheme.dark(accent: BifrostAccents.heimdall, touchTargets: true);

/// Sizes the test window to [width] by [height] logical pixels.
void sizeWindow(WidgetTester t, double width, [double height = 800]) {
  t.view.physicalSize = Size(width, height);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// Pumps [child] as the body of a [Scaffold] under the Bifrost theme.
Future<void> pumpBody(
  WidgetTester t,
  Widget child, {
  ThemeData? theme,
  double textScale = 1,
}) {
  return t.pumpWidget(
    MaterialApp(
      theme: theme ?? lightTheme(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(body: child),
    ),
  );
}
