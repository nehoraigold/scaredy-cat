import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'scare_warnings_rig.dart';

const _millisecond = Duration(milliseconds: 1);

void main() {
  test('AC-13: a scare at 0 warns at position 0', () {
    final rig = ScareWarningsRig([0]);

    expect(rig.warnAt(Duration.zero), isTrue);
  });

  test('AC-13: a scare exactly at position + lead warns', () {
    final rig = ScareWarningsRig([10], lead: 3);

    expect(rig.warnAt(seconds(7)), isTrue);
  });

  test('AC-13: a scare 1 ms past position + lead does not warn', () {
    final rig = ScareWarningsRig([10], lead: 3);

    expect(rig.warnAt(seconds(7) - _millisecond), isFalse);
  });

  test('AC-14: each call warns about at most one scare, in time order, '
      'without repeats', () {
    final rig = ScareWarningsRig([10, 12], lead: 5);

    expect(rig.warnAt(seconds(5)), isTrue);
    expect(rig.warnAt(seconds(6)), isFalse);
    expect(rig.warnAt(seconds(7)), isTrue);
    expect(rig.warnAt(seconds(8)), isFalse);

    expect(rig.warnedTimes, [seconds(10), seconds(12)]);
  });

  test('AC-14: one call that crosses two scares warns once', () {
    final rig = ScareWarningsRig([10, 12], lead: 5);

    expect(rig.warnAt(seconds(7)), isTrue);
    expect(rig.warnAt(seconds(8)), isFalse);

    expect(rig.alert.warned, hasLength(1));
  });

  test('AC-15: a scare past the late limit does not warn', () {
    final rig = ScareWarningsRig([10]);

    expect(rig.warnAt(seconds(12)), isFalse);
    expect(rig.alert.warned, isEmpty);
  });

  test('AC-16: moving back to a point still covered leaves warned alone', () {
    final rig = ScareWarningsRig([10], lead: 5)..warnAt(seconds(5));
    final before = rig.warnings.warned;

    rig.warnings.movedBackTo(seconds(6));

    expect(rig.warnings.warned, same(before));
  });

  test('AC-16: moving forward behind through leaves warned alone', () {
    final rig = ScareWarningsRig([10], lead: 5)..warnAt(seconds(5));
    final before = rig.warnings.warned;

    rig.warnings.movedForwardTo(seconds(8));

    expect(rig.warnings.warned, same(before));
  });

  test('AC-17: rapid moves warn once per back-move across the warning '
      'point, never twice at one position', () {
    final rig = ScareWarningsRig([10])
      ..warnAt(seconds(10))
      ..warnAt(seconds(10));

    rig.warnings.movedBackTo(seconds(5));
    rig
      ..warnAt(seconds(5))
      ..warnings.movedForwardTo(seconds(8))
      ..warnAt(seconds(10))
      ..warnAt(seconds(10))
      ..warnings.movedBackTo(seconds(9))
      ..warnAt(seconds(10));

    expect(rig.warnedTimes, [seconds(10), seconds(10), seconds(10)]);
  });
}
