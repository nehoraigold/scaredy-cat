import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/data/movies/stored_movie_list_reader.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

import '../fakes/in_memory_movie_payload_store.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/recording_movie_list_decoder.dart';
import '../fakes/report_capture.dart';

final _savedAt = DateTime.utc(2026, 12, 28, 9);

StoredMoviePayload _stored(List<int> bytes, {String? version}) =>
    StoredMoviePayload(
      bytes: Uint8List.fromList(bytes),
      apiVersion: version ?? MovieApiV1.version,
      savedAt: _savedAt,
    );

void main() {
  late InMemoryMoviePayloadStore store;

  StoredMovieListReader reader() => StoredMovieListReader(
    current: CurrentMoviePayload(store: store),
    decoder: const InlineMovieListDecoder(),
  );

  setUp(() => store = InMemoryMoviePayloadStore());

  test('a saved list reads back with the time it was saved', () async {
    store.payload = _stored(MoviePayloads.twoMovies);

    final saved = await reader().read();

    expect(saved?.movies.map((movie) => movie.id), ['tmdb-1', 'tmdb-2']);
    expect(saved?.savedAt, _savedAt);
  });

  test('nothing saved reads as null, with no report', () async {
    final reported = captureReports();

    expect(await reader().read(), isNull);
    expect(reported, isEmpty);
  });

  test('EC-1: a store read failure is reported and reads as null', () async {
    final reported = captureReports();
    store.failReads = true;

    expect(await reader().read(), isNull);
    expect(reported.single.exception, isA<MoviePayloadReadFailure>());
  });

  test('EC-2: a payload the decoder rejects is reported and reads as null, '
      'and a good download then replaces it', () async {
    final reported = captureReports();
    final truncated = MoviePayloads.twoMovies.sublist(0, 40);
    for (final bytes in [truncated, ...MoviePayloads.malformed.values]) {
      store.payload = _stored(bytes);
      expect(await reader().read(), isNull);
    }
    expect(reported, everyElement(_reportsDataFailure));

    store.payload = _stored(MoviePayloads.twoMovies);
    expect((await reader().read())?.movies, hasLength(2));
  });

  test('EC-3: a list saved by another API version reads as null and is '
      'never decoded', () async {
    store.payload = _stored(MoviePayloads.twoMovies, version: 'v2');
    final decoder = RecordingMovieListDecoder();

    final saved = await StoredMovieListReader(
      current: CurrentMoviePayload(store: store),
      decoder: decoder,
    ).read();

    expect(saved, isNull);
    expect(decoder.decoded, isEmpty);
  });

  test('EC-12: a saved empty list reads as an empty list, not as nothing '
      'saved', () async {
    store.payload = _stored(MoviePayloads.emptyList);

    final saved = await reader().read();

    expect(saved, isNotNull);
    expect(saved?.movies, isEmpty);
  });
}

final _reportsDataFailure = isA<FlutterErrorDetails>().having(
  (details) => details.exception,
  'exception',
  isA<MovieDataFailure>(),
);
