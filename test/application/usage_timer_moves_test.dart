import 'package:flutter_test/flutter_test.dart';

import '../fakes/long_movies.dart';
import '../fakes/scare_at.dart';
import 'usage_rig.dart';

/// [longMovie] watched up to [position], with its started event dropped.
Future<UsageRig> _watchedTo(
  Duration position, {
  bool isPaused = false,
  List<Duration>? scareTimes,
}) async {
  final rig = await UsageRig.offline();
  rig.watch(scareTimes == null ? longMovie : longMovieWithScaresAt(scareTimes));
  rig.timer.clock.tickAt(position);
  if (isPaused) rig.playback.pause();
  rig.queue.clear();
  return rig;
}

void main() {
  for (final isPaused in [false, true]) {
    final state = isPaused ? 'paused' : 'playing';

    test('#536 AC-4: each skip while $state is one adjusted', () async {
      final rig = await _watchedTo(minutes(20), isPaused: isPaused);

      rig.playback.adjustBy(seconds(-5));
      expect(rig.queued, ['adjusted']);
      rig.playback.adjustBy(seconds(5));

      expect(rig.queued, ['adjusted', 'adjusted']);
    });

    test('#536 AC-4: a skip into the lead of a scare while $state is one '
        'adjusted and one warning', () async {
      final rig = await _watchedTo(minutes(9, 53), isPaused: isPaused);

      rig.playback.adjustBy(seconds(5));

      expect(rig.queued, ['adjusted']);
      expect(rig.timer.warnedTimes, [minutes(10)]);
    });

    test('#536 AC-6: dragging to a new time while $state is one '
        'adjusted', () async {
      final rig = await _watchedTo(minutes(20), isPaused: isPaused);

      rig.timer.dragTo(minutes(40));

      expect(rig.queued, ['adjusted']);
    });

    test('#536 AC-6: a grab without a move while $state is no event', () async {
      final rig = await _watchedTo(minutes(20), isPaused: isPaused);

      rig.drags
        ..grab()
        ..release();

      expect(rig.queued, isEmpty);
    });

    test('#536 AC-6: a drag cancelled by leaving the app while $state is no '
        'event', () async {
      final rig = await _watchedTo(minutes(20), isPaused: isPaused);

      rig.drags
        ..grab()
        ..turnBy(0.2);
      rig.timer.appUse.leave();

      expect(rig.playback.isHeld, isFalse);
      expect(rig.queued, isEmpty);
    });

    for (final (name, moveToEnd) in [
      ('skip', (UsageRig rig) => rig.playback.adjustBy(seconds(30))),
      ('drag', (UsageRig rig) => rig.timer.dragTo(minutes(100))),
    ]) {
      test('#536 AC-9: a $name to the end while $state is adjusted, then '
          'finished', () async {
        final rig = await _watchedTo(minutes(99, 40), isPaused: isPaused);

        moveToEnd(rig);

        expect(rig.queued, ['adjusted', 'finished']);
      });
    }
  }

  test('#536 AC-5: a skip back at 0:00 is no event, and one from 0:05 that '
      'stops at 0:00 is one adjusted', () async {
    final rig = await _watchedTo(Duration.zero);
    rig.playback.adjustBy(seconds(-5));
    expect(rig.queued, isEmpty);

    rig.timer.clock.tickAt(seconds(5));
    rig.playback.adjustBy(seconds(-10));

    expect(rig.playback.exactElapsed, Duration.zero);
    expect(rig.queued, ['adjusted']);
  });

  test('#536 AC-8: a scare at the very end warns once and the movie is one '
      'finished, with nothing after it', () async {
    final rig = await _watchedTo(minutes(99), scareTimes: [minutes(100)]);

    rig.timer.clock
      ..tickAt(minutes(100))
      ..tickAt(minutes(100, 1))
      ..emitTick();
    rig.timer.rig.selection.value = null;

    expect(rig.queued, ['finished']);
    expect(rig.timer.warnedTimes, [minutes(100)]);
  });

  test('#536 AC-9: a movie that runs out during a hold is only a '
      'finished', () async {
    final rig = await _watchedTo(minutes(99));
    rig.drags.grab();
    rig.timer.clock.tickAt(minutes(100, 10));
    expect(rig.queued, isEmpty);

    rig.drags.release();

    expect(rig.queued, ['finished']);
  });
}
