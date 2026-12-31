import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/warnings/scare_warnings.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// Records each call in order and answers what the test sets.
class RecordingScareWarnings extends ChangeNotifier implements ScareWarnings {
  final List<String> calls = [];

  /// The schedule of the latest [warnDueAt] call.
  JumpScareSchedule? lastSchedule;

  /// What [warnDueAt] returns.
  bool warnsNext = false;

  /// Called on each [warnDueAt], so a test can look at other state then.
  VoidCallback? onWarnDueAt;

  @override
  Duration leadTime = Duration.zero;

  @override
  ScareFilter scareFilter = ScareFilter.all;

  @override
  WarnedScares warned = WarnedScares.none;

  bool get isListenedTo => hasListeners;

  /// Notifies listeners as a lead change would.
  void changeLead() => notifyListeners();

  @override
  bool warnDueAt(Duration position, JumpScareSchedule schedule) {
    calls.add('warnDueAt $position');
    lastSchedule = schedule;
    onWarnDueAt?.call();
    return warnsNext;
  }

  @override
  void movedForwardTo(Duration position) =>
      calls.add('movedForwardTo $position');

  @override
  void movedBackTo(Duration position) => calls.add('movedBackTo $position');

  @override
  void leaveToNotifications(Set<Duration> scareTimes) =>
      calls.add('leaveToNotifications ${scareTimes.join(', ')}');

  @override
  void restore(WarnedScares warned) {
    calls.add('restore');
    this.warned = warned;
  }

  @override
  void reset() => calls.add('reset');
}
