import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/app_header.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movie_search_field.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../app_harness.dart';
import '../fake_system_insets.dart';
import '../find_logo.dart';
import 'movies_screen_harness.dart';
import 'sort_filter_harness.dart';

final searchAllYearsButton = find.byType(SecondaryActionButton);
final noMatchTitle = find.text(MoviesScreen.emptyTitle);
final confusedCat = findLogo(LogoExpression.confused);
final _searchField = find.byType(MovieSearchField);

const _phone = Size(360, 640);
const _statusBar = 24.0;

/// Pumps the app on a phone, chooses each of [choices] and searches for
/// [query], with the keyboard still down.
Future<AppHarness> pumpNoMatch(
  WidgetTester tester, {
  String query = 'alien',
  List<String> choices = const ['2010s'],
  List<Movie>? movies,
  double textScale = 1,
}) async {
  final app = await pumpSortFilterApp(
    tester,
    movies: movies,
    surface: _phone,
    textScale: textScale,
  );
  await moveKeyboard(tester, 0);
  if (choices.isNotEmpty) await _chooseScrolling(tester, choices);
  await searchMovies(tester, query);
  return app;
}

/// Like [choose], scrolling to each control first, for large text.
Future<void> _chooseScrolling(WidgetTester tester, List<String> labels) async {
  await openSortFilter(tester);
  for (final label in labels) {
    await tester.ensureVisible(pillFor(label));
    await tester.pumpAndSettle();
    await tapPill(tester, label);
  }
  await tester.ensureVisible(showMoviesButton);
  await tester.pumpAndSettle();
  await closeSortFilter(tester);
}

/// Sets the keyboard to [height] and pumps the one frame that follows.
Future<void> moveKeyboard(
  WidgetTester tester,
  double height, {
  double homeIndicator = 0,
}) async {
  fakeSystemInsets(
    tester,
    top: _statusBar,
    homeIndicator: homeIndicator,
    keyboard: height,
  );
  await tester.pump();
}

/// Drags the empty state up to its end, as a finger would.
Future<void> dragNoMatchToEnd(WidgetTester tester) async {
  await tester.drag(noMatchTitle, const Offset(0, -600));
  await tester.pumpAndSettle();
}

double headerBottom(WidgetTester tester) =>
    tester.getRect(find.byType(AppHeader)).bottom;

double searchFieldTop(WidgetTester tester) => tester.getRect(_searchField).top;

/// How far the list and the empty state have scrolled, together.
double scrolledBy(WidgetTester tester) => tester
    .stateList<ScrollableState>(
      find.descendant(
        of: find.byType(MoviesScreen),
        matching: find.byType(Scrollable),
      ),
    )
    .fold(0, (total, scrollable) => total + scrollable.position.pixels);

/// Checks the layout with the keyboard up: no cat, and the title 24 dp under
/// the header.
void expectCompact(WidgetTester tester, {String? reason}) {
  expect(confusedCat, findsNothing, reason: reason);
  expect(
    tester.getRect(noMatchTitle).top - headerBottom(tester),
    24,
    reason: reason,
  );
}

/// Checks the layout with the keyboard down: the cat 110 dp under the header.
void expectFull(WidgetTester tester, {String? reason}) {
  expect(confusedCat, findsOneWidget, reason: reason);
  expect(
    tester.getRect(confusedCat).top - headerBottom(tester),
    110,
    reason: reason,
  );
}
