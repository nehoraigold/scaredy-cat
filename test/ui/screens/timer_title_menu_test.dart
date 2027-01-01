import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../drawn_text.dart';
import '../find_back_button.dart';
import '../navigation/shared_header_harness.dart' show headerTitle;
import 'compact_timer_harness.dart';
import 'end_movie_harness.dart';
import 'timer_title_harness.dart';

/// Plays a movie with a 2-line title on 360×640 and returns where its title
/// is.
Future<List<Rect>> _play(WidgetTester tester) async {
  await showCompactTimer(
    tester,
    textScale: 1,
    movie: longestDescribed(title: twoLineTitle),
  );
  expect(lineCount(drawnTitle()), 2);
  return titlePlaces(tester);
}

Future<void> _tapOutside(WidgetTester tester) =>
    tester.tapAt(tester.getCenter(find.byType(TimerRing)));

/// The timer still shows and plays, with its title at [places].
void _expectStillPlaying(WidgetTester tester, List<Rect> places) {
  expect(tester.takeException(), isNull);
  expect(find.byType(MovieScreen), findsOneWidget);
  expect(playbackOf(tester).status, PlaybackStatus.playing);
  expect(titlePlaces(tester), places);
}

void _expectLeft(WidgetTester tester, PlaybackStatus status) {
  expect(tester.takeException(), isNull);
  expect(find.byType(MovieScreen), findsNothing);
  expect(playbackOf(tester).status, status);
}

void main() {
  testWidgets('#510 AC-10: opening "…" covers the end of a 2-line title and '
      "doesn't move it", (tester) async {
    final places = await _play(tester);

    await tester.tap(endMenu);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 125));
    expect(titlePlaces(tester), places);
    await tester.pumpAndSettle();

    _expectStillPlaying(tester, places);
    final capsule = tester.getRect(endMenu);
    final title = tester.getRect(headerTitle);
    expect(capsule.left, inExclusiveRange(title.left, title.right));
    expect(capsule.right, greaterThan(title.right));
  });

  testWidgets('#510 AC-10: a tap outside, or system Back, only closes the '
      'menu over a 2-line title', (tester) async {
    final places = await _play(tester);

    for (final close in [
      () => _tapOutside(tester),
      () async => tester.binding.handlePopRoute(),
    ]) {
      await openEndMenu(tester);
      expect(isMenuOpen(tester), isTrue);
      await close();
      await tester.pumpAndSettle();

      expect(isMenuOpen(tester), isFalse);
      _expectStillPlaying(tester, places);
    }
  });

  testWidgets('#510 AC-10: "<" leaves in one tap with the menu open over a '
      '2-line title, and the session runs on', (tester) async {
    await _play(tester);
    await openEndMenu(tester);

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();

    _expectLeft(tester, PlaybackStatus.playing);
  });

  testWidgets('#510 AC-10: over a 2-line title, Keep watching returns with the '
      'menu open, and End movie ends the session', (tester) async {
    final places = await _play(tester);
    await openEndSheet(tester);

    await tester.tap(keepWatching);
    await tester.pumpAndSettle();
    expect(isMenuOpen(tester), isTrue);
    _expectStillPlaying(tester, places);

    await tester.tap(endMenu);
    await tester.pumpAndSettle();
    await tester.tap(confirmEnd);
    await tester.pumpAndSettle();
    _expectLeft(tester, PlaybackStatus.notStarted);
    expect(selectionOf(tester).value, isNull);
  });

  testWidgets('#510 AC-11: quick taps on "…", outside and "…" again leave the '
      'menu open and a 2-line title in place', (tester) async {
    final places = await _play(tester);

    for (final tap in [
      () => tester.tap(endMenu),
      () => _tapOutside(tester),
      () => tester.tap(endMenu),
    ]) {
      await tap();
      await tester.pump();
      expect(titlePlaces(tester), places);
    }
    await tester.pumpAndSettle();

    expect(isMenuOpen(tester), isTrue);
    expect(endSheet, findsNothing);
    _expectStillPlaying(tester, places);
  });

  testWidgets("#510 AC-7: at 2x the End movie sheet's text follows the text "
      'size and has the whole title', (tester) async {
    await showCompactTimer(
      tester,
      textScale: 2,
      movie: longestDescribed(title: veryLongTitle),
    );
    await openEndSheet(tester);

    for (final text in [
      EndMovieSheet.heading,
      EndMovieSheet.body(veryLongTitle),
    ]) {
      final drawn = tester.renderObject<RenderParagraph>(
        find.descendant(of: endSheet, matching: find.text(text)),
      );
      expect(drawnScale(drawn), 2, reason: text);
      expect(drawn.didExceedMaxLines, isFalse, reason: text);
    }
  });
}
