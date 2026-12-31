import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/movies/movie_list_download.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notice.dart';
import 'package:scaredy_cat/application/movies/refresh_failure_reporter.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_list_age.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list_reader.dart';

/// Owns the movie list on screen. It changes only through [load], [refresh]
/// and [showLatest], so an automatic download never swaps the list while the
/// user is looking at it.
class MovieListController extends ChangeNotifier {
  MovieListController(
    MovieReader reader, {
    required this._saved,
    required this._failures,
    required this.canRefresh,
    this._now = DateTime.now,
  }) : _download = MovieListDownload(reader, now: _now);

  final MovieListDownload _download;
  final SavedMovieListReader _saved;
  final RefreshFailureReporter _failures;
  final DateTime Function() _now;

  /// Whether the list can change after launch, so a pull may download.
  final bool canRefresh;
  MovieListState _state = const MovieListLoading();
  Future<void>? _running;
  _Attended? _attended;
  List<Movie>? _latest;
  bool _isDisposed = false;

  MovieListState get state => _state;
  DateTime? get lastGoodDownloadAt => _download.lastGoodAt;
  DateTime? get lastDownloadAttemptAt => _download.lastAttemptAt;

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
    return _running = _settle(_attend(isPull: false));
  }

  /// Pull to refresh: downloads, or joins the download already running, and
  /// shows the result at once. Completes with true when the list on screen
  /// was updated. Never throws. Does nothing and completes false unless
  /// [canRefresh] and a list is loaded.
  Future<bool> refresh() async =>
      canRefresh && _state is MovieListLoaded && await _attend(isPull: true);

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
    _download.rememberGood(saved.savedAt);
    _show(List.unmodifiable(saved.movies));
    await _attend(isPull: false);
  }

  Future<void> _downloadAndShow() async {
    try {
      _show(await _download.run());
    } on MovieLoadFailure catch (failure) {
      _setState(MovieListFailed(failure));
    }
  }

  // One outcome per download, however many pulls and automatic refreshes
  // joined it, so a failure is reported at most once.
  Future<bool> _attend({required bool isPull}) {
    final download = _download.run();
    var attended = _attended;
    if (attended == null || !identical(attended.download, download)) {
      attended = _attended = _Attended(download);
      attended.outcome = _outcomeOf(attended);
    }
    if (isPull) attended.isPulled = true;
    return attended.outcome;
  }

  Future<bool> _outcomeOf(_Attended attended) async {
    try {
      final movies = await attended.download;
      if (_isDisposed) return false;
      _failures.withdrawPending();
      if (!attended.isPulled) _latest = movies;
      if (attended.isPulled) _show(movies);
      return attended.isPulled;
    } on MovieLoadFailure catch (failure) {
      if (!_isDisposed) _reportFailure(failure, isPull: attended.isPulled);
      return false;
    }
  }

  // A failed pull shows any held list first, so the notice's date matches
  // the list on screen.
  void _reportFailure(MovieLoadFailure failure, {required bool isPull}) {
    final (savedAt, now) = (_download.lastGoodAt, _now());
    if (savedAt == null) return;
    if (!isPull && !MovieListAge.isStale(savedAt: savedAt, now: now)) return;
    if (isPull) showLatest();
    _failures.report(
      MovieRefreshNotice(failure, savedAt: savedAt, reportedAt: now),
    );
  }

  void _show(List<Movie> movies) {
    _latest = null;
    _setState(MovieListLoaded(movies));
  }

  void _setState(MovieListState state) {
    _state = state;
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

class _Attended {
  _Attended(this.download);

  final Future<List<Movie>> download;
  late final Future<bool> outcome;
  bool isPulled = false;
}
