import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/domain/jump_scare_type.dart';

import '../fakes/mock_backend.dart';
import '../fakes/movie_payloads.dart';

void main() {
  const twoMovies = [
    {
      'title': 'The Haunting',
      'director': 'Jane Doe',
      'year': '1999',
      'jumpScares': [
        {'time': '0:10:00', 'description': 'First', 'type': 'minor'},
        {'time': '1:05:30', 'description': 'Second', 'type': 'major'},
      ],
    },
    {'title': 'Quiet Film', 'director': 'John Roe', 'year': '2001'},
  ];

  test('AC-8: returns every movie with its fields and jump scares', () async {
    final movies = await MockBackend.respondingJson(
      MoviePayloads.withIds(twoMovies),
    ).readAll();

    expect(movies.map((movie) => movie.title), ['The Haunting', 'Quiet Film']);
    expect(movies.first.director, 'Jane Doe');
    expect(movies.first.year, '1999');
    final scares = movies.first.jumpScares;
    expect(scares.map((scare) => scare.description), ['First', 'Second']);
    expect(scares.map((scare) => scare.type), [
      JumpScareType.minor,
      JumpScareType.major,
    ]);
    expect(scares.last.time, const Duration(hours: 1, minutes: 5, seconds: 30));
  });

  test('decoded jump scare lists cannot be modified', () async {
    final movies = await MockBackend.respondingJson(
      MoviePayloads.withIds(twoMovies),
    ).readAll();

    expect(() => movies.first.jumpScares.clear(), throwsUnsupportedError);
  });

  test('AC-9: sends a GET to <base>/movies over https', () async {
    late http.BaseRequest sent;
    final reader = MockBackend.withHandler((request) async {
      sent = request;
      return http.Response('{"movies": []}', 200);
    });

    await reader.readAll();

    expect(sent.method, 'GET');
    expect(sent.url.toString(), 'https://api.example.com/v1/movies');
    expect(sent.url.scheme, 'https');
  });

  test('#279 AC-16: a /v1/ base reads <base>movies with ids', () async {
    late Uri sent;
    final reader = MockBackend.withHandler((request) async {
      sent = request.url;
      return http.Response.bytes(MoviePayloads.twoMovies, 200);
    });

    final movies = await reader.readAll();

    expect(MockBackend.baseUri.path, endsWith('/v1/'));
    expect(sent.path, '/v1/movies');
    expect(movies.map((movie) => movie.id), ['tmdb-1', 'tmdb-2']);
  });

  test('AC-10: an empty array is an empty list, not a failure', () async {
    expect(
      await MockBackend.respondingText('{"movies": []}').readAll(),
      isEmpty,
    );
  });

  test('AC-11: decodes non-ASCII titles as UTF-8 without a charset', () async {
    final bytes = utf8.encode(
      jsonEncode(
        MoviePayloads.withIds([
          {'title': 'Amélie'},
          {'title': '千と千尋'},
        ]),
      ),
    );
    final reader = MockBackend.withHandler(
      (_) async => http.Response.bytes(
        bytes,
        200,
        headers: {'content-type': 'application/json'},
      ),
    );

    final movies = await reader.readAll();

    expect(movies.map((movie) => movie.title), ['Amélie', '千と千尋']);
  });

  test('AC-12: applies defaults for optional fields and scare types', () async {
    final movies = await MockBackend.respondingJson(
      MoviePayloads.withIds([
        {'title': 'Bare'},
        {
          'title': 'Scary',
          'jumpScares': [
            {'time': '0:00:01', 'type': 'major'},
            {'time': '0:00:02', 'type': 'minor'},
            {'time': '0:00:03', 'type': 'huge'},
          ],
        },
      ]),
    ).readAll();

    expect(movies.first.director, isNull);
    expect(movies.first.year, isNull);
    expect(movies.first.jumpScares, isEmpty);
    final scares = movies.last.jumpScares;
    expect(scares.map((scare) => scare.description), ['', '', '']);
    expect(scares.map((scare) => scare.type), [
      JumpScareType.major,
      JumpScareType.minor,
      JumpScareType.unknown,
    ]);
  });

  test('E-2: decodes 1000 movies', () async {
    final many = List.generate(1000, (index) => {'title': 'Movie $index'});

    expect(
      await MockBackend.respondingJson(MoviePayloads.withIds(many)).readAll(),
      hasLength(1000),
    );
  });
}
