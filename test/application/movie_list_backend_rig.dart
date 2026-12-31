import 'package:http/http.dart' as http;
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/data/movies/current_movie_payload.dart';
import 'package:scaredy_cat/data/movies/stored_movie_download_cache.dart';
import 'package:scaredy_cat/data/movies/stored_movie_list_reader.dart';

import '../fakes/fake_wall_clock.dart';
import '../fakes/in_memory_movie_payload_store.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/mock_backend.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/recording_refresh_failure_reporter.dart';

/// A backend build's movie list over the real save path (download cache,
/// stored reader) and a scripted backend, so a test can launch the app
/// again on what the last run saved.
class MovieListBackendRig {
  static final listA = MoviePayloads.encodeMovies([
    {'title': 'Film A'},
  ]);
  static final listB = MoviePayloads.encodeMovies([
    {'title': 'Film B1'},
    {'title': 'Film B2'},
  ]);

  final store = InMemoryMoviePayloadStore();
  final clock = FakeWallClock();
  final failures = RecordingRefreshFailureReporter();

  /// What the backend answers next. A 304 has no body.
  List<int> payload = listA;
  int status = 200;
  String? entityTag;
  int requests = 0;

  /// The `If-None-Match` of every request, null where none was sent.
  final sentEntityTags = <String?>[];

  MovieListController launch() {
    const decoder = InlineMovieListDecoder();
    final current = CurrentMoviePayload(store: store);
    return MovieListController(
      MockBackend.withHandler(
        _answer,
        cache: StoredMovieDownloadCache(
          current: current,
          store: store,
          decoder: decoder,
          now: clock.call,
        ),
      ),
      failures: failures,
      canRefresh: true,
      saved: StoredMovieListReader(current: current, decoder: decoder),
      now: clock.call,
    );
  }

  Future<http.Response> _answer(http.Request request) async {
    requests++;
    sentEntityTags.add(request.headers['If-None-Match']);
    final headers = {'etag': ?entityTag};
    if (status == 304) return http.Response('', 304, headers: headers);
    return http.Response.bytes(payload, status, headers: headers);
  }

  /// Launches once with [payload], so a list is saved, then resets the
  /// request count.
  Future<void> saveList(List<int> payload) async {
    this.payload = payload;
    final controller = launch();
    await controller.load();
    controller.dispose();
    requests = 0;
    sentEntityTags.clear();
  }
}

/// The titles on screen, or null when no list is showing.
List<String>? titlesOf(MovieListController controller) =>
    switch (controller.state) {
      MovieListLoaded(:final movies) => [
        for (final movie in movies) movie.title,
      ],
      _ => null,
    };
