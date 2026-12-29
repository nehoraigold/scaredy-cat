import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/jump_scare_notification.dart';
import 'package:scaredy_cat/data/warning_notification_ids.dart';

import 'notification_rig.dart';

const _testId = 63;
final _movieIds = {for (var id = 0; id < 63; id++) id};

DateTime _inMinutes(int minutes) =>
    DateTime.now().add(Duration(minutes: minutes));

List<DateTime> _times(int count) => [
  for (var i = 1; i <= count; i++) _inMinutes(i),
];

Map<Object?, Object?> _arguments(NotificationRig rig, int id) =>
    rig.platform
            .callsTo('zonedSchedule')
            .map((call) => call.arguments as Map<Object?, Object?>)
            .lastWhere((arguments) => arguments['id'] == id)
        as Map<Object?, Object?>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the test slot is 63 and movie warnings get 0 to 62', () {
    expect(WarningNotificationIds.testId, _testId);
    expect(WarningNotificationIds.movieIds.toSet(), _movieIds);
  });

  for (final targetPlatform in [TargetPlatform.android, TargetPlatform.iOS]) {
    test('AC-1: on $targetPlatform the test is a movie warning on id 63, with '
        'no movie text', () async {
      final rig = NotificationRig.start(targetPlatform);
      final at = _inMinutes(5);
      rig.warnings.scheduleAt([at]);
      await rig.test.sendAt(at);

      expect(rig.platform.pending, {0, _testId});
      final test = Map.of(_arguments(rig, _testId))..remove('id');
      final movie = Map.of(_arguments(rig, 0))..remove('id');
      expect(test, movie);
      expect(test['title'], JumpScareNotification.title);
      expect(test['body'], isNull);
    });
  }

  test('AC-2: sending again leaves one test, at the new time', () async {
    final rig = NotificationRig.start();
    final later = _inMinutes(9);
    await rig.test.sendAt(_inMinutes(5));
    await rig.test.sendAt(later);

    expect(rig.platform.pending, {_testId});
    expect(
      _arguments(rig, _testId)['scheduledDateTime'],
      later.toUtc().toIso8601String().split('.').first,
    );
  });

  test('AC-3: movie scheduling and cancelling never touch the test', () async {
    final rig = NotificationRig.start();
    rig.warnings.scheduleAt(_times(3));
    await rig.test.sendAt(_inMinutes(5));

    rig.warnings.scheduleAt(_times(4));
    await pumpEventQueue();
    expect(rig.platform.pending, {0, 1, 2, 3, _testId});

    rig.warnings.cancelAll();
    await pumpEventQueue();
    expect(rig.platform.pending, {_testId});
    expect(rig.platform.methods, isNot(contains('cancelAll')));
  });

  test('AC-4: cancelling the test leaves every movie warning', () async {
    final rig = NotificationRig.start();
    rig.warnings.scheduleAt(_times(63));
    await rig.test.sendAt(_inMinutes(5));

    await rig.test.cancel();

    expect(rig.platform.pending, _movieIds);
  });

  test('AC-5: rescheduling clears delivered movie warnings, and cancel '
      'clears a delivered test', () async {
    final rig = NotificationRig.start();
    rig.warnings.scheduleAt(_times(2));
    await rig.test.sendAt(_inMinutes(5));
    rig.platform.deliverAll();

    rig.warnings.scheduleAt([]);
    await pumpEventQueue();
    expect(rig.platform.delivered, {_testId});

    await rig.test.cancel();
    expect(rig.platform.delivered, isEmpty);
  });

  for (final count in [63, 64, 70]) {
    test(
      'AC-6: $count times keep at most 63 pending, in ids 0 to 62',
      () async {
        final rig = NotificationRig.start();
        rig.warnings.scheduleAt(_times(count));
        await pumpEventQueue();

        expect(rig.platform.pending, _movieIds);
      },
    );
  }
}
