import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/scare_warnings.dart';
import 'package:scaredy_cat/domain/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

/// Warns [leadTime] before each scare, reading the lead at every check so a
/// change in Settings applies at once.
class LeadTimeScareWarnings implements ScareWarnings {
  LeadTimeScareWarnings({required this._alert, required this._leadTime});

  final JumpScareAlert _alert;
  final ValueListenable<Duration> _leadTime;

  WarnedScares _warned = WarnedScares.none;

  @override
  Duration get leadTime => _leadTime.value;

  @override
  WarnedScares get warned => _warned;

  @override
  bool warnDueAt(Duration position, JumpScareSchedule schedule) {
    final check = _warned.check(schedule, position: position, lead: leadTime);
    _warned = check.next;
    if (check.due case final due?) _alert.warn(due);
    return check.due != null;
  }

  @override
  void movedForwardTo(Duration position) =>
      _warned = _warned.movedForwardTo(position);

  @override
  void movedBackTo(Duration position) =>
      _warned = _warned.movedBackTo(position, lead: leadTime);

  @override
  void reset() => _warned = WarnedScares.none;

  @override
  void addListener(VoidCallback listener) => _leadTime.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _leadTime.removeListener(listener);
}
