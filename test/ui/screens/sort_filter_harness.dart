import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list_reader.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/choices/choice_pill_group.dart';
import 'package:scaredy_cat/ui/components/choices/selectable_capsule.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_button.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_sheet.dart';
import 'package:scaredy_cat/ui/screens/movies_screen/movies_heading.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';

import '../../fakes/sort_filter_movies.dart';
import '../app_harness.dart';
import '../settings/display_motion_harness.dart' show shippedMenu;
import '../settings/general_harness.dart';
import 'settings_screen_harness.dart';

/// A phone tall enough to show every one of [SortFilterMovies.all] at once.
const tallPhone = Size(390, 1100);

/// The empty state's detail when no movie from the 2010s matches a search.
const noMatchIn2010s = 'No movie from the 2010s matches.';

final sortFilterButton = find.byType(SortFilterButton);
final sortFilterSheet = find.byType(SortFilterSheet);
final resetButton = find.text(SortFilterSheet.resetLabel);
final showMoviesButton = find.descendant(
  of: sortFilterSheet,
  matching: find.byType(PrimaryActionButton),
);
final _heading = find.byType(MoviesHeading);

/// Pumps the app, with the shipped Settings menu, over [movies] or
/// [SortFilterMovies.all]. With [saved] it's a backend build.
Future<AppHarness> pumpSortFilterApp(
  WidgetTester tester, {
  List<Movie>? movies,
  bool? spoilerFree,
  SavedMovieListReader? saved,
  Size surface = tallPhone,
  double textScale = 1,
}) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final app = AppHarness(movies ?? SortFilterMovies.all)
    ..settingsMenu = shippedMenu
    ..saved = saved;
  if (spoilerFree != null) await storeSpoilerFree(app, value: spoilerFree);
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

/// Changes Spoiler-free in Settings and comes back to Movies.
Future<void> toggleSpoilerFree(WidgetTester tester, AppHarness app) async {
  await tapBarTab(tester, SettingsScreen.heading);
  await openArea(tester, GeneralArea.title);
  await tapSpoilerFree(tester);
  await app.systemBack(tester);
  await tapBarTab(tester, 'Movies');
}

Future<void> openSortFilter(WidgetTester tester) async {
  await tester.tap(sortFilterButton);
  await tester.pumpAndSettle();
  expect(sortFilterSheet, findsOneWidget);
}

Future<void> closeSortFilter(WidgetTester tester) async {
  await tester.tap(showMoviesButton);
  await tester.pumpAndSettle();
  expect(sortFilterSheet, findsNothing);
}

/// The pill labeled [label] in the open sheet.
Finder pillFor(String label) => find.descendant(
  of: sortFilterSheet,
  matching: find.widgetWithText(SelectableCapsule, label),
);

Future<void> tapPill(WidgetTester tester, String label) async {
  await tester.tap(pillFor(label));
  await tester.pumpAndSettle();
}

/// Opens the sheet, taps each of [labels] and closes it.
Future<void> choose(WidgetTester tester, List<String> labels) async {
  await openSortFilter(tester);
  for (final label in labels) {
    await tapPill(tester, label);
  }
  await closeSortFilter(tester);
}

/// Every pill under [title], in order.
List<String> pillsUnder(WidgetTester tester, String title) =>
    _groupOf(tester, title).labels;

/// The selected pill under [title], checked against how the pills look.
String selectedUnder(WidgetTester tester, String title) {
  final group = _groupOf(tester, title);
  final filled = [
    for (final label in group.labels)
      if (tester.widget<SelectableCapsule>(pillFor(label)).isSelected) label,
  ];
  expect(filled, [group.labels[group.selectedIndex]]);
  return filled.single;
}

ChoicePillGroup _groupOf(WidgetTester tester, String title) => tester
    .widgetList<ChoicePillGroup>(find.byType(ChoicePillGroup))
    .singleWhere((group) => group.title == title);

/// What "Show N movies" says.
String showMoviesLabel(WidgetTester tester) =>
    tester.widget<PrimaryActionButton>(showMoviesButton).label;

/// The texts above the list: the heading, the button and any summary line.
List<String?> headingTexts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: _heading, matching: find.byType(Text)),
  ))
    text.data,
];

bool isButtonFilled(WidgetTester tester) => tester
    .widget<SelectableCapsule>(
      find.descendant(
        of: sortFilterButton,
        matching: find.byType(SelectableCapsule),
      ),
    )
    .isSelected;

/// Checks the look with nothing applied: a plain button and no summary.
void expectNothingApplied(WidgetTester tester) {
  expect(headingTexts(tester), ['All movies', 'Sort & filter']);
  expect(isButtonFilled(tester), isFalse);
}

/// Checks the look with [summary] applied, under [heading].
void expectApplied(
  WidgetTester tester,
  String summary, {
  required String heading,
}) {
  expect(headingTexts(tester), [heading, 'Sort & filter', summary]);
  expect(isButtonFilled(tester), isTrue);
}
