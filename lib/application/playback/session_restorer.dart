import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/restorable_playback.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/restored_session.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store_failure.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_scheduler.dart';

/// Continues the session an earlier run of the app saved, once per launch.
/// Notifies once, when it is done.
class SessionRestorer extends ChangeNotifier {
  /// [movies] is the first list that loads, and [warningsLoaded] completes
  /// once the lead time and the scare filter are known.
  SessionRestorer({
    required this._store,
    required this._movies,
    required this._warningsLoaded,
    required this._scheduler,
    required this._playback,
    required this._selection,
    required this._now,
  }) {
    unawaited(_run());
  }

  final SavedSessionStore _store;
  final Future<List<Movie>> _movies;
  final Future<void> _warningsLoaded;
  final BackgroundWarningScheduler _scheduler;
  final RestorablePlayback _playback;
  final MovieSelection _selection;
  final DateTime Function() _now;

  bool _isRestoring = true;
  Movie? _restoredMovie;
  bool _isDisposed = false;

  bool get isRestoring => _isRestoring;

  /// The movie whose session continues. Null when none did.
  Movie? get restoredMovie => _restoredMovie;

  // The Movies list waits for this, so it ends whatever happens.
  Future<void> _run() async {
    try {
      await _restore();
    } finally {
      _isRestoring = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  Future<void> _restore() async {
    final saved = await _readSaved();
    if (_isDisposed) return;
    // Only a playing session's warnings may stay pending while this waits.
    if (saved == null || !saved.isPlaying) _scheduler.cancelAll();
    if (saved == null) return;
    final movies = await _movies;
    await _warningsLoaded;
    if (_isDisposed) return;
    if (!saved.isPlaying) return _continue(_resolve(saved, movies));
    final undelivered = await _scheduler.takeBackAll();
    if (_isDisposed) return;
    final session = _resolve(saved, movies);
    _continue(session?.takingBack(undelivered, lead: _playback.leadTime));
  }

  Future<SavedSession?> _readSaved() async {
    try {
      return await _store.read();
    } on SavedSessionReadFailure {
      return null;
    }
  }

  RestoredSession? _resolve(SavedSession saved, List<Movie> movies) {
    final movie = movies
        .where((movie) => movie.id == saved.movieId)
        .firstOrNull;
    if (movie == null) return null;
    return RestoredSession.of(saved, movie, now: _now());
  }

  void _continue(RestoredSession? session) {
    if (session == null) return;
    _playback.restore(session);
    _selection.select(session.movie);
    _restoredMovie = session.movie;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
