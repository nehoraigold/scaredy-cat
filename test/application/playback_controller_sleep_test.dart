import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

Duration _minutes(int value) => Duration(minutes: value);
Duration _millis(int value) => Duration(milliseconds: value);

void main() {
  test('AC-3c: a jump forward shows the jumped time and the next scare', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [_minutes(20)]))
      ..playThrough([seconds(30)]);

    rig.clock.tickAt(_minutes(10));

    expect(rig.controller.elapsed, _minutes(10));
    expect(rig.controller.nextJumpScare?.time, _minutes(20));
    expect(rig.controller.countdown?.remaining, _minutes(10));
    expect(rig.controller.status, PlaybackStatus.playing);
  });

  test('AC-3c: a jump past the end finishes the movie', () {
    final rig = PlaybackRig(
      movieWithScaresAt('A', [_minutes(2)], runtime: _minutes(5)),
    )..playThrough([seconds(30)]);

    rig.clock.tickAt(_minutes(15));

    expect(rig.controller.status, PlaybackStatus.finished);
    expect(rig.alert.warned, isEmpty);
  });

  test('AC-7: a sleep gap over scares gives no late alert, now or later', () {
    final rig = PlaybackRig(
      movieWithScaresAt('A', [_minutes(2), _minutes(5), _minutes(15)]),
    )..playThrough([seconds(30)]);
    final notificationsBefore = rig.notifications;

    rig.clock.tickAt(_minutes(10) + seconds(30));
    expect(rig.alert.warned, isEmpty);
    expect(rig.notifications, greaterThan(notificationsBefore));
    expect(rig.controller.nextJumpScare?.time, _minutes(15));

    rig.clock.tickAt(_minutes(10) + seconds(31));
    expect(rig.alert.warned, isEmpty);

    rig.clock.tickAt(_minutes(15));
    expect(rig.warnedTimes, [_minutes(15)]);
  });

  test('AC-11: a movie with no scares survives a sleep gap silently', () {
    final rig = PlaybackRig(movieWithScaresAt('Quiet', []))
      ..playThrough([seconds(1), _minutes(30), _minutes(30) + seconds(1)]);

    expect(rig.alert.warned, isEmpty);
    expect(rig.controller.elapsed, _minutes(30) + seconds(1));
  });

  test('AC-11: the last scare alerts on time, then the movie ends', () {
    final rig = PlaybackRig(
      movieWithScaresAt('A', [seconds(5)], runtime: seconds(8)),
    )..playThrough([seconds(4), seconds(5), seconds(8)]);

    expect(rig.warnedTimes, [seconds(5)]);
    expect(rig.controller.status, PlaybackStatus.finished);
  });

  test('AC-14: a frame stall under 1 s still alerts for the scare crossed', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(5)]));

    rig.playThrough([_millis(4900), _millis(5800)]);

    expect(rig.warnedTimes, [seconds(5)]);
  });
}
