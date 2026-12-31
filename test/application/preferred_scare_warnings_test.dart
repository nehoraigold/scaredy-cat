import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import '../fakes/scare_at.dart';
import 'scare_warnings_rig.dart';

void main() {
  test('AC-3: lead 0 warns once for a scare at its time', () {
    final rig = ScareWarningsRig([10]);

    expect(rig.warnAt(seconds(10)), isTrue);
    expect(rig.warnedTimes, [seconds(10)]);
  });

  test('AC-4: lead 5 s warns at 5 s for a scare at 10 s, not at 4 s', () {
    final rig = ScareWarningsRig([10], lead: 5);

    expect(rig.warnAt(seconds(4)), isFalse);
    expect(rig.warnAt(seconds(5)), isTrue);
    expect(rig.warnedTimes, [seconds(10)]);
  });

  test('AC-5: a warned scare does not warn again', () {
    final rig = ScareWarningsRig([10])..warnAt(seconds(10));

    expect(rig.warnAt(seconds(10)), isFalse);
    expect(rig.warnAt(seconds(11)), isFalse);
    expect(rig.warnedTimes, [seconds(10)]);
  });

  test('AC-6: nothing due returns false and records nothing', () {
    final rig = ScareWarningsRig([10]);

    expect(rig.warnAt(seconds(3)), isFalse);
    expect(rig.alert.warned, isEmpty);
  });

  test('AC-7: moving back before the warning point warns again', () {
    final rig = ScareWarningsRig([10], lead: 2)..warnAt(seconds(8));

    rig.warnings.movedBackTo(seconds(5));

    expect(rig.warnAt(seconds(8)), isTrue);
    expect(rig.warnedTimes, [seconds(10), seconds(10)]);
  });

  test('AC-8: moving forward past scares skips their warnings', () {
    final rig = ScareWarningsRig([10, 20]);

    rig.warnings.movedForwardTo(seconds(25));

    expect(rig.warnAt(seconds(25)), isFalse);
    expect(rig.alert.warned, isEmpty);
  });

  test('AC-9: reset forgets every warning', () {
    final rig = ScareWarningsRig([10])..warnAt(seconds(10));

    rig.warnings.reset();

    expect(rig.warnings.warned.through, WarnedScares.none.through);
    expect(rig.warnAt(seconds(10)), isTrue);
  });

  test('AC-10: lead changes notify listeners until they are removed', () {
    final rig = ScareWarningsRig([10]);
    var notified = 0;
    void listener() => notified++;
    rig.warnings.addListener(listener);

    rig.leadTime.value = seconds(3);
    rig.warnings.removeListener(listener);
    rig.leadTime.value = seconds(5);

    expect(notified, 1);
  });

  test('AC-10: the lead is read at each call', () {
    final rig = ScareWarningsRig([10]);
    expect(rig.warnAt(seconds(5)), isFalse);

    rig.leadTime.value = seconds(5);

    expect(rig.warnAt(seconds(5)), isTrue);
  });

  test('AC-11: leadTime and warned report the current state', () {
    final rig = ScareWarningsRig([10], lead: 3);
    expect(rig.warnings.leadTime, seconds(3));

    rig.warnAt(seconds(4));
    expect(rig.warnings.warned.through, seconds(7));

    rig.leadTime.value = seconds(5);
    expect(rig.warnings.leadTime, seconds(5));
  });

  test('AC-12: an empty schedule never warns', () {
    final rig = ScareWarningsRig([]);

    for (final at in [0, 10, 3600]) {
      expect(rig.warnAt(seconds(at)), isFalse);
    }
    expect(rig.alert.warned, isEmpty);
  });
}
