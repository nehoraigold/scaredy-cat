import 'package:flutter_test/flutter_test.dart';

import '../settings/warnings_harness.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      'AC-37: Warnings with the default 3 s at text scale $scaleName',
      goldenFile: 'goldens/warnings_$scaleName.png',
      pumpState: (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpWarnings(tester);
      },
    );
  }
}
