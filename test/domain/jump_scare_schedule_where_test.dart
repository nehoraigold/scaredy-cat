import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';

import '../fakes/scare_at.dart';

List<Duration> _times(JumpScareSchedule schedule) =>
    schedule.inTimeOrder.map((scare) => scare.time).toList();

void main() {
  final schedule = JumpScareSchedule([
    scareAt(seconds(30)),
    scareAt(seconds(5)),
    scareAt(seconds(20)),
    scareAt(seconds(10)),
  ]);

  bool afterTen(JumpScare scare) => scare.time > seconds(10);

  test('AC-7: where keeps time order', () {
    expect(_times(schedule.where(afterTen)), [seconds(20), seconds(30)]);
  });

  test('AC-7: where leaves the original schedule unchanged', () {
    schedule.where(afterTen);

    expect(_times(schedule), [
      seconds(5),
      seconds(10),
      seconds(20),
      seconds(30),
    ]);
  });

  test('AC-7: a test that matches nothing gives an empty schedule', () {
    final none = schedule.where((_) => false);

    expect(none.inTimeOrder, isEmpty);
    expect(none.nextAfter(Duration.zero), isNull);
    expect(none.end, Duration.zero);
  });

  test('AC-7: a test that matches everything gives the same contents', () {
    expect(_times(schedule.where((_) => true)), _times(schedule));
  });

  test('AC-7: the filtered list cannot be modified', () {
    final scares = schedule.where(afterTen).inTimeOrder;

    expect(() => scares.add(scareAt(seconds(1))), throwsUnsupportedError);
  });
}
