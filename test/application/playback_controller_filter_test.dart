import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

const _minor = JumpScareType.minor;
const _major = JumpScareType.major;
const _unknown = JumpScareType.unknown;

PlaybackRig _rig(
  Map<int, JumpScareType> types, {
  ScareFilter filter = ScareFilter.majorOnly,
}) => PlaybackRig(movieWithTypedScares(types))
  ..leadTime.value = seconds(3)
  ..scareFilter.value = filter;

PlaybackPhase _phase(PlaybackRig rig) =>
    PlaybackPhase.of(rig.controller.status, rig.controller.countdown);

void main() {
  test('AC-8: Major only skips the minor warning and keeps the major', () {
    final rig = _rig({60: _minor, 120: _major})
      ..playThrough([seconds(57), seconds(58), seconds(60)]);
    expect(rig.alert.warned, isEmpty);

    rig.clock.tickAt(seconds(117));

    expect(rig.warnedTimes, [seconds(120)]);
  });

  test('AC-8: All scares warns for both', () {
    final rig = _rig({60: _minor, 120: _major}, filter: ScareFilter.all)
      ..playThrough([seconds(57), seconds(117)]);

    expect(rig.warnedTimes, [seconds(60), seconds(120)]);
  });

  test('AC-9: under Major only an unknown scare warns and counts down', () {
    final rig = _rig({60: _unknown})..playThrough([seconds(10)]);
    expect(rig.controller.nextJumpScare?.time, seconds(60));

    rig.clock.tickAt(seconds(57));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('AC-10: countdown and nextJumpScare skip minor scares', () {
    final rig = _rig({30: _minor, 60: _major, 70: _minor})
      ..playThrough([seconds(10)]);

    expect(rig.controller.nextJumpScare?.time, seconds(60));
    expect(rig.controller.countdown?.remaining, seconds(50));
    expect(rig.controller.warningSchedule.inTimeOrder, hasLength(1));
  });

  test('AC-11: only minor scares left means no more warnings', () {
    final rig = _rig({30: _major, 60: _minor, 90: _minor})
      ..playThrough([seconds(40)]);

    expect(rig.controller.countdown, isNull);
    expect(_phase(rig), PlaybackPhase.noMoreWarnings);
  });

  test('AC-11: the movie still finishes at its last scare of any type', () {
    // A runtime shorter than the scares makes the last scare the end.
    final rig =
        PlaybackRig(
            movieWithTypedScares({30: _major, 90: _minor}, runtime: seconds(1)),
          )
          ..scareFilter.value = ScareFilter.majorOnly
          ..playThrough([seconds(89)]);
    expect(rig.controller.status, PlaybackStatus.playing);

    rig.clock.tickAt(seconds(90));

    expect(rig.controller.status, PlaybackStatus.finished);
  });

  test('a filter change notifies listeners and reports the filter', () {
    final rig = _rig({60: _minor}, filter: ScareFilter.all);
    final before = rig.notifications;

    rig.scareFilter.value = ScareFilter.majorOnly;

    expect(rig.notifications, before + 1);
    expect(rig.controller.scareFilter, ScareFilter.majorOnly);
  });

  test('the controller stops listening to the filter when disposed', () {
    final rig = _rig({60: _minor});

    rig.controller.dispose();

    expect(() => rig.scareFilter.value = ScareFilter.all, returnsNormally);
  });
}
