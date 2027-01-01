import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/due_jump_scare.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import '../fakes/scare_at.dart';

const _millisecond = Duration(milliseconds: 1);
final _scareAt10 = JumpScareSchedule([scareAt(seconds(10))]);

void main() {
  for (final lead in [Duration.zero, seconds(3)]) {
    ({Duration? due, bool hasSkipped}) findAt(Duration position) {
      final found = DueJumpScare.find(
        _scareAt10,
        after: Duration.zero,
        upTo: position + lead,
        position: position,
      );
      return (due: found.due?.time, hasSkipped: found.hasSkipped);
    }

    group('#544 AC-28: with a lead of ${lead.inSeconds} s,', () {
      test('a scare exactly lateLimit past is due and not skipped', () {
        expect(findAt(seconds(10) + DueJumpScare.lateLimit), (
          due: seconds(10),
          hasSkipped: false,
        ));
      });

      test('a scare 1 ms later than that is skipped and not due', () {
        expect(findAt(seconds(10) + DueJumpScare.lateLimit + _millisecond), (
          due: null,
          hasSkipped: true,
        ));
      });

      test('no scare in the window is no skip', () {
        expect(findAt(seconds(5)), (due: null, hasSkipped: false));
      });
    });
  }

  test('#544 AC-28: a late warning that still comes before the scare is no '
      'skip', () {
    final found = DueJumpScare.find(
      _scareAt10,
      after: Duration.zero,
      upTo: seconds(18),
      position: seconds(8),
    );

    expect(found.due?.time, seconds(10));
    expect(found.hasSkipped, isFalse);
  });

  test('#544 AC-29: a late scare is skipped even when a later one in the '
      'window still warns', () {
    final found = DueJumpScare.find(
      JumpScareSchedule([scareAt(seconds(10)), scareAt(seconds(20))]),
      after: Duration.zero,
      upTo: seconds(20),
      position: seconds(20),
    );

    expect(found.due?.time, seconds(20));
    expect(found.hasSkipped, isTrue);
  });

  test('#544 AC-30: a late scare left to a notification is no skip', () {
    final check = WarnedScares.none
        .withNotifications({seconds(10)})
        .check(_scareAt10, position: seconds(30), lead: Duration.zero);

    expect(check.hasSkipped, isFalse);
  });

  test('#544 AC-30: a late scare the filter hides is no skip', () {
    final schedule = ScareFilter.majorOnly.applyTo(
      JumpScareSchedule([scareOfTypeAt(seconds(10), JumpScareType.minor)]),
    );

    final check = WarnedScares.none.check(
      schedule,
      position: seconds(30),
      lead: Duration.zero,
    );

    expect(check.hasSkipped, isFalse);
  });

  test('#544 AC-30: a skipped scare is found only once', () {
    final first = WarnedScares.none.check(
      _scareAt10,
      position: seconds(30),
      lead: Duration.zero,
    );
    final second = first.next.check(
      _scareAt10,
      position: seconds(31),
      lead: Duration.zero,
    );

    expect(first.hasSkipped, isTrue);
    expect(second.hasSkipped, isFalse);
  });
}
