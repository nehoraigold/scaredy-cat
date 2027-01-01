import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../screens/movies_screen_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'search_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

EditableTextState _input(WidgetTester tester) =>
    tester.state<EditableTextState>(find.byType(EditableText));

/// Checks that one focused field with the keyboard up shows [text].
void _expectTyping(WidgetTester tester, String text) {
  expect(searchField, findsOneWidget);
  expect(searchFieldText(tester), text);
  expect(searchFieldFocused(tester), isTrue);
  expect(tester.testTextInput.isVisible, isTrue);
}

void main() {
  searchClosers.forEach((name, close) {
    testWidgets('#546 AC-10: $name mid-opening turns the bar around where it '
        'is', (tester) async {
      usePhone(tester);
      await AppHarness(SampleMovies.two).pump(tester);
      await tapSearchButton(tester);
      await tester.pump(ms(50));
      final turn = searchProgress(tester);
      expect(turn, inExclusiveRange(0, 1));

      await expectNoJump(tester, () => close(tester));
      await expectSearchMoves(tester, from: turn, to: 0);

      expect(searchField, findsNothing);
      expect(searchOf(tester).isOpen, isFalse);
    });
  });

  testWidgets('#546 AC-11: reopening mid-closing turns the bar around with a '
      'new, empty field that takes typing at once', (tester) async {
    usePhone(tester);
    await AppHarness(SampleMovies.two).pump(tester);
    await searchMovies(tester, 'haunt');
    await tapSearchButton(tester);
    await tester.pump(ms(50));
    final turn = searchProgress(tester);

    await expectNoJump(tester, () => tapSearchButton(tester));
    _expectTyping(tester, '');

    tester.testTextInput.enterText('quiet');
    await expectSearchMoves(
      tester,
      from: turn,
      to: 1,
      check: () => _expectTyping(tester, 'quiet'),
    );
    expect(shownTitles(tester), [SampleMovies.quietFilm.title]);
  });

  for (final (taps, endsOpen) in [(5, true), (6, false)]) {
    testWidgets('#546 AC-12: $taps quick taps end where the last one asks, '
        'with no jump and nothing queued', (tester) async {
      usePhone(tester);
      await AppHarness(SampleMovies.two).pump(tester);

      for (var tap = 1; tap <= taps; tap++) {
        await expectNoJump(tester, () => tapSearchButton(tester));
        if (tap < taps) await tester.pump(ms(30));
      }
      await expectSearchMoves(
        tester,
        from: searchProgress(tester),
        to: endsOpen ? 1 : 0,
      );

      expect(searchOf(tester).isOpen, endsOpen);
      expect(searchField, endsOpen ? findsOneWidget : findsNothing);
      expect(tabBar, endsOpen ? findsNothing : findsOneWidget);
    });
  }

  testWidgets('#546 AC-13: what is typed mid-opening stays as the tab bar '
      'leaves', (tester) async {
    usePhone(tester);
    await AppHarness(SampleMovies.two).pump(tester);
    await tapSearchButton(tester);
    final input = _input(tester);

    await tester.pump(ms(50));
    tester.testTextInput.enterText('haunt');
    await tester.pumpAndSettle();

    expect(tabBar, findsNothing);
    _expectTyping(tester, 'haunt');
    expect(_input(tester), same(input), reason: 'not rebuilt');
    expect(shownTitles(tester), [SampleMovies.haunting.title]);
  });

  testWidgets('#546 E-2: two taps in one frame act once', (tester) async {
    usePhone(tester);
    await AppHarness(SampleMovies.two).pump(tester);
    final button = tester.getCenter(searchButton);

    for (final isOpen in [true, false]) {
      await tester.tapAt(button);
      await tester.tapAt(button);
      await tester.pumpAndSettle();
      expect(searchOf(tester).isOpen, isOpen);
    }
  });

  testWidgets('#546 E-4: search while a swipe settles on Movies lets it '
      'finish', (tester) async {
    usePhone(tester);
    await AppHarness(SampleMovies.two).pump(tester);
    await tapTab(tester, 'Settings');
    final finger = await holdSwipe(tester, 0.6);
    await finger.up();
    await tester.pump();
    await tester.pump(ms(60));
    final pages = pagePosition(tester);
    expect(pages, inExclusiveRange(0, 0.4));

    await expectNoJump(tester, () => tapSearchButton(tester));
    expect(pagePosition(tester), pages);
    await tester.pump(AppMotion.move - ms(60));
    expect(shownTab(tester), 0);
    await tester.pumpAndSettle();

    expect(searchOf(tester).isOpen, isTrue);
    await closeSearch(tester);
    expectAtRestOn(tester, 'Movies');
  });
}
