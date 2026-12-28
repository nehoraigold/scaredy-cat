import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movie_payload_decoder.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';

import '../fakes/movie_payloads.dart';

void main() {
  test('AC-10: valid bytes decode to movies', () {
    final movies = MoviePayloadDecoder.decode(MoviePayloads.twoMovies);

    expect(movies.map((movie) => movie.title), ['The Haunting', 'Quiet Film']);
    expect(movies.first.jumpScares.map((scare) => scare.type), [
      JumpScareType.minor,
      JumpScareType.major,
    ]);
  });

  group(
    'AC-10: malformed bytes are a data failure, never a FormatException',
    () {
      MoviePayloads.malformed.forEach((name, bytes) {
        test(name, () {
          expect(
            () => MoviePayloadDecoder.decode(bytes),
            throwsA(isA<MovieDataFailure>()),
          );
        });
      });
    },
  );

  test(
    'an unknown scare type decodes as unknown, as the backend path does',
    () {
      final movies = MoviePayloadDecoder.decode(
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
