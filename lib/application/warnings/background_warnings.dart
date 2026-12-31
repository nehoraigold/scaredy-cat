import 'dart:async';

import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/warnings/warning_handover.dart';
import 'package:scaredy_cat/application/warnings/warning_playback.dart';
import 'package:scaredy_cat/domain/device/app_use.dart';
import 'package:scaredy_cat/domain/playback/movie_start.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_plan.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_scheduler.dart';

/// Keeps background warnings pending exactly while the app is not in use and
/// the movie is playing. Each scare has one warner: one whose notification
/// is really pending is left to it, and the app warns about every other.
class BackgroundWarnings {
  BackgroundWarnings({
    required this._playback,
    required this._scheduler,
    required this._appUse,
    this._now = DateTime.now,
  }) {
    _playback.addListener(_update);
    _appUse.onChanged = _update;
  }

  final WarningPlayback _playback;
  final BackgroundWarningScheduler _scheduler;
  final AppUse _appUse;
  final DateTime Function() _now;

  /// Null while no warnings are scheduled.
  WarningHandover? _handover;
  bool _isDisposed = false;

  bool get _shouldSchedule =>
      !_appUse.isInUse && _playback.status == PlaybackStatus.playing;

  // Playback notifies every second, so this acts only when warnings should
  // start, stop, or move because the viewer moved playback or changed the
  // lead time or the scare filter.
  void _update() {
    if (!_shouldSchedule) return _cancel();
    final now = _now();
    final next = WarningHandover(
      start: MovieStart.of(_playback.exactElapsed, now: now),
      leadTime: _playback.leadTime,
      scareFilter: _playback.scareFilter,
    );
    if (_handover?.matches(next) ?? false) return;
    _replaceHandover(next, now: now);
    unawaited(_schedule(next, now: now));
  }

  // The app keeps warning until the scheduler answers: the answer can wait
  // behind a permission prompt, and can be that nothing is pending.
  Future<void> _schedule(WarningHandover next, {required DateTime now}) async {
    final timesUntil = _playback.warned.timesUntilWarnings(
      _playback.warningSchedule,
      elapsed: now.difference(next.start),
      lead: next.leadTime,
    );
    final pending = await _scheduler.scheduleAt(
      BackgroundWarningPlan.times(timesUntil, now: now),
    );
    // Once replaced, its warnings are cancelled, so the answer is out of date.
    if (!identical(next, _handover) || pending.isEmpty) return;
    next.warningTimes = pending;
    _playback.leaveToNotifications({
      ..._playback.warned.byNotification,
      ...next.scareTimes,
    });
  }

  void _cancel() {
    if (_handover == null) return;
    _replaceHandover(null, now: _now());
    _scheduler.cancelAll();
  }

  // The app takes back the scares whose notification hasn't fired. That makes
  // playback notify, so the handover is replaced first: the nested _update
  // then finds nothing to do.
  void _replaceHandover(WarningHandover? next, {required DateTime now}) {
    final unfired = _handover?.unfiredAt(now) ?? const {};
    _handover = next;
    if (unfired.isEmpty) return;
    _playback.leaveToNotifications(
      _playback.warned.byNotification.difference(unfired),
    );
  }

  /// Cancels nothing: closing the app must leave a playing movie's warnings
  /// pending.
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _handover = null;
    _playback.removeListener(_update);
    _appUse.dispose();
  }
}
