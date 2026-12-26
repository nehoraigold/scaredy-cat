import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/movie_card.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../material_app_harness.dart';

/// Pumps [MoviesScreen] over [movies], with the providers that a pushed movie
/// screen needs, and returns the selection that Watch Movie updates.
Future<MovieSelection> pumpMoviesScreen(
  WidgetTester tester,
  List<Movie> movies,
) async {
  final selection = MovieSelection();
  addTearDown(selection.dispose);
  await pumpInMaterialApp(tester, MoviesScreen(movies), selection: selection);
  return selection;
}

/// Types [query] into the search field and rebuilds.
Future<void> searchMovies(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(SearchBar), query);
  await tester.pump();
}

/// The screen's own scrollable, not the one inside the search field.
final moviesScrollable = find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

/// The card that shows [title].
Finder movieCardFor(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(MovieCard));

/// The titles of the cards on screen, top to bottom.
List<String> shownTitles(WidgetTester tester) => [
  for (final card in tester.widgetList<MovieCard>(find.byType(MovieCard)))
    card.movie.title,
];
