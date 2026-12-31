import 'package:scaredy_cat/application/playback/latest_session_save.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/session_playback.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';

/// Saves the running session whenever a restore would bring back something
/// different, and removes it once the session is over.
class SessionKeeper {
  SessionKeeper({
    required this._playback,
    required this._save,
    required this._now,
  }) {
    _playback.addListener(_update);
  }

  final SessionPlayback _playback;
  final LatestSessionSave _save;
  final DateTime Function() _now;

  /// The session last given to [_save], or null once it was removed.
  SavedSession? _lastSaved;
  bool _isRemoved = false;

  void _update() {
    final movie = _playback.movie;
    switch (_playback.status) {
      case PlaybackStatus.playing || PlaybackStatus.paused when movie != null:
        _saveIfChanged(_sessionOf(movie));
      case _:
        _removeOnce();
    }
  }

  // Playback notifies every second, so most calls find nothing to save.
  void _saveIfChanged(SavedSession session) {
    final schedule = _playback.warningSchedule;
    if (_lastSaved?.restoresSameAs(session, schedule) ?? false) return;
    _lastSaved = session;
    _isRemoved = false;
    _save.write(session);
  }

  // Nothing is selected at launch, and what an earlier run saved must survive
  // that so it can be restored.
  void _removeOnce() {
    final isLaunch = _playback.movie == null && _lastSaved == null;
    if (_isRemoved || isLaunch) return;
    _lastSaved = null;
    _isRemoved = true;
    _save.remove();
  }

  SavedSession _sessionOf(Movie movie) => SavedSession(
    movieId: movie.id,
    position: _playback.exactElapsed,
    savedAt: _now(),
    isPlaying: _playback.status == PlaybackStatus.playing,
    warned: _playback.warned,
  );

  /// Only stops saving: closing the app must leave the session saved.
  void dispose() => _playback.removeListener(_update);
}
