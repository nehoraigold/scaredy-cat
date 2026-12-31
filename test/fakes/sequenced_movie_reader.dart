import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

/// Answers the nth `readAll()` with the nth of [readers], so a test can
/// script a failure followed by a load that stays pending.
class SequencedMovieReader implements MovieReader {
  SequencedMovieReader(this.readers);

  final List<MovieReader> readers;
  int _callCount = 0;

  int get callCount => _callCount;

  @override
  Future<List<Movie>> readAll() => readers[_callCount++].readAll();
}
