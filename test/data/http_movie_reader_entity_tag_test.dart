import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/movie_payloads.dart';
import 'conditional_backend.dart';

final _listA = MoviePayloads.encodeMovies([
  {'title': 'Film A'},
]);
final _listB = MoviePayloads.encodeMovies([
  {'title': 'Film B'},
]);

void main() {
  test('AC-1: a 200 with an ETag saves the body with that tag', () async {
    final backend = ConditionalBackend([
      ConditionalBackend.ok(_listA, entityTag: '"v1"'),
    ]);

    await backend.reader().readAll();

    expect(backend.store.payload?.bytes, _listA);
    expect(backend.store.payload?.entityTag, '"v1"');
  });

  test('AC-2: a saved tag is sent exactly as If-None-Match', () async {
    final backend = ConditionalBackend([ConditionalBackend.notModified()])
      ..save(_listA, entityTag: 'W/"v1"');

    await backend.reader().readAll();

    expect(backend.sentEntityTags, ['W/"v1"']);
  });

  test('AC-3, E-4, E-9: no If-None-Match with nothing saved, a saved list '
      'with no tag, or a list from another API version', () async {
    final cases = <String, void Function(ConditionalBackend)>{
      'empty store': (_) {},
      'no tag': (backend) => backend.save(_listA),
      'other version': (backend) =>
          backend.save(_listA, entityTag: '"v1"', version: 'v2'),
    };
    for (final MapEntry(key: name, value: arrange) in cases.entries) {
      final backend = ConditionalBackend([ConditionalBackend.ok(_listB)]);
      arrange(backend);

      await backend.reader().readAll();

      expect(backend.sentEntityTags, [null], reason: name);
    }
  });

  test('AC-5, AC-7: a 304 returns the saved films, keeps the bytes and tag, '
      'and re-dates the saved list', () async {
    final backend = ConditionalBackend([ConditionalBackend.notModified()])
      ..save(_listA, entityTag: '"v1"');

    final movies = await backend.reader().readAll();

    expect(movies.map((movie) => movie.title), ['Film A']);
    expect(backend.store.payload?.bytes, _listA);
    expect(backend.store.payload?.entityTag, '"v1"');
    expect(backend.store.payload?.savedAt, backend.clock.current);
  });

  test('AC-8: a 200 replaces both the list and its tag', () async {
    final backend = ConditionalBackend([
      ConditionalBackend.ok(_listB, entityTag: '"v2"'),
    ])..save(_listA, entityTag: '"v1"');

    final movies = await backend.reader().readAll();

    expect(movies.map((movie) => movie.title), ['Film B']);
    expect(backend.store.payload?.bytes, _listB);
    expect(backend.store.payload?.entityTag, '"v2"');
  });

  test('AC-9: a 200 with no ETag drops the old tag, so the next GET is '
      'unconditional', () async {
    final backend = ConditionalBackend([
      ConditionalBackend.ok(_listB),
      ConditionalBackend.ok(_listA),
    ])..save(_listA, entityTag: '"v1"');

    await backend.reader().readAll();
    expect(backend.store.payload?.bytes, _listB);
    expect(backend.store.payload?.entityTag, isNull);

    await backend.reader().readAll();
    expect(backend.sentEntityTags, ['"v1"', null]);
  });

  test('AC-10: a backend that never sends an ETag gets unconditional GETs '
      'that each save and return films', () async {
    final backend = ConditionalBackend([
      for (var index = 0; index < 3; index++) ConditionalBackend.ok(_listA),
    ]);

    for (var index = 0; index < 3; index++) {
      expect(await backend.reader().readAll(), hasLength(1));
    }

    expect(backend.sentEntityTags, [null, null, null]);
    expect(backend.store.writeCount, 3);
  });

  test('AC-11: other statuses fail with their status and leave the store '
      'untouched, with and without a saved tag', () async {
    for (final tag in [null, '"v1"']) {
      for (final status in [404, 500, 503, 401, 301]) {
        final backend = ConditionalBackend([http.Response('', status)])
          ..save(_listA, entityTag: tag);
        final before = backend.store.payload;

        await expectLater(
          backend.reader().readAll(),
          throwsA(_serverFailure(status)),
          reason: '$status, $tag',
        );
        expect(backend.store.payload, same(before), reason: '$status, $tag');
      }
    }
  });

  test('AC-12: a 304 to an unconditional GET is a server failure', () async {
    final backend = ConditionalBackend([ConditionalBackend.notModified()]);

    await expectLater(backend.reader().readAll(), throwsA(_serverFailure(304)));
  });
}

Matcher _serverFailure(int status) => isA<MovieServerFailure>().having(
  (failure) => failure.statusCode,
  'statusCode',
  status,
);
