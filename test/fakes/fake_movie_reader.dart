import 'dart:async';

import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

/// Answers every `readAll()` with the scripted outcome: immediately, unless a
/// test sets [held].
class FakeMovieReader implements MovieReader {
  FakeMovieReader.returning(List<Movie> movies) : _movies = movies;

  FakeMovieReader.failing(MovieLoadFailure failure)
    : _movies = const [],
      _failure = failure;

  List<Movie> _movies;
  MovieLoadFailure? _failure;
  int _callCount = 0;

  int get callCount => _callCount;

  void returnNext(List<Movie> movies) {
    _movies = movies;
    _failure = null;
  }

  void failNext(MovieLoadFailure failure) => _failure = failure;

  /// When set, `readAll()` answers only once this completes.
  Completer<void>? held;

  @override
  Future<List<Movie>> readAll() async {
    _callCount++;
    if (held case final held?) await held.future;
    final failure = _failure;
    if (failure != null) throw failure;
    return _movies;
  }
}
