import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/search_transition.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../record_platform_messages.dart';
import '../screens/movies_screen_harness.dart';
import 'now_playing_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'search_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';

void main() {
  closedBars.forEach((name, pumpApp) {
    testWidgets('#546 AC-1, AC-2: with $name, opening search is one motion '
        'from the closed bar to the open one', (tester) async {
      usePhone(tester);
      await pumpApp(tester);
      await tester.pumpAndSettle();
      final closed = barLook(tester);

      await expectNoJump(tester, () => tapSearchButton(tester));
      await expectSearchMoves(
        tester,
        from: 0,
        to: 1,
        check: barHoldsTogether(tester, closed),
      );

      expect(tester.getRect(searchField), closed['tab bar rect']);
      expect(tester.getRect(searchButton), closed['button rect']);
      expect(tabBar, findsNothing);
      expect(nowPlayingBar, findsNothing);
    });

    searchClosers.forEach((closer, close) {
      testWidgets(
        '#546 AC-6, AC-7: $closer, with $name, runs the motion backwards to the '
        'bar before search',
        (tester) async {
          usePhone(tester);
          await pumpApp(tester);
          await tester.pumpAndSettle();
          final closed = barLook(tester);
          await openSearch(tester);
          final calls = recordPlatformCalls(tester);

          await expectNoJump(tester, () => close(tester));
          await expectSearchMoves(
            tester,
            from: 1,
            to: 0,
            check: barHoldsTogether(tester, closed),
          );

          expect(barLook(tester), closed);
          expect(searchField, findsNothing);
          expect(selectedTab(tester), 0);
          expect(calls, isNot(contains('SystemNavigator.pop')));
        },
      );
    });
  });

  testWidgets('#546 AC-3: each part is drawn as visible as the transition '
      'says', (tester) async {
    usePhone(tester);
    await playThenLeave(tester);
    await tapSearchButton(tester);

    for (final elapsed in [ms(20), ms(30), ms(50)]) {
      await tester.pump(elapsed);
      final look = barLook(tester);
      final transition = SearchTransition(searchProgress(tester), isOpen: true);
      for (final (part, opacity) in [
        ('close glyph', transition.closeGlyphOpacity),
        ('field', transition.fieldOpacity),
        ('text', transition.textOpacity),
        ('tab bar', transition.closedBarsOpacity),
        ('now playing', transition.closedBarsOpacity),
      ]) {
        expect(look['$part opacity'], closeTo(opacity, 1e-6), reason: part);
      }
    }
    await tester.pumpAndSettle();
  });

  testWidgets('#546 AC-5: from Settings the bar and the pages move together', (
    tester,
  ) async {
    usePhone(tester);
    await AppHarness(SampleMovies.two).pump(tester);
    await tapTab(tester, 'Settings');

    await expectNoJump(tester, () => tapSearchButton(tester));
    await expectSearchMoves(
      tester,
      from: 0,
      to: 1,
      check: () =>
          expect(pagePosition(tester), atPosition(1 - searchProgress(tester))),
    );

    expect(shownTab(tester), 0);
    expect(searchOf(tester).isOpen, isTrue);
  });

  searchClosers.forEach((closer, close) {
    testWidgets('#546 AC-16: $closer clears the query and shows the full list '
        'in the first frame, and search reopens empty', (tester) async {
      usePhone(tester);
      await AppHarness(SampleMovies.two).pump(tester);
      await searchMovies(tester, 'haunt');
      expect(shownTitles(tester), [SampleMovies.haunting.title]);

      await close(tester);

      expect(searchField, findsOneWidget, reason: 'still closing');
      expect(searchOf(tester).query, isEmpty);
      expect(shownTitles(tester), [
        for (final movie in SampleMovies.two) movie.title,
      ]);

      await tester.pumpAndSettle();
      await openSearch(tester);
      expect(searchFieldText(tester), isEmpty);
    });
  });

  testWidgets('#546 AC-2: the parts are laid out from the phone\'s edges', (
    tester,
  ) async {
    usePhone(tester);
    await AppHarness(SampleMovies.two).pump(tester);
    await openSearch(tester);

    expect(tester.getRect(searchField), const Rect.fromLTRB(16, 564, 270, 628));
    expect(
      tester.getRect(searchButton),
      const Rect.fromLTRB(280, 564, 344, 628),
    );
  });
}
