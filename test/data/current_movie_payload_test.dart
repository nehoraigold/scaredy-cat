import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

import '../fakes/in_memory_movie_payload_store.dart';
import '../fakes/report_capture.dart';

StoredMoviePayload _payload(String version) => StoredMoviePayload(
  bytes: Uint8List(0),
  apiVersion: version,
  savedAt: DateTime.utc(2026),
  entityTag: '"v1"',
);

void main() {
  test('a payload of this API version reads back as saved', () async {
    final saved = _payload(MovieApiV1.version);

    final read = await CurrentMoviePayload(
      store: InMemoryMoviePayloadStore(saved),
    ).read();

    expect(read, same(saved));
  });

  test('E-9: a payload from another API version reads as null', () async {
    final store = InMemoryMoviePayloadStore(_payload('v2'));

    expect(await CurrentMoviePayload(store: store).read(), isNull);
  });

  test('E-8: a store read failure is reported and reads as null', () async {
    final reported = captureReports();
    final store = InMemoryMoviePayloadStore(_payload(MovieApiV1.version))
      ..failReads = true;

    expect(await CurrentMoviePayload(store: store).read(), isNull);
    expect(reported.single.exception, isA<MoviePayloadReadFailure>());
  });
}
