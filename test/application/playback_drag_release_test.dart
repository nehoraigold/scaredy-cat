import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import '../fakes/long_movies.dart';
import '../fakes/scare_at.dart';
import 'playback_drag_rig.dart';

PlaybackDragRig _playingAt(Duration position) =>
    PlaybackDragRig()..playTo(position);

void main() {
  for (final isPaused in [false, true]) {
    final state = isPaused ? 'paused' : 'playing';
    test('AC-16: released after a move while $state, it is there and still '
        '$state', () {
      final rig = PlaybackDragRig();
      isPaused ? rig.playThenPauseAt(minutes(20)) : rig.playTo(minutes(20));
      rig.drags.grab();
      final playbackNotifications = rig.rig.notifications;
      final dragNotifications = rig.notifications;

      rig.drags
        ..turnBy(0.2)
        ..release();

      expect(rig.playback.exactElapsed, minutes(40));
      expect(rig.playback.isPlaying, !isPaused);
      expect(rig.drags.drag, isNull);
      expect(rig.playback.isHeld, isFalse);
      expect(rig.rig.notifications, greaterThan(playbackNotifications));
      expect(rig.notifications, greaterThan(dragNotifications));
    });

    test('AC-17: released at the runtime while $state, it finishes with no '
        'alert, even for a scare there', () {
      final rig = PlaybackDragRig.of(
        longMovieWithScaresAt([minutes(10), minutes(100)]),
      );
      isPaused ? rig.playThenPauseAt(minutes(20)) : rig.playTo(minutes(20));

      rig.dragTo(minutes(100));

      expect(rig.playback.status, PlaybackStatus.finished);
      expect(rig.clock.isRunning, isFalse);
      expect(rig.warnedTimes, isEmpty);
    });
  }

  test('AC-17: with no runtime, released at the end it does not finish', () {
    final rig = PlaybackDragRig.of(endlessMovie)..playTo(minutes(20));

    rig.drags
      ..grab()
      ..turnBy(1)
      ..release();

    expect(rig.playback.exactElapsed, minutes(50));
    expect(rig.playback.status, PlaybackStatus.playing);
    expect(rig.warnedTimes, isEmpty);
  });

  test('AC-18: moved away and back, it goes to the grabbed time', () {
    final rig = _playingAt(minutes(9, 50));
    rig.drags
      ..grab()
      ..turnBy(-0.01);
    rig.clock.tickAt(minutes(10, 20));

    rig.drags
      ..turnBy(0.01)
      ..release();
    expect(rig.playback.exactElapsed, minutes(9, 50));
    expect(rig.warnedTimes, isEmpty);

    rig.playTo(minutes(9, 57));
    expect(rig.warnedTimes, [minutes(10)]);
  });

  test('AC-21: held past the runtime, a turn back is from the runtime', () {
    final rig = PlaybackDragRig()
      ..holdFrom(minutes(99, 50), runTo: minutes(100, 20));

    rig.drags.turnBy(-0.1);
    expect(rig.drags.drag?.position, minutes(90));
    rig.drags.release();

    expect(rig.playback.exactElapsed, minutes(90));
    expect(rig.playback.status, PlaybackStatus.playing);
  });

  test('AC-22: with no runtime, a drag past the last scare starts from it', () {
    final rig = PlaybackDragRig.of(endlessMovie)..playTo(minutes(55));

    rig.drags
      ..grab()
      ..turnBy(-0.1);

    expect(rig.drags.drag?.position, minutes(45));
  });

  group('AC-23: released forward', () {
    test('past scares, or exactly on one, nothing alerts for them', () {
      for (final target in [minutes(40), minutes(30)]) {
        final rig = _playingAt(minutes(5))..dragTo(target);
        rig.clock.emitTick();

        expect(rig.warnedTimes, isEmpty, reason: '$target');
      }
    });

    for (final target in [minutes(49, 57), minutes(49, 58)]) {
      test('to $target, the scare within the lead alerts at once', () {
        final rig = _playingAt(minutes(5))..dragTo(target);
        expect(rig.warnedTimes, [minutes(50)]);

        rig.clock.emitTick();
        expect(rig.warnedTimes, [minutes(50)]);
      });
    }

    test('to just before the lead, it alerts when the lead starts', () {
      final rig = _playingAt(minutes(5))..dragTo(minutes(49, 56));
      expect(rig.warnedTimes, isEmpty);

      rig.playTo(minutes(49, 57));
      expect(rig.warnedTimes, [minutes(50)]);
    });
  });

  group('AC-24: released back', () {
    test('before scares that alerted, each alerts once more', () {
      final rig = PlaybackDragRig();
      final warnings = [minutes(9, 57), minutes(29, 57)];
      warnings.forEach(rig.playTo);
      expect(rig.warnedTimes, [minutes(10), minutes(30)]);

      rig.dragTo(minutes(5));
      expect(rig.warnedTimes, hasLength(2));

      for (final time in warnings) {
        rig
          ..playTo(time)
          ..playTo(time + seconds(1));
      }
      expect(rig.warnedTimes, [
        minutes(10),
        minutes(30),
        minutes(10),
        minutes(30),
      ]);
    });

    test('2 s before a scare that alerted, it does not alert again', () {
      final rig = _playingAt(minutes(9, 57))
        ..playTo(minutes(12))
        ..dragTo(minutes(9, 58));
      rig.playTo(minutes(10));

      expect(rig.warnedTimes, [minutes(10)]);
    });
  });

  test('AC-25: a scare just before the new position, passed only while held, '
      'does not alert late', () {
    final rig = PlaybackDragRig.of(longMovieWithScaresAt([seconds(30)]))
      ..playTo(seconds(26));
    rig.drags
      ..grab()
      ..turnBy(5 / 6000);
    rig.clock.tickAt(seconds(40));

    rig.drags.release();
    rig.clock.emitTick();

    expect(rig.playback.exactElapsed, seconds(31));
    expect(rig.playback.warned.through, greaterThanOrEqualTo(seconds(31)));
    expect(rig.warnedTimes, isEmpty);
  });
}
