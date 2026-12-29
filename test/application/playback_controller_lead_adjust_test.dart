import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

PlaybackRig _rig(List<int> scareSeconds, {required int lead}) =>
    PlaybackRig(movieWithScaresAt('A', scareSeconds.map(seconds).toList()))
      ..leadTime.value = seconds(lead);

void main() {
  test('AC-19: moving forward into a lead window warns at once, and nothing '
      'skipped ever fires', () {
    final rig = _rig([20, 30, 100], lead: 5)..playThrough([seconds(10)]);

    rig.controller.adjustBy(seconds(17));
    expect(rig.warnedTimes, [seconds(30)]);

    rig.clock
      ..emitTick()
      ..tickAt(seconds(40));
    expect(rig.warnedTimes, [seconds(30)]);
  });

  test('AC-20: moving forward past an already warned scare does not warn '
      'twice', () {
    final rig = _rig([30, 100], lead: 5)..playThrough([seconds(25)]);
    expect(rig.warnedTimes, [seconds(30)]);

    rig.controller.adjustBy(seconds(2));
    rig.clock.emitTick();

    expect(rig.warnedTimes, [seconds(30)]);
  });

  test('AC-21: moving back warns nothing at once, then again when the '
      'warning point is reached', () {
    final rig = _rig([30, 100], lead: 5)
      ..playThrough([seconds(25), seconds(50)]);
    expect(rig.warnedTimes, [seconds(30)]);

    rig.controller.adjustBy(seconds(-30));
    rig.clock
      ..emitTick()
      ..tickAt(seconds(24));
    expect(rig.warnedTimes, [seconds(30)]);

    rig.clock.tickAt(seconds(25));
    expect(rig.warnedTimes, [seconds(30), seconds(30)]);
  });

  test('AC-22: with L = 0, moving forward and back set the boundary to the '
      'new position', () {
    final rig = _rig([20, 40], lead: 0)..playThrough([seconds(10)]);

    rig.controller.adjustBy(seconds(10));
    expect(rig.controller.warned.through, seconds(20));
    expect(rig.alert.warned, isEmpty);

    rig.controller.adjustBy(seconds(-5));
    expect(rig.controller.warned.through, seconds(15));
  });

  test('AC-23: moving forward to exactly the warning point warns once', () {
    final rig = _rig([30, 100], lead: 5)..playThrough([seconds(10)]);

    rig.controller.adjustBy(seconds(15));
    rig.clock
      ..emitTick()
      ..tickAt(seconds(26));

    expect(rig.warnedTimes, [seconds(30)]);
  });
}
