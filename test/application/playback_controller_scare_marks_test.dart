import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/playback/scare_mark.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

const _major = ScareMark(position: 0.25, type: JumpScareType.major);
const _minor = ScareMark(position: 0.5, type: JumpScareType.minor);
const _unknown = ScareMark(position: 0.75, type: JumpScareType.unknown);

/// 1:40 long: a major scare at 0:25, a minor one at 0:50 and an unknown one
/// at 1:15.
PlaybackRig _rig() => PlaybackRig(
  movieWithTypedScares({
    25: JumpScareType.major,
    50: JumpScareType.minor,
    75: JumpScareType.unknown,
  }, runtime: seconds(100)),
);

/// [count] scares are ahead, which is none exactly when there's no next one.
void _expectAhead(PlaybackRig rig, int count) {
  expect(rig.controller.jumpScaresAhead, count);
  expect(rig.controller.nextJumpScare == null, count == 0);
}

void main() {
  test(
    '#405 AC-5: every scare is marked, and passing them changes nothing',
    () {
      final rig = _rig();
      expect(rig.controller.scareMarks, [_major, _minor, _unknown]);

      rig.controller.start();
      for (final second in [0, 25, 60, 80, 100]) {
        rig.clock.tickAt(seconds(second));

        expect(rig.controller.scareMarks, [_major, _minor, _unknown]);
      }
    },
  );

  test('#405 AC-5: Major only marks no minor scare, and keeps the unknown', () {
    final rig = _rig()..scareFilter.value = ScareFilter.majorOnly;

    expect(rig.controller.scareMarks, [_major, _unknown]);
  });

  test("#405 AC-5: another movie brings only that movie's marks", () {
    final rig = _rig()..playThrough([seconds(30)]);

    rig.selection.value = movieWithTypedScares({
      10: JumpScareType.minor,
    }, runtime: seconds(20));

    expect(rig.controller.scareMarks, [_minor]);
    _expectAhead(rig, 1);
  });

  test('#405 AC-6: a scare at 0:00 is ahead until the first tick', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [Duration.zero, seconds(9)]))
      ..controller.start();
    _expectAhead(rig, 2);

    rig.clock.tickAt(Duration.zero);

    _expectAhead(rig, 1);
  });

  test('#405 AC-6: a scare is ahead until playback reaches it', () {
    final rig = _rig()..controller.start();

    for (final (second, ahead) in [
      (24, 3),
      (25, 2),
      (26, 2),
      (74, 1),
      (75, 0),
      (76, 0),
      (100, 0),
    ]) {
      rig.clock.tickAt(seconds(second));

      _expectAhead(rig, ahead);
    }
  });

  test('#405 AC-6: paused exactly at a scare, it is no longer ahead', () {
    final rig = _rig()
      ..playThrough([seconds(25)])
      ..controller.pause();

    _expectAhead(rig, 2);
  });

  test('#405 AC-6: a scare that has warned is ahead until it comes', () {
    final rig = _rig()
      ..leadTime.value = seconds(3)
      ..playThrough([seconds(21), seconds(23)]);
    expect(rig.warnedTimes, [seconds(25)]);

    _expectAhead(rig, 3);
  });

  test('#405 AC-6: moving over a scare drops it, and back counts it again', () {
    final rig = _rig()..playThrough([seconds(20)]);

    rig.controller.adjustBy(seconds(15));
    _expectAhead(rig, 2);

    rig.controller.adjustBy(seconds(-15));
    _expectAhead(rig, 3);
  });

  test('#405 AC-6: under Major only a minor scare is never ahead', () {
    final rig = _rig()
      ..scareFilter.value = ScareFilter.majorOnly
      ..controller.start();

    for (final (second, ahead) in [(0, 2), (30, 1), (50, 1), (75, 0)]) {
      rig.clock.tickAt(seconds(second));

      _expectAhead(rig, ahead);
    }
  });
}
