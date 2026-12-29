import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/application/scare_warnings.dart';
import 'package:scaredy_cat/domain/due_jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_timeline.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

/// Plays the selected movie, owns its clock, and decides when to warn.
class PlaybackController extends ChangeNotifier {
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
  MovieTimeline _timeline = MovieTimeline.empty;
  Duration _checkedUntil = DueJumpScare.beforeStart;
  bool _hasStarted = false;
  bool _isFinished = false;

  /// Whole seconds, for display. Timing uses [exactElapsed].
  Duration get elapsed => Duration(seconds: _clock.elapsed.inSeconds);
  Duration get exactElapsed => _clock.elapsed;
  bool get isPlaying => _clock.isRunning;
  bool get hasStarted => _hasStarted;
  Duration get leadTime => _warnings.leadTime;
  ScareFilter get scareFilter => _warnings.scareFilter;

  /// The scares that warn. Finishing, adjusting and progress use every scare.
  JumpScareSchedule get warningSchedule =>
      scareFilter.applyTo(_timeline.schedule);
  WarnedScares get warned => _warnings.warned;

  PlaybackStatus get status {
    if (_isFinished) return PlaybackStatus.finished;
    if (!_hasStarted) return PlaybackStatus.notStarted;
    return isPlaying ? PlaybackStatus.playing : PlaybackStatus.paused;
  }

  JumpScare? get nextJumpScare => warningSchedule.nextAfter(_checkedUntil);
  ScareCountdown? get countdown => switch (nextJumpScare) {
    final next? => ScareCountdown.until(next.time, elapsed: _clock.elapsed),
    null => null,
  };

  /// Whole seconds, like [elapsed], so the bar moves with the elapsed display.
  double get progress => _timeline.progressSpan.at(elapsed);

  void start() {
    if (_movie == null || _clock.isRunning || _isFinished) return;
    _clock.start();
    _hasStarted = true;
    notifyListeners();
  }

  void pause() {
    if (!_clock.isRunning) return;
    _clock.pause();
    notifyListeners();
  }

  void toggle() => isPlaying ? pause() : start();

  // Whole seconds, so a button's state matches the time on screen.
  bool get canMoveBack => _canAdjust && _timeline.range.canMoveBack(elapsed);
  bool get canMoveForward =>
      _canAdjust && _timeline.range.canMoveForward(elapsed);
  bool get _canAdjust => _hasStarted && !_isFinished;

  /// Moves playback by [offset] if allowed, clamped to the range, keeping
  /// [isPlaying]; landing on the movie's end finishes it.
  void adjustBy(Duration offset) {
    if (!(offset.isNegative ? canMoveBack : canMoveForward)) return;
    final target = _timeline.range.shift(_clock.elapsed, offset);
    _clock.seekTo(target);
    _checkedUntil = target;
    offset.isNegative
        ? _warnings.movedBackTo(target)
        : _warnings.movedForwardTo(target);
    _warnings.warnDueAt(target, warningSchedule);
    _finishIfOver(target);
    notifyListeners();
  }

  // Null means no movie has been watched yet, or the session ended. A new
  // selection comes only from Watch Movie, which has already asked before
  // replacing a running session.
  void _onSelectionChanged() {
    final movie = _selection.value;
    if (identical(movie, _movie)) return;
    _movie = movie;
    _timeline = movie == null ? MovieTimeline.empty : MovieTimeline.of(movie);
    _resetSession();
    notifyListeners();
  }

  void _resetSession() {
    _clock.reset();
    _checkedUntil = DueJumpScare.beforeStart;
    _warnings.reset();
    _hasStarted = false;
    _isFinished = false;
  }

  // Alerts come before finishing, so a scare at the very end still warns.
  void _onTick(Duration _) {
    if (_isFinished) return;
    final now = _clock.elapsed;
    final secondChanged = now.inSeconds != _checkedUntil.inSeconds;
    _checkedUntil = now;
    final warned = _warnings.warnDueAt(now, warningSchedule);
    _finishIfOver(now);
    if (warned || secondChanged || _isFinished) notifyListeners();
  }

  void _finishIfOver(Duration position) {
    if (!_timeline.end.hasPassed(position)) return;
    _clock.pause();
    _isFinished = true;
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
