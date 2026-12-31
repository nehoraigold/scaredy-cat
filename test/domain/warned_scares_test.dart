import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import '../fakes/scare_at.dart';

JumpScareSchedule _scheduleAt(List<int> times) =>
    JumpScareSchedule(times.map((time) => scareAt(seconds(time))));

const _millisecond = Duration(milliseconds: 1);

void main() {
  test('none has warned nothing, so a scare at 0:00:00 is due', () {
    final result = WarnedScares.none.check(
      _scheduleAt([0]),
      position: Duration.zero,
      lead: Duration.zero,
    );

    expect(result.due?.time, Duration.zero);
  });

  test('check warns about a scare its lead ahead, and moves through', () {
    final result = WarnedScares.none.check(
      _scheduleAt([60]),
      position: seconds(57),
      lead: seconds(3),
    );

    expect(result.due?.time, seconds(60));
    expect(result.next.through, seconds(60));
  });

  test('AC-13: two scares in one window report the latest, once', () {
    final schedule = _scheduleAt([30, 32]);
    final first = WarnedScares.none.check(
      schedule,
      position: seconds(29),
      lead: seconds(3),
    );
    final later = first.next.check(
      schedule,
      position: seconds(31),
      lead: seconds(3),
    );

    expect(first.due?.time, seconds(32));
    expect(later.due, isNull);
  });

  test('AC-40: a scare exactly at position + lead is included, 1 ms later '
      'is not', () {
    final atEdge = WarnedScares.none.check(
      JumpScareSchedule([scareAt(seconds(13))]),
      position: seconds(10),
      lead: seconds(3),
    );
    final pastEdge = WarnedScares.none.check(
      JumpScareSchedule([scareAt(seconds(13) + _millisecond)]),
      position: seconds(10),
      lead: seconds(3),
    );

    expect(atEdge.due, isNotNull);
    expect(pastEdge.due, isNull);
  });

  test('a check never moves through back when the lead is lowered', () {
    final warned = WarnedScares.none
        .check(_scheduleAt([]), position: seconds(5), lead: seconds(10))
        .next
        .check(_scheduleAt([]), position: seconds(6), lead: Duration.zero)
        .next;

    expect(warned.through, seconds(15));
  });

  test('movedForwardTo never moves through back', () {
    final warned = WarnedScares.none.movedForwardTo(seconds(30));

    expect(warned.through, seconds(30));
    expect(warned.movedForwardTo(seconds(20)).through, seconds(30));
  });

  test('#448 AC-25: movedBackTo never leaves through before position', () {
    final warned = WarnedScares.none.movedForwardTo(seconds(29));

    expect(
      warned.movedBackTo(seconds(31), lead: seconds(3)).through,
      seconds(31),
    );
    expect(
      warned
          .withNotifications({seconds(90)})
          .movedBackTo(seconds(31), lead: seconds(3))
          .through,
      seconds(31),
    );
  });

  test('movedBackTo limits through to position + lead', () {
    final warned = WarnedScares.none.movedForwardTo(seconds(55));

    expect(
      warned.movedBackTo(seconds(20), lead: seconds(5)).through,
      seconds(25),
    );
    expect(
      warned.movedBackTo(seconds(52), lead: seconds(5)).through,
      seconds(55),
    );
  });

  group('timesUntilWarnings', () {
    test('AC-24: L = 5 s, scares at 30 s and 60 s, at 0 s', () {
      final times = WarnedScares.none.timesUntilWarnings(
        _scheduleAt([60, 30]),
        elapsed: Duration.zero,
        lead: seconds(5),
      );

      expect(times, [seconds(25), seconds(55)]);
    });

    test('AC-27: a scare already warned about is not listed', () {
      final warned = WarnedScares.none.movedForwardTo(seconds(30));

      final times = warned.timesUntilWarnings(
        _scheduleAt([30, 60]),
        elapsed: seconds(27),
        lead: seconds(3),
      );

      expect(times, [seconds(30)]);
    });

    test('AC-39: an empty schedule lists nothing', () {
      expect(
        WarnedScares.none.timesUntilWarnings(
          JumpScareSchedule.empty,
          elapsed: Duration.zero,
          lead: seconds(3),
        ),
        isEmpty,
      );
    });
  });
}
