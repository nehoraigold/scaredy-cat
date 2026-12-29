import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

PlaybackRig _rig(List<int> scareSeconds, {required int lead}) =>
    PlaybackRig(movieWithScaresAt('A', scareSeconds.map(seconds).toList()))
      ..leadTime.value = seconds(lead);

void main() {
  test('AC-15: raising the lead past a scare 8 s ahead warns at once', () {
    final rig = _rig([60], lead: 3)..playThrough([seconds(52)]);
    expect(rig.alert.warned, isEmpty);

    rig.leadTime.value = seconds(10);
    rig.clock.emitTick();

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('AC-16: lowering the lead after a warning gives no second one', () {
    final rig = _rig([60], lead: 10)..playThrough([seconds(55)]);
    expect(rig.warnedTimes, [seconds(60)]);

    rig.leadTime.value = Duration.zero;
    rig.clock
      ..tickAt(seconds(59))
      ..tickAt(seconds(60))
      ..tickAt(seconds(61));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('AC-17: lowering the lead before a warning moves it later', () {
    final rig = _rig([60], lead: 10)..playThrough([seconds(45)]);

    rig.leadTime.value = seconds(3);
    rig.clock.tickAt(seconds(56));
    expect(rig.alert.warned, isEmpty);
    rig.clock.tickAt(seconds(57));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('AC-18: a lead change notifies listeners', () {
    final rig = _rig([60], lead: 3);
    final before = rig.notifications;

    rig.leadTime.value = seconds(5);

    expect(rig.notifications, before + 1);
    expect(rig.controller.leadTime, seconds(5));
  });

  test('AC-43: rapid lead changes give no repeated warnings', () {
    final rig = _rig([60], lead: 3)..playThrough([seconds(50)]);

    for (final lead in [10, 0, 5]) {
      rig.leadTime.value = seconds(lead);
      rig.clock.emitTick();
    }
    rig.clock
      ..tickAt(seconds(55))
      ..tickAt(seconds(60));

    expect(rig.warnedTimes, [seconds(60)]);
  });

  test('the controller stops listening to the lead when disposed', () {
    final rig = _rig([60], lead: 3);

    rig.controller.dispose();

    // A disposed ChangeNotifier throws if it is told to notify.
    expect(() => rig.leadTime.value = seconds(5), returnsNormally);
  });
}
