import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/data/movies/stored_movie_payload_codec.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';

import '../fakes/movie_payloads.dart';
import '../fakes/report_capture.dart';
import 'conditional_backend.dart';

final _listA = MoviePayloads.encodeMovies([
  {'title': 'Film A'},
]);

void main() {
  test('E-2: an ETag with a newline or space is saved as no tag, and the '
      'saved file still decodes', () async {
    for (final unsafe in ['"a b"', '"a"\nv1 x']) {
      final backend = ConditionalBackend([
        http.Response.bytes(_listA, 200, headers: {'etag': unsafe}),
      ]);

      expect(await backend.reader().readAll(), hasLength(1));
      final saved = backend.store.payload!;
      expect(saved.entityTag, isNull, reason: unsafe);

      const codec = StoredMoviePayloadCodec();
      final reread = codec.decode(codec.encode(saved));
      expect(reread.bytes, _listA, reason: unsafe);
      expect(reread.entityTag, isNull, reason: unsafe);
    }
  });

  test('E-5: a 304 over a corrupt saved file downloads once more without '
      'If-None-Match and saves that answer', () async {
    final backend = ConditionalBackend([
      ConditionalBackend.notModified(),
      ConditionalBackend.ok(_listA, entityTag: '"v2"'),
    ])..save(MoviePayloads.malformed['not JSON']!, entityTag: '"v1"');

    final movies = await backend.reader().readAll();

    expect(movies.map((movie) => movie.title), ['Film A']);
    expect(backend.sentEntityTags, ['"v1"', null]);
    expect(backend.store.payload?.bytes, _listA);
    expect(backend.store.payload?.entityTag, '"v2"');
  });

  test('E-5: if that second GET also answers 304 it fails, after exactly two '
      'requests', () async {
    final backend = ConditionalBackend([
      ConditionalBackend.notModified(),
      ConditionalBackend.notModified(),
    ])..save(MoviePayloads.malformed['not JSON']!, entityTag: '"v1"');

    await expectLater(
      backend.reader().readAll(),
      throwsA(isA<MovieServerFailure>()),
    );
    expect(backend.sentEntityTags, hasLength(2));
  });

  test('E-8: a store read failure is reported and the GET is unconditional '
      'and succeeds', () async {
    final reported = captureReports();
    final backend = ConditionalBackend([ConditionalBackend.ok(_listA)])
      ..save(_listA, entityTag: '"v1"');
    backend.store.failReads = true;

    expect(await backend.reader().readAll(), hasLength(1));
    expect(backend.sentEntityTags, [null]);
    expect(reported.single.exception, isA<MoviePayloadReadFailure>());
  });

  test('E-10: a network error with a saved tag is a network failure and the '
      'store is untouched', () async {
    final backend = ConditionalBackend([])
      ..save(_listA, entityTag: '"v1"')
      ..networkFailure = const SocketException('offline');
    final before = backend.store.payload;

    await expectLater(
      backend.reader().readAll(),
      throwsA(isA<MovieNetworkFailure>()),
    );
    expect(backend.store.payload, same(before));
  });

  test('E-11: the ETag header is read whatever its case', () async {
    for (final name in ['ETag', 'etag']) {
      final backend = ConditionalBackend([
        http.Response.bytes(_listA, 200, headers: {name: '"v1"'}),
      ]);

      await backend.reader().readAll();

      expect(backend.store.payload?.entityTag, '"v1"', reason: name);
    }
  });

  test('E-12: the second refresh sends the tag the first one saved', () async {
    final backend = ConditionalBackend([
      ConditionalBackend.ok(_listA, entityTag: '"v1"'),
      ConditionalBackend.notModified(),
    ]);

    await backend.reader().readAll();
    await backend.reader().readAll();

    expect(backend.sentEntityTags, [null, '"v1"']);
  });
}
