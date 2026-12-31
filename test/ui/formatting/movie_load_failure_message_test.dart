import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_load_failure_message.dart';

const _failures = <MovieLoadFailure>[
  MovieNetworkFailure(),
  MovieServerFailure(503),
  MovieDataFailure(),
];

void main() {
  test('AC-4: every failure kind has a non-empty, distinct title', () {
    final messages = _failures.map(MovieLoadFailureMessage.of).toList();

    for (final message in messages) {
      expect(message.title, isNotEmpty);
      expect(message.detail, isNotEmpty);
    }
    expect(messages.map((message) => message.title).toSet(), hasLength(3));
  });

  test('#326 AC-11: the network title is the new copy; the rest is as '
      'before', () {
    final network = MovieLoadFailureMessage.of(const MovieNetworkFailure());
    final data = MovieLoadFailureMessage.of(const MovieDataFailure());
    final server = MovieLoadFailureMessage.of(const MovieServerFailure(503));

    expect(network.title, "Can't reach the server");
    expect(network.detail, 'Check your connection and try again.');
    expect(data.title, "We couldn't read the movie list");
    expect(data.detail, 'Please try again later.');
    expect(server.title, 'The movie server had a problem');
    expect(server.detail, 'Error 503. Please try again later.');
  });

  test('AC-4: a server failure names its status code', () {
    final message = MovieLoadFailureMessage.of(const MovieServerFailure(418));

    expect(message.detail, contains('418'));
  });

  test('#159 E-8: the message has no icon, so the cat is the only image', () {
    final source = File(
      'lib/ui/formatting/movies/movie_load_failure_message.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('icon')));
    expect(source, isNot(contains('IconData')));
  });
}
