import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/spoilers/movie_page_visibility.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_level_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../material_app_harness.dart';
import 'movie_page_harness.dart';

Future<void> _pump(
  WidgetTester tester, {
  bool showsCounts = true,
  bool showsScareTimes = true,
  bool listStartsOpen = true,
}) => pumpInMaterialApp(
  tester,
  MovieScreen(mixedMovie),
  scareVisibility: ScareVisibility(
    moviesList: ScareVisibility.everything.moviesList,
    moviePage: MoviePageVisibility(
      showsCounts: showsCounts,
      showsScareTimes: showsScareTimes,
      listStartsOpen: listStartsOpen,
    ),
    timer: ScareVisibility.everything.timer,
  ),
);

void main() {
  testWidgets('#422 AC-29: without counts, only the counts change', (
    tester,
  ) async {
    await _pump(tester, showsCounts: false);

    expect(find.byType(ScareSummary), findsNothing);
    expect(find.byType(ScareLevelCard), findsOneWidget);
    expect(rowTexts(tester), mixedRowsWithTimes);
  });

  testWidgets('#422 AC-29: without scare times, only the row times change', (
    tester,
  ) async {
    await _pump(tester, showsScareTimes: false);

    expect(find.byType(ScareSummary), findsOneWidget);
    expect(find.byType(ScareLevelCard), findsNothing);
    expect(rowTexts(tester), mixedRowsWithoutTimes);
  });

  testWidgets('#422 AC-29: with a list that starts closed, only that '
      'changes', (tester) async {
    await _pump(tester, listStartsOpen: false);

    expect(find.byType(ScareSummary), findsOneWidget);
    expect(find.byType(ScareLevelCard), findsNothing);
    expect(scareRows, findsNothing);
    await tapListHeader(tester);
    expect(rowTexts(tester), mixedRowsWithTimes);
  });
}
