import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

const _millisecond = Duration(milliseconds: 1);

PlaybackRig _rig(List<int> scareSeconds, {required int lead}) =>
    PlaybackRig(movieWithScaresAt('A', scareSeconds.map(seconds).toList()))
      ..leadTime.value = seconds(lead);

PlaybackPhase _phaseOf(PlaybackRig rig) =>
    PlaybackPhase.of(rig.controller.status, rig.controller.countdown);

void main() {
  test('AC-9: L = 3 s warns once at the first tick at or after 57 s', () {
    final rig = _rig([60], lead: 3)
      ..playThrough([seconds(56), seconds(57) - _millisecond]);
    expect(rig.alert.warned, isEmpty);

    rig.clock
      ..tickAt(seconds(57))
      ..tickAt(seconds(58))
      ..tickAt(seconds(60))
      ..tickAt(seconds(61));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('AC-10: L = 0 warns at the scare, as before', () {
    final rig = _rig([60], lead: 0)..playThrough([seconds(59)]);
    expect(rig.alert.warned, isEmpty);

    rig.clock.tickAt(seconds(60));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  for (final lead in [5, 10]) {
    test('AC-11: L = $lead s warns $lead s before the scare', () {
      final rig = _rig([60], lead: lead)
        ..playThrough([seconds(60 - lead) - _millisecond]);
      expect(rig.alert.warned, isEmpty);

      rig.clock.tickAt(seconds(60 - lead));

      expect(rig.warnedTimes, [seconds(60)]);
    });
  }

  test('AC-12: a scare earlier than the lead warns on the first tick', () {
    final rig = _rig([4], lead: 10)..playThrough([Duration.zero]);

    expect(rig.warnedTimes, [seconds(4)]);
  });

  test('AC-14: a warned scare never warns again on later ticks, a pause '
      'and resume, or a lead change', () {
    final rig = _rig([60], lead: 3)..playThrough([seconds(57), seconds(58)]);
    rig.controller.pause();
    rig.controller.start();
    rig.leadTime.value = seconds(10);
    rig.clock
      ..tickAt(seconds(59))
      ..tickAt(seconds(60));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('AC-29: the countdown runs to the scare, not its warning', () {
    final rig = _rig([60], lead: 10)..playThrough([seconds(49)]);
    final phaseBefore = _phaseOf(rig);

    rig.clock.tickAt(seconds(50));
    expect(rig.controller.countdown?.remaining, seconds(10));
    expect(_phaseOf(rig), phaseBefore);

    rig.clock.tickAt(seconds(60) - _millisecond);
    expect(rig.controller.countdown?.remaining, seconds(1));
    expect(rig.controller.nextJumpScare?.time, seconds(60));
  });

  test('AC-41: the phase moves to no more warnings only after the last '
      'scare, not at its warning', () {
    final rig = _rig([60], lead: 10)..playThrough([seconds(50)]);
    expect(rig.warnedTimes, [seconds(60)]);
    expect(_phaseOf(rig), isNot(PlaybackPhase.noMoreWarnings));

    rig.clock.tickAt(seconds(60));

    expect(_phaseOf(rig), PlaybackPhase.noMoreWarnings);
  });

  test('AC-42: pausing at the warning point, then resuming, warns once', () {
    final rig = _rig([60], lead: 3)..playThrough([seconds(57)]);
    rig.controller.pause();
    rig.clock.emitTick();
    rig.controller.start();
    rig.clock
      ..tickAt(seconds(58))
      ..tickAt(seconds(60));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('AC-42: pausing at the scare, then resuming, does not repeat', () {
    final rig = _rig([60, 90], lead: 3)
      ..playThrough([seconds(57), seconds(60)]);
    rig.controller.pause();
    rig.clock.emitTick();
    rig.controller.start();
    rig.clock.tickAt(seconds(61));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('AC-44: a new session warns from the start with the current lead', () {
    final rig = _rig([4], lead: 10)..playThrough([Duration.zero]);
    rig.selection.value = movieWithScaresAt('B', [seconds(4)]);

    rig.playThrough([Duration.zero]);

    expect(rig.warnedTimes, [seconds(4), seconds(4)]);
  });

  test('AC-46: waking past the warning point but before the scare warns '
      'at once', () {
    final rig = _rig([60], lead: 10)..playThrough([seconds(30)]);

    rig.clock.tickAt(seconds(58));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('AC-46: waking more than 1 s past the scare does not warn', () {
    final rig = _rig([60, 300], lead: 10)..playThrough([seconds(30)]);

    rig.clock.tickAt(seconds(61) + _millisecond);

    expect(rig.alert.warned, isEmpty);
  });
}
