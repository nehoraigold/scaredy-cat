import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/background_movie_list_decoder.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/movie_payloads.dart';

List<Object?> _describe(Movie movie) => [
  movie.id,
  movie.title,
  movie.director,
  movie.year,
  movie.runtime,
  for (final scare in movie.jumpScares)
    [scare.time, scare.description, scare.type],
];

void main() {
  const decoder = BackgroundMovieListDecoder();

  Future<List<Movie>> decode(List<int> bytes) =>
      decoder.decode(Uint8List.fromList(bytes));

  test(
    '#326 AC-13: decodes in the background to the same films as v1',
    () async {
      final movies = await decode(MoviePayloads.twoMovies);

      expect(
        movies.map(_describe),
        MovieApiV1.decode(MoviePayloads.twoMovies).map(_describe),
      );
      expect(movies, hasLength(2));
    },
  );

  group('#326 AC-14: an invalid payload throws MovieDataFailure unwrapped', () {
    MoviePayloads.malformed.forEach((name, bytes) {
      test(name, () async {
        await expectLater(decode(bytes), throwsA(isA<MovieDataFailure>()));
      });
    });
  });

  test('#326 AC-18: 1,000 films (about 1.2 MB) decode in order', () async {
    final films = [
      for (var index = 0; index < 1000; index++)
        {
          'title': 'Film $index',
          'director': 'Director $index',
          'year': '${1950 + index % 70}',
          'runtime': '1:45:00',
          'jumpScares': [
            for (var scare = 0; scare < 12; scare++)
              {
                'time': '0:${10 + scare * 4}:00',
                'description': 'Something lunges out of the dark, scare $scare',
                'type': scare.isEven ? 'minor' : 'major',
              },
          ],
        },
    ];
    final bytes = MoviePayloads.encodeMovies(films);

    final movies = await decode(bytes);

    expect(bytes.length, greaterThan(1000 * 1000));
    expect(movies.map((movie) => movie.title), [
      for (var index = 0; index < 1000; index++) 'Film $index',
    ]);
  });
}
