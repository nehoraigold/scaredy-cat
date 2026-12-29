import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/due_jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_timeline.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

/// Plays the selected movie, warns before each scare, and owns its clock.
class PlaybackController extends ChangeNotifier {
  PlaybackController({
    required this._selection,
    required this._clock,
    required this._alert,
    required this._leadTime,
  }) {
    _selection.addListener(_onSelectionChanged);
    _leadTime.addListener(notifyListeners);
    _ticks = _clock.ticks.listen(_onTick);
    _onSelectionChanged();
  }

  final ValueListenable<Movie?> _selection;
  final PlaybackClock _clock;
  final JumpScareAlert _alert;
  final ValueListenable<Duration> _leadTime;
  late final StreamSubscription<Duration> _ticks;
  Movie? _movie;
  MovieTimeline _timeline = MovieTimeline.empty;
  Duration _checkedUntil = DueJumpScare.beforeStart;
  WarnedScares _warned = WarnedScares.none;
  bool _hasStarted = false;
  bool _isFinished = false;

  /// Whole seconds, for display. Timing uses [exactElapsed].
  Duration get elapsed => Duration(seconds: _clock.elapsed.inSeconds);
  Duration get exactElapsed => _clock.elapsed;
  bool get isPlaying => _clock.isRunning;
  bool get hasStarted => _hasStarted;
  JumpScareSchedule get schedule => _timeline.schedule;
  Duration get leadTime => _leadTime.value;
  WarnedScares get warned => _warned;
  PlaybackStatus get status {
    if (_isFinished) return PlaybackStatus.finished;
    if (!_hasStarted) return PlaybackStatus.notStarted;
    return isPlaying ? PlaybackStatus.playing : PlaybackStatus.paused;
  }

  JumpScare? get nextJumpScare => _timeline.schedule.nextAfter(_checkedUntil);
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
    _warned = offset.isNegative
        ? _warned.movedBackTo(target, lead: leadTime)
        : _warned.movedForwardTo(target);
    _warnDue(target);
    _finishIfOver(target);
    notifyListeners();
  }

  // Null: no movie yet, or it ended. Watch Movie asked before replacing one.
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
    _warned = WarnedScares.none;
    _hasStarted = false;
    _isFinished = false;
  }

  // Alerts come before finishing, so a scare at the very end still warns.
  void _onTick(Duration _) {
    if (_isFinished) return;
    final now = _clock.elapsed;
    final secondChanged = now.inSeconds != _checkedUntil.inSeconds;
    _checkedUntil = now;
    final warned = _warnDue(now);
    _finishIfOver(now);
    if (warned || secondChanged || _isFinished) notifyListeners();
  }

  bool _warnDue(Duration position) {
    final check = _warned.check(schedule, position: position, lead: leadTime);
    _warned = check.next;
    if (check.due case final due?) _alert.warn(due);
    return check.due != null;
  }

  void _finishIfOver(Duration position) {
    if (!_timeline.end.hasPassed(position)) return;
    _clock.pause();
    _isFinished = true;
  }

  @override
  void dispose() {
    _selection.removeListener(_onSelectionChanged);
    _leadTime.removeListener(notifyListeners);
    unawaited(_ticks.cancel());
    unawaited(_clock.dispose());
    super.dispose();
  }
}
