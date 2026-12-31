import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'movie_page_harness.dart';
import 'movie_summary_harness.dart';
import 'movies_screen_harness.dart';

const _runtime = Duration(minutes: 90);

Movie _shortMovie() => buildMovie(
  title: 'Alien',
  runtime: _runtime,
  jumpScares: [scareAt(seconds(300))],
  description: premise,
);

/// Checks that neither the card nor its text is seen or heard.
void _expectNoSummary() {
  final words = RegExp('Summary|distress');
  expect(find.textContaining(words, findRichText: true), findsNothing);
  expect(find.semantics.byLabel(words), findsNothing);
}

void main() {
  testWidgets('#365 AC-27: while another movie plays, Summary works as usual '
      'and stays open through its clock and its end', (tester) async {
    final browsed = describedMovie();
    final app = AppHarness([nowPlayingMovie, browsed]);
    await app.pump(tester);
    await app.openMovie(tester, nowPlayingMovie.title);
    await watchMovie(tester);
    await app.systemBack(tester);
    await app.openMovie(tester, browsed.title);
    expect(nowPlayingBar, findsOneWidget);
    expect(summaryText, findsNothing);
    await tapSummary(tester);
    expect(summaryText, findsOneWidget);

    for (final elapsed in [seconds(10), seconds(140), seconds(5000)]) {
      await tickTo(tester, app, elapsed);
      expect(summaryText, findsOneWidget);
    }
    app.autoEndTimer.fire();
    await tester.pumpAndSettle();

    expect(nowPlayingBar, findsNothing);
    expect(summaryText, findsOneWidget);
  });

  testWidgets('#365 AC-28: Ready shows no Summary', (tester) async {
    final handle = tester.ensureSemantics();
    await openMoviePage(tester, _shortMovie(), spoilerFree: false);

    await openReadyScreen(tester);

    expect(find.byType(ReadyScreen), findsOneWidget);
    _expectNoSummary();
    handle.dispose();
  });

  testWidgets('#365 AC-28: the timer shows no Summary while playing, paused '
      'or finished', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await startWatching(tester, _shortMovie());
    expect(find.text(PlaybackPhaseLabel.next), findsOneWidget);
    _expectNoSummary();

    await tapPlaybackControl(tester);
    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    _expectNoSummary();

    await tapPlaybackControl(tester);
    await tickTo(tester, app, _runtime);
    expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
    _expectNoSummary();
    handle.dispose();
  });

  testWidgets('#365 AC-29: Movies never shows or searches a description', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await AppHarness([_shortMovie()]).pump(tester);
    expect(find.byType(MovieRow), findsOneWidget);
    _expectNoSummary();

    await searchMovies(tester, 'alien');
    await tester.pumpAndSettle();
    expect(find.byType(MovieRow), findsOneWidget);

    await searchMovies(tester, 'crew');
    await tester.pumpAndSettle();
    expect(find.byType(MovieRow), findsNothing);
    handle.dispose();
  });
}
