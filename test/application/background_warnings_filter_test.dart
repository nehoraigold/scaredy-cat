import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';

import '../fakes/scare_at.dart';
import 'background_warnings_rig.dart';

/// Lead 0, a major scare at 30 s, a minor one at 60 s and an unknown one at
/// 90 s, playing and hidden at 0 s.
BackgroundWarningsRig _hiddenRig(ScareFilter filter) {
  final rig = BackgroundWarningsRig.forMovie(
    movieWithTypedScares({
      30: JumpScareType.major,
      60: JumpScareType.minor,
      90: JumpScareType.unknown,
    }),
  );
  rig.playback.scareFilter.value = filter;
  rig.playback.controller.start();
  rig.visibility.hide();
  return rig;
}

void main() {
  test('AC-15: Major only schedules only major and unknown scares', () {
    final rig = _hiddenRig(ScareFilter.majorOnly);

    expect(rig.scheduler.pending, rig.momentsOf([seconds(30), seconds(90)]));
  });

  test('AC-16: switching to Major only while hidden replaces the schedule', () {
    final rig = _hiddenRig(ScareFilter.all);
    expect(rig.scheduler.pending, hasLength(3));

    rig.playback.scareFilter.value = ScareFilter.majorOnly;

    expect(rig.scheduler.scheduled, hasLength(2));
    expect(rig.scheduler.pending, rig.momentsOf([seconds(30), seconds(90)]));
  });

  test('AC-16: switching back to All scares reschedules the minor one', () {
    final rig = _hiddenRig(ScareFilter.majorOnly);

    rig.playback.scareFilter.value = ScareFilter.all;

    expect(rig.scheduler.scheduled, hasLength(2));
    expect(
      rig.scheduler.pending,
      rig.momentsOf([seconds(30), seconds(60), seconds(90)]),
    );
  });

  test('AC-16: no filter change means no extra reschedule', () {
    final rig = _hiddenRig(ScareFilter.majorOnly);

    rig.playback.scareFilter.value = ScareFilter.majorOnly;
    for (var second = 1; second <= 20; second++) {
      rig.tickAt(seconds(second));
    }

    expect(rig.scheduler.scheduled, hasLength(1));
  });
}
