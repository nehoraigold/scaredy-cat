import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/sample_movies.dart';
import '../large_text_phone.dart';
import 'movies_screen_harness.dart';

final _longTitle = buildMovie(
  title: List.filled(10, 'Haunting').join(' '),
  year: '2001',
  jumpScares: SampleMovies.haunting.jumpScares,
);
final _movies = [
  ...SampleMovies.two,
  _longTitle,
  for (var i = 1; i <= 4; i++) buildMovie(title: 'Movie $i'),
];

void main() {
  testWidgets('AC-20: at 2x text the list scrolls and the last card opens', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);
    await pumpMoviesScreen(tester, _movies);
    final lastCard = movieCardFor(_movies.last.title);

    await tester.scrollUntilVisible(
      lastCard,
      100,
      scrollable: moviesScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(lastCard);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      tester.widget<MovieScreen>(find.byType(MovieScreen)).movie,
      _movies.last,
    );
  });

  testWidgets('AC-20: at 2x text the empty state is whole and reachable', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);
    await pumpMoviesScreen(tester, _movies);

    await searchMovies(tester, 'zzz');
    await tester.ensureVisible(find.text(MoviesScreen.emptyDetail));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final detail = tester.getRect(find.text(MoviesScreen.emptyDetail));
    expect(detail.bottom, lessThanOrEqualTo(640));
    expect(detail.left, greaterThanOrEqualTo(0));
    expect(detail.right, lessThanOrEqualTo(360));
  });

  testWidgets('AC-22, #200: header, heading, cards, then the search button '
      'in the bottom bar', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMoviesScreen(tester, SampleMovies.two);

    final spoken = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        if (node.label.isNotEmpty || node.hint.isNotEmpty)
          node.label.isEmpty ? node.hint : node.label,
    ];

    expect(spoken, [
      appName,
      MoviesScreen.listHeading,
      SortFilterButton.semanticLabel,
      'The Haunting, 1999, 1 jump scare',
      'Quiet Film, No jump scares',
      MovieSearchField.hint,
    ]);
    handle.dispose();
  });
}
