import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../screens/movies_screen_harness.dart';
import 'now_playing_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'tab_state_harness.dart';

Future<void> _expectSearchOpensOnMovies(WidgetTester tester) async {
  await openSearch(tester);
  expect(shownTab(tester), 0, reason: 'search opens on Movies');
  expect(find.byType(MovieSearchField), findsOneWidget);
}

void main() {
  testWidgets('AC-7: opening search keeps the Movies scroll offset, from '
      'Movies or from Settings', (tester) async {
    await AppHarness(scrollableMovies).pump(tester);
    await scrollMovies(tester, 300);
    final offset = moviesScrollOffset(tester);

    await openSearch(tester);
    expect(moviesScrollOffset(tester), offset);
    await closeSearch(tester);

    await tapTab(tester, 'Settings');
    await openSearch(tester);
    expect(moviesScrollOffset(tester), offset);
  });

  testWidgets('AC-8: search from Settings filters by title and shows the '
      'empty state with no match', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await tapTab(tester, 'Settings');

    await searchMovies(tester, 'haunt');
    expect(shownTitles(tester), [SampleMovies.haunting.title]);

    await tester.enterText(movieSearchInput, 'zzz');
    await tester.pump();
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  });

  for (final (name, failure) in [
    ('failed', const MovieServerFailure(500)),
    ('offline', const MovieNetworkFailure()),
  ]) {
    testWidgets('AC-10: with a $name load, search from About opens on '
        'Movies over the error', (tester) async {
      final app = AppHarness(const []);
      app.reader.failNext(failure);
      await app.pump(tester);
      await tapTab(tester, 'About');

      await _expectSearchOpensOnMovies(tester);
      expect(find.text(MovieLoadErrorView.retryLabel), findsOneWidget);
    });
  }

  testWidgets('AC-10: with no movies, search from Settings opens on Movies '
      'over the empty list', (tester) async {
    await AppHarness(const []).pump(tester);
    await tapTab(tester, 'Settings');

    await _expectSearchOpensOnMovies(tester);
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  });

  testWidgets('AC-11: the now-playing bar sits above the tabs and button on '
      'every tab, and search hides it', (tester) async {
    await playThenLeave(tester);

    for (final tab in allTabs) {
      await tapTab(tester, tab);
      final bar = tester.getRect(nowPlayingBar);
      final tabs = tester.getRect(find.byType(GlassTabBar));
      expect(bar.bottom, lessThanOrEqualTo(tabs.top), reason: tab);
      expect(
        bar.bottom,
        lessThanOrEqualTo(tester.getRect(searchButton).top),
        reason: tab,
      );
    }

    await openSearch(tester);
    expect(nowPlayingBar, findsNothing);
  });

  testWidgets('AC-19: two quick taps on search leave it open on Movies', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await tapTab(tester, 'Settings');

    await tester.tap(searchButton);
    await tester.tap(searchButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(searchOf(tester).isOpen, isTrue);
    expect(shownTab(tester), 0);
  });

  testWidgets('AC-19: search and a tab tap in one frame end consistent', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await tapTab(tester, 'Settings');

    await tester.tap(searchButton);
    await tester.tap(find.text('About'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final open = searchOf(tester).isOpen;
    expect(find.byType(MovieSearchField), open ? findsOneWidget : findsNothing);
    expect(find.byType(GlassTabBar), open ? findsNothing : findsOneWidget);
  });

  testWidgets('AC-21, AC-22: reopening search on Movies starts empty and '
      'keeps Movies selected', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await searchMovies(tester, 'haunt');
    await closeSearch(tester);

    await openSearch(tester);

    expect(tester.takeException(), isNull);
    expect(searchFieldText(tester), '');
    expect(searchOf(tester).query, '');
    expect(shownTab(tester), 0);
  });
}
