import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/movie_payloads.dart';

void main() {
  test('AC-2c: the v1 version and movies path', () {
    expect(MovieApiV1.version, 'v1');
    expect(MovieApiV1.moviesPath, 'v1/movies');
  });

  test('AC-10: valid bytes decode to movies', () {
    final movies = MovieApiV1.decode(MoviePayloads.twoMovies);

    expect(movies.map((movie) => movie.title), ['The Haunting', 'Quiet Film']);
    expect(movies.first.jumpScares.map((scare) => scare.type), [
      JumpScareType.minor,
      JumpScareType.major,
    ]);
  });

  group(
    'AC-2e, AC-10: malformed bytes are a data failure, never a FormatException',
    () {
      MoviePayloads.malformed.forEach((name, bytes) {
        test(name, () {
          expect(
            () => MovieApiV1.decode(bytes),
            throwsA(isA<MovieDataFailure>()),
          );
        });
      });
    },
  );

  test(
    'AC-6d: an unknown scare type decodes as unknown, as the backend path does',
    () {
      final movies = MovieApiV1.decode(
        MoviePayloads.encodeMovies([
          {
            'title': 'Odd',
            'jumpScares': [
              {'time': '0:00:01', 'type': 'huge'},
            ],
          },
        ]),
      );

      expect(movies.single.jumpScares.single.type, JumpScareType.unknown);
    },
  );
}
