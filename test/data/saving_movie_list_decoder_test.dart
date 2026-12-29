import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movie_api_v1.dart';
import 'package:scaredy_cat/data/saving_movie_list_decoder.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/stored_movie_payload.dart';

import '../fakes/fake_wall_clock.dart';
import '../fakes/in_memory_movie_payload_store.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/report_capture.dart';

void main() {
  late InMemoryMoviePayloadStore store;
  final clock = FakeWallClock();

  SavingMovieListDecoder decoder() => SavingMovieListDecoder(
    inner: const InlineMovieListDecoder(),
    store: store,
    now: clock.call,
  );

  setUp(() => store = InMemoryMoviePayloadStore());

  test('AC-1: a payload that decodes is saved exactly, with the API version '
      'and the time, and its films are returned', () async {
    final bytes = Uint8List.fromList(MoviePayloads.twoMovies);

    final movies = await decoder().decode(bytes);

    expect(movies.map((movie) => movie.title), ['The Haunting', 'Quiet Film']);
    expect(store.payload?.bytes, bytes);
    expect(store.payload?.apiVersion, MovieApiV1.version);
    expect(store.payload?.savedAt, clock.current);
  });

  test('AC-3: a payload that fails decoding throws and saves nothing, so the '
      'previous list stays', () async {
    final previous = StoredMoviePayload(
      bytes: Uint8List.fromList(MoviePayloads.twoMovies),
      apiVersion: MovieApiV1.version,
      savedAt: DateTime.utc(2026),
    );
    store.payload = previous;

    for (final bytes in MoviePayloads.malformed.values) {
      await expectLater(
        decoder().decode(Uint8List.fromList(bytes)),
        throwsA(isA<MovieDataFailure>()),
      );
    }

    expect(store.payload, same(previous));
    expect(store.writeCount, 0);
  });

  test('EC-4: a failed save is reported and the films still return', () async {
    final reported = captureReports();
    store.failWrites = true;

    final movies = await decoder().decode(
      Uint8List.fromList(MoviePayloads.twoMovies),
    );

    expect(movies, hasLength(2));
    expect(reported.single.exception, isA<MoviePayloadWriteFailure>());
  });

  test('EC-12: a valid empty list is saved like any other', () async {
    final movies = await decoder().decode(
      Uint8List.fromList(MoviePayloads.emptyList),
    );

    expect(movies, isEmpty);
    expect(store.writeCount, 1);
  });
}
