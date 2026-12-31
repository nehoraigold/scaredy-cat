import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/scare_at.dart';
import 'one_warner_rig.dart';

void main() {
  test('#419 AC-28: a longer lead while away reschedules only the scares that '
      'have not fired', () async {
    final rig = await OneWarnerRig.leftAt(seconds(82));
    rig.suspendUntil(seconds(95));

    rig.leadTime.value = seconds(30);
    await pumpEventQueue();

    expect(rig.scheduler.scheduled, hasLength(2));
    expect(rig.scheduler.pending, [rig.wallClock.current.add(seconds(75))]);
    rig.tickThrough([seconds(96), scareA, seconds(170), scareB]);
    expect(rig.alerted, isEmpty);
  });

  test('#419 AC-29: a longer lead that puts a scare within reach warns in '
      'the app', () async {
    final rig = await OneWarnerRig.leftAt(seconds(60));
    rig.tickAt(seconds(75));

    rig.leadTime.value = seconds(30);
    await pumpEventQueue();
    expect(rig.pending, [scareB]);
    rig.tickThrough([seconds(76), scareA]);

    expect(rig.alerted, [scareA]);
  });

  test(
    '#419 AC-29: a filter change while away replaces what is pending',
    () async {
      final rig = OneWarnerRig(
        movie: movieWithTypedScares({
          100: JumpScareType.minor,
          200: JumpScareType.major,
        }),
      )..playTo(seconds(30));
      await rig.leave();

      rig.scareFilter.value = ScareFilter.majorOnly;
      await pumpEventQueue();
      expect(rig.pending, [scareB]);

      rig.scareFilter.value = ScareFilter.all;
      await pumpEventQueue();
      expect(rig.pending, [scareA, scareB]);

      rig.tickThrough([warningA, scareA, warningB, scareB]);
      expect(rig.alerted, isEmpty);
    },
  );

  test('#419 AC-29: moving forward while away reschedules the rest', () async {
    final rig = await OneWarnerRig.leftAt(seconds(30));

    rig.playback.adjustBy(seconds(30));
    await pumpEventQueue();

    expect(rig.scheduler.scheduled, hasLength(2));
    expect(rig.pending, [scareA, scareB]);
    rig.tickThrough([warningA, scareA, warningB]);
    expect(rig.alerted, isEmpty);
  });

  test('#419 AC-29: moving into the lead of a pending scare warns in the app '
      'at once', () async {
    final rig = await OneWarnerRig.leftAt(seconds(63));

    rig.playback.adjustBy(seconds(30));
    await pumpEventQueue();

    expect(rig.alerted, [scareA]);
    expect(rig.pending, [scareB]);
    rig.tickThrough([seconds(94), scareA]);
    expect(rig.alerted, [scareA]);
  });

  test('#419 AC-29: moving back while away schedules a fired scare '
      'again', () async {
    final rig = await OneWarnerRig.leftAt(seconds(82));
    rig.suspendUntil(seconds(95));

    rig.playback.adjustBy(seconds(-15));
    await pumpEventQueue();

    expect(rig.pending, [scareA, scareB]);
    rig.tickThrough([warningA, scareA]);
    expect(rig.alerted, isEmpty);
  });
}
