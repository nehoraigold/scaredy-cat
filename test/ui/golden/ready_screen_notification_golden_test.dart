import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_card.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../screens/ready_screen_harness.dart';
import 'golden_test_case.dart';

final _screen = find.byType(ReadyScreen);

const _states = {
  'not_asked': BackgroundWarningAccess.notRequested,
  'allowed': BackgroundWarningAccess.allowed,
  'denied': BackgroundWarningAccess.denied,
};

void main() {
  for (final MapEntry(key: name, value: access) in _states.entries) {
    testGolden(
      'ready screen, background warnings $name',
      goldenFile: 'goldens/ready_screen_notifications_$name.png',
      subject: _screen,
      pumpState: (tester) => openReady(tester, backgroundAccess: access),
    );
  }

  for (final name in ['not_asked', 'denied']) {
    testGolden(
      'ready screen, background warnings $name at 2x text',
      goldenFile: 'goldens/ready_screen_notifications_${name}_2x_text.png',
      subject: _screen,
      pumpState: (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await openReady(tester, backgroundAccess: _states[name]!);
        // Below the fold at this size, so scrolled into view.
        await tester.ensureVisible(find.byType(NotificationStatusCard));
        await tester.pumpAndSettle();
      },
    );
  }
}
