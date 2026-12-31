import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';

import '../fakes/scare_at.dart';

const _instant = Duration(microseconds: 1);

JumpScareSchedule _scheduleOf(List<int> scares) =>
    JumpScareSchedule([for (final second in scares) scareAt(seconds(second))]);

void main() {
  final schedule = _scheduleOf([60, 30, 90, 60]);
  for (final (name, elapsed, count) in [
    ('at 0', Duration.zero, 4),
    ('just before the first', seconds(30) - _instant, 4),
    ('exactly at the first', seconds(30), 3),
    ('exactly at two at once', seconds(60), 1),
    ('exactly at the last', seconds(90), 0),
  ]) {
    test('#405 AC-3: $name, $count scares are after', () {
      expect(schedule.countAfter(elapsed), count);
    });
  }

  test('#405 AC-3: an empty schedule has none after', () {
    expect(JumpScareSchedule.empty.countAfter(-_instant), 0);
    expect(JumpScareSchedule.empty.countAfter(Duration.zero), 0);
  });

  test('#405 AC-3: a scare at 0:00 is after the time before the start, not '
      'after 0:00', () {
    final coldOpen = _scheduleOf([0]);

    expect(coldOpen.countAfter(-_instant), 1);
    expect(coldOpen.countAfter(Duration.zero), 0);
  });
}
