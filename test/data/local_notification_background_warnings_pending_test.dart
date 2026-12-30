import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notification_rig.dart';

const _testId = 63;

// Ahead of the real time, because the plugin rejects a time in the past.
final _now = DateTime.now().toUtc().add(const Duration(days: 1));

DateTime _in(Duration duration) => _now.add(duration);

final _soon = _in(const Duration(minutes: 5));
final _later = _in(const Duration(minutes: 6));

NotificationRig _rig({
  TargetPlatform platform = TargetPlatform.android,
  Map<String, Object?> refused = const {},
}) =>
    NotificationRig.allowed(platform, () => _now)
      ..platform.results.addAll(refused);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('#419 AC-14: where notifications cannot arrive', () {
    for (final (name, platform, refused) in [
      (
        'Android with notifications off',
        TargetPlatform.android,
        {'areNotificationsEnabled': false},
      ),
      (
        'Android without exact alarms',
        TargetPlatform.android,
        {'canScheduleExactNotifications': false},
      ),
      (
        'iOS disabled',
        TargetPlatform.iOS,
        {
          'checkPermissions': {'isEnabled': false},
        },
      ),
    ]) {
      test('$name: nothing is scheduled until access is granted', () async {
        final reported = recordReportedErrors();
        final rig = _rig(platform: platform, refused: refused);

        expect(await rig.warnings.scheduleAt([_soon]), isEmpty);

        expect(
          rig.platform.callsTo('cancel'),
          hasLength(cancelMovieWarnings.length),
        );
        expect(rig.platform.callsTo('zonedSchedule'), isEmpty);
        expect(
          rig.platform.methods.where((method) => method.startsWith('request')),
          isEmpty,
        );

        rig.platform.grantAll(granted: true);
        expect(await rig.warnings.scheduleAt([_soon]), {_soon});
        expect(rig.platform.pending, {0});
        expect(reported, isEmpty);
      });
    }
  });

  group('#419 AC-15: when the second warning fails to schedule', () {
    test('none stays pending, and only the warning test survives', () async {
      final reported = recordReportedErrors();
      final rig = _rig();
      await rig.test.sendAt(_soon);
      rig.platform.failingOnCall['zonedSchedule'] = 3;

      expect(await rig.warnings.scheduleAt([_soon, _later]), isEmpty);

      expect(rig.platform.pending, {_testId});
      expect(reported, hasLength(1));

      final callsAfterFailure = rig.platform.calls.length;
      expect(await rig.warnings.scheduleAt([_later]), isEmpty);
      expect(rig.platform.calls, hasLength(callsAfterFailure));
    });

    test('a cleanup that fails too still answers empty', () async {
      final reported = recordReportedErrors();
      final rig = _rig();
      rig.platform.failingOnCall
        ..['zonedSchedule'] = 2
        ..['cancel'] = cancelMovieWarnings.length + 1;

      expect(await rig.warnings.scheduleAt([_soon, _later]), isEmpty);

      expect(reported, hasLength(1));
    });
  });

  test('#419 AC-20: only times at least a second ahead are scheduled, and '
      'each is returned exactly', () async {
    final rig = _rig();
    final onTheEdge = _in(const Duration(seconds: 1));
    final fractional = _in(const Duration(seconds: 90, microseconds: 123456));

    final pending = await rig.warnings.scheduleAt([
      _in(const Duration(seconds: -5)),
      _now,
      _in(const Duration(milliseconds: 999)),
      onTheEdge,
      fractional,
    ]);

    expect(pending, {onTheEdge, fractional});
    expect(rig.platform.callsTo('zonedSchedule'), hasLength(2));
  });
}
