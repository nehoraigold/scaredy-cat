import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/stored_movie_list_reader.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

import '../fakes/in_memory_movie_payload_store.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/movie_payloads.dart';

const _allDetails = <String, Object?>{
  'genres': ['horror', 'science fiction'],
  'certification': 'R',
  'cut': 'Theatrical',
};

List<int> _payload(Map<String, Object?> fields) => MoviePayloads.encodeMovies([
  {'title': 'Alien', ...fields},
]);

Movie _decoded(Map<String, Object?> fields) =>
    MovieApiV1.decode(_payload(fields)).single;

/// Reads [bytes] back as a list saved at [savedAt], without a download.
Future<List<Movie>?> _readSaved(List<int> bytes, DateTime savedAt) async {
  final store = InMemoryMoviePayloadStore()
    ..payload = StoredMoviePayload(
      bytes: Uint8List.fromList(bytes),
      apiVersion: MovieApiV1.version,
      savedAt: savedAt,
    );
  final saved = await StoredMovieListReader(
    current: CurrentMoviePayload(store: store),
    decoder: const InlineMovieListDecoder(),
  ).read();
  return saved?.movies;
}

void _expectAllUnknown(Movie movie) {
  expect(movie.genres, isEmpty);
  expect(movie.certification, isNull);
  expect(movie.cut, isNull);
}

void main() {
  test('#407 AC-1: genres, rating and cut are kept as sent', () {
    const genres = ['science fiction', 'horror', 'drama', 'TV movie'];
    final movie = _decoded({
      'genres': genres,
      'certification': 'pg-13',
      'cut': 'extended',
    });

    expect(movie.genres, genres);
    expect(movie.certification, 'pg-13');
    expect(movie.cut, 'extended');
  });

  test('#407 AC-2: missing, null or empty details are unknown', () {
    _expectAllUnknown(_decoded({}));
    _expectAllUnknown(
      _decoded({'genres': null, 'certification': null, 'cut': null}),
    );
    _expectAllUnknown(_decoded({'genres': <Object?>[]}));
  });

  test('#407 AC-2: one unknown detail leaves the others alone', () {
    for (final key in _allDetails.keys) {
      final movie = _decoded({..._allDetails, key: null});

      expect(movie.genres.isEmpty, key == 'genres', reason: key);
      expect(movie.certification == null, key == 'certification', reason: key);
      expect(movie.cut == null, key == 'cut', reason: key);
    }
  });

  test('#407 AC-3: values are trimmed, and blank genres are dropped', () {
    final movie = _decoded({
      'genres': [' horror ', '', '  ', null, 'drama'],
      'certification': ' R ',
      'cut': '\tTheatrical ',
    });

    expect(movie.genres, ['horror', 'drama']);
    expect(movie.certification, 'R');
    expect(movie.cut, 'Theatrical');
  });

  test('#407 AC-3: a blank rating or cut is unknown', () {
    for (final blank in ['', '  ', '\t\n']) {
      _expectAllUnknown(_decoded({'certification': blank, 'cut': blank}));
    }
  });

  for (final name in [
    'genres is a string',
    'genres is an object',
    'numeric genre',
    'object genre',
    'numeric certification',
    'list certification',
    'numeric cut',
    'object cut',
  ]) {
    test('#407 AC-4: $name is a data failure', () {
      expect(
        () => MovieApiV1.decode(MoviePayloads.malformed[name]!),
        throwsA(isA<MovieDataFailure>()),
      );
    });
  }

  test('#407 AC-5: a list saved years ago keeps every detail', () async {
    final movies = await _readSaved(_payload(_allDetails), DateTime.utc(2020));

    expect(movies?.single.genres, _allDetails['genres']);
    expect(movies?.single.certification, 'R');
    expect(movies?.single.cut, 'Theatrical');
  });

  test('#407 AC-6: a list saved without the details still loads', () async {
    final movies = await _readSaved(
      MoviePayloads.twoMovies,
      DateTime.utc(2026, 12, 28),
    );

    expect(movies, hasLength(2));
    movies?.forEach(_expectAllUnknown);
  });
}
