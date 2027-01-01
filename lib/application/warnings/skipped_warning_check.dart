import 'package:scaredy_cat/domain/device/app_use.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning_reporter.dart';

/// Decides whether a warning skipped for being late was unexpected, and
/// reports it if so.
class SkippedWarningCheck {
  SkippedWarningCheck({required this._appUse, required this._reporter})
    : _wasAway = !_appUse.isInUse {
    _appUse.onChanged = _noteAway;
  }

  final AppUse _appUse;
  final MissedWarningReporter _reporter;

  /// Whether the app was away at any time since the last check.
  bool _wasAway;

  /// Call it after every check for due scares, because it also remembers
  /// whether the app was away since the last one. [hasNotifications] is
  /// whether notifications took over any scare this session: without them, a
  /// scare that passes while the app is away is expected to get no warning.
  void afterCheck({required bool hasSkipped, required bool hasNotifications}) {
    final wasAway = _wasAway;
    _wasAway = !_appUse.isInUse;
    if (!hasSkipped) return;
    if (!wasAway) return _reporter.report(MissedWarning.whileInUse);
    if (hasNotifications) _reporter.report(MissedWarning.whileAway);
  }

  void _noteAway() {
    if (!_appUse.isInUse) _wasAway = true;
  }

  void dispose() => _appUse.dispose();
}
