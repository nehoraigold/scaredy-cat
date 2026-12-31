import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/movie_payloads.dart';

void main() {
  test('AC-6a: a film with only id and title decodes with defaults', () {
    final movie = MovieApiV1.decode(
      MoviePayloads.encode(
        MoviePayloads.wrap([
          {'id': 'tmdb-1', 'title': 'Bare'},
        ]),
      ),
    ).single;

    expect(movie.id, 'tmdb-1');
    expect(movie.title, 'Bare');
    expect(movie.director, isNull);
    expect(movie.year, isNull);
    expect(movie.runtime, isNull);
    expect(movie.jumpScares, isEmpty);
  });

  test('AC-6b: a scare with only time decodes with defaults', () {
    final scare = MovieApiV1.decode(
      MoviePayloads.encodeMovies([
        {
          'title': 'Scary',
          'jumpScares': [
            {'time': '0:00:00'},
          ],
        },
      ]),
    ).single.jumpScares.single;

    expect(scare.time, Duration.zero);
    expect(scare.description, '');
    expect(scare.type, JumpScareType.unknown);
  });

  test('AC-6c: unknown keys at every level are ignored', () {
    final movie = MovieApiV1.decode(
      MoviePayloads.encode({
        'generatedAt': '2026-12-28',
        'movies': [
          {
            'id': 'tmdb-1',
            'title': 'Extra',
            'poster': 'extra.jpg',
            'jumpScares': [
              {'time': '0:00:05', 'type': 'major', 'intensity': 9},
            ],
          },
        ],
      }),
    ).single;

    expect(movie.title, 'Extra');
    expect(movie.jumpScares.single.time, const Duration(seconds: 5));
    expect(movie.jumpScares.single.type, JumpScareType.major);
  });

  test('AC-6e: a missing required field is a data failure', () {
    final missingRequired = [
      MoviePayloads.wrap([
        {'title': 'No id'},
      ]),
      MoviePayloads.wrap([
        {'id': 'tmdb-1'},
      ]),
      MoviePayloads.withIds([
        {
          'title': 'No time',
          'jumpScares': [
            {'description': 'Boo'},
          ],
        },
      ]),
    ];
    for (final json in missingRequired) {
      expect(
        () => MovieApiV1.decode(MoviePayloads.encode(json)),
        throwsA(isA<MovieDataFailure>()),
        reason: '$json',
      );
    }
  });
}
