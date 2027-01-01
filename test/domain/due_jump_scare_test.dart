import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/warnings/due_jump_scare.dart';

import '../fakes/scare_at.dart';

final _scareAt10 = JumpScareSchedule([scareAt(seconds(10))]);

Duration? _foundAt(JumpScareSchedule schedule, Duration upTo) =>
    DueJumpScare.find(
      schedule,
      after: Duration.zero,
      upTo: upTo,
      position: upTo,
    ).due?.time;

void main() {
  test('AC-6: a scare 5 s in the past gets no warning', () {
    expect(_foundAt(_scareAt10, seconds(15)), isNull);
  });

  test('AC-6: a scare exactly lateLimit in the past is returned', () {
    expect(DueJumpScare.lateLimit, seconds(1));
    expect(_foundAt(_scareAt10, seconds(11)), seconds(10));
  });

  test('AC-6: a scare 1 ms past lateLimit gets no warning', () {
    final upTo = seconds(11) + const Duration(milliseconds: 1);

    expect(_foundAt(_scareAt10, upTo), isNull);
  });

  test('a scare reached on time is returned', () {
    expect(_foundAt(_scareAt10, seconds(10)), seconds(10));
  });

  test('a scare at or before after, or still ahead, is not returned', () {
    expect(
      DueJumpScare.find(
        _scareAt10,
        after: seconds(10),
        upTo: seconds(11),
        position: seconds(11),
      ).due,
      isNull,
    );
    expect(_foundAt(_scareAt10, seconds(9)), isNull);
  });

  test('of several scares crossed, only the latest is returned', () {
    final schedule = JumpScareSchedule([
      scareAt(seconds(5)),
      scareAt(const Duration(milliseconds: 5500)),
    ]);

    expect(_foundAt(schedule, seconds(6)), const Duration(milliseconds: 5500));
  });

  test('an empty schedule returns nothing', () {
    expect(_foundAt(JumpScareSchedule.empty, seconds(60)), isNull);
  });

  group('AC-45 (#72): lateLimit counts from the scare', () {
    test('a late warning that still comes before the scare is returned', () {
      final due = DueJumpScare.find(
        _scareAt10,
        after: Duration.zero,
        upTo: seconds(18),
        position: seconds(8),
      ).due;

      expect(due?.time, seconds(10));
    });

    test('a scare more than 1 s before position is dropped', () {
      final due = DueJumpScare.find(
        _scareAt10,
        after: Duration.zero,
        upTo: seconds(21),
        position: const Duration(milliseconds: 11001),
      ).due;

      expect(due, isNull);
    });
  });
}
