import 'dart:async';

import 'package:bifrost_ui/testing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before the tests of this directory: loads the fonts and installs a
/// golden comparator that tolerates a hair of antialiasing noise.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadBifrostFonts();

  final installed = goldenFileComparator as LocalFileComparator;
  goldenFileComparator = _TolerantComparator(installed.basedir);

  await testMain();
}

/// Passes a golden when at most 0.5 % of its pixels differ: enough for the
/// antialiasing of two machines.
///
/// That is a proportion of the whole image, so it is a loose check at the large
/// sizes: 0.5 % of 1440 x 900 is 6,480 px, more than a 120 x 44 button (5,280
/// px) covers, so a button that vanished from a 1440 or 768 golden would still
/// pass. A changed colour, a moved panel, a different font or a layout that
/// shifts reflows far more pixels and fails. The presence and size of each
/// control is checked by the widget tests of `bifrost_ui`; the goldens are for
/// the eye and for coarse regressions.
class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(Uri basedir)
    : super(basedir.resolve('flutter_test_config.dart'));

  static const double _tolerance = 0.005;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed) return true;
    if (result.diffPercent <= _tolerance) {
      debugPrint(
        'golden ${golden.pathSegments.last} differs by '
        '${(result.diffPercent * 100).toStringAsFixed(3)}%, within tolerance',
      );

      return true;
    }

    throw FlutterError(await generateFailureOutput(result, golden, basedir));
  }
}
