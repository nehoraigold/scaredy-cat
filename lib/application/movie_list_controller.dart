import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/movie_list_state.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movie_reader.dart';
import 'package:scaredy_cat/domain/saved_movie_list_reader.dart';

/// Owns the movie list on screen. It changes only through [load] and
/// [showLatest], so an automatic download never swaps the list while the
/// user is looking at it.
class MovieListController extends ChangeNotifier {
  MovieListController(
    this._reader, {
    required this._saved,
    this._now = DateTime.now,
  });

  final MovieReader _reader;
  final SavedMovieListReader _saved;
  final DateTime Function() _now;
  MovieListState _state = const MovieListLoading();
  Future<void>? _running;
  List<Movie>? _latest;
  DateTime? _lastGoodDownloadAt;
  DateTime? _lastDownloadAttemptAt;
  MovieLoadFailure? _autoDownloadFailure;
  bool _isDisposed = false;

  MovieListState get state => _state;
  DateTime? get lastGoodDownloadAt => _lastGoodDownloadAt;
  DateTime? get lastDownloadAttemptAt => _lastDownloadAttemptAt;

  /// The last automatic download's failure; null after any success.
  MovieLoadFailure? get autoDownloadFailure => _autoDownloadFailure;

  /// Shows the saved list at once when there is one, then downloads.
  /// Joins a load or download already running. Never throws.
  Future<void> load() => _running ??= _settle(_load());

  /// Downloads and holds the result for [showLatest]. With no list on screen
  /// it [load]s instead. Joins a load or download already running. Never
  /// throws.
  Future<void> refreshAutomatically() {
    final running = _running;
    if (running != null) return running;
    if (_state is! MovieListLoaded) return load();
    return _running = _settle(_downloadAndHold());
  }

  /// Shows the list an automatic download is holding, if any.
  void showLatest() {
    final latest = _latest;
    if (latest != null) _show(latest);
  }

  Future<void> _settle(Future<void> work) =>
      work.whenComplete(() => _running = null);

  Future<void> _load() async {
    if (_state is! MovieListLoading) _setState(const MovieListLoading());
    final saved = await _saved.read();
    if (saved == null) return _downloadAndShow();
    _lastGoodDownloadAt = saved.savedAt;
    _show(List.unmodifiable(saved.movies));
    await _downloadAndHold();
  }

  Future<void> _downloadAndShow() async {
    try {
      _show(await _download());
    } on MovieLoadFailure catch (failure) {
      _setState(MovieListFailed(failure));
    }
  }

  Future<void> _downloadAndHold() async {
    try {
      _latest = await _download();
    } on MovieLoadFailure catch (failure) {
      _autoDownloadFailure = failure;
      _notify();
    }
  }

  Future<List<Movie>> _download() async {
    _lastDownloadAttemptAt = _now();
    final movies = await _reader.readAll();
    _lastGoodDownloadAt = _now();
    _autoDownloadFailure = null;
    return List.unmodifiable(movies);
  }

  void _show(List<Movie> movies) {
    _latest = null;
    _setState(MovieListLoaded(movies));
  }

  void _setState(MovieListState state) {
    _state = state;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
