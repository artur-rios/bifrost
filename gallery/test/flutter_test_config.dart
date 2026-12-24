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
/// antialiasing of two machines, far too little to hide a moved control or a
/// changed colour.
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
