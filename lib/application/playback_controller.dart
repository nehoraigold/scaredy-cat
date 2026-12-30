import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:scaredy_cat/application/playback_session.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/application/scare_warnings.dart';
import 'package:scaredy_cat/application/session_playback.dart';
import 'package:scaredy_cat/application/warning_playback.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

/// Plays the selected movie, owns its clock, and decides when to warn.
class PlaybackController extends ChangeNotifier
    implements WarningPlayback, SessionPlayback {
  PlaybackController({
    required this._selection,
    required this._clock,
    required this._warnings,
  }) {
    _selection.addListener(_onSelectionChanged);
    _warnings.addListener(notifyListeners);
    _ticks = _clock.ticks.listen(_onTick);
    _onSelectionChanged();
  }

  final ValueListenable<Movie?> _selection;
  final PlaybackClock _clock;
  final ScareWarnings _warnings;
  late final StreamSubscription<Duration> _ticks;

  Movie? _movie;
  PlaybackSession _session = PlaybackSession.of(null);

  @override
  Movie? get movie => _movie;

  /// Whole seconds, for display. Timing uses [exactElapsed].
  Duration get elapsed => Duration(seconds: _clock.elapsed.inSeconds);
  @override
  Duration get exactElapsed => _clock.elapsed;
  bool get isPlaying => _clock.isRunning;
  bool get hasStarted => _session.hasStarted;
  @override
  Duration get leadTime => _warnings.leadTime;
  @override
  ScareFilter get scareFilter => _warnings.scareFilter;

  /// The scares that warn. Finishing, adjusting and progress use every scare.
  @override
  JumpScareSchedule get warningSchedule =>
      scareFilter.applyTo(_session.timeline.schedule);
  @override
  WarnedScares get warned => _warnings.warned;

  @override
  PlaybackStatus get status => _session.statusWhile(isPlaying: isPlaying);

  JumpScare? get nextJumpScare => _session.nextIn(warningSchedule);
  ScareCountdown? get countdown => switch (nextJumpScare) {
    final next? => ScareCountdown.until(next.time, elapsed: _clock.elapsed),
    null => null,
  };

  /// Whole seconds, like [elapsed], so the bar moves with the elapsed display.
  double get progress => _session.timeline.progressSpan.at(elapsed);

  void start() {
    if (_movie == null || _clock.isRunning || _session.isFinished) return;
    _clock.start();
    _session.markStarted();
    notifyListeners();
  }

  void pause() {
    if (!_clock.isRunning) return;
    _clock.pause();
    notifyListeners();
  }

  void toggle() => isPlaying ? pause() : start();

  // Whole seconds, so a button's state matches the time on screen.
  bool get canMoveBack => _session.canMoveBack(elapsed);
  bool get canMoveForward => _session.canMoveForward(elapsed);

  /// Moves playback by [offset] if allowed, clamped to the range, keeping
  /// [isPlaying]; landing on the movie's end finishes it.
  void adjustBy(Duration offset) {
    if (!(offset.isNegative ? canMoveBack : canMoveForward)) return;
    final target = _session.timeline.range.shift(_clock.elapsed, offset);
    _clock.seekTo(target);
    _session.checkUntil(target);
    offset.isNegative
        ? _warnings.movedBackTo(target)
        : _warnings.movedForwardTo(target);
    _finishIfOver(target);
    // Before the check, so a scare whose notification this move cancels is
    // the app's again and warns at once if it's within the lead.
    notifyListeners();
    if (_warnings.warnDueAt(target, warningSchedule)) notifyListeners();
  }

  @override
  void leaveToNotifications(Set<Duration> scareTimes) {
    _warnings.leaveToNotifications(scareTimes);
    notifyListeners();
  }

  // Null means no movie has been watched yet, or the session ended. A new
  // selection comes only from Watch Movie, which has already asked before
  // replacing a running session.
  void _onSelectionChanged() {
    final movie = _selection.value;
    if (identical(movie, _movie)) return;
    _movie = movie;
    _session = PlaybackSession.of(movie);
    _clock.reset();
    _warnings.reset();
    notifyListeners();
  }

  // Alerts come before finishing, so a scare at the very end still warns.
  void _onTick(Duration _) {
    if (_session.isFinished) return;
    final now = _clock.elapsed;
    final secondChanged = _session.checkUntil(now);
    final warned = _warnings.warnDueAt(now, warningSchedule);
    _finishIfOver(now);
    if (warned || secondChanged || _session.isFinished) notifyListeners();
  }

  void _finishIfOver(Duration position) {
    if (_session.finishIfOver(position)) _clock.pause();
  }

  @override
  void dispose() {
    _selection.removeListener(_onSelectionChanged);
    _warnings.removeListener(notifyListeners);
    unawaited(_ticks.cancel());
    unawaited(_clock.dispose());
    super.dispose();
  }
}
