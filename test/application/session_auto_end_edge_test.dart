import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback_status.dart';

import '../fakes/scare_at.dart';
import 'session_auto_end_rig.dart';

final _movie = movieWithScaresAt('A', [seconds(5)], runtime: seconds(20));

void main() {
  test('AC-19: ending manually cancels a pending auto-end', () {
    final rig = SessionAutoEndRig(_movie)..playThrough([seconds(20)]);

    rig.selection.clear();

    expect(rig.timer.isPending, isFalse);
    expect(rig.selection.value, isNull);
  });

  test('AC-20: dispose cancels and stops listening', () {
    final rig = SessionAutoEndRig(_movie)..playThrough([seconds(20)]);

    rig.autoEnd.dispose();
    expect(rig.timer.isPending, isFalse);

    rig.selection.select(movieWithScaresAt('B', [], runtime: seconds(1)));
    rig.playThrough([seconds(1)]);
    expect(rig.playback.status, PlaybackStatus.finished);
    expect(rig.timer.startCount, 1);
  });

  test('AC-33: no timer at time 0 or before the movie starts', () {
    final rig = SessionAutoEndRig(_movie);
    rig.clock.tickAt(Duration.zero);
    rig.playThrough([Duration.zero]);

    expect(rig.timer.startCount, 0);
  });

  test('AC-33: a last scare equal to the runtime finishes once', () {
    final movie = movieWithScaresAt('E', [seconds(20)], runtime: seconds(20));
    final rig = SessionAutoEndRig(movie)
      ..playThrough([seconds(20), seconds(21)]);

    expect(rig.playback.status, PlaybackStatus.finished);
    expect(rig.timer.startCount, 1);
  });

  test('AC-34: with nothing selected, clear is a safe no-op', () {
    final rig = SessionAutoEndRig(_movie)..selection.clear();
    var notifications = 0;
    rig.selection.addListener(() => notifications++);

    rig.selection.clear();

    expect(notifications, 0);
    expect(rig.timer.startCount, 0);
  });
}
