import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';

/// Decides which jump scare, if any, one check of playback warns about, and
/// whether it came too late for one.
abstract final class DueJumpScare {
  /// A scare further in the past than this gets no vibration, because a
  /// warning that comes after the scare is a false cue (for example once the
  /// device wakes from sleep). It counts from the scare, not its warning: a
  /// late warning that still comes before the scare is useful.
  static const lateLimit = Duration(seconds: 1);

  /// The `after` of a check before any other, so a jump scare at 0:00:00
  /// fires on the very first tick.
  static const beforeStart = Duration(microseconds: -1);

  /// Of the scares with `after < time <= upTo`, due is the latest, or null
  /// when there is none or it is more than [lateLimit] before [position].
  /// hasSkipped is whether the earliest is that late, even if a later one is
  /// due.
  static ({JumpScare? due, bool hasSkipped}) find(
    JumpScareSchedule schedule, {
    required Duration after,
    required Duration upTo,
    required Duration position,
  }) {
    bool isTooLate(JumpScare scare) => position - scare.time > lateLimit;
    final crossed = schedule.dueBetween(after: after, upTo: upTo);
    if (crossed.isEmpty) return (due: null, hasSkipped: false);
    return (
      due: isTooLate(crossed.last) ? null : crossed.last,
      hasSkipped: isTooLate(crossed.first),
    );
  }
}
