import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';

import '../fakes/scare_at.dart';

List<Duration> _times(List<JumpScare> scares) =>
    scares.map((scare) => scare.time).toList();

void main() {
  test('AC-4: sorts jump scares supplied out of order', () {
    final schedule = JumpScareSchedule([
      scareAt(seconds(30)),
      scareAt(seconds(5)),
      scareAt(seconds(10)),
    ]);

    final due = schedule.dueBetween(after: Duration.zero, upTo: seconds(60));

    expect(_times(due), [seconds(5), seconds(10), seconds(30)]);
    expect(schedule.nextAfter(Duration.zero)?.time, seconds(5));
  });

  test('AC-5: after is exclusive and upTo is inclusive', () {
    final schedule = JumpScareSchedule([scareAt(seconds(5))]);

    expect(schedule.dueBetween(after: seconds(5), upTo: seconds(10)), isEmpty);
    expect(_times(schedule.dueBetween(after: seconds(4), upTo: seconds(5))), [
      seconds(5),
    ]);
  });

  test('AC-6: a jump scare at 0:00:00 is due just before the start', () {
    final schedule = JumpScareSchedule([scareAt(Duration.zero)]);

    final due = schedule.dueBetween(
      after: const Duration(microseconds: -1),
      upTo: Duration.zero,
    );

    expect(_times(due), [Duration.zero]);
  });

  test('AC-7: nextAfter finds the first later scare or null', () {
    final schedule = JumpScareSchedule([
      scareAt(seconds(5)),
      scareAt(seconds(10)),
    ]);

    expect(schedule.nextAfter(seconds(5))?.time, seconds(10));
    expect(schedule.nextAfter(seconds(10)), isNull);
    expect(schedule.nextAfter(seconds(99)), isNull);
  });

  test('AC-8: an empty schedule has nothing due and nothing next', () {
    for (final schedule in [
      JumpScareSchedule.empty,
      JumpScareSchedule(const []),
    ]) {
      expect(
        schedule.dueBetween(after: Duration.zero, upTo: seconds(99)),
        isEmpty,
      );
      expect(schedule.nextAfter(Duration.zero), isNull);
    }
  });

  test('AC-18: inTimeOrder lists unsorted scares ascending by time', () {
    final schedule = JumpScareSchedule([
      scareAt(seconds(65)),
      scareAt(Duration.zero),
      scareAt(seconds(5)),
    ]);

    expect(_times(schedule.inTimeOrder), [
      Duration.zero,
      seconds(5),
      seconds(65),
    ]);
  });

  test('E-3: the last scare sorts last even when listed first', () {
    final schedule = JumpScareSchedule([
      scareAt(seconds(90)),
      scareAt(seconds(5)),
    ]);

    expect(schedule.inTimeOrder.last.time, seconds(90));
  });

  test('AC-19: inTimeOrder cannot be modified', () {
    final scares = JumpScareSchedule([scareAt(seconds(5))]).inTimeOrder;

    expect(() => scares.add(scareAt(seconds(1))), throwsUnsupportedError);
    expect(scares.removeLast, throwsUnsupportedError);
  });

  test('AC-20: an empty schedule lists no scares', () {
    expect(JumpScareSchedule.empty.inTimeOrder, isEmpty);
    expect(JumpScareSchedule(const []).inTimeOrder, isEmpty);
  });

  test('AC-9: mutating the source list does not change the schedule', () {
    final source = [scareAt(seconds(5))];
    final schedule = JumpScareSchedule(source);

    source
      ..clear()
      ..add(scareAt(seconds(1)));

    expect(schedule.nextAfter(Duration.zero)?.time, seconds(5));
  });
}
