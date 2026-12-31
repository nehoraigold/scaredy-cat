import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

import '../fakes/mock_backend.dart';
import '../fakes/movie_payloads.dart';

void main() {
  Future<void> expectFailure<T extends MovieLoadFailure>(
    MovieReader reader, {
    String? reason,
  }) async {
    await expectLater(reader.readAll(), throwsA(isA<T>()), reason: reason);
  }

  test('AC-13: a ClientException is a network failure', () async {
    await expectFailure<MovieNetworkFailure>(
      MockBackend.withHandler(
        (_) async => throw http.ClientException('connection refused'),
      ),
    );
  });

  test('AC-14: a SocketException is a network failure', () async {
    await expectFailure<MovieNetworkFailure>(
      MockBackend.withHandler(
        (_) async => throw const SocketException('no route to host'),
      ),
    );
  });

  test(
    'AC-15: a backend that never answers times out as a network failure',
    () async {
      final reader = MockBackend.withHandler(
        (_) => Completer<http.Response>().future,
        timeout: const Duration(milliseconds: 10),
      );

      await expectFailure<MovieNetworkFailure>(reader);
    },
  );

  test(
    'AC-16: any status but 200 is a server failure with that status',
    () async {
      for (final status in [404, 500, 503, 201, 301]) {
        await expectLater(
          MockBackend.respondingText('[]', status: status).readAll(),
          throwsA(
            isA<MovieServerFailure>().having(
              (failure) => failure.statusCode,
              'statusCode',
              status,
            ),
          ),
          reason: '$status',
        );
      }
    },
  );

  test('AC-17: bytes that are not UTF-8 are a data failure', () async {
    await expectFailure<MovieDataFailure>(
      MockBackend.respondingBytes([0xFF, 0xFE]),
    );
  });

  test('AC-18: invalid JSON is a data failure', () async {
    for (final body in ['not json', '{"a":', '']) {
      await expectFailure<MovieDataFailure>(
        MockBackend.respondingText(body),
        reason: body,
      );
    }
  });

  test('#279 AC-17: the old top-level array is a data failure', () async {
    await expectFailure<MovieDataFailure>(
      MockBackend.respondingJson(MoviePayloads.twoMoviesJson),
    );
  });

  test('AC-19: JSON of the wrong shape is a data failure', () async {
    final wrongFilms = <List<Map<String, Object?>>>[
      [
        {'director': 'No title'},
      ],
      [
        {'title': 42},
      ],
      [
        {'title': 'Numeric year', 'year': 1999},
      ],
      for (final time in ['1:02', 'abc', '1:2:3:4', ''])
        [
          {
            'title': 'Bad time',
            'jumpScares': [
              {'time': time},
            ],
          },
        ],
      [
        {'title': 'Bad scares', 'jumpScares': 'none'},
      ],
    ];
    final wrongShapes = <Object?>[
      {'title': 'Not a list'},
      MoviePayloads.wrap(['not an object']),
      for (final films in wrongFilms) MoviePayloads.withIds(films),
    ];
    for (final json in wrongShapes) {
      await expectFailure<MovieDataFailure>(
        MockBackend.respondingJson(json),
        reason: '$json',
      );
    }
  });

  test('AC-20: an Error from the client propagates unchanged', () async {
    final reader = MockBackend.withHandler(
      (_) async => throw StateError('bug'),
    );

    await expectLater(reader.readAll(), throwsStateError);
  });
}
