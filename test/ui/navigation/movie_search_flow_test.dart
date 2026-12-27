import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_search.dart';
import 'package:scaredy_cat/ui/components/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/navigation/movie_search_button.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../record_platform_messages.dart';
import '../screens/movies_screen_harness.dart';
import 'tab_state_harness.dart';

final _searchButton = find.byType(MovieSearchButton);
final _closeButton = find.bySemanticsLabel('Close search');

MovieSearch _searchOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<MovieSearch>();

Future<void> _pumpPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await AppHarness(SampleMovies.two).pump(tester);
}

void main() {
  testWidgets('AC-8: the search button shows beside the tabs on Movies only', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);
    final tabs = tester.getRect(find.byType(GlassTabBar));
    expect(tester.getRect(_searchButton).left, greaterThan(tabs.right));

    await tapTab(tester, 'Settings');
    expect(_searchButton, findsNothing);
    await tapTab(tester, 'About');
    expect(_searchButton, findsNothing);
    await tapTab(tester, 'Movies');
    expect(_searchButton, findsOneWidget);
  });

  testWidgets('AC-13: tapping search shows a focused field and a close '
      'button in place of the tabs', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await openSearch(tester);

    expect(_searchOf(tester).isOpen, isTrue);
    expect(find.text(MovieSearchField.hint), findsOneWidget);
    final input = tester.widget<EditableText>(find.byType(EditableText));
    expect(input.focusNode.hasFocus, isTrue);
    expect(_closeButton, findsOneWidget);
    expect(find.byType(GlassTabBar), findsNothing);
    expect(_searchButton, findsNothing);
  });

  testWidgets('AC-14: the field sits above the keyboard, or above the home '
      'indicator when there is none', (tester) async {
    tester.view.padding = const FakeViewPadding(bottom: 34);
    await _pumpPhone(tester);
    await openSearch(tester);
    expect(
      tester.getBottomLeft(find.byType(MovieSearchField)).dy,
      lessThanOrEqualTo(640 - 34),
    );

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    expect(
      tester.getBottomLeft(find.byType(MovieSearchField)).dy,
      lessThanOrEqualTo(640 - 300),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-17: close removes the field, brings the tabs back and '
      'shows the full list', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await searchMovies(tester, 'haunt');

    await closeSearch(tester);

    expect(find.byType(MovieSearchField), findsNothing);
    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(_searchButton, findsOneWidget);
    expect(shownTitles(tester), [
      for (final movie in SampleMovies.two) movie.title,
    ]);
    expect(_searchOf(tester).query, '');
  });

  testWidgets('AC-18: Back closes search first; then it leaves as before', (
    tester,
  ) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);
    await searchMovies(tester, 'haunt');
    final calls = recordPlatformCalls(tester);

    await app.systemBack(tester);

    expect(_searchOf(tester).isOpen, isFalse);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(calls, isNot(contains('SystemNavigator.pop')));

    await app.systemBack(tester);
    expect(calls, contains('SystemNavigator.pop'));
  });

  testWidgets('AC-21: rapid open and close, then fast typing, end on the '
      'last action with no stale query', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);
    _searchOf(tester)
      ..open()
      ..close()
      ..open()
      ..close();
    await tester.pumpAndSettle();
    expect(_searchOf(tester).isOpen, isFalse);
    expect(find.byType(GlassTabBar), findsOneWidget);

    await openSearch(tester);
    const typed = 'the haunting of a hill';
    for (var length = 1; length <= 20; length++) {
      await tester.enterText(movieSearchInput, typed.substring(0, length));
    }
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(_searchOf(tester).query, typed.substring(0, 20));
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  });
}
