import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_level_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/held_read_preference_store.dart';
import '../../fakes/platform_call_recorder.dart';
import '../app_harness.dart';
import 'movie_page_harness.dart';
import 'movie_summary_harness.dart';
import 'scare_reveal_harness.dart';
import 'settings_screen_harness.dart' show useReduceMotion;

void main() {
  for (final spoilerFree in [false, true]) {
    final mode = spoilerFree ? 'on' : 'off';

    testWidgets('#365 AC-12: with spoiler-free $mode, each card opens and '
        'closes on its own', (tester) async {
      await openMoviePage(tester, describedMovie(), spoilerFree: spoilerFree);
      final listAsOpened = spoilerFree ? findsNothing : findsWidgets;
      final listToggled = spoilerFree ? findsWidgets : findsNothing;

      await tapSummary(tester);
      expect(summaryText, findsOneWidget);
      expect(scareRows, listAsOpened);

      await tester.ensureVisible(listHeader);
      await tapListHeader(tester);
      expect(summaryText, findsOneWidget);
      expect(scareRows, listToggled);

      await tester.ensureVisible(summaryHeader);
      await tapSummary(tester);
      expect(summaryText, findsNothing);
      expect(scareRows, listToggled);
    });

    testWidgets('#365 AC-14: with spoiler-free $mode, toggling Summary at the '
        'bottom edge never scrolls, vibrates or makes a sound', (tester) async {
      usePhone(tester, revealPhone);
      final calls = PlatformCallRecorder.start(tester);
      final app = await openMoviePage(
        tester,
        describedMovie(description: longText),
        spoilerFree: spoilerFree,
      );
      final edge = bottomOf(tester, summaryCard);
      usePhone(tester, Size(revealPhone.width, edge));
      await tester.pumpAndSettle();
      expect(bottomOf(tester, summaryCard), edge);

      for (var tap = 0; tap < 3; tap++) {
        await tapSummary(tester);
        expect(offsetOf(tester), 0);
      }

      expect(summaryText, findsOneWidget);
      expect(app.tapFeedback.tapCount, 0);
      expect(app.hapticDevice.vibrations, 0);
      expect(calls.haptics, isEmpty);
      expect(calls.sounds, 0);
    });
  }

  testWidgets('#365 AC-13: Summary is closed and back at its top on every '
      'visit', (tester) async {
    final movie = describedMovie(description: longText);
    final app = await openMoviePage(tester, movie, spoilerFree: false);
    await tapSummary(tester);
    await swipeSummary(tester, -60);
    expect(summaryPosition(tester).pixels, greaterThan(0));

    await app.systemBack(tester);
    await app.openMovie(tester, movie.title);

    expect(summaryText, findsNothing);
    await tapSummary(tester);
    expect(summaryPosition(tester).pixels, 0);
  });

  testWidgets('#365 AC-23: markup, links, accents and emoji show literally '
      'and do nothing when tapped', (tester) async {
    const text = '<b>x</b> **x** https://example.com/a?b=1 Amélie 👻';
    final movie = describedMovie(description: text);
    await openMoviePage(tester, movie, spoilerFree: false);
    await tapSummary(tester);
    expect(find.text(text), findsOneWidget);

    final calls = PlatformCallRecorder.start(tester);
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();

    expect(find.text(text), findsOneWidget);
    expect(find.byType(MovieScreen), findsOneWidget);
    expect(calls.haptics, isEmpty);
    expect(calls.sounds, 0);
  });

  for (final (taps, isOpen) in [(2, false), (3, true)]) {
    testWidgets('#365 AC-24: after $taps quick taps the last one wins', (
      tester,
    ) async {
      await openMoviePage(tester, describedMovie(), spoilerFree: false);

      for (var tap = 0; tap < taps; tap++) {
        await tester.tap(summaryHeader);
        await tester.pump();
        await tester.pump(AppMotion.move ~/ 3);
        expect(tester.hasRunningAnimations, isTrue);
      }
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(summaryText, isOpen ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('#365 AC-25: with reduce motion, Summary opens and closes on '
      'the next frame', (tester) async {
    useReduceMotion(tester);
    await openMoviePage(tester, describedMovie(), spoilerFree: false);
    final closed = tester.getSize(summaryCard).height;

    await tester.tap(summaryHeader);
    await tester.pump();
    final opened = tester.getSize(summaryCard).height;
    expect(opened, greaterThan(closed));
    await tester.pumpAndSettle();
    expect(tester.getSize(summaryCard).height, opened);

    await tester.tap(summaryHeader);
    await tester.pump();
    expect(tester.getSize(summaryCard).height, closed);
    expect(summaryText, findsNothing);
  });

  testWidgets('#365 AC-26: Summary then a double tap on Watch Movie opens '
      'Ready once', (tester) async {
    final app = await openMoviePage(
      tester,
      describedMovie(),
      spoilerFree: false,
    );
    final watch = find.text(MovieScreen.watchLabel);

    await tester.tap(summaryHeader);
    await tester.tap(watch);
    await tester.tap(watch, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(ReadyScreen, skipOffstage: false), findsOneWidget);
    await app.systemBack(tester);
    expect(find.byType(ReadyScreen, skipOffstage: false), findsNothing);
    expect(find.byType(MovieScreen), findsOneWidget);
  });

  testWidgets('#365 AC-30: an open Summary stays open when the saved '
      'spoiler-free choice is read late', (tester) async {
    final store = HeldReadPreferenceStore(SpoilerFreePreference.key);
    await store.writeBool(SpoilerFreePreference.key, value: false);
    final movie = describedMovie(description: longText);
    final app = AppHarness([movie], preferenceStore: store);
    await app.pump(tester);
    await app.openMovie(tester, movie.title);
    expect(find.byType(ScareLevelCard), findsOneWidget);
    await tapSummary(tester);
    await swipeSummary(tester, -60);
    final scrolled = summaryPosition(tester).pixels;

    store.release();
    await tester.pumpAndSettle();

    expect(find.byType(ScareSummary), findsOneWidget);
    expect(summaryText, findsOneWidget);
    expect(summaryPosition(tester).pixels, scrolled);
  });
}
