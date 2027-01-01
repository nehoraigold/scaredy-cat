import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/settings/crash_reports_row.dart';

import '../settings/crash_reports_harness.dart';
import 'golden_test_case.dart';

void main() {
  for (final isOn in [true, false]) {
    final name = isOn ? 'on' : 'off';
    testGolden(
      '#543 AC-47: General in a build with a backend, Crash reports $name',
      goldenFile: 'goldens/general_crash_reports_$name.png',
      pumpState: (tester) =>
          CrashReportsSettings.stored(isOn).openGeneral(tester),
    );
  }

  testGolden(
    '#543 AC-47: General at 2x text, scrolled to Crash reports',
    goldenFile: 'goldens/general_crash_reports_on_2x.png',
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await CrashReportsSettings.stored(true).openGeneral(tester);
      await tester.ensureVisible(find.byType(CrashReportsRow));
      await tester.pumpAndSettle();
    },
  );
}
