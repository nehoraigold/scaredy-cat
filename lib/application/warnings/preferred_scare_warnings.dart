import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/warnings/scare_warnings.dart';
import 'package:scaredy_cat/application/warnings/skipped_warning_check.dart';
import 'package:scaredy_cat/domain/haptics/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// Warns [leadTime] before each scare that [scareFilter] lets through,
/// reading both preferences at every check so a change in Settings applies
/// at once.
class PreferredScareWarnings implements ScareWarnings {
  PreferredScareWarnings({
    required this._alert,
    required this._leadTime,
    required this._scareFilter,
    required this._skippedWarnings,
  });

  final JumpScareAlert _alert;
  final ValueListenable<Duration> _leadTime;
  final ValueListenable<ScareFilter> _scareFilter;
  final SkippedWarningCheck _skippedWarnings;

  WarnedScares _warned = WarnedScares.none;

  @override
  Duration get leadTime => _leadTime.value;

  @override
  ScareFilter get scareFilter => _scareFilter.value;

  @override
  WarnedScares get warned => _warned;

  @override
  bool warnDueAt(Duration position, JumpScareSchedule schedule) {
    final check = _warned.check(schedule, position: position, lead: leadTime);
    _warned = check.next;
    if (check.due case final due?) _alert.warn(due);
    _skippedWarnings.afterCheck(
      hasSkipped: check.hasSkipped,
      hasNotifications: _warned.byNotification.isNotEmpty,
    );
    return check.due != null;
  }

  @override
  void movedForwardTo(Duration position) =>
      _warned = _warned.movedForwardTo(position);

  @override
  void movedBackTo(Duration position) =>
      _warned = _warned.movedBackTo(position, lead: leadTime);

  @override
  void leaveToNotifications(Set<Duration> scareTimes) =>
      _warned = _warned.withNotifications(scareTimes);

  @override
  void restore(WarnedScares warned) => _warned = warned;

  @override
  void reset() => _warned = WarnedScares.none;

  @override
  void addListener(VoidCallback listener) {
    _leadTime.addListener(listener);
    _scareFilter.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    _leadTime.removeListener(listener);
    _scareFilter.removeListener(listener);
  }
}
