import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../tool/movie_data/tmdb_api.dart';
import '../../../tool/movie_data/tmdb_failure.dart';
import 'export_samples.dart';

const _token = 'secret-token';

TmdbApi _api(Future<http.Response> Function(http.Request) answer) =>
    TmdbApi(MockClient(answer), _token);

TmdbApi _answering(String body, {int status = 200}) =>
    _api((_) async => ExportSamples.response(body, status: status));

void main() {
  test(
    'AC-20: searches by title and year with the token in a header',
    () async {
      final requests = <http.Request>[];
      final found = await _api((request) async {
        requests.add(request);
        return ExportSamples.response(ExportSamples.tmdbAlien);
      }).search('Alien', year: '1979');

      final request = requests.single;
      expect(request.method, 'GET');
      expect(request.url.host, 'api.themoviedb.org');
      expect(request.url.path, '/3/search/movie');
      expect(request.url.queryParameters, {
        'query': 'Alien',
        'year': '1979',
        'include_adult': 'false',
      });
      expect(request.headers['authorization'], 'Bearer $_token');
      expect('${request.url}', isNot(contains(_token)));
      expect(
        [for (final it in found) it.toJson()],
        [
          {'id': 348, 'title': 'Alien', 'year': '1979'},
        ],
      );
    },
  );

  test('AC-20: searches without a year when none is given', () async {
    Uri? url;
    await _api((request) async {
      url = request.url;
      return http.Response('{"results":[]}', 200);
    }).search('Alien');

    expect(url!.queryParameters.containsKey('year'), isFalse);
  });

  test('AC-13: a result without a release date has no year', () async {
    final found = await _answering(
      '{"results":[{"id":1,"title":"Alien","release_date":""},'
      '{"id":2,"title":"Alien"}]}',
    ).search('Alien');

    expect([for (final it in found) it.year], [null, null]);
  });

  group('AC-25: fails with only the status or cause, never the token', () {
    final cases = {
      'HTTP 401': _answering('{}', status: 401),
      'HTTP 429': _answering('{}', status: 429),
      'HTTP 500': _answering('{}', status: 500),
      'malformed JSON': _answering('<html>'),
      'no results list': _answering('{"page":1}'),
      'a result without an id': _answering('{"results":[{"title":"A"}]}'),
      'network down': _api((_) async => throw http.ClientException('offline')),
    };
    for (final MapEntry(key: name, value: api) in cases.entries) {
      test(name, () async {
        await expectLater(
          api.search('Alien', year: '1979'),
          throwsA(
            isA<TmdbFailure>().having(
              (failure) => '$failure',
              'message',
              isNot(contains(_token)),
            ),
          ),
        );
      });
    }
  });

  test('reads only the directors from the credits', () async {
    http.Request? sent;
    final directors = await _api((request) async {
      sent = request;
      return ExportSamples.response(
        '{"id":348,"cast":[],"crew":[{"job":"Director","name":"Ridley Scott"},'
        '{"job":"Producer","name":"Walter Hill"}]}',
      );
    }).directorsOf(348);

    expect(directors, ['Ridley Scott']);
    expect(sent!.url.path, '/3/movie/348/credits');
    expect(sent!.headers['authorization'], 'Bearer $_token');
    expect('${sent!.url}', isNot(contains(_token)));
  });

  test('credits that fail or have no crew are a TmdbFailure', () async {
    for (final api in [
      _answering('{}', status: 404),
      _answering('{"id":348}'),
    ]) {
      await expectLater(api.directorsOf(348), throwsA(isA<TmdbFailure>()));
    }
  });
}
