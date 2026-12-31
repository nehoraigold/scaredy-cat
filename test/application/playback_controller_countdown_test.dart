import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

final _twoScares = movieWithScaresAt('Two', [seconds(30), seconds(60)]);

Duration? _remaining(PlaybackRig rig) => rig.controller.countdown?.remaining;

void main() {
  test('AC-2: at a scare the countdown moves on to the following one', () {
    final rig = PlaybackRig(_twoScares)..playThrough([seconds(29)]);
    expect(_remaining(rig), seconds(1));

    rig.clock.tickAt(seconds(30));

    expect(rig.warnedTimes, [seconds(30)]);
    expect(_remaining(rig), seconds(30));
  });

  test('AC-4: past the last scare, or with no scares, there is none', () {
    final rig = PlaybackRig(_twoScares)..playThrough([seconds(61)]);
    expect(rig.controller.countdown, isNull);

    final quiet = PlaybackRig(movieWithScaresAt('Quiet', const []));
    expect(quiet.controller.countdown, isNull);
    quiet.playThrough([seconds(5)]);
    expect(quiet.controller.countdown, isNull);
  });

  test('AC-14: one notification per second, not per 250 ms tick', () {
    final rig = PlaybackRig(_twoScares)..controller.start();
    final before = rig.notifications;

    for (final millis in [250, 500, 750]) {
      rig.clock.tickAt(Duration(milliseconds: 10000 + millis));
      expect(_remaining(rig), seconds(20));
    }
    rig.clock.tickAt(seconds(11));

    expect(_remaining(rig), seconds(19));
    expect(rig.notifications, before + 2, reason: 'seconds 10 and 11');
  });

  test('AC-15: a scare at 0:00:00 before start counts down from 0', () {
    final rig = PlaybackRig(movieWithScaresAt('Cold open', [Duration.zero]));

    expect(_remaining(rig), Duration.zero);
    expect(rig.controller.countdown?.isImminent, isTrue);
  });

  test('AC-16: several scares in one tick target the first still ahead', () {
    final movie = movieWithScaresAt('Busy', [
      seconds(5),
      seconds(6),
      seconds(7),
      seconds(40),
    ]);
    final rig = PlaybackRig(movie)..playThrough([seconds(8)]);

    expect(_remaining(rig), seconds(32));
  });

  test('AC-17: pausing on a scare fires once and targets the next one', () {
    final rig = PlaybackRig(_twoScares)..playThrough([seconds(30)]);

    rig.controller.pause();
    rig.clock.emitTick();
    expect(_remaining(rig), seconds(30));

    rig.controller.start();
    rig.clock.tickAt(seconds(30));

    expect(rig.warnedTimes, [seconds(30)]);
    expect(_remaining(rig), seconds(30));
  });

  test('AC-18: rapid toggling keeps countdown and progress on the clock', () {
    final rig = PlaybackRig(_twoScares)..playThrough([seconds(15)]);

    for (var i = 0; i < 10; i++) {
      rig.controller.toggle();
      rig.clock.tickAt(seconds(15 + i));
      final elapsed = rig.clock.elapsed;
      final expected = ScareCountdown.until(seconds(30), elapsed: elapsed);
      expect(_remaining(rig), expected.remaining);
      expect(rig.controller.progress, elapsed.inSeconds / 60);
    }
  });

  test('#105: progress follows whole elapsed seconds to the last scare', () {
    final rig = PlaybackRig(_twoScares)
      ..playThrough([const Duration(milliseconds: 15900)]);
    expect(rig.controller.progress, 0.25);

    rig.clock.tickAt(seconds(90));
    expect(rig.controller.progress, 1.0);
  });
}
