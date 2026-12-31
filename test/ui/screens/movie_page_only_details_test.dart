import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/full_movie.dart';
import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'full_movie_harness.dart';
import 'movie_page_harness.dart';
import 'movies_list_spoiler_harness.dart';
import 'movies_screen_harness.dart';

void main() {
  for (final spoilerFree in [false, true]) {
    testWidgets('#407 AC-17: with spoiler-free $spoilerFree the page shows the '
        'same details and cut note', (tester) async {
      final movie = buildFullMovie();
      await openMoviePage(tester, movie, spoilerFree: spoilerFree);

      expect(textsIn(tester, movieDetails), fullMovieLines);
      expect(textsIn(tester, cutNote), [scareTimesNote]);
    });
  }

  testWidgets('#407 AC-18: the Movies row and search results show none of the '
      'details', (tester) async {
    final handle = tester.ensureSemantics();
    final movie = buildFullMovie();
    await AppHarness([movie]).pump(tester);
    expect(movieRowLabels(tester).single, startsWith(movie.title));
    expectNoPageOnlyDetail();

    await openSearch(tester);
    await tester.enterText(movieSearchInput, movie.title);
    await tester.pumpAndSettle();
    expect(movieRowLabels(tester).single, startsWith(movie.title));
    expectNoPageOnlyDetail();
    handle.dispose();
  });

  testWidgets('#407 AC-18: Ready shows none of the details', (tester) async {
    final handle = tester.ensureSemantics();
    await openMoviePage(tester, buildFullMovie(), spoilerFree: false);

    await openReadyScreen(tester);

    expect(find.byType(ReadyScreen), findsOneWidget);
    expectNoPageOnlyDetail();
    handle.dispose();
  });

  testWidgets('#407 AC-18: the timer shows none of the details while playing, '
      'paused or finished', (tester) async {
    final handle = tester.ensureSemantics();
    final movie = buildFullMovie();
    final app = await startWatching(tester, movie);
    expect(find.text(PlaybackPhaseLabel.next), findsOneWidget);
    expectNoPageOnlyDetail();

    await tapPlaybackControl(tester);
    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    expectNoPageOnlyDetail();

    await tapPlaybackControl(tester);
    await tickTo(tester, app, movie.runtime!);
    expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
    expectNoPageOnlyDetail();
    handle.dispose();
  });

  testWidgets('#407 AC-18: the now-playing bar shows none of the details', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await playThenLeave(tester, movie: buildFullMovie());

    expect(nowPlayingBar, findsOneWidget);
    expectNoPageOnlyDetail();
    handle.dispose();
  });

  testWidgets('#407 AC-19: while the full movie plays, another movie page '
      'shows only its own details', (tester) async {
    final playing = buildFullMovie();
    final browsed = buildMovie(
      title: 'Quiet Film',
      year: '2001',
      certification: 'pg-13',
      genres: ['drama'],
      jumpScares: [scareAt(seconds(5))],
    );
    final app = AppHarness([playing, browsed]);
    await app.pump(tester);
    await app.openMovie(tester, playing.title);
    await watchMovie(tester);
    await app.systemBack(tester);

    await app.openMovie(tester, browsed.title);

    expect(find.byType(MovieScreen), findsOneWidget);
    expect(nowPlayingBar, findsOneWidget);
    expect(textsIn(tester, movieDetails), ['2001 · Rated PG-13', 'Drama']);
    expectNoCutMention();
  });
}
