import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import '../fakes/scare_at.dart';
import 'session_auto_end_rig.dart';

final _movie = movieWithScaresAt('A', [seconds(5)], runtime: seconds(20));

void main() {
  late SessionAutoEndRig rig;

  setUp(() => rig = SessionAutoEndRig(_movie));

  test('AC-12: ending manually cancels a pending auto-end (old AC-19)', () {
    rig.playback.finish();

    rig.selection.clear();
    rig.playback.reset();

    expect(rig.timer.isPending, isFalse);
    expect(rig.selection.value, isNull);
  });

  test('AC-12: dispose cancels and stops listening (old AC-20)', () {
    rig.playback.finish();

    rig.autoEnd.dispose();

    expect(rig.timer.isPending, isFalse);
    expect(rig.playback.isListenedTo, isFalse);
  });

  test('AC-13: with nothing selected, the timer firing is a no-op', () {
    rig.selection.clear();
    var notifications = 0;
    rig.selection.addListener(() => notifications++);
    rig.playback.finish();

    rig.timer.fire();

    expect(notifications, 0);
    expect(rig.selection.value, isNull);
  });

  test('E-1: finishing at time 0 with no play first starts one timer', () {
    expect(rig.playback.status, PlaybackStatus.notStarted);
    expect(rig.timer.startCount, 0, reason: 'not started (old AC-33)');

    rig.playback.finish();

    expect(rig.timer.startCount, 1);
  });

  test('E-2: finishing twice in a row starts one timer', () {
    rig.playback
      ..finish()
      ..finish();

    expect(rig.timer.startCount, 1);
  });

  test('E-3: finish, reset, finish leaves one pending timer', () {
    rig.playback
      ..finish()
      ..reset()
      ..finish();

    expect(rig.timer.startCount, 2);
    expect(rig.timer.isPending, isTrue);
    rig.timer.fire();
    expect(rig.timer.isPending, isFalse);
  });

  test('E-4: after dispose, playback changes start nothing', () {
    rig.autoEnd.dispose();

    rig.playback
      ..play()
      ..finish()
      ..tick();

    expect(rig.timer.startCount, 0);
  });
}
