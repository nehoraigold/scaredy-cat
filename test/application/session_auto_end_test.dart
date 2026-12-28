import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/application/session_auto_end.dart';

import '../fakes/scare_at.dart';
import 'session_auto_end_rig.dart';

final _movie = movieWithScaresAt('A', [seconds(5)], runtime: seconds(20));

void main() {
  test('AC-11: reaching the runtime end starts one 1-minute timer', () {
    final rig = SessionAutoEndRig(_movie)..playThrough([seconds(20)]);

    expect(rig.timer.delays, [const Duration(minutes: 1)]);
    expect(SessionAutoEnd.delay, const Duration(minutes: 1));
    expect(rig.selection.value, same(_movie));
    expect(rig.playback.status, PlaybackStatus.finished);
  });

  test('AC-12: the timer firing clears the selection and resets', () {
    final rig = SessionAutoEndRig(_movie)..playThrough([seconds(20)]);

    rig.timer.fire();

    expect(rig.selection.value, isNull);
    expect(rig.playback.status, PlaybackStatus.notStarted);
    expect(rig.playback.elapsed, Duration.zero);
  });

  test('AC-13: a last scare after the runtime starts the timer there', () {
    final late = movieWithScaresAt('L', [seconds(30)], runtime: seconds(20));
    final rig = SessionAutoEndRig(late)..playThrough([seconds(20)]);
    expect(rig.timer.startCount, 0);

    rig.clock.tickAt(seconds(30));

    expect(rig.playback.status, PlaybackStatus.finished);
    expect(rig.timer.startCount, 1);
  });

  test('AC-14: a movie with no runtime never starts the timer', () {
    final noRuntime = movieWithScaresAt('N', [seconds(5)]);
    final rig = SessionAutoEndRig(noRuntime)
      ..playThrough([seconds(5), const Duration(hours: 10)]);

    expect(rig.timer.startCount, 0);
    rig.selection.clear();
    expect(rig.selection.value, isNull);
  });

  test('AC-15: a paused movie never starts the timer', () {
    final rig = SessionAutoEndRig(_movie)..playThrough([seconds(10)]);
    rig.playback.pause();

    rig.clock.tickAt(const Duration(hours: 1));

    expect(rig.playback.status, PlaybackStatus.paused);
    expect(rig.timer.startCount, 0);
  });

  test('AC-16: leaving finished cancels the pending timer', () {
    final rig = SessionAutoEndRig(_movie)..playThrough([seconds(20)]);
    final other = movieWithScaresAt('B', [seconds(5)], runtime: seconds(20));

    rig.selection.select(other);

    expect(rig.timer.isPending, isFalse);
    expect(rig.selection.value, same(other));
  });

  test('AC-17: notifications while finished do not restart the minute', () {
    final rig = SessionAutoEndRig(_movie)..playThrough([seconds(20)]);

    rig.playback
      ..start()
      ..toggle();
    rig.clock.tickAt(seconds(30));

    expect(rig.timer.startCount, 1);
    expect(rig.timer.isPending, isTrue);
  });

  test('AC-18: +30 s onto the end of a paused movie starts the minute', () {
    final rig = SessionAutoEndRig(_movie)..playThrough([seconds(10)]);
    rig.playback.pause();

    rig.playback.adjustBy(seconds(30));

    expect(rig.playback.status, PlaybackStatus.finished);
    expect(rig.timer.startCount, 1);
  });
}
