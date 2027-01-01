import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_button.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../record_platform_messages.dart';
import '../screens/movies_screen_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'tab_state_harness.dart';

void main() {
  for (final tab in allTabs) {
    testWidgets('AC-1, AC-13: on $tab the tab bar and one 48 dp search '
        'button show', (tester) async {
      await AppHarness(SampleMovies.two).pump(tester);
      await tapTab(tester, tab);

      expect(find.byType(GlassTabBar), findsOneWidget);
      expect(searchButton, findsOneWidget);
      expect(find.bySemanticsLabel(MovieSearchField.hint), findsOneWidget);
      final button = tester.getSize(searchButton);
      expect(button.width, greaterThanOrEqualTo(48));
      expect(button.height, greaterThanOrEqualTo(48));
    });
  }

  testWidgets('AC-2, AC-9: the tab bar and button keep one size and place '
      'on every tab', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);
    final bar = tester.getRect(find.byType(GlassTabBar));
    final button = tester.getRect(searchButton);

    for (final (index, tab) in [...allTabs.skip(1), allTabs.first].indexed) {
      await tapTab(tester, tab);
      expect(selectedTab(tester), (index + 1) % allTabs.length);
      expect(tester.getRect(find.byType(GlassTabBar)), bar, reason: tab);
      expect(tester.getRect(searchButton), button, reason: tab);
    }
  });

  for (final tab in otherTabs) {
    testWidgets('AC-3, AC-4, #546: search from $tab selects Movies and opens '
        'search in one frame, then slides to it', (tester) async {
      await AppHarness(SampleMovies.two).pump(tester);
      await tapTab(tester, tab);

      await tester.tap(searchButton);
      await tester.pump();

      expect(selectedTab(tester), 0);
      expect(find.byType(MovieSearchField), findsOneWidget);

      await tester.pumpAndSettle();
      expect(shownTab(tester), 0);
      expect(find.byType(GlassTabBar), findsNothing);
      expect(searchFieldFocused(tester), isTrue);
    });
  }

  testWidgets('AC-3: with animations off, one frame after the tap shows '
      'Movies with search open and no tab bar', (tester) async {
    disableAnimations(tester);
    await AppHarness(SampleMovies.two).pump(tester);
    await tapTab(tester, 'Settings');

    await tester.tap(searchButton);
    await tester.pump();

    expect(shownTab(tester), 0);
    expect(find.byType(MovieSearchField), findsOneWidget);
    expect(find.byType(GlassTabBar), findsNothing);
  });

  testWidgets('AC-5: close after search from Settings brings back the tabs '
      'on Movies', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await tapTab(tester, 'Settings');
    await searchMovies(tester, 'haunt');

    await closeSearch(tester);

    expect(searchOf(tester).query, '');
    expect(selectedTab(tester), 0);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(searchButton, findsOneWidget);
  });

  testWidgets('AC-6: Back after search from Settings closes search and '
      'stays on Movies', (tester) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);
    await tapTab(tester, 'Settings');
    await openSearch(tester);
    final calls = recordPlatformCalls(tester);

    await app.systemBack(tester);

    expect(searchOf(tester).isOpen, isFalse);
    expect(calls, isNot(contains('SystemNavigator.pop')));
    expect(selectedTab(tester), 0);
  });

  testWidgets('AC-20: Settings after a search from it shows the button and '
      'its hint', (tester) async {
    final semantics = tester.ensureSemantics();
    await AppHarness(SampleMovies.two).pump(tester);
    await tapTab(tester, 'Settings');
    await openSearch(tester);
    await closeSearch(tester);

    await tapTab(tester, 'Settings');

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(tester.getSemantics(searchButton).hint, 'Opens the Movies tab');
    semantics.dispose();
  });

  testWidgets('AC-12: the button is "Search movies" everywhere, with a hint '
      'off Movies only', (tester) async {
    final semantics = tester.ensureSemantics();
    await AppHarness(SampleMovies.two).pump(tester);

    for (final tab in allTabs) {
      await tapTab(tester, tab);
      expect(
        tester.getSemantics(find.byType(MovieSearchButton)),
        isSemantics(
          isButton: true,
          label: MovieSearchField.hint,
          hint: tab == 'Movies' ? '' : 'Opens the Movies tab',
        ),
        reason: tab,
      );
    }
    semantics.dispose();
  });
}
