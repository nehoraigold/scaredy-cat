import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:scaredy_cat/application/playback_readout.dart';
import 'package:scaredy_cat/application/playback_session.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/application/restorable_playback.dart';
import 'package:scaredy_cat/application/scare_warnings.dart';
import 'package:scaredy_cat/application/session_playback.dart';
import 'package:scaredy_cat/application/warning_playback.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';
import 'package:scaredy_cat/domain/restored_session.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

/// Plays the selected movie, owns its clock, and decides when to warn.
class PlaybackController extends ChangeNotifier
    with PlaybackReadout
    implements WarningPlayback, SessionPlayback, RestorablePlayback {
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

  PlaybackSession _session = PlaybackSession.of(null);

  @override
  @protected
  PlaybackSession get session => _session;
  @override
  Movie? get movie => _session.movie;
  @override
  Duration get exactElapsed => _clock.elapsed;
  bool get isPlaying => _clock.isRunning;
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

  void start() {
    if (!_session.canStart || _clock.isRunning) return;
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

  @override
  void restore(RestoredSession session) {
    _session = PlaybackSession.restored(session);
    _clock.seekTo(session.position);
    _warnings.restore(session.warned);
    if (session.isPlaying) {
      _clock.start();
      _warnings.warnDueAt(session.position, warningSchedule);
    }
    notifyListeners();
  }

  // A new selection comes only from Watch Movie, which has already asked
  // before replacing a running session, or from SessionRestorer, after this
  // already holds its movie.
  void _onSelectionChanged() {
    final movie = _selection.value;
    if (identical(movie, _session.movie)) return;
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
