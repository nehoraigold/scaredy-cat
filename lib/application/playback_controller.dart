import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/due_jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_end.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';
import 'package:scaredy_cat/domain/playback_range.dart';
import 'package:scaredy_cat/domain/progress_span.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';

/// Plays the selected movie, alerts at each scare, and owns its clock.
class PlaybackController extends ChangeNotifier {
  PlaybackController({
    required this._selection,
    required this._clock,
    required this._alert,
  }) {
    _selection.addListener(_onSelectionChanged);
    _ticks = _clock.ticks.listen(_onTick);
    _onSelectionChanged();
  }

  final ValueListenable<Movie?> _selection;
  final PlaybackClock _clock;
  final JumpScareAlert _alert;
  late final StreamSubscription<Duration> _ticks;

  Movie? _movie;
  JumpScareSchedule _schedule = JumpScareSchedule.empty;
  MovieEnd _end = MovieEnd.unknown;
  ProgressSpan _progressSpan = ProgressSpan.empty;
  PlaybackRange _range = PlaybackRange.empty;
  Duration _checkedUntil = DueJumpScare.beforeStart;
  bool _hasStarted = false;
  bool _isFinished = false;

  /// Whole seconds, for display. Timing uses [exactElapsed].
  Duration get elapsed => Duration(seconds: _clock.elapsed.inSeconds);
  Duration get exactElapsed => _clock.elapsed;
  bool get isPlaying => _clock.isRunning;
  bool get hasStarted => _hasStarted;
  JumpScareSchedule get schedule => _schedule;

  PlaybackStatus get status {
    if (_isFinished) return PlaybackStatus.finished;
    if (!_hasStarted) return PlaybackStatus.notStarted;
    return isPlaying ? PlaybackStatus.playing : PlaybackStatus.paused;
  }

  JumpScare? get nextJumpScare => _schedule.nextAfter(_checkedUntil);
  ScareCountdown? get countdown => switch (nextJumpScare) {
    final next? => ScareCountdown.until(next.time, elapsed: _clock.elapsed),
    null => null,
  };

  /// Whole seconds, like [elapsed], so the bar moves with the elapsed display.
  double get progress => _progressSpan.at(elapsed);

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

  /// Starts a finished movie over, back to [PlaybackStatus.notStarted].
  void dismissFinished() {
    if (!_isFinished) return;
    _resetSession();
    notifyListeners();
  }

  // Whole seconds, so a button's state matches the time on screen.
  bool get canMoveBack => _canAdjust && _range.canMoveBack(elapsed);
  bool get canMoveForward => _canAdjust && _range.canMoveForward(elapsed);
  bool get _canAdjust => _hasStarted && !_isFinished;

  /// Moves playback by [offset], clamped to the movie, keeping [isPlaying].
  /// Scares at or before the new position never alert; scares after it alert
  /// once when reached. A move onto the movie's end finishes it (a seek emits
  /// no tick). Does nothing if that direction isn't allowed.
  void adjustBy(Duration offset) {
    if (!(offset.isNegative ? canMoveBack : canMoveForward)) return;
    final target = _range.shift(_clock.elapsed, offset);
    _clock.seekTo(target);
    _checkedUntil = target;
    _finishIfOver(target);
    notifyListeners();
  }

  // Null means no movie has been watched yet. A new selection comes only from
  // Watch Movie, which has already asked before replacing a running session.
  void _onSelectionChanged() {
    final movie = _selection.value;
    if (movie == null || identical(movie, _movie)) return;
    _movie = movie;
    _schedule = JumpScareSchedule(movie.jumpScares);
    _end = MovieEnd(movie);
    _progressSpan = ProgressSpan.of(movie);
    _range = PlaybackRange.of(movie);
    _resetSession();
    notifyListeners();
  }

  void _resetSession() {
    _clock.reset();
    _checkedUntil = DueJumpScare.beforeStart;
    _hasStarted = false;
    _isFinished = false;
  }

  // Alerts come before finishing, so a scare at the very end still warns.
  void _onTick(Duration _) {
    if (_isFinished) return;
    final now = _clock.elapsed;
    final due = DueJumpScare.find(_schedule, after: _checkedUntil, upTo: now);
    final secondChanged = now.inSeconds != _checkedUntil.inSeconds;
    _checkedUntil = now;
    if (due != null) _alert.warn(due);
    _finishIfOver(now);
    if (due != null || secondChanged || _isFinished) notifyListeners();
  }

  void _finishIfOver(Duration position) {
    if (!_end.hasPassed(position)) return;
    _clock.pause();
    _isFinished = true;
  }

  @override
  void dispose() {
    _selection.removeListener(_onSelectionChanged);
    unawaited(_ticks.cancel());
    unawaited(_clock.dispose());
    super.dispose();
  }
}
