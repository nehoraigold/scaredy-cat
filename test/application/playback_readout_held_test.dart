import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/timer_reading.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../fakes/long_movies.dart';
import 'playback_drag_rig.dart';

/// What [rig] reads at rest at [position], and while it's dragged there from
/// 5:00.
(TimerReading, TimerReading) _restingAndDragged(Movie movie, int minute) {
  final resting = PlaybackDragRig.of(movie)..playTo(minutes(minute));
  final dragged = PlaybackDragRig.of(movie)..playTo(minutes(5));
  dragged.drags
    ..grab()
    ..turnBy((minute - 5) / 100);
  return (
    resting.playback.reading,
    dragged.playback.readingWhile(dragged.drags.drag!),
  );
}

void main() {
  for (final minute in [0, 10, 29, 50, 99, 100]) {
    test(
      '#404: dragged to $minute min it reads what it would at rest there',
      () {
        final (resting, dragged) = _restingAndDragged(longMovie, minute);

        expect(dragged.elapsed, resting.elapsed);
        expect(dragged.progress, resting.progress);
        expect(dragged.nextJumpScare, resting.nextJumpScare);
        expect(dragged.countdown?.remaining, resting.countdown?.remaining);
        expect(dragged.jumpScaresAhead, resting.jumpScaresAhead);
        expect(dragged.isMovieOver, resting.isMovieOver);
        expect(dragged.isMovieOver, minute == 100);
      },
    );
  }

  test('#404 AC-10: a still hold follows the clock, but not past the end', () {
    final rig = PlaybackDragRig()
      ..holdFrom(minutes(99, 50), runTo: minutes(99, 55));
    TimerReading held() => rig.playback.readingWhile(rig.drags.drag!);
    expect(held().elapsed, minutes(99, 55));

    rig.clock.tickAt(minutes(100, 20));
    expect(held().elapsed, minutes(100));
    expect(held().isMovieOver, isTrue);
  });

  test('#404 AC-11: with no runtime a still hold may be past the last scare, '
      'and is never over', () {
    final rig = PlaybackDragRig.of(endlessMovie)
      ..holdFrom(minutes(49), runTo: minutes(55));
    final held = rig.playback.readingWhile(rig.drags.drag!);

    expect(held.elapsed, minutes(55));
    expect(held.progress, 1);
    expect(held.isMovieOver, isFalse);
  });

  test('#404 AC-25: once disposed, the drag does nothing and throws '
      'nothing', () {
    final rig = PlaybackDragRig()..playTo(minutes(9, 50));
    rig.drags
      ..grab()
      ..turnBy(0.3)
      ..dispose();
    final notifications = rig.notifications;

    rig.drags
      ..turnBy(0.1)
      ..release()
      ..cancel();

    expect(rig.drags.drag, isNull);
    expect(rig.clock.elapsed, minutes(9, 50));
    expect(rig.notifications, notifications);
    expect(rig.feedback.tapCount, 1);
  });
}
