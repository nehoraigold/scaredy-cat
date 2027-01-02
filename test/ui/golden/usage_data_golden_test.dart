import 'package:flutter_test/flutter_test.dart';

import '../settings/usage_data_harness.dart';
import 'golden_test_case.dart';

void main() {
  for (final (name, isOn) in [('default', null), ('on', true)]) {
    testGolden(
      '#536 AC-42: General in a build with a backend, Usage data $name',
      goldenFile: 'goldens/general_usage_data_$name.png',
      pumpState: (tester) => UsageDataApp.left(isOn: isOn).openGeneral(tester),
    );
  }

  testGolden(
    '#536 AC-42: General at 2x text, scrolled to Usage data',
    goldenFile: 'goldens/general_usage_data_default_2x.png',
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await UsageDataApp.left(isOn: null).openGeneral(tester);
      await tester.ensureVisible(usageDataSwitch);
      await tester.pumpAndSettle();
    },
  );
}
