import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/playback_moves.dart';
import 'package:scaredy_cat/application/playback/playback_readout.dart';
import 'package:scaredy_cat/application/playback/playback_session.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/restorable_playback.dart';
import 'package:scaredy_cat/application/playback/session_playback.dart';
import 'package:scaredy_cat/application/playback/timer_activity.dart';
import 'package:scaredy_cat/application/warnings/scare_warnings.dart';
import 'package:scaredy_cat/application/warnings/warning_playback.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/playback_clock.dart';
import 'package:scaredy_cat/domain/playback/restored_session.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// Plays the selected movie, owns its clock, and decides when to warn.
class PlaybackController extends ChangeNotifier
    with PlaybackReadout, PlaybackMoves
    implements
        WarningPlayback,
        SessionPlayback,
        RestorablePlayback,
        TimerActivity {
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
  int _startCount = 0;

  @override
  @protected
  PlaybackSession get session => _session;
  @override
  @protected
  PlaybackClock get clock => _clock;
  @override
  @protected
  ScareWarnings get warnings => _warnings;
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
  @override
  int get startCount => _startCount;

  void start() {
    if (!_session.canStart || _clock.isRunning) return;
    _clock.start();
    if (!_session.hasStarted) _startCount++;
    _session.markStarted();
    notifyListeners();
  }

  void pause() {
    if (isHeld || !_clock.isRunning) return;
    _clock.pause();
    notifyListeners();
  }

  void toggle() => isPlaying ? pause() : start();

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
  // While held, only the display follows the clock.
  void _onTick(Duration _) {
    if (_session.isFinished) return;
    final now = _clock.elapsed;
    final secondChanged = _session.checkUntil(now);
    final warned = !isHeld && _warnings.warnDueAt(now, warningSchedule);
    finishIfOver(now);
    if (warned || secondChanged || _session.isFinished) notifyListeners();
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
