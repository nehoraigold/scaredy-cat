import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';

import '../screens/warning_test_harness.dart';
import 'golden_test_case.dart';

void main() {
  testGolden(
    'AC-42: the test at Start',
    goldenFile: 'goldens/warning_test_start.png',
    pumpState: pumpWarningTest,
  );

  testGolden(
    'AC-42: the test at Start while access is still read',
    goldenFile: 'goldens/warning_test_start_checking.png',
    pumpState: (tester) async {
      final app = await pumpWarningsFor(tester);
      app.backgroundWarningPermission.isPending = true;
      await openWarningTest(tester);
    },
  );

  for (final (name, access) in [
    ('not_asked', BackgroundWarningAccess.notRequested),
    ('denied', BackgroundWarningAccess.denied),
  ]) {
    testGolden(
      'AC-42: the test at Start with notifications $name',
      goldenFile: 'goldens/warning_test_blocked_$name.png',
      pumpState: (tester) => pumpWarningTest(tester, access: access),
    );
  }

  testGolden(
    'AC-42: the test waiting, 7 seconds left',
    goldenFile: 'goldens/warning_test_waiting.png',
    pumpState: (tester) async {
      final app = await pumpWarningTest(tester);
      await sendTest(tester);
      await waitSeconds(tester, app, 3);
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    'AC-42: the app was still open',
    goldenFile: 'goldens/warning_test_app_was_open.png',
    pumpState: (tester) async {
      final app = await pumpWarningTest(tester);
      await sendTest(tester);
      await waitSeconds(tester, app, 9);
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    'AC-42: the viewer came back early',
    goldenFile: 'goldens/warning_test_came_back_early.png',
    pumpState: (tester) async {
      final app = await pumpWarningTest(tester);
      await sendTest(tester);
      app.visibility
        ..hide()
        ..show();
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    'AC-42: the test could not be sent',
    goldenFile: 'goldens/warning_test_send_failed.png',
    pumpState: (tester) async {
      final app = await pumpWarningTest(tester);
      app.warningTestSender.failSends = true;
      await sendTest(tester);
    },
  );
}
