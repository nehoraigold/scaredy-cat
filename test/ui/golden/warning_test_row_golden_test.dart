import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warning_destination.dart';
import 'package:scaredy_cat/domain/warning_test_result.dart';

import '../screens/warning_test_harness.dart';
import 'golden_test_case.dart';

void main() {
  for (final result in WarningTestResult.values) {
    testGolden(
      'AC-43: Warnings with the test row after ${result.name}',
      goldenFile: 'goldens/warnings_test_row_${result.name}.png',
      pumpState: (tester) => pumpWarningsFor(tester, stored: result),
    );
  }

  testGolden(
    'AC-43: Warnings without background warnings has no test row',
    goldenFile: 'goldens/warnings_test_row_none.png',
    pumpState: (tester) =>
        pumpWarningsFor(tester, destination: WarningDestination.none),
  );
}
