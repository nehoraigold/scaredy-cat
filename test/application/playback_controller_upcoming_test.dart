import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

Duration _minutes(int value) => Duration(minutes: value);

void main() {
  group('AC-11: a scare missed while hidden never buzzes on return', () {
    test('one 3 minutes past gives no alert', () {
      final rig = PlaybackRig(movieWithScaresAt('A', [_minutes(2)]))
        ..playThrough([seconds(10)]);

      rig.clock.tickAt(_minutes(5));

      expect(rig.alert.warned, isEmpty);
    });

    test('one less than a second past still alerts', () {
      final rig = PlaybackRig(movieWithScaresAt('A', [_minutes(2)]))
        ..playThrough([seconds(10)]);

      rig.clock.tickAt(_minutes(2) + const Duration(milliseconds: 900));

      expect(rig.warnedTimes, [_minutes(2)]);
    });
  });

  test('exactElapsed is the exact clock time, unlike elapsed', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [_minutes(2)]))
      ..playThrough([const Duration(milliseconds: 1500)]);

    expect(rig.controller.exactElapsed, const Duration(milliseconds: 1500));
    expect(rig.controller.elapsed, seconds(1));
  });

  test('schedule is the selected movie in time order', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(30), seconds(5)]));

    expect(
      rig.controller.warningSchedule.inTimeOrder.map((scare) => scare.time),
      [seconds(5), seconds(30)],
    );
  });
}
