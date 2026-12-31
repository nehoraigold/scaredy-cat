import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_session.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/playback/movie_timeline.dart';

import '../fakes/scare_at.dart';

const _ms = Duration(milliseconds: 1);
final _end = seconds(120);
final _movie = movieWithScaresAt('Session', [
  Duration.zero,
  seconds(30),
], runtime: _end);

PlaybackSession _started() => PlaybackSession.of(_movie)..markStarted();

void main() {
  test('AC-6: a session with no movie is empty and cannot move', () {
    final session = PlaybackSession.of(null);

    expect(session.timeline, same(MovieTimeline.empty));
    expect(session.hasStarted, isFalse);
    expect(session.isFinished, isFalse);
    expect(session.canMoveBack(seconds(1)), isFalse);
    expect(session.canMoveForward(Duration.zero), isFalse);
  });

  test('AC-7: status is idle until started, then follows the clock', () {
    final session = PlaybackSession.of(_movie);
    expect(session.statusWhile(isPlaying: true), PlaybackStatus.notStarted);
    expect(session.statusWhile(isPlaying: false), PlaybackStatus.notStarted);

    session.markStarted();

    expect(session.hasStarted, isTrue);
    expect(session.statusWhile(isPlaying: true), PlaybackStatus.playing);
    expect(session.statusWhile(isPlaying: false), PlaybackStatus.paused);
  });

  test('AC-8: it finishes exactly at the end and stays finished', () {
    final session = _started();

    expect(session.finishIfOver(_end - _ms), isFalse);
    expect(session.isFinished, isFalse);
    expect(session.finishIfOver(_end), isTrue);
    expect(session.isFinished, isTrue);
    expect(session.finishIfOver(_end), isTrue);
  });

  test('AC-9: a finished session reports finished and cannot move', () {
    final session = _started()..finishIfOver(_end);

    expect(session.statusWhile(isPlaying: true), PlaybackStatus.finished);
    expect(session.statusWhile(isPlaying: false), PlaybackStatus.finished);
    expect(session.canMoveBack(seconds(60)), isFalse);
    expect(session.canMoveForward(seconds(60)), isFalse);
  });

  test('AC-10: checkUntil reports when the whole second changes', () {
    final session = _started();
    const ms = Duration(milliseconds: 100);

    expect(session.checkUntil(ms * 12), isTrue);
    expect(session.checkUntil(ms * 19), isFalse);
    expect(session.checkUntil(ms * 20), isTrue);
    expect(session.checkUntil(ms * 9), isTrue);
  });

  test('AC-11: nextIn starts before 0:00 and follows the checked time', () {
    final session = PlaybackSession.of(_movie);
    final schedule = session.timeline.schedule;

    expect(session.nextIn(schedule)?.time, Duration.zero);
    session.checkUntil(seconds(10));
    expect(session.nextIn(schedule)?.time, seconds(30));
    session.checkUntil(seconds(30));
    expect(session.nextIn(schedule), isNull);
  });

  test('AC-12: a started session moves only inside its range', () {
    final session = _started();

    expect(session.canMoveBack(Duration.zero), isFalse);
    expect(session.canMoveForward(_end), isFalse);
    expect(session.canMoveBack(seconds(60)), isTrue);
    expect(session.canMoveForward(seconds(60)), isTrue);
  });

  test('an unstarted session cannot move', () {
    final session = PlaybackSession.of(_movie);

    expect(session.canMoveBack(seconds(60)), isFalse);
    expect(session.canMoveForward(seconds(60)), isFalse);
  });
}
