import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

/// The movie list download in flight, shared by everyone who asks while it
/// runs, and when the last attempt and the last good download happened.
class MovieListDownload {
  MovieListDownload(this._reader, {this._now = DateTime.now});

  final MovieReader _reader;
  final DateTime Function() _now;
  Future<List<Movie>>? _running;
  DateTime? _lastAttemptAt;
  DateTime? _lastGoodAt;

  DateTime? get lastAttemptAt => _lastAttemptAt;
  DateTime? get lastGoodAt => _lastGoodAt;

  /// Downloads, or joins the download already running by returning the same
  /// future, so callers can tell with `identical`. Throws `MovieLoadFailure`.
  Future<List<Movie>> run() =>
      _running ??= _download().whenComplete(() => _running = null);

  /// A saved list counts as the last good download until a new one lands.
  void rememberGood(DateTime savedAt) => _lastGoodAt = savedAt;

  Future<List<Movie>> _download() async {
    _lastAttemptAt = _now();
    final movies = await _reader.readAll();
    _lastGoodAt = _now();
    return List.unmodifiable(movies);
  }
}
