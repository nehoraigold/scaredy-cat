import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_sheet.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen/no_movies_view.dart';

import '../../fakes/platform_call_recorder.dart';
import '../../fakes/sort_filter_movies.dart';
import 'movies_screen_harness.dart';
import 'sort_filter_harness.dart';

const _smallPhone = Size(320, 568);
const _pills = [
  'A to Z',
  'Newest first',
  'Fewest scares',
  'Default',
  '2010s',
  '2000s',
  '1970s',
  'Any time',
];
final _searchAllYears = find.text(NoMoviesView.searchAllYears);

/// The height that takes taps inside [control].
double _tapHeight(WidgetTester tester, Finder control) => tester
    .getSize(
      find.descendant(of: control, matching: find.byType(SilentTapTarget)),
    )
    .height;

void main() {
  testWidgets('#364 AC-47: two taps in one frame open one sheet, and two on '
      'Show N movies close only it', (tester) async {
    await pumpSortFilterApp(tester);

    await tester.tap(sortFilterButton);
    await tester.tap(sortFilterButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(sortFilterSheet, findsOneWidget);

    await tester.tap(showMoviesButton);
    await tester.tap(showMoviesButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(sortFilterSheet, findsNothing);
    expect(find.byType(MoviesScreen), findsOneWidget);
  });

  testWidgets('#364 AC-48: pills tapped a frame apart leave the last sort and '
      'decade everywhere', (tester) async {
    await pumpSortFilterApp(tester);
    await openSortFilter(tester);

    // The last two are selected already, so they change nothing.
    for (final label in [
      'A to Z',
      '1970s',
      'Newest first',
      '2010s',
      'Fewest scares',
      'Fewest scares',
      '2010s',
    ]) {
      await tester.tap(pillFor(label));
      await tester.pump();
    }

    expect(selectedUnder(tester, SortFilterSheet.sortTitle), 'Fewest scares');
    expect(selectedUnder(tester, SortFilterSheet.decadeTitle), '2010s');
    expect(shownTitles(tester), SortFilterMovies.from2010sByFewestScares);
    expect(showMoviesLabel(tester), 'Show 3 movies');
    expectApplied(tester, '2010s · Fewest scares', heading: 'Movies');
  });

  testWidgets('#364 AC-49: the sheet covers the bottom bar', (tester) async {
    await pumpSortFilterApp(tester);
    expect(find.byType(GlassTabBar).hitTestable(), findsOneWidget);

    await openSortFilter(tester);

    expect(find.byType(GlassTabBar).hitTestable(), findsNothing);
    expect(resetButton.hitTestable(), findsOneWidget);
  });

  testWidgets('#364 AC-50: every control is silent', (tester) async {
    final app = await pumpSortFilterApp(tester);
    final calls = PlatformCallRecorder.start(tester);

    await openSortFilter(tester);
    await tapPill(tester, 'Newest first');
    await tester.tap(resetButton);
    await tester.pumpAndSettle();
    await tapPill(tester, '2010s');
    await closeSortFilter(tester);
    await searchMovies(tester, 'alien');
    await tester.tap(_searchAllYears);
    await tester.pumpAndSettle();

    expect(app.tapFeedback.tapCount, 0);
    expect(app.hapticDevice.vibrations, 0);
    expect(app.alert.warned, isEmpty);
    expect(calls.sounds, 0);
    expect(calls.haptics, isEmpty);
  });

  testWidgets('#364 AC-54: on a small phone at 200% text everything wraps, '
      'fits and can be tapped', (tester) async {
    await pumpSortFilterApp(tester, surface: _smallPhone, textScale: 2);
    final heading = find.byType(SectionHeading);
    expect(
      tester.getRect(sortFilterButton).top,
      greaterThanOrEqualTo(tester.getRect(heading).bottom),
    );

    await openSortFilter(tester);
    for (final label in _pills) {
      await tester.ensureVisible(pillFor(label));
      await tester.pumpAndSettle();
      await tapPill(tester, label);
      final title = _pills.indexOf(label) < 4
          ? SortFilterSheet.sortTitle
          : SortFilterSheet.decadeTitle;
      expect(selectedUnder(tester, title), label);
    }
    expect(
      tester.getRect(pillFor('Fewest scares')).top,
      greaterThan(tester.getRect(pillFor('Default')).bottom),
    );
    await tester.ensureVisible(resetButton);
    await tester.tap(resetButton);
    await tester.pumpAndSettle();
    await tester.ensureVisible(showMoviesButton);
    await tester.pumpAndSettle();
    await closeSortFilter(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('#364 AC-54: on a small phone at 200% text, Search all years '
      'can be reached', (tester) async {
    await pumpSortFilterApp(tester, surface: _smallPhone, textScale: 2);
    await openSortFilter(tester);
    await tester.ensureVisible(pillFor('2010s'));
    await tapPill(tester, '2010s');
    await tester.ensureVisible(showMoviesButton);
    await tester.pumpAndSettle();
    await closeSortFilter(tester);
    await searchMovies(tester, 'alien');

    await tester.ensureVisible(_searchAllYears);
    await tester.pumpAndSettle();
    await tester.tap(_searchAllYears);
    await tester.pumpAndSettle();

    expect(_searchAllYears, findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final textScale in [1.0, 2.0]) {
    testWidgets('#364 AC-55: the button and the pills take taps over at least '
        '48 dp at ${textScale}x text', (tester) async {
      await pumpSortFilterApp(tester, textScale: textScale);
      expect(_tapHeight(tester, sortFilterButton), greaterThanOrEqualTo(48));

      await openSortFilter(tester);

      for (final label in _pills) {
        expect(_tapHeight(tester, pillFor(label)), greaterThanOrEqualTo(48));
      }
    });
  }
}
