import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/warnings/no_background_warnings.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_failure.dart';

import 'notification_rig.dart';

final _soon = DateTime.now().add(const Duration(minutes: 5));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AC-7: failures', () {
    for (final method in ['initialize', 'cancel', 'zonedSchedule']) {
      test('sendAt throws WarningTestNotSent when $method fails', () async {
        final reported = recordReportedErrors();
        final rig = NotificationRig.start();
        rig.platform.failing.add(method);

        await expectLater(
          rig.test.sendAt(_soon),
          throwsA(isA<WarningTestNotSent>()),
        );
        expect(reported, hasLength(1));
      });
    }

    test('a failure latched by movie warnings fails the test too', () async {
      recordReportedErrors();
      final rig = NotificationRig.start();
      rig.platform.failing.add('areNotificationsEnabled');
      expect(await rig.warnings.check(), BackgroundWarningAccess.denied);
      rig.platform.failing.clear();

      await expectLater(
        rig.test.sendAt(_soon),
        throwsA(isA<WarningTestNotSent>()),
      );
      expect(rig.platform.callsTo('zonedSchedule'), isEmpty);
    });

    test('cancel never throws, even when the plugin fails', () async {
      final reported = recordReportedErrors();
      final rig = NotificationRig.start();
      rig.platform.failing.add('cancel');

      await expectLater(rig.test.cancel(), completes);
      await expectLater(rig.test.cancel(), completes);
      expect(reported, hasLength(1));
    });
  });

  test('AC-8: calls made without awaiting run one at a time, in order, '
      'after one initialize', () async {
    final rig = NotificationRig.allowed();
    final scheduled = rig.warnings.scheduleAt([_soon]);
    final sent = rig.test.sendAt(_soon);
    rig.warnings.cancelAll();
    final cancelled = rig.test.cancel();
    await Future.wait([scheduled, sent, cancelled]);

    final movieCancels = cancelMovieWarnings;
    expect(rig.platform.methods, [
      'initialize',
      ...movieCancels,
      ...readAndroidAccess,
      'zonedSchedule',
      'cancel',
      'zonedSchedule',
      ...movieCancels,
      'cancel',
    ]);
    expect(rig.platform.pending, isEmpty);
  });

  test('AC-9: NoBackgroundWarnings never sends a test', () async {
    const none = NoBackgroundWarnings();

    await expectLater(none.sendAt(_soon), throwsA(isA<WarningTestNotSent>()));
    await expectLater(none.cancel(), completes);
  });
}
