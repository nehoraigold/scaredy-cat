import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import '../fakes/scare_at.dart';

final _schedule = JumpScareSchedule([
  scareAt(seconds(30)),
  scareAt(seconds(60)),
]);

WarnedScares _leaving(List<int> scareSeconds) =>
    WarnedScares.none.withNotifications(scareSeconds.map(seconds).toSet());

void main() {
  test('none leaves nothing to notifications', () {
    expect(WarnedScares.none.byNotification, isEmpty);
  });

  test('withNotifications replaces the set and keeps through', () {
    final warned = WarnedScares.none
        .movedForwardTo(seconds(10))
        .withNotifications({seconds(30)})
        .withNotifications({seconds(60)});

    expect(warned.byNotification, {seconds(60)});
    expect(warned.through, seconds(10));
  });

  group('#419 AC-33: byNotification', () {
    test('check skips its scares and still moves through', () {
      final result = _leaving([30])
          .check(_schedule, position: seconds(25), lead: seconds(5));

      expect(result.due, isNull);
      expect(result.next.through, seconds(30));
      expect(result.next.byNotification, {seconds(30)});
    });

    test('timesUntilWarnings leaves its scares out', () {
      final times = _leaving(
        [30],
      ).timesUntilWarnings(_schedule, elapsed: Duration.zero, lead: seconds(5));

      expect(times, [seconds(55)]);
    });

    test('movedForwardTo keeps it', () {
      final warned = _leaving([30, 60]).movedForwardTo(seconds(40));

      expect(warned.byNotification, {seconds(30), seconds(60)});
    });

    test('movedBackTo drops only scares later than position + lead', () {
      final warned = _leaving([29, 30, 31])
          .movedBackTo(seconds(25), lead: seconds(5));

      expect(warned.byNotification, {seconds(29), seconds(30)});
    });
  });
}
