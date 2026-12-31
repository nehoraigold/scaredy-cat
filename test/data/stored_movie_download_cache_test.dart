import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/stored_movie_download_cache.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

import '../fakes/fake_wall_clock.dart';
import '../fakes/in_memory_movie_payload_store.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/report_capture.dart';

void main() {
  late InMemoryMoviePayloadStore store;
  final clock = FakeWallClock();
  final twoMovies = Uint8List.fromList(MoviePayloads.twoMovies);
  final previous = StoredMoviePayload(
    bytes: twoMovies,
    apiVersion: MovieApiV1.version,
    savedAt: DateTime.utc(2026),
    entityTag: '"old"',
  );

  StoredMovieDownloadCache cache() => StoredMovieDownloadCache(
    current: CurrentMoviePayload(store: store),
    store: store,
    decoder: const InlineMovieListDecoder(),
    now: clock.call,
  );

  setUp(() => store = InMemoryMoviePayloadStore());

  test('accept saves the bytes exactly, with the API version, the time and '
      'the tag, and returns the films', () async {
    final movies = await cache().accept(twoMovies, entityTag: '"v1"');

    expect(movies.map((movie) => movie.title), ['The Haunting', 'Quiet Film']);
    expect(store.payload?.bytes, twoMovies);
    expect(store.payload?.apiVersion, MovieApiV1.version);
    expect(store.payload?.savedAt, clock.current);
    expect(store.payload?.entityTag, '"v1"');
  });

  test('E-6: a body that fails decoding throws and saves nothing, so the old '
      'bytes and tag stay', () async {
    store.payload = previous;

    for (final bytes in MoviePayloads.malformed.values) {
      await expectLater(
        cache().accept(Uint8List.fromList(bytes), entityTag: '"new"'),
        throwsA(isA<MovieDataFailure>()),
      );
    }

    expect(store.payload, same(previous));
    expect(store.writeCount, 0);
  });

  test('E-7: a failed save is reported and the films still return, on a 200 '
      'and on a 304', () async {
    final reported = captureReports();
    store
      ..payload = previous
      ..failWrites = true;

    expect(await cache().accept(twoMovies, entityTag: null), hasLength(2));
    expect(await cache().confirm(previous), hasLength(2));

    expect(reported, hasLength(2));
    expect(
      reported.map((details) => details.exception),
      everyElement(isA<MoviePayloadWriteFailure>()),
    );
  });

  test('confirm keeps the bytes and tag and dates the list now', () async {
    store.payload = previous;

    expect(await cache().confirm(previous), hasLength(2));

    expect(store.payload?.bytes, twoMovies);
    expect(store.payload?.entityTag, '"old"');
    expect(store.payload?.savedAt, clock.current);
  });

  test('a valid empty list is saved like any other', () async {
    final empty = Uint8List.fromList(MoviePayloads.emptyList);

    expect(await cache().accept(empty, entityTag: null), isEmpty);
    expect(store.writeCount, 1);
  });
}
