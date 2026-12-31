import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import '../fakes/long_movies.dart';
import '../fakes/scare_at.dart';
import 'playback_drag_rig.dart';

const _halfSecond = Duration(milliseconds: 500);

void main() {
  for (final MapEntry(key: name, value: letGo) in letGoInPlace.entries) {
    group('AC-19: $name', () {
      test('keeps the time the clock ran on to, or the paused time', () {
        final playing = PlaybackDragRig()
          ..holdFrom(minutes(20), runTo: minutes(20, 40));
        letGo(playing.drags);
        expect(playing.playback.exactElapsed, minutes(20, 40));
        expect(playing.playback.isPlaying, isTrue);

        final paused = PlaybackDragRig()..playThenPauseAt(minutes(20));
        paused.drags.grab();
        letGo(paused.drags);
        expect(paused.playback.exactElapsed, minutes(20));
        expect(paused.playback.status, PlaybackStatus.paused);
        expect(paused.playback.isHeld, isFalse);
      });

      for (final late in [_halfSecond, seconds(40)]) {
        test('never alerts for a scare that passed $late ago', () {
          final rig = PlaybackDragRig()
            ..holdFrom(minutes(9, 50), runTo: minutes(10) + late);

          letGo(rig.drags);
          rig.clock.emitTick();

          expect(rig.warnedTimes, isEmpty);
        });
      }

      test('alerts at once, and once, for a scare within the lead', () {
        final rig = PlaybackDragRig()
          ..holdFrom(minutes(9, 50), runTo: minutes(9, 58));

        letGo(rig.drags);
        expect(rig.warnedTimes, [minutes(10)]);

        rig.playTo(minutes(9, 59));
        expect(rig.warnedTimes, [minutes(10)]);
      });

      test('alerts on time for a scare further ahead', () {
        final rig = PlaybackDragRig()
          ..holdFrom(minutes(9, 50), runTo: minutes(9, 55));

        letGo(rig.drags);
        rig.playTo(minutes(9, 56));
        expect(rig.warnedTimes, isEmpty);

        rig.playTo(minutes(9, 57));
        expect(rig.warnedTimes, [minutes(10)]);
      });

      test('does not alert again for a scare that alerted before', () {
        final rig = PlaybackDragRig()
          ..holdFrom(minutes(9, 57), runTo: minutes(9, 59));

        letGo(rig.drags);
        rig.playTo(minutes(10));

        expect(rig.warnedTimes, [minutes(10)]);
      });

      test('alerts nothing when paused exactly on a scare', () {
        final rig = PlaybackDragRig()..playThenPauseAt(minutes(10));
        final before = rig.warnedTimes;
        rig.drags.grab();

        letGo(rig.drags);

        expect(rig.warnedTimes, before);
      });
    });

    test('AC-21: past the runtime, $name finishes at exactly the runtime', () {
      final rig = PlaybackDragRig.of(
        longMovieWithScaresAt([minutes(10), minutes(100)]),
      )..holdFrom(minutes(99, 50), runTo: minutes(100, 20));

      letGo(rig.drags);

      expect(rig.playback.status, PlaybackStatus.finished);
      expect(rig.playback.exactElapsed, minutes(100));
      expect(rig.clock.isRunning, isFalse);
      expect(rig.warnedTimes, isEmpty);
    });

    test('AC-22: with no runtime, $name past the last scare keeps the '
        'clock\'s time', () {
      final rig = PlaybackDragRig.of(endlessMovie)..playTo(minutes(55));
      rig.drags.grab();

      letGo(rig.drags);

      expect(rig.playback.exactElapsed, minutes(55));
    });
  }

  for (final runTo in [minutes(9, 55), minutes(9, 58), minutes(10, 5)]) {
    test('AC-20: held to $runTo, a cancel after a move is the same as one '
        'without', () {
      final still = PlaybackDragRig()..holdFrom(minutes(9, 50), runTo: runTo);
      final moved = PlaybackDragRig()..holdFrom(minutes(9, 50), runTo: runTo);
      moved.drags.turnBy(0.4);

      still.drags.cancel();
      moved.drags.cancel();

      expect(moved.drags.drag, isNull);
      expect(moved.playback.exactElapsed, still.playback.exactElapsed);
      expect(moved.playback.status, still.playback.status);
      expect(moved.playback.warned.through, still.playback.warned.through);
      expect(moved.warnedTimes, still.warnedTimes);
    });
  }
}
