import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/movie_payloads.dart';

Movie _decodeWith(Map<String, Object?> extraFields) => MovieApiV1.decode(
  MoviePayloads.encodeMovies([
    {'title': 'A', ...extraFields},
  ]),
).single;

void main() {
  test('#468: a blank or space-only year or director is missing', () {
    for (final blank in ['', '  ', '\t\n']) {
      final movie = _decodeWith({'year': blank, 'director': blank});

      expect(movie.year, isNull);
      expect(movie.director, isNull);
    }
  });

  test('#468: a blank year keeps the director, and the other way round', () {
    expect(_decodeWith({'year': ' ', 'director': 'Jane'}).director, 'Jane');
    expect(_decodeWith({'year': '1999', 'director': ' '}).year, '1999');
  });

  test('#468: only the spaces around a year or director are trimmed', () {
    final movie = _decodeWith({'year': ' 1963 ', 'director': ' Robert Wise '});

    expect(movie.year, '1963');
    expect(movie.director, 'Robert Wise');
  });

  test('#468: a year or director that is not a string is a data failure', () {
    for (final key in ['year', 'director']) {
      expect(
        () => _decodeWith({key: 1999}),
        throwsA(isA<MovieDataFailure>()),
        reason: key,
      );
    }
  });
}
