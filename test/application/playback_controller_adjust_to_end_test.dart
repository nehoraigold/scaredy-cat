import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

final _runtime = seconds(100);

/// Last scare 40 s, runtime 100 s.
final _withRuntime = movieWithScaresAt('R', [
  seconds(10),
  seconds(40),
], runtime: _runtime);

final _noRuntime = movieWithScaresAt('N', [seconds(10), seconds(40)]);

PlaybackRig _playingAt(Duration elapsed) =>
    PlaybackRig(_withRuntime)..playThrough([elapsed]);

void main() {
  test('AC-1: after the last scare +15 s and +30 s move forward', () {
    final rig = _playingAt(seconds(50));
    expect(rig.controller.canMoveForward, isTrue);

    rig.controller.adjustBy(seconds(15));
    expect(rig.controller.elapsed, seconds(65));
    rig.controller.adjustBy(seconds(30));
    expect(rig.controller.elapsed, seconds(95));

    expect(rig.controller.status, PlaybackStatus.playing);
  });

  test('AC-3: +30 s at R - 10 s lands exactly on R and finishes', () {
    final rig = _playingAt(_runtime - seconds(10));

    rig.controller.adjustBy(seconds(30));

    expect(rig.clock.elapsed, _runtime);
    expect(rig.controller.status, PlaybackStatus.finished);
  });

  test('AC-5: with no runtime, plus stops at the last scare', () {
    final rig = PlaybackRig(_noRuntime)..playThrough([seconds(40)]);
    expect(rig.controller.canMoveForward, isFalse);

    rig.controller.adjustBy(seconds(15));

    expect(rig.clock.elapsed, seconds(40));
    expect(rig.controller.status, PlaybackStatus.playing);
  });

  test('E-1: a finishing move pauses the clock, paused or playing', () {
    final playing = _playingAt(seconds(90));
    final paused = _playingAt(seconds(90))..controller.pause();

    for (final rig in [playing, paused]) {
      rig.controller.adjustBy(seconds(30));
      expect(rig.clock.isRunning, isFalse);
      expect(rig.controller.status, PlaybackStatus.finished);
    }
  });

  test('E-2: landing on R finishes; one second short does not', () {
    final exact = _playingAt(_runtime - seconds(15));
    final short = _playingAt(_runtime - seconds(16));

    exact.controller.adjustBy(seconds(15));
    short.controller.adjustBy(seconds(15));

    expect(exact.controller.status, PlaybackStatus.finished);
    expect(short.controller.elapsed, _runtime - seconds(1));
    expect(short.controller.status, PlaybackStatus.playing);
    expect(short.controller.canMoveForward, isTrue);
  });

  test('E-3, E-8: taps after finishing change nothing and notify once', () {
    final rig = _playingAt(seconds(80));
    final before = rig.notifications;

    for (var i = 0; i < 3; i++) {
      rig.controller.adjustBy(seconds(30));
    }

    expect(rig.clock.elapsed, _runtime);
    expect(rig.notifications, before + 1);
    expect(rig.controller.status, PlaybackStatus.finished);
  });

  test('E-4: a tick after a finishing move neither alerts nor notifies', () {
    final rig = _playingAt(seconds(90))..controller.adjustBy(seconds(30));
    final before = rig.notifications;

    rig.clock.emitTick();

    expect(rig.alert.warned, isEmpty);
    expect(rig.notifications, before);
  });

  test('E-5: runtime equal to the last scare: a move onto it finishes, '
      'with no alert', () {
    final rig = PlaybackRig(
      movieWithScaresAt('E', [seconds(10), seconds(40)], runtime: seconds(40)),
    )..playThrough([seconds(20)]);

    rig.controller.adjustBy(seconds(30));

    expect(rig.clock.elapsed, seconds(40));
    expect(rig.controller.status, PlaybackStatus.finished);
    expect(rig.controller.canMoveForward, isFalse);
    expect(rig.alert.warned, isEmpty);
  });

  test('E-6: runtime before the last scare: the range ends at the scare', () {
    final rig = PlaybackRig(
      movieWithScaresAt('S', [seconds(10), seconds(40)], runtime: seconds(30)),
    )..playThrough([seconds(20)]);

    rig.controller.adjustBy(seconds(30));

    expect(rig.clock.elapsed, seconds(40));
    expect(rig.controller.canMoveForward, isFalse);
  });

  test('E-7: moves skip passed scares; a later scare alerts once', () {
    final rig = PlaybackRig(
      movieWithScaresAt('M', [seconds(10), seconds(60)], runtime: _runtime),
    )..playThrough([seconds(5)]);

    rig.controller.adjustBy(seconds(30));
    rig.clock
      ..tickAt(seconds(59))
      ..tickAt(seconds(60))
      ..tickAt(seconds(61));
    rig.controller.adjustBy(seconds(30));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('E-9: at 0:00 minus is off and plus on; no scares runs to R', () {
    final rig = PlaybackRig(movieWithScaresAt('Z', [], runtime: _runtime))
      ..controller.start();
    expect(rig.controller.canMoveBack, isFalse);
    expect(rig.controller.canMoveForward, isTrue);

    for (var i = 0; i < 4; i++) {
      rig.controller.adjustBy(seconds(30));
    }
    expect(rig.clock.elapsed, _runtime);

    final empty = PlaybackRig(movieWithScaresAt('Y', []))..controller.start();
    expect(empty.controller.canMoveForward, isFalse);
  });

  test('E-13: a new movie after finishing uses its own runtime', () {
    final rig = _playingAt(seconds(90))..controller.adjustBy(seconds(30));

    rig
      ..selection.value = _noRuntime
      ..playThrough([seconds(40)]);

    expect(rig.controller.canMoveForward, isFalse);
  });
}
