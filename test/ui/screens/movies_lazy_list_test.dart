import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/movie_builder.dart';
import '../app_harness.dart';
import '../navigation/tab_state_harness.dart';
import 'movies_screen_harness.dart';

final _thousand = <Movie>[
  for (var i = 0; i < 1000; i++)
    buildMovie(title: 'Film ${i.toString().padLeft(4, '0')}', year: '2000'),
];

String _title(int index) => _thousand[index].title;

Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.fling(moviesScrollable, const Offset(0, -100000), 100000);
  await tester.pumpAndSettle();
  final position = tester.state<ScrollableState>(moviesScrollable).position;
  position.jumpTo(position.maxScrollExtent);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('#326 AC-19: 1,000 movies build only the rows near the screen', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, _thousand);

    expect(find.text(_title(0)), findsOneWidget);
    final built = find.byType(MovieRow, skipOffstage: false).evaluate();
    expect(built.length, lessThan(40));
  });

  testWidgets('#326 AC-20: scrolling to the end finds the last title and '
      'drops the first; scrolling back finds the first again', (tester) async {
    await pumpMoviesScreen(tester, _thousand);

    await _scrollToEnd(tester);
    expect(find.text(_title(999)), findsOneWidget);
    expect(find.text(_title(0), skipOffstage: false), findsNothing);

    tester.state<ScrollableState>(moviesScrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text(_title(0)), findsOneWidget);
  });

  testWidgets('#326 AC-21: tapping a row mid-list opens that movie', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, _thousand);
    tester.state<ScrollableState>(moviesScrollable).position.jumpTo(500 * 71);
    await tester.pumpAndSettle();

    await tester.tap(movieCardFor(_title(500)));
    await tester.pumpAndSettle();

    expect(find.byType(MovieScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(MovieScreen),
        matching: find.text(_title(500)),
      ),
      findsWidgets,
    );
  });

  testWidgets('#326 AC-22: order and search filtering are unchanged over '
      '1,000 movies', (tester) async {
    await pumpMoviesScreen(tester, _thousand);
    expect(shownTitles(tester).take(3), [_title(0), _title(1), _title(2)]);

    await searchMovies(tester, _title(777));
    expect(shownTitles(tester), [_title(777)]);

    await searchMovies(tester, 'no such film');
    expect(find.byType(MovieRow), findsNothing);
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  });

  testWidgets('#326 AC-25: the heading sits above the card and scrolls '
      'with it', (tester) async {
    await pumpMoviesScreen(tester, _thousand);
    final heading = find.byType(SectionHeading);
    final firstRow = movieCardFor(_title(0));
    final gap = tester.getTopLeft(firstRow).dy - tester.getTopLeft(heading).dy;
    expect(gap, greaterThan(0));

    await tester.drag(moviesScrollable, const Offset(0, -40));
    await tester.pump();

    expect(tester.getTopLeft(firstRow).dy - tester.getTopLeft(heading).dy, gap);
  });

  testWidgets('#326 AC-25: the scroll position over 1,000 movies survives a '
      'tab switch', (tester) async {
    await AppHarness(_thousand).pump(tester);
    await scrollMovies(tester, 3000);
    final offset = moviesScrollOffset(tester);

    await roundTripThroughSettings(tester);

    expect(moviesScrollOffset(tester), offset);
  });
}
