import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/sample_movies.dart';
import '../find_glyph.dart';
import 'movies_screen_harness.dart';

final _alien = buildMovie(title: 'Alien');
final _three = [SampleMovies.haunting, _alien, SampleMovies.quietFilm];

Finder _inCard(Movie movie, Finder part) =>
    find.descendant(of: movieCardFor(movie.title), matching: part);

Movie _openedMovie(WidgetTester tester) =>
    tester.widget<MovieScreen>(find.byType(MovieScreen)).movie;

final _cardParts = <String, Finder Function(Movie)>{
  'title': (movie) => _inCard(movie, find.text(movie.title)),
  'subtitle': (movie) => _inCard(movie, find.textContaining('jump scare')),
  'chevron': (movie) => _inCard(movie, findGlyph(AppGlyph.rowChevron)),
};

void main() {
  group('AC-2: a tap anywhere on the card opens the movie', () {
    for (final MapEntry(key: part, value: finderFor) in _cardParts.entries) {
      testWidgets('AC-2: tapping the $part', (tester) async {
        await pumpMoviesScreen(tester, _three);

        await tester.tap(finderFor(_alien));
        await tester.pumpAndSettle();

        expect(_openedMovie(tester), _alien);
      });
    }

    testWidgets('AC-2: tapping the padding', (tester) async {
      await pumpMoviesScreen(tester, _three);
      final card = tester.getRect(movieCardFor(_alien.title));

      await tester.tapAt(card.topLeft + const Offset(4, 4));
      await tester.pumpAndSettle();

      expect(_openedMovie(tester), _alien);
    });
  });

  testWidgets('EC-11: opening a movie leaves the selection alone', (
    tester,
  ) async {
    final selection = await pumpMoviesScreen(tester, _three);

    await tester.tap(movieCardFor(_alien.title));
    await tester.pumpAndSettle();

    expect(_openedMovie(tester), _alien);
    expect(selection.value, isNull);
  });

  testWidgets('AC-3: the 2nd card opens the 2nd movie', (tester) async {
    await pumpMoviesScreen(tester, _three);

    await tester.tap(find.byType(MovieRow).at(1));
    await tester.pumpAndSettle();

    expect(_openedMovie(tester), _three[1]);
  });

  testWidgets('AC-4: two quick taps push only one movie screen', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, _three);

    await tester.tap(movieCardFor(_alien.title));
    await tester.tap(movieCardFor(_alien.title), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(MovieScreen), findsOneWidget);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsNothing);
    expect(navigator.canPop(), isFalse);
  });

  testWidgets('AC-6: every card is at least the minimum tap height', (
    tester,
  ) async {
    final shortNoYear = buildMovie(title: 'It');
    await pumpMoviesScreen(tester, [..._three, shortNoYear]);

    for (final card in tester.widgetList(find.byType(MovieRow))) {
      expect(
        tester.getSize(find.byWidget(card)).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
    }
  });
}
