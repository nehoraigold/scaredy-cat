import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

final _movie = movieWithScaresAt('A', [seconds(5)], runtime: seconds(20));

/// A rig whose movie has just finished.
PlaybackRig _finishedRig() =>
    PlaybackRig(_movie)..playThrough([seconds(5), seconds(20)]);

void main() {
  test('AC-3: status follows start, pause and resume', () {
    final rig = PlaybackRig(_movie);
    expect(rig.controller.status, PlaybackStatus.notStarted);

    rig.controller.start();
    expect(rig.controller.status, PlaybackStatus.playing);

    rig.controller.toggle();
    expect(rig.controller.status, PlaybackStatus.paused);
    expect(rig.controller.hasStarted, isTrue);
    expect(rig.controller.isPlaying, isFalse);

    rig.controller.toggle();
    expect(rig.controller.status, PlaybackStatus.playing);
  });

  test('AC-16: once finished the clock stops and start/toggle do nothing', () {
    final rig = _finishedRig();
    expect(rig.controller.status, PlaybackStatus.finished);
    expect(rig.clock.isRunning, isFalse);
    final notifications = rig.notifications;

    rig.controller
      ..start()
      ..toggle();
    rig.clock.tickAt(seconds(40));

    expect(rig.controller.status, PlaybackStatus.finished);
    expect(rig.clock.isRunning, isFalse);
    expect(rig.controller.elapsed, seconds(20));
    expect(rig.warnedTimes, [seconds(5)]);
    expect(rig.notifications, notifications);
  });

  test('AC-17: ending a finished session resets it, and the same movie '
      'starts over', () {
    final rig = _finishedRig();
    final notifications = rig.notifications;

    rig.selection.value = null;

    expect(rig.controller.status, PlaybackStatus.notStarted);
    expect(rig.controller.elapsed, Duration.zero);
    expect(rig.notifications, notifications + 1);
    rig.selection.value = _movie;
    rig.playThrough([seconds(5)]);
    expect(rig.warnedTimes, [seconds(5), seconds(5)]);
  });

  test('AC-18: selecting another movie clears finished', () {
    final rig = _finishedRig();

    rig.selection.value = movieWithScaresAt('B', [seconds(1)]);

    expect(rig.controller.status, PlaybackStatus.notStarted);
    expect(rig.controller.elapsed, Duration.zero);
  });
}
