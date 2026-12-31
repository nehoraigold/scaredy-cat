import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

const _minor = JumpScareType.minor;
const _major = JumpScareType.major;

/// Lead 3 s, a minor scare at 60 s and a major one at 120 s.
PlaybackRig _rig(ScareFilter filter) =>
    PlaybackRig(movieWithTypedScares({60: _minor, 120: _major}))
      ..leadTime.value = seconds(3)
      ..scareFilter.value = filter;

void main() {
  test('AC-12: switching to All scares mid-movie warns for minor scares', () {
    final rig = _rig(ScareFilter.majorOnly)..playThrough([seconds(50)]);

    rig.scareFilter.value = ScareFilter.all;
    rig.clock.tickAt(seconds(57));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('AC-12: switching to Major only mid-movie skips minor scares', () {
    final rig = _rig(ScareFilter.all)..playThrough([seconds(50)]);

    rig.scareFilter.value = ScareFilter.majorOnly;
    rig.clock
      ..tickAt(seconds(57))
      ..tickAt(seconds(117));

    expect(rig.warnedTimes, [seconds(120)]);
  });

  test('AC-12: a minor scare already in the lead window gets no warning '
      'after switching to All scares, but the countdown shows it', () {
    final rig = _rig(ScareFilter.majorOnly)..playThrough([seconds(58)]);

    rig.scareFilter.value = ScareFilter.all;
    rig.clock.tickAt(seconds(59));

    expect(rig.alert.warned, isEmpty);
    expect(rig.controller.nextJumpScare?.time, seconds(60));
  });

  test('AC-12: switching to Major only just before a minor warning '
      'stops it and moves the countdown on', () {
    final rig = _rig(ScareFilter.all)..playThrough([seconds(56)]);
    expect(rig.controller.nextJumpScare?.time, seconds(60));

    rig.scareFilter.value = ScareFilter.majorOnly;
    rig.clock.tickAt(seconds(57));

    expect(rig.alert.warned, isEmpty);
    expect(rig.controller.nextJumpScare?.time, seconds(120));
  });

  test('AC-13: a change at time 0, before starting, applies from start', () {
    final rig = _rig(ScareFilter.all)
      ..scareFilter.value = ScareFilter.majorOnly
      ..playThrough([Duration.zero, seconds(57), seconds(117)]);

    expect(rig.warnedTimes, [seconds(120)]);
  });

  test('AC-13: a change exactly at the warning time applies to it', () {
    final skipped = _rig(ScareFilter.all)..playThrough([seconds(56)]);
    skipped.scareFilter.value = ScareFilter.majorOnly;
    skipped.clock.tickAt(seconds(57));

    final warned = _rig(ScareFilter.majorOnly)..playThrough([seconds(56)]);
    warned.scareFilter.value = ScareFilter.all;
    warned.clock.tickAt(seconds(57));

    expect(skipped.alert.warned, isEmpty);
    expect(warned.warnedTimes, [seconds(60)]);
  });

  test('AC-13: a change while paused gives no warning on resume for '
      'skipped scares', () {
    final rig = _rig(ScareFilter.all)..playThrough([seconds(50)]);
    rig.controller.pause();

    rig.scareFilter.value = ScareFilter.majorOnly;
    rig.controller.start();
    rig.clock
      ..tickAt(seconds(57))
      ..tickAt(seconds(60));

    expect(rig.alert.warned, isEmpty);
  });

  test('AC-13: progress and adjusting still use every scare', () {
    final rig = PlaybackRig(movieWithTypedScares({30: _major, 90: _minor}))
      ..scareFilter.value = ScareFilter.majorOnly
      ..playThrough([seconds(45)]);

    expect(rig.controller.progress, 0.5);
    rig.controller.adjustBy(seconds(30));

    expect(rig.controller.elapsed, seconds(75));
    expect(rig.controller.canMoveForward, isTrue);
  });
}
