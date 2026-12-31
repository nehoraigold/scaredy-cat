import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/playback/restored_session.dart';

import '../fakes/long_movies.dart';
import '../fakes/saved_session_builder.dart';
import '../fakes/scare_at.dart';
import 'playback_drag_rig.dart';

final _otherMovie = longMovieWithScaresAt([minutes(20)]);

void _expectNotHeld(PlaybackDragRig rig) {
  expect(rig.drags.drag, isNull);
  expect(rig.playback.isHeld, isFalse);
}

void main() {
  test('AC-15: the drag starts from the clock at the first move', () {
    final rig = PlaybackDragRig()
      ..holdFrom(minutes(20), runTo: minutes(20, 30));

    rig.drags.turnBy(0);
    expect(rig.drags.drag?.hasMoved, isFalse);

    rig.drags.turnBy(0.01);
    rig.clock.tickAt(minutes(25));
    expect(rig.drags.drag?.position, minutes(21, 30));
  });

  test('AC-28: a grab while the app is not in use does nothing', () {
    final rig = PlaybackDragRig()..playTo(minutes(9, 50));
    rig.appUse.leave();

    rig.drags.grab();
    _expectNotHeld(rig);
    expect(rig.feedback.tapCount, 0);

    rig.playTo(minutes(9, 57));
    expect(rig.warnedTimes, [minutes(10)]);
  });

  test('AC-28: leaving and coming back while not held does nothing', () {
    final rig = PlaybackDragRig()..playTo(minutes(20));
    final before = rig.rig.notifications;

    rig.appUse
      ..leave()
      ..comeBack();

    expect(rig.playback.exactElapsed, minutes(20));
    expect(rig.rig.notifications, before);
    expect(rig.notifications, 0);
  });

  test('AC-27: leaving the app while held cancels', () {
    final rig = PlaybackDragRig()
      ..holdFrom(minutes(9, 50), runTo: minutes(10, 5));
    rig.drags.turnBy(0.2);

    rig.appUse.leave();
    _expectNotHeld(rig);

    rig.appUse.comeBack();
    rig.drags
      ..turnBy(0.1)
      ..release();
    expect(rig.playback.exactElapsed, minutes(10, 5));
    expect(rig.warnedTimes, isEmpty);
  });

  final newSessions = <String, void Function(PlaybackDragRig)>{
    'selecting another movie': (rig) => rig.rig.selection.value = _otherMovie,
    'restoring a session': (rig) => rig.playback.restore(
      RestoredSession.of(
        buildSavedSession(movieId: _otherMovie.id),
        _otherMovie,
        now: buildSavedSession().savedAt,
      )!,
    ),
  };
  for (final MapEntry(key: name, value: startNew) in newSessions.entries) {
    test(
      'AC-29: $name while held ends the hold, and the new session warns',
      () {
        final rig = PlaybackDragRig()
          ..holdFrom(minutes(5), runTo: minutes(6))
          ..drags.turnBy(0.3);

        startNew(rig);
        _expectNotHeld(rig);
        final position = rig.playback.exactElapsed;
        rig.drags.release();
        expect(rig.playback.exactElapsed, position);

        rig.playTo(minutes(19, 57));
        expect(rig.warnedTimes, [minutes(20)]);
      },
    );
  }

  test('AC-29: ending the session while held ends the hold', () {
    final rig = PlaybackDragRig()..holdFrom(minutes(5), runTo: minutes(6));

    rig.rig.selection.value = null;

    _expectNotHeld(rig);
    expect(rig.playback.hasStarted, isFalse);
  });

  final notHoldable = <String, PlaybackDragRig Function()>{
    'with no movie': () => PlaybackDragRig.of(null),
    'before the start': PlaybackDragRig.new,
    'when finished': () => PlaybackDragRig()..playTo(minutes(100)),
  };
  for (final MapEntry(key: name, value: create) in notHoldable.entries) {
    test('AC-30: a grab $name does nothing', () {
      final rig = create();

      rig.drags.grab();

      _expectNotHeld(rig);
      expect(rig.feedback.tapCount, 0);
    });
  }

  test('AC-31: without a grab, turning, releasing and cancelling do '
      'nothing', () {
    final rig = PlaybackDragRig()..playTo(minutes(20));

    rig.drags
      ..turnBy(0.1)
      ..release()
      ..cancel();

    expect(rig.playback.exactElapsed, minutes(20));
    expect(rig.notifications, 0);
    expect(rig.feedback.tapCount, 0);
  });

  test('AC-31: a second grab adds no tap and keeps the drag', () {
    final rig = PlaybackDragRig()..playTo(minutes(20));

    rig.drags
      ..grab()
      ..turnBy(0.1)
      ..grab();

    expect(rig.feedback.tapCount, 1);
    expect(rig.drags.drag?.position, minutes(30));
  });

  test('AC-31: once released, another release or cancel does nothing, and it '
      'can be grabbed again', () {
    final rig = PlaybackDragRig()..playTo(minutes(20));
    rig.drags
      ..grab()
      ..turnBy(0.1)
      ..release();
    rig.playTo(minutes(31));

    rig.drags
      ..release()
      ..cancel();
    expect(rig.playback.exactElapsed, minutes(31));

    rig.drags.grab();
    expect(rig.drags.drag?.position, minutes(31));
    expect(rig.playback.isHeld, isTrue);
  });

  test('AC-33: one tap on the grab and one on each arrival at a stop', () {
    final rig = PlaybackDragRig()..playTo(minutes(35));
    rig.drags.grab();
    expect(rig.feedback.tapCount, 1);

    for (final (turns, taps) in [
      (-0.1, 1),
      (-0.3, 2),
      (-0.2, 2),
      (0.1, 2),
      (0.2, 2),
      (-0.3, 3),
      (2.0, 4),
      (0.5, 4),
    ]) {
      rig.drags.turnBy(turns);
      expect(rig.feedback.tapCount, taps, reason: '$turns');
    }

    rig.drags.cancel();
    expect(rig.feedback.tapCount, 4);
    expect(rig.warnedTimes, isEmpty);
  });

  test('AC-33: a grab at a stop taps once, and a release never does', () {
    final rig = PlaybackDragRig.of(endlessMovie)..playThenPauseAt(minutes(50));

    rig.drags
      ..grab()
      ..turnBy(0.2)
      ..turnBy(-0.5)
      ..release();

    expect(rig.feedback.tapCount, 1);
    expect(rig.playback.exactElapsed, minutes(35));
  });

  test('disposing it stops listening and disposes its AppUse', () {
    final rig = PlaybackDragRig()..playTo(minutes(20));
    rig.drags
      ..grab()
      ..dispose();

    rig.clock.tickAt(seconds(1300));
    rig.rig.selection.value = null;

    expect(rig.appUse.isDisposed, isTrue);
  });
}
