import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/session_auto_end.dart';

import '../fakes/scare_at.dart';
import 'session_auto_end_rig.dart';

final _movie = movieWithScaresAt('A', [seconds(5)], runtime: seconds(20));

void main() {
  late SessionAutoEndRig rig;

  setUp(() => rig = SessionAutoEndRig(_movie));

  group('AC-8: finishing starts one 1-minute timer', () {
    test('from playing (old AC-11)', () {
      rig.playback
        ..play()
        ..finish();

      expect(rig.timer.delays, [const Duration(minutes: 1)]);
      expect(SessionAutoEnd.delay, const Duration(minutes: 1));
      expect(rig.selection.value, same(_movie));
    });

    test('from paused, as +30 s onto the end does (old AC-18)', () {
      rig.playback
        ..play()
        ..pause()
        ..finish();

      expect(rig.timer.startCount, 1);
    });
  });

  test('AC-8: the timer firing clears the selection (old AC-12)', () {
    rig.playback.finish();

    rig.timer.fire();

    expect(rig.selection.value, isNull);
  });

  test('AC-9: playing or paused never starts the timer (old AC-14, 15)', () {
    rig.playback.play();
    for (var i = 0; i < 10; i++) {
      rig.playback.tick();
    }
    rig.playback
      ..pause()
      ..tick();

    expect(rig.timer.startCount, 0);
  });

  group('AC-10: leaving finished cancels the pending timer (old AC-16)', () {
    setUp(() => rig.playback.finish());

    test('on a new session', () {
      rig.playback.reset();

      expect(rig.timer.isPending, isFalse);
    });

    test('on playing again', () {
      rig.playback.play();

      expect(rig.timer.isPending, isFalse);
    });
  });

  test('AC-11: ticks while finished do not restart the minute (old AC-17)', () {
    rig.playback.finish();

    for (var i = 0; i < 10; i++) {
      rig.playback.tick();
    }

    expect(rig.timer.startCount, 1);
    expect(rig.timer.isPending, isTrue);
  });
}
