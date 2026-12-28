import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movie_json_decoder.dart';
import 'package:scaredy_cat/data/movie_payload_decoder.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';

import '../fakes/movie_payloads.dart';

List<Movie> _decode(Object? json) =>
    MovieJsonDecoder.decodeList(jsonEncode(json));

Matcher _failsNamingMoviesObject() => throwsA(
  isA<FormatException>().having(
    (error) => error.message,
    'message',
    contains('"movies"'),
  ),
);

void main() {
  test('AC-1: the films decode from the "movies" key, in order', () {
    final movies = MoviePayloadDecoder.decode(MoviePayloads.twoMovies);

    expect(movies.map((movie) => movie.title), ['The Haunting', 'Quiet Film']);
  });

  test('AC-2: the old top-level array is rejected', () {
    final oldShape = MoviePayloads.encode(MoviePayloads.twoMoviesJson);

    expect(
      () => MoviePayloadDecoder.decode(oldShape),
      throwsA(isA<MovieDataFailure>()),
    );
    expect(
      () => _decode(MoviePayloads.twoMoviesJson),
      _failsNamingMoviesObject(),
    );
  });

  test('AC-3: a missing or non-list "movies" value is rejected', () {
    final shapes = <Object?>[
      <String, Object?>{},
      {'movies': null},
      {'movies': <String, Object?>{}},
      {'movies': 'x'},
      {'movies': 5},
    ];
    for (final json in shapes) {
      expect(() => _decode(json), _failsNamingMoviesObject(), reason: '$json');
      expect(
        () => MoviePayloadDecoder.decode(MoviePayloads.encode(json)),
        throwsA(isA<MovieDataFailure>()),
        reason: '$json',
      );
    }
  });

  test('AC-4: the existing fields decode as before', () {
    final haunting = MoviePayloadDecoder.decode(MoviePayloads.twoMovies).first;

    expect(haunting.director, 'Jane Doe');
    expect(haunting.year, '1999');
    expect(haunting.runtime, const Duration(hours: 1, minutes: 30));
    expect(haunting.jumpScares.map((scare) => scare.description), [
      'First',
      'Second',
    ]);
    expect(haunting.jumpScares.map((scare) => scare.type), [
      JumpScareType.minor,
      JumpScareType.major,
    ]);
    expect(
      haunting.jumpScares.last.time,
      const Duration(hours: 1, minutes: 5, seconds: 30),
    );
  });

  test('AC-5: the id is read onto the movie', () {
    final movies = _decode(
      MoviePayloads.wrap([
        {'id': 'tmdb-348', 'title': 'Alien'},
      ]),
    );

    expect(movies.single.id, 'tmdb-348');
  });

  test('AC-6: one film with a bad id fails the whole list', () {
    for (final id in <Object?>['', null, 348, <Object?>[]]) {
      final json = MoviePayloads.wrap([
        {'id': 'tmdb-348', 'title': 'Alien'},
        {'id': id, 'title': 'Bad'},
      ]);
      expect(
        () => MoviePayloadDecoder.decode(MoviePayloads.encode(json)),
        throwsA(isA<MovieDataFailure>()),
        reason: '$id',
      );
    }
    final missing = MoviePayloads.wrap([
      {'title': 'No id'},
    ]);
    expect(() => _decode(missing), throwsFormatException);
  });

  test('AC-7: unknown top-level and film fields are ignored', () {
    final movies = _decode({
      'version': 1,
      'movies': [
        {'id': 'tmdb-348', 'title': 'Alien', 'poster': 'alien.jpg'},
      ],
    });

    expect(movies.single.title, 'Alien');
  });

  test('AC-8: an empty "movies" list is an empty list, not a failure', () {
    expect(MoviePayloadDecoder.decode(MoviePayloads.emptyList), isEmpty);
    for (final bytes in [const <int>[], utf8.encode('{oops')]) {
      expect(
        () => MoviePayloadDecoder.decode(bytes),
        throwsA(isA<MovieDataFailure>()),
      );
    }
  });

  test('AC-9: duplicate ids are both returned', () {
    final movies = _decode(
      MoviePayloads.wrap([
        {'id': 'tmdb-348', 'title': 'Alien'},
        {'id': 'tmdb-348', 'title': 'Alien again'},
      ]),
    );

    expect(movies.map((movie) => movie.title), ['Alien', 'Alien again']);
  });

  test('AC-10: only MovieJsonDecoder spells out the "movies" key', () {
    expect(MovieJsonDecoder.listKey, 'movies');
    // Matches the literal used as a map key or index, not the URL path.
    final keyUse = RegExp(r"[\[{]\s*'movies'|'movies'\s*[:\]]");
    final repeats = [
      for (final folder in ['lib', 'tool'])
        for (final file in Directory(folder).listSync(recursive: true))
          if (file is File &&
              file.path.endsWith('.dart') &&
              !file.path.endsWith('movie_json_decoder.dart') &&
              file.readAsStringSync().contains(keyUse))
            file.path,
    ];

    expect(repeats, isEmpty);
  });
}
