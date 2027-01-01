import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_button.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_dock.dart';
import 'package:scaredy_cat/ui/navigation/tabs/home_tab.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../material_app_harness.dart';

/// Pumps [MoviesScreen] over [movies] above the search dock, with the
/// providers that a pushed movie screen needs, and returns the selection
/// that Watch Movie updates.
Future<MovieSelection> pumpMoviesScreen(
  WidgetTester tester,
  List<Movie> movies,
) async {
  final selection = MovieSelection();
  addTearDown(selection.dispose);
  await pumpInMaterialApp(
    tester,
    const Column(
      children: [
        Expanded(child: MoviesScreen()),
        MovieSearchDock(
          home: HomeTab(label: 'Movies', isSelected: true, select: _stay),
          nowPlaying: SizedBox.shrink(),
          tabBar: _noTabs,
        ),
      ],
    ),
    selection: selection,
    movies: movies,
  );
  return selection;
}

// The screen is pumped alone, so it is always the selected home tab.
void _stay() {}

Widget _noTabs({double? contentWidth}) => const SizedBox.shrink();

/// The text field inside the open search field.
final movieSearchInput = find.descendant(
  of: find.byType(MovieSearchField),
  matching: find.byType(TextField),
);

/// Opens search with the round button if it isn't open yet.
Future<void> openSearch(WidgetTester tester) async {
  if (find.byType(MovieSearchField).evaluate().isNotEmpty) return;
  await tester.tap(find.byType(MovieSearchButton));
  await tester.pumpAndSettle();
}

/// Taps the close button and waits for the bar to come back.
Future<void> closeSearch(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(MovieSearchButton.closeLabel));
  await tester.pumpAndSettle();
}

/// Opens search if needed, types [query] into the field and rebuilds.
Future<void> searchMovies(WidgetTester tester, String query) async {
  await openSearch(tester);
  await tester.enterText(movieSearchInput, query);
  await tester.pump();
}

/// The text currently in the search field.
String searchFieldText(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: movieSearchInput,
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

/// The screen's own scrollable, not the one inside the search field.
final moviesScrollable = find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

/// The card that shows [title].
Finder movieCardFor(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(MovieRow));

/// The titles of the cards on screen, top to bottom.
List<String> shownTitles(WidgetTester tester) => [
  for (final card in tester.widgetList<MovieRow>(find.byType(MovieRow)))
    card.movie.title,
];
