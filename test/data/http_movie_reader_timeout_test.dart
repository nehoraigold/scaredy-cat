import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/data/movies/http_movie_reader.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/mock_backend.dart';
import '../fakes/recording_refresh_failure_reporter.dart';
import '../fakes/unsaved_movie_download_cache.dart';

/// A reader at its default timeout over a backend that never answers.
HttpMovieReader _silentBackend() => HttpMovieReader(
  client: MockClient((_) => Completer<http.Response>().future),
  cache: const UnsavedMovieDownloadCache(),
  baseUri: MockBackend.baseUri,
);

void main() {
  test('AC-7: a silent backend is still pending at 14 s and fails as a '
      'network failure at 15 s', () {
    fakeAsync((async) {
      Object? failure;
      unawaited(
        _silentBackend().readAll().then<void>(
          (_) {},
          onError: (Object error) => failure = error,
        ),
      );

      async.elapse(const Duration(seconds: 14));
      expect(failure, isNull);

      async.elapse(const Duration(seconds: 1));
      expect(failure, isA<MovieNetworkFailure>());
    });
  });

  test('AC-7: with nothing saved, the timeout reaches the error screen', () {
    fakeAsync((async) {
      final controller = MovieListController(
        _silentBackend(),
        failures: RecordingRefreshFailureReporter(),
        canRefresh: true,
        saved: FakeSavedMovieListReader(),
      );
      unawaited(controller.load());

      async.elapse(const Duration(seconds: 14));
      expect(controller.state, isA<MovieListLoading>());

      async.elapse(const Duration(seconds: 1));
      expect(
        (controller.state as MovieListFailed).failure,
        isA<MovieNetworkFailure>(),
      );
    });
  });
}
