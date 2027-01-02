import 'package:flutter_test/flutter_test.dart';

import '../fakes/long_movies.dart';
import '../fakes/saved_session_builder.dart';
import '../fakes/scare_at.dart';
import 'restored_usage.dart';
import 'usage_rig.dart';

void main() {
  test('#536 AC-1: Watch Movie queues one started, and ticks add '
      'nothing', () async {
    final rig = await UsageRig.offline();

    rig.watch(longMovie);
    for (var second = 1; second <= 5; second++) {
      rig.timer.clock.tickAt(seconds(second));
    }

    expect(rig.queued, ['started']);
  });

  test('#536 AC-2: pausing twice with a resume between is two paused and no '
      'new started', () async {
    final rig = await UsageRig.offline();
    rig.watch(longMovie);

    rig.playback
      ..pause()
      ..start()
      ..pause();

    expect(rig.queued, ['started', 'paused', 'paused']);
  });

  test('#536 AC-3: a second start in the same frame is no event', () async {
    final rig = await UsageRig.offline();

    rig.watch(longMovie);
    rig.playback.start();

    expect(rig.queued, ['started']);
  });

  test('#536 AC-3: six quick taps on play/pause are three paused, and pausing '
      'a timer that is not playing is no event', () async {
    final rig = await UsageRig.offline();
    rig.playback.pause();
    rig.watch(longMovie);

    for (var tap = 0; tap < 6; tap++) {
      rig.playback.toggle();
    }
    rig.playback
      ..pause()
      ..pause();

    expect(rig.queued, ['started', 'paused', 'paused', 'paused', 'paused']);
  });

  test('#536 AC-7: pausing exactly at the last scare is one paused, and the '
      'scare warned once', () async {
    for (final movie in [longMovie, endlessMovie]) {
      final rig = await UsageRig.offline();
      rig.watch(movie);
      rig.timer.clock.tickAt(minutes(50));

      rig.playback.pause();

      expect(rig.queued, ['started', 'paused'], reason: movie.title);
      expect(rig.timer.warnedTimes, [minutes(50)], reason: movie.title);
    }
  });

  for (final isPaused in [false, true]) {
    final state = isPaused ? 'paused' : 'playing';

    test('#536 AC-10: ending a $state movie is no event', () async {
      final rig = await UsageRig.offline();
      rig.watch(longMovie);
      if (isPaused) rig.playback.pause();
      final before = rig.queued;

      rig.timer.rig.selection.value = null;

      expect(rig.queued, before);
    });

    test('#536 AC-10: switching from a $state movie is only a '
        'started', () async {
      final rig = await UsageRig.offline();
      rig.watch(longMovie);
      if (isPaused) rig.playback.pause();
      final before = rig.queued;

      rig.watch(endlessMovie);

      expect(rig.queued, [...before, 'started']);
    });

    test('#536 AC-12: a restored $state session is no event, and only what '
        'the viewer does next is', () async {
      final rig = await UsageRig.offline();

      restoreSession(
        rig,
        longMovie,
        buildSavedSession(movieId: longMovie.id, isPlaying: !isPaused),
      );
      expect(rig.queued, isEmpty);
      rig.playback.start();
      expect(rig.queued, isEmpty, reason: 'resuming is no start');

      rig.playback
        ..pause()
        ..adjustBy(seconds(5))
        ..start();
      rig.timer.clock.tickAt(minutes(100));

      expect(rig.queued, ['paused', 'adjusted', 'finished']);
    });
  }

  for (final (name, end) in [
    ('finished', (UsageRig rig) => rig.timer.clock.tickAt(minutes(100))),
    ('ended', (UsageRig _) {}),
  ]) {
    test('#536 AC-11: watching a $name movie again is another '
        'started', () async {
      final rig = await UsageRig.offline();
      rig.watch(longMovie);
      end(rig);
      rig.timer.rig.selection.value = null;

      rig.watch(longMovie);

      expect(rig.queued.where((event) => event == 'started'), hasLength(2));
      expect(rig.queued.last, 'started');
    });
  }
}
