import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../screens/ready_screen_harness.dart';
import 'golden_test_case.dart';

final _screen = find.byType(ReadyScreen);

// The first-time and offer states are the not-asked and allowed images in
// ready_screen_notification_golden_test.dart.
void main() {
  testGolden(
    'AC-13: ready screen without background warnings (web, desktop)',
    goldenFile: 'goldens/ready_screen_default.png',
    subject: _screen,
    pumpState: openReady,
  );

  testGolden(
    'AC-13: ready screen, vibration unavailable',
    goldenFile: 'goldens/ready_screen_unavailable.png',
    subject: _screen,
    pumpState: (tester) => openReady(tester, isUnavailable: true),
  );

  testGolden(
    '#188 AC-13: ready screen, every later visit',
    goldenFile: 'goldens/ready_screen_later.png',
    subject: _screen,
    pumpState: (tester) async {
      await openReady(
        tester,
        backgroundAccess: BackgroundWarningAccess.allowed,
      );
      await tapAndSettle(tester, notNowButton);
    },
  );

  testGolden(
    'AC-13, #188 E-9: ready screen with the offer at 2x text',
    goldenFile: 'goldens/ready_screen_large_text.png',
    subject: _screen,
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openReady(
        tester,
        backgroundAccess: BackgroundWarningAccess.allowed,
      );
      // Below the fold at this size, so scrolled into view.
      await tester.ensureVisible(offerCard);
      await tester.pumpAndSettle();
    },
  );
}
