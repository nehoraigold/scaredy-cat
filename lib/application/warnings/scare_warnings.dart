import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// Warns once before each jump scare of the current session.
/// Notifies its listeners when the lead time or the scare filter changes.
abstract interface class ScareWarnings implements Listenable {
  Duration get leadTime;

  /// Which scares warn. The caller applies it to the schedule it passes in.
  ScareFilter get scareFilter;

  WarnedScares get warned;

  /// Warns about the scare due at [position] in [schedule], if any.
  /// Returns whether it warned.
  bool warnDueAt(Duration position, JumpScareSchedule schedule);

  /// Scares at or before [position] never warn.
  void movedForwardTo(Duration position);

  /// Scares whose warning point is after [position] warn again.
  void movedBackTo(Duration position);

  /// Notifications warn, or have warned, about the scares at exactly these
  /// times, so the app doesn't. Replaces the earlier set.
  void leaveToNotifications(Set<Duration> scareTimes);

  /// Continues from what an earlier run of the app warned about.
  void restore(WarnedScares warned);

  /// Forgets every warning, for a new session.
  void reset();
}
