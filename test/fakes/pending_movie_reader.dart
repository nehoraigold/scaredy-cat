import 'dart:async';

import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

/// Holds every `readAll()` open until the test completes or fails it.
class PendingMovieReader implements MovieReader {
  final _completer = Completer<List<Movie>>();
  int _callCount = 0;

  int get callCount => _callCount;

  void complete(List<Movie> movies) => _completer.complete(movies);

  void fail(MovieLoadFailure failure) => _completer.completeError(failure);

  @override
  Future<List<Movie>> readAll() {
    _callCount++;
    return _completer.future;
  }
}
