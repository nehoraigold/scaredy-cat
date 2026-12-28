import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../tool/export_movies.dart';
import 'export_samples.dart';

const _marker = 'COPYRIGHTED-MARKER-TEXT';
const _environment = {'TMDB_API_KEY': 'secret-token'};

final _alien = ExportSamples.listing('alien');
final _unknown = ExportSamples.listing('unknown', title: 'Unknown');

void main() {
  late Directory folder;
  late List<Uri> requests;
  late int clients;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('export_movies');
    requests = [];
    clients = 0;
    final page = ExportSamples.page(description: _marker);
    for (final MapEntry(:key, :value) in {
      'pages/full-movie-list.html': ExportSamples.index([_alien, _unknown]),
      'pages/alien.html': page,
      'pages/unknown.html': page,
      'choices.json': '{}',
    }.entries) {
      File('${folder.path}/$key')
        ..createSync(recursive: true)
        ..writeAsStringSync(value);
    }
  });
  tearDown(() => folder.deleteSync(recursive: true));

  File file(String name) => File('${folder.path}/$name');

  /// TMDB knows Alien, and fails with [unknownStatus] for anything else.
  Future<int> export({
    List<String> arguments = const [],
    Map<String, String> environment = _environment,
    int unknownStatus = 200,
  }) => exportMovies(
    arguments,
    environment,
    () {
      clients++;
      return MockClient((request) async {
        requests.add(request.url);
        final isAlien = request.url.queryParameters['query'] == 'Alien';
        if (isAlien) return ExportSamples.response(ExportSamples.tmdbAlien);
        return http.Response('{"results":[]}', unknownStatus);
      });
    },
    workFolder: folder.path,
    choicesPath: file('choices.json').path,
  );

  test('AC-8: neither file has a description or the site text', () async {
    expect(await export(), 0);

    for (final name in ['seed.json', 'review.json']) {
      final text = file(name).readAsStringSync();
      expect(text, isNot(contains(_marker)), reason: name);
      expect(text, isNot(contains('description')), reason: name);
      expect(text, isNot(contains('sourceDescription')), reason: name);
    }
    final seed = jsonDecode(file('seed.json').readAsStringSync());
    expect(seed, containsPair('movies', [containsPair('id', 'tmdb-348')]));
    expect(file('review.json').readAsStringSync(), contains('"unknown"'));
    expect(requests.every((url) => url.host == 'api.themoviedb.org'), isTrue);
  });

  test('AC-25: a TMDB failure writes nothing but keeps answers', () async {
    expect(await export(unknownStatus: 401), 1);

    expect(file('seed.json').existsSync(), isFalse);
    expect(file('review.json').existsSync(), isFalse);
    expect(file('tmdb_answers.json').readAsStringSync(), contains('Alien'));
  });

  test('AC-27: a missing or blank key stops before any download', () async {
    expect(await export(environment: {}), 1);
    expect(await export(environment: {'TMDB_API_KEY': '  '}), 1);
    expect(clients, 0);
  });

  test('AC-27: the key is never accepted as an argument', () async {
    expect(await export(arguments: ['secret-token'], environment: {}), 1);
    expect(await export(arguments: ['--key', 'secret-token']), 1);
    expect(clients, 0);
  });

  test('AC-27: a malformed choices file stops before any download', () async {
    file('choices.json').writeAsStringSync('{"alien": 0}');

    expect(await export(), 1);
    expect(clients, 0);
  });

  test('AC-28: an empty movie list writes an empty seed', () async {
    file('pages/full-movie-list.html')
        .writeAsStringSync(ExportSamples.index([]));

    expect(await export(), 0);
    final seed = jsonDecode(file('seed.json').readAsStringSync());
    expect(seed, containsPair('movies', isEmpty));
  });
}
