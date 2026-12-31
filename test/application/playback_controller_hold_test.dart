import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_session.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import '../fakes/long_movies.dart';
import '../fakes/scare_at.dart';
import 'playback_drag_rig.dart';

void main() {
  test(
    'AC-10: while held nothing warns, and the display follows the clock',
    () {
      final rig = PlaybackDragRig()..playTo(minutes(9, 50));
      rig.drags.grab();
      final warned = rig.playback.warned.through;

      for (final time in [minutes(10, 5), minutes(30)]) {
        final before = rig.rig.notifications;
        rig.clock.tickAt(time);
        expect(rig.playback.exactElapsed, time);
        expect(rig.rig.notifications, greaterThan(before));
      }
      rig.drags.turnBy(0.1);

      expect(rig.warnedTimes, isEmpty);
      expect(rig.playback.exactElapsed, minutes(30));
      expect(rig.playback.status, PlaybackStatus.playing);
      expect(rig.playback.warned.through, warned);
    },
  );

  test('AC-11: while held the movie does not finish', () {
    final rig = PlaybackDragRig()
      ..holdFrom(minutes(99, 50), runTo: minutes(100, 20));

    expect(rig.playback.status, PlaybackStatus.playing);
    expect(rig.clock.isRunning, isTrue);
  });

  for (final isPaused in [false, true]) {
    test('AC-12: while held ${isPaused ? 'paused' : 'playing'}, no other '
        'control acts and the buttons look the same', () {
      final rig = PlaybackDragRig();
      isPaused ? rig.playThenPauseAt(minutes(20)) : rig.playTo(minutes(20));
      rig.drags.grab();
      final status = rig.playback.status;

      expect(rig.playback.adjustBy(seconds(30)), isFalse);
      expect(rig.playback.adjustBy(seconds(-30)), isFalse);
      rig.playback
        ..pause()
        ..start()
        ..toggle();

      expect(rig.playback.exactElapsed, minutes(20));
      expect(rig.playback.status, status);
      expect(rig.playback.canMoveBack, isTrue);
      expect(rig.playback.canMoveForward, isTrue);
    });
  }

  test('adjustBy says whether it moved', () {
    final rig = PlaybackDragRig()..playTo(Duration.zero);

    expect(rig.playback.adjustBy(seconds(-30)), isFalse);
    expect(rig.playback.adjustBy(seconds(30)), isTrue);
  });

  test('letGo without a hold does nothing', () {
    final rig = PlaybackDragRig()..playTo(minutes(20));
    final before = rig.rig.notifications;

    rig.playback.letGo(at: minutes(40));

    expect(rig.playback.exactElapsed, minutes(20));
    expect(rig.rig.notifications, before);
  });

  test('a session is held only while started and unfinished', () {
    final session = PlaybackSession.of(longMovie);
    expect(session.hold(), isFalse);

    session.markStarted();
    expect(session.hold(), isTrue);
    expect(session.canStart, isFalse);
    expect(session.canAdjust, isTrue);
    expect(session.finishIfOver(minutes(100)), isFalse);

    session.letGo();
    expect(session.isHeld, isFalse);
    expect(session.finishIfOver(minutes(100)), isTrue);
    expect(session.hold(), isFalse);
  });
}
