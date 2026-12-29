import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/app_visibility.dart';
import 'package:scaredy_cat/domain/background_warning_plan.dart';
import 'package:scaredy_cat/domain/background_warning_scheduler.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';

/// Keeps background warnings pending exactly while the app is hidden and the
/// movie is playing. With the app on screen nothing is pending, so each scare
/// gets one warning: the in-app one.
class BackgroundWarnings {
  BackgroundWarnings({
    required this._playback,
    required this._scheduler,
    required this._visibility,
    this._now = DateTime.now,
  }) {
    // Clears anything an earlier process left pending.
    _scheduler.cancelAll();
    _playback.addListener(_update);
    _visibility.onChanged = _update;
  }

  /// A smaller shift of the movie's start is the playback and wall clocks
  /// drifting apart, not a seek, and is below a notification's precision.
  static const seekTolerance = Duration(seconds: 1);

  final PlaybackController _playback;
  final BackgroundWarningScheduler _scheduler;
  final AppVisibility _visibility;
  final DateTime Function() _now;

  /// When the movie started by the wall clock, for the pending warnings.
  /// Null while none are pending.
  DateTime? _scheduledStart;
  Duration? _scheduledLead;
  ScareFilter? _scheduledFilter;
  bool _isDisposed = false;

  bool get _shouldSchedule =>
      !_visibility.isVisible && _playback.status == PlaybackStatus.playing;

  // Playback notifies every second, so this acts only when warnings should
  // start, stop, or move because the viewer moved playback or changed the
  // lead time or the scare filter.
  void _update() {
    if (!_shouldSchedule) return _cancel();
    final now = _now();
    final elapsed = _playback.exactElapsed;
    final start = now.subtract(elapsed);
    final lead = _playback.leadTime;
    final filter = _playback.scareFilter;
    if (_isScheduledFrom(start) && _isScheduledWith(lead, filter)) return;
    _scheduledStart = start;
    _scheduledLead = lead;
    _scheduledFilter = filter;
    final timesUntil = _playback.warned.timesUntilWarnings(
      _playback.warningSchedule,
      elapsed: elapsed,
      lead: lead,
    );
    _scheduler.scheduleAt(BackgroundWarningPlan.times(timesUntil, now: now));
  }

  bool _isScheduledFrom(DateTime start) {
    final scheduledStart = _scheduledStart;
    if (scheduledStart == null) return false;
    return start.difference(scheduledStart).abs() < seekTolerance;
  }

  bool _isScheduledWith(Duration lead, ScareFilter filter) =>
      lead == _scheduledLead && filter == _scheduledFilter;

  void _cancel() {
    if (_scheduledStart == null) return;
    _scheduledStart = null;
    _scheduler.cancelAll();
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _playback.removeListener(_update);
    _visibility.dispose();
    _scheduler.cancelAll();
  }
}
