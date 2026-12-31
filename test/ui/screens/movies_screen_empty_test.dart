import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/components/status/status_view.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import 'movies_screen_harness.dart';

const _noMatch = 'zzz';

void _expectEmptyState() {
  expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  expect(find.text(MoviesScreen.emptyDetail), findsOneWidget);
  expect(find.byType(MovieRow), findsNothing);
  expect(find.byType(SectionHeading), findsNothing);
}

void main() {
  testWidgets('AC-16: no match shows the message and keeps the query', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, SampleMovies.two);

    await searchMovies(tester, _noMatch);

    _expectEmptyState();
    expect(searchFieldText(tester), _noMatch);
  });

  testWidgets('AC-17: a matching query brings the cards back', (tester) async {
    await pumpMoviesScreen(tester, SampleMovies.two);
    await searchMovies(tester, _noMatch);

    await searchMovies(tester, 'quiet');

    expect(shownTitles(tester), [SampleMovies.quietFilm.title]);
    expect(find.byType(StatusView), findsNothing);
  });

  testWidgets('AC-18: an empty movie list shows the empty state', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, const []);

    expect(tester.takeException(), isNull);
    _expectEmptyState();
  });

  testWidgets('AC-21: the empty message is centered horizontally', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await pumpMoviesScreen(tester, const []);

    for (final text in [MoviesScreen.emptyTitle, MoviesScreen.emptyDetail]) {
      final center = tester.getCenter(find.text(text));
      expect(center.dx, moreOrLessEquals(180, epsilon: 0.5));
    }
  });
}
