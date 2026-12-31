import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/background_movie_list_decoder.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/stored_movie_download_cache.dart';
import 'package:scaredy_cat/data/movies/stored_movie_list_reader.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_wall_clock.dart';
import '../fakes/in_memory_movie_payload_store.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/movie_payloads.dart';

const _film = <String, Object?>{
  'title': 'Alien',
  'year': '1979',
  'cut': 'Theatrical',
};

Movie _decoded(Map<String, Object?> fields) => MovieApiV1.decode(
  MoviePayloads.encodeMovies([
    {..._film, ...fields},
  ]),
).single;

/// Saves [bytes] as a download would, then reads the saved list back the way
/// an offline launch does.
Future<List<Movie>> _saveAndReadOffline(List<int> bytes) async {
  final store = InMemoryMoviePayloadStore();
  await StoredMovieDownloadCache(
    current: CurrentMoviePayload(store: store),
    store: store,
    decoder: const InlineMovieListDecoder(),
    now: FakeWallClock().call,
  ).accept(Uint8List.fromList(bytes), entityTag: null);
  final saved = await StoredMovieListReader(
    current: CurrentMoviePayload(store: store),
    decoder: const InlineMovieListDecoder(),
  ).read();
  return saved!.movies;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('#365 AC-1: a description is trimmed and keeps its line breaks', () {
    final movie = _decoded({'description': '  A premise.\nSecond line.  '});

    expect(movie.description, 'A premise.\nSecond line.');
  });

  for (final (name, fields) in [
    ('missing', <String, Object?>{}),
    ('null', {'description': null}),
    ('empty', {'description': ''}),
    ('blank', {'description': ' \t\n '}),
  ]) {
    test('#365 AC-2: a $name description is unknown and changes nothing '
        'else', () {
      final movie = _decoded(fields);

      expect(movie.description, isNull);
      expect(movie.title, 'Alien');
      expect(movie.year, '1979');
      expect(movie.cut, 'Theatrical');
    });
  }

  for (final type in ['numeric', 'boolean', 'list', 'object']) {
    test('#365 AC-3: a $type description is a data failure', () {
      expect(
        () => MovieApiV1.decode(MoviePayloads.malformed['$type description']!),
        throwsA(isA<MovieDataFailure>()),
      );
    });
  }

  test('#365 AC-4: a saved download keeps its description', () async {
    final movies = await _saveAndReadOffline(
      MoviePayloads.encodeMovies([
        {'title': 'Alien', 'description': 'A crew answers a distress call.'},
      ]),
    );

    expect(movies.single.description, 'A crew answers a distress call.');
  });

  test('#365 AC-4: a list saved without descriptions still loads', () async {
    final movies = await _saveAndReadOffline(MoviePayloads.twoMovies);

    expect(movies, hasLength(2));
    expect(movies.map((movie) => movie.description), everyElement(isNull));
  });

  test('#365 AC-5: the shipped movies have no description', () async {
    final movies = await BundledMovieReader(
      bundle: rootBundle,
      decoder: const BackgroundMovieListDecoder(),
    ).readAll();

    expect(movies, isNotEmpty);
    expect(movies.map((movie) => movie.description), everyElement(isNull));
  });
}
