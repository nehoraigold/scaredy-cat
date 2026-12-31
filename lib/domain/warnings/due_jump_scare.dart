import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';

/// Decides which jump scare, if any, one check of playback warns about.
abstract final class DueJumpScare {
  /// A scare further in the past than this gets no vibration, because a
  /// warning that comes after the scare is a false cue (for example once the
  /// device wakes from sleep). It counts from the scare, not its warning: a
  /// late warning that still comes before the scare is useful.
  static const lateLimit = Duration(seconds: 1);

  /// The `after` of a check before any other, so a jump scare at 0:00:00
  /// fires on the very first tick.
  static const beforeStart = Duration(microseconds: -1);

  /// The latest scare with `after < time <= upTo`, or null when there is
  /// none or it is more than [lateLimit] before [position].
  static JumpScare? find(
    JumpScareSchedule schedule, {
    required Duration after,
    required Duration upTo,
    required Duration position,
  }) {
    final due = schedule.dueBetween(after: after, upTo: upTo);
    if (due.isEmpty || position - due.last.time > lateLimit) return null;
    return due.last;
  }
}
