import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scaredy_cat/data/movies/http_movie_reader.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/mock_backend.dart';
import '../fakes/sample_movies.dart';
import '../fakes/sequenced_movie_reader.dart';
import '../fakes/unsaved_movie_download_cache.dart';
import '../ui/main_screen_harness.dart';
import '../ui/pull_to_refresh_driver.dart';
import '../ui/refresh_notice_driver.dart';

final _quiet = SampleMovies.quietFilm.title;

/// A backend that never answers, so only the reader's timeout ends a call.
HttpMovieReader _silentBackend() => HttpMovieReader(
  client: MockClient((_) => Completer<http.Response>().future),
  cache: const UnsavedMovieDownloadCache(),
  baseUri: MockBackend.baseUri,
);

void main() {
  testWidgets('AC-11: a pull on a silent backend ends at the 15 s timeout '
      'with the notice', (tester) async {
    await tester.pumpWidget(
      MainScreenHarness(
        SequencedMovieReader([
          FakeMovieReader.returning(SampleMovies.two),
          _silentBackend(),
        ]),
        saved: FakeSavedMovieListReader.holding(SampleMovies.two),
      ),
    );
    await tester.pumpAndSettle();

    await PullToRefreshDriver.pullAndRelease(tester);
    await tester.pump(const Duration(seconds: 14));
    expect(RefreshNoticeDriver.notice, findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(RefreshNoticeDriver.notice, findsOneWidget);
    await tester.pumpAndSettle();
    expect(PullToRefreshDriver.holdExtent(tester), 0);
    await tester.pump(const Duration(seconds: 8));
  });

  testWidgets('AC-42: a 2-day-old list with a failing download shows with '
      'one notice; a good pull then shows the new list and no notice', (
    tester,
  ) async {
    final app = await RefreshNoticeDriver.launchFailing(tester);
    expect(find.text(SampleMovies.haunting.title), findsOneWidget);
    expect(RefreshNoticeDriver.notice, findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    await RefreshNoticeDriver.fadeOut(tester);

    app.reader.returnNext(SampleMovies.two);
    await PullToRefreshDriver.pullAndRelease(tester);
    await PullToRefreshDriver.finishRefresh(tester);

    expect(find.text(_quiet), findsOneWidget);
    expect(RefreshNoticeDriver.anyNotice, findsNothing);
  });

  testWidgets('AC-43: a 1-hour-old list with a failing download shows no '
      'notice; a failing reopen 30 days on does', (tester) async {
    final app = await RefreshNoticeDriver.launchFailing(
      tester,
      savedAge: const Duration(hours: 1),
    );
    expect(RefreshNoticeDriver.anyNotice, findsNothing);

    app.reader.failNext(const MovieNetworkFailure());
    await app.reopenAfter(tester, const Duration(days: 30));
    await tester.pump();

    expect(RefreshNoticeDriver.notice, findsOneWidget);
    expect(app.reader.callCount, 2);
    await tester.pump(const Duration(seconds: 8));
  });
}
