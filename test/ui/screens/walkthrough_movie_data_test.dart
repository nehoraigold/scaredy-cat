import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../settings/general_harness.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'settings_screen_harness.dart';
import 'walkthrough_harness.dart';

final _movie = movieWithScaresAt('Zombie Lullaby', [
  const Duration(minutes: 47, seconds: 11),
], description: 'Cellar hatch');
final _otherMovie = movieWithScaresAt('Moth House', [
  const Duration(minutes: 58, seconds: 39),
]);

/// Any of the two movies' titles, scare times or descriptions.
final _movieData = RegExp(r'Zombie|Moth House|47:11|58:39|Cellar|Scare at');

void _expectNoMovieData() {
  expect(find.textContaining(_movieData), findsNothing);
  expect(find.semantics.byLabel(_movieData), findsNothing);
  expect(find.semantics.byValue(_movieData), findsNothing);
}

void main() {
  for (final isSpoilerFree in [true, false]) {
    testWidgets('#547 AC-27: with Spoiler-free ${isSpoilerFree ? 'on' : 'off'} '
        'no step shows or says anything from a movie', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = AppHarness([
        _movie,
        _otherMovie,
      ], preferenceStore: spoilerFreeStore(isSpoilerFree));
      await app.pump(tester);
      await app.openMovie(tester, _movie.title);
      await watchMovie(tester);
      await tickTo(tester, app, seconds(5));
      await app.systemBack(tester);

      await openWalkthrough(tester);
      for (final step in WalkthroughStep.values) {
        expectStep(step);
        _expectNoMovieData();
        if (step.next != null) await tapAndSettle(tester, nextButton);
      }
      semantics.dispose();
    });
  }

  testWidgets('#547 AC-28: with no movie list it still works, and Movies '
      'shows the load error afterwards', (tester) async {
    final app = AppHarness.reading(
      FakeMovieReader.failing(const MovieNetworkFailure()),
    );
    await pumpWalkthrough(tester, app: app);

    for (final step in WalkthroughStep.values) {
      expectStep(step);
      expect(find.byType(MovieLoadErrorView), findsNothing);
      if (step.next != null) await tapAndSettle(tester, nextButton);
    }
    await tapAndSettle(tester, doneButton);

    await tapBarTab(tester, 'Movies');
    expect(find.byType(MovieLoadErrorView), findsOneWidget);
  });
}
