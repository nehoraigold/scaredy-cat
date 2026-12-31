import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';

import '../fakes/scare_at.dart';

void main() {
  test('E-8: end is the last scare time, whatever the input order', () {
    final schedule = JumpScareSchedule(
      [seconds(90), seconds(10), seconds(45)].map(scareAt),
    );

    expect(schedule.end, seconds(90));
  });

  test('E-8: end is zero when there are no scares', () {
    expect(JumpScareSchedule.empty.end, Duration.zero);
  });
}
