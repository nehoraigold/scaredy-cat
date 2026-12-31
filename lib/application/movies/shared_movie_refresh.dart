import 'package:scaredy_cat/application/movies/movie_list_download.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

/// Gives each download one outcome, however many pulls and automatic
/// refreshes joined it, so a failure is reported at most once.
class SharedMovieRefresh {
  SharedMovieRefresh(
    this._download, {
    required this._onDownloaded,
    required this._onFailed,
  });

  final MovieListDownload _download;
  final bool Function(List<Movie> movies, {required bool isPulled})
  _onDownloaded;
  final void Function(MovieLoadFailure failure, {required bool isPulled})
  _onFailed;
  _Attended? _attended;

  /// Downloads, or joins the download already running. Completes with what
  /// onDownloaded returned, or false when the download failed.
  Future<bool> join({required bool isPull}) {
    final download = _download.run();
    var attended = _attended;
    if (attended == null || !identical(attended.download, download)) {
      attended = _attended = _Attended(download);
      attended.outcome = _outcomeOf(attended);
    }
    if (isPull) attended.isPulled = true;
    return attended.outcome;
  }

  // Reads isPulled only once the download ends, because a pull can join late.
  Future<bool> _outcomeOf(_Attended attended) async {
    try {
      final movies = await attended.download;
      return _onDownloaded(movies, isPulled: attended.isPulled);
    } on MovieLoadFailure catch (failure) {
      _onFailed(failure, isPulled: attended.isPulled);
      return false;
    }
  }
}

class _Attended {
  _Attended(this.download);

  final Future<List<Movie>> download;
  late final Future<bool> outcome;
  bool isPulled = false;
}
