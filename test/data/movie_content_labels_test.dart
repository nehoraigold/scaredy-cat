import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/stored_movie_download_cache.dart';
import 'package:scaredy_cat/data/movies/stored_movie_list_reader.dart';
import 'package:scaredy_cat/domain/movies/content_label.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_wall_clock.dart';
import '../fakes/in_memory_movie_payload_store.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/mock_backend.dart';
import '../fakes/movie_payloads.dart';

List<Movie> _decode(List<Map<String, Object?>> films) =>
    MovieApiV1.decode(MoviePayloads.encodeMovies(films));

Set<ContentLabel> _labelsFrom(Object? json) => _decode([
  {'title': 'A', 'contentLabels': json},
]).single.contentLabels;

/// Saves [bytes] as a download would, then reads the saved list back.
Future<List<Movie>> _saveAndRead(List<int> bytes) async {
  final store = InMemoryMoviePayloadStore();
  final current = CurrentMoviePayload(store: store);
  await StoredMovieDownloadCache(
    current: current,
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
  test('#394 AC-1: a film labeled gore decodes with that label, once', () {
    expect(_labelsFrom(['gore']), {ContentLabel.gore});
    expect(_labelsFrom(['gore', 'gore']), {ContentLabel.gore});
  });

  test('#394 AC-2: a missing, null or empty field gives no labels and '
      'changes nothing else', () {
    const film = {'title': 'A', 'year': '1999', 'director': 'Jane Doe'};
    for (final fields in [
      film,
      {...film, 'contentLabels': null},
      {...film, 'contentLabels': <Object?>[]},
    ]) {
      final movie = _decode([fields]).single;

      expect(movie.contentLabels, isEmpty);
      expect(movie.title, 'A');
      expect(movie.year, '1999');
      expect(movie.director, 'Jane Doe');
    }
  });

  test('#394 AC-3: entries the app does not know are skipped', () {
    expect(
      _labelsFrom([
        'body_horror',
        'gore',
        7,
        null,
        <String, Object?>{},
        ['gore'],
      ]),
      {ContentLabel.gore},
    );
    expect(_labelsFrom(['body_horror']), isEmpty);
    expect(_labelsFrom(['Gore']), isEmpty);
  });

  test('#394 AC-3: a film with unknown labels does not stop the others', () {
    final movies = _decode([
      {
        'title': 'A',
        'contentLabels': ['body_horror'],
      },
      {
        'title': 'B',
        'contentLabels': ['gore'],
      },
      {'title': 'C'},
    ]);

    expect(movies.map((movie) => movie.title), ['A', 'B', 'C']);
  });

  test('#394 AC-4: labels that are not an array are a data failure', () {
    for (final json in [
      'gore',
      {'gore': true},
      1,
      true,
    ]) {
      expect(
        () => _labelsFrom(json),
        throwsA(isA<MovieDataFailure>()),
        reason: '$json',
      );
    }
  });

  test('#394 AC-5: only the film a backend labels has the label', () async {
    final movies = await MockBackend.respondingJson(
      MoviePayloads.withIds([
        {
          'title': 'Labeled',
          'contentLabels': ['gore'],
        },
        {'title': 'Unlabeled'},
      ]),
    ).readAll();

    expect(movies.map((movie) => movie.contentLabels), [
      {ContentLabel.gore},
      isEmpty,
    ]);
  });

  test('#394 AC-6: a saved download keeps its labels', () async {
    final movies = await _saveAndRead(
      MoviePayloads.encodeMovies([
        {
          'title': 'Labeled',
          'contentLabels': ['gore'],
        },
      ]),
    );

    expect(movies.single.contentLabels, {ContentLabel.gore});
  });

  test(
    '#394 AC-6: a download saved before labels existed still loads',
    () async {
      final movies = await _saveAndRead(MoviePayloads.twoMovies);

      expect(movies, hasLength(2));
      expect(movies.map((movie) => movie.contentLabels), everyElement(isEmpty));
    },
  );
}
