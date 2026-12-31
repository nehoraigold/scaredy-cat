import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/warnings/no_background_warnings.dart';
import 'package:scaredy_cat/data/warnings/warning_notification_ids.dart';

import 'notification_rig.dart';

final _soon = DateTime.now().add(const Duration(hours: 1));
final _later = _soon.add(const Duration(minutes: 1));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('#402 AC-35: takeBackAll', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      test('cancels and counts only movie warnings on ${platform.name}, after '
          'an earlier schedule', () async {
        final rig = NotificationRig.allowed(platform);
        await rig.test.sendAt(_soon);
        final scheduled = rig.warnings.scheduleAt([_soon, _later]);

        expect(await rig.warnings.takeBackAll(), 2);

        expect(await scheduled, hasLength(2));
        expect(rig.platform.pending, {WarningNotificationIds.testId});
      });
    }

    test('does not count what was delivered', () async {
      final rig = NotificationRig.allowed();
      await rig.warnings.scheduleAt([_soon, _later]);
      rig.platform.pending.remove(WarningNotificationIds.movieIds.first);

      expect(await rig.warnings.takeBackAll(), 1);
    });

    test('is 0 when nothing is pending', () async {
      expect(await NotificationRig.allowed().warnings.takeBackAll(), 0);
    });

    for (final method in ['initialize', 'cancel']) {
      test('is null, without throwing, when $method fails', () async {
        final reported = recordReportedErrors();
        final rig = NotificationRig.allowed();
        rig.platform.failing.add(method);

        expect(await rig.warnings.takeBackAll(), isNull);
        expect(reported, hasLength(1));
      });
    }

    test('still cancels the movie warnings when the pending list cannot be '
        'read', () async {
      final reported = recordReportedErrors();
      final rig = NotificationRig.allowed();
      await rig.warnings.scheduleAt([_soon, _later]);
      rig.platform.failing.add('pendingNotificationRequests');

      expect(await rig.warnings.takeBackAll(), isNull);

      expect(rig.platform.pending, isEmpty);
      expect(reported, hasLength(1));
    });

    test('is 0 where the platform has no notifications', () async {
      expect(await const NoBackgroundWarnings().takeBackAll(), 0);
    });
  });
}
