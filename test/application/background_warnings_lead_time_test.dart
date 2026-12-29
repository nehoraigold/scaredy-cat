import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

import '../fakes/scare_at.dart';
import 'background_warnings_rig.dart';

BackgroundWarningsRig _rig(List<int> scareSeconds, {required int lead}) {
  final rig = BackgroundWarningsRig(scareSeconds.map(seconds).toList());
  rig.playback.leadTime = seconds(lead);
  return rig;
}

void main() {
  test('AC-24: L = 5 s schedules each warning 5 s before its scare', () {
    final rig = _rig([30, 60], lead: 5);
    rig.playback.play();
    rig.visibility.hide();

    expect(rig.scheduler.pending, [
      rig.now.add(seconds(25)),
      rig.now.add(seconds(55)),
    ]);
  });

  test('AC-25: a lead change while hidden replaces the pending warnings', () {
    final rig = _rig([30, 60], lead: 3);
    rig.playback.play();
    rig.tickAt(seconds(5));
    rig.visibility.hide();

    rig.playback.leadTime = seconds(10);

    expect(rig.scheduler.scheduled, hasLength(2));
    expect(rig.scheduler.pending, [
      rig.now.add(seconds(15)),
      rig.now.add(seconds(45)),
    ]);
  });

  test('AC-26: a warning whose time has passed is not scheduled', () {
    final rig = _rig([30, 60], lead: 3);
    rig.playback.play();
    rig.tickAt(seconds(25));
    rig.visibility.hide();

    rig.playback.leadTime = seconds(10);

    expect(rig.scheduler.pending, [rig.now.add(seconds(25))]);
  });

  test('AC-27: a scare the app already warned about is not scheduled', () {
    final rig = _rig([30, 60], lead: 5);
    rig.playback.play();
    rig.tickAt(seconds(26));
    // In the app, the 30 s scare warned at 25 s, so warned runs to 26 + 5.
    rig.playback.warned = WarnedScares.none.movedForwardTo(seconds(31));

    rig.visibility.hide();

    expect(rig.scheduler.pending, [rig.now.add(seconds(29))]);
  });

  test('AC-28: an unchanged lead does not reschedule', () {
    final rig = _rig([30, 60, 300], lead: 5);
    rig.playback.play();
    rig.visibility.hide();

    rig.playback.leadTime = seconds(5);
    for (var second = 1; second <= 20; second++) {
      rig.tickAt(seconds(second));
    }

    expect(rig.scheduler.scheduled, hasLength(1));
  });
}
