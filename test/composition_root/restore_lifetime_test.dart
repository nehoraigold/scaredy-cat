import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/sheets/confirm_sheet.dart';
import 'package:scaredy_cat/ui/components/status/top_notice.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/scare_at.dart';
import '../ui/screens/end_movie_harness.dart';
import 'restoring_app.dart';
import 'saved_session_app.dart';

Future<bool> _refresh(WidgetTester tester) => tester
    .element(find.byType(MaterialApp))
    .read<MovieListController>()
    .refresh();

/// A backend build whose saved list holds [sessionMovie].
RestoringApp _backendApp() =>
    RestoringApp()
      ..harness.saved = FakeSavedMovieListReader.holding([sessionMovie]);

void main() {
  testWidgets('#402 AC-32: a backend build restores from the saved list, '
      'without waiting for the download', (tester) async {
    final app = _backendApp();
    app.harness.reader.held = Completer();
    await app.save();

    await app.launch(tester, away: seconds(30));

    expect(timer, findsOneWidget);
    expect(elapsedLine(seconds(90)), findsOneWidget);
  });

  testWidgets('#402 AC-32: a refreshed list never restores or opens it '
      'again', (tester) async {
    final app = _backendApp();
    await app.save();
    await app.launch(tester);
    await tester.pumpAndSettle();
    await app.harness.systemBack(tester);

    expect(await _refresh(tester), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsNothing);

    await tester.tap(nowPlayingBars);
    await tester.pumpAndSettle();
    await openEndSheet(tester);
    await tester.tap(confirmEnd);
    await tester.pumpAndSettle();
    expect(await _refresh(tester), isTrue);
    await tester.pumpAndSettle();

    expect(find.byType(MovieRow), findsOneWidget);
    expect(selectionOf(tester).value, isNull);
    expect(app.scheduler.takeBackCount, 1);
  });

  for (final isPlaying in [true, false]) {
    testWidgets('#402 AC-33: restoring keeps the screen on only for a playing '
        'movie, with no haptic or notice (playing: $isPlaying)', (
      tester,
    ) async {
      final app = RestoringApp();
      await app.harness.preferenceStore.writeBool(
        KeepScreenOnPreference.key,
        value: true,
      );
      await app.save(isPlaying: isPlaying);

      await app.launch(tester);
      await tester.pumpAndSettle();

      expect(app.harness.screenWakeLock.isHeld, isPlaying);
      expect(app.harness.tapFeedback.tapCount, 0);
      expect(find.byType(ConfirmSheet), findsNothing);
      expect(find.byType(TopNotice), findsNothing);
    });
  }

  testWidgets('#402 AC-33: a restored movie still finishes and ends by '
      'itself', (tester) async {
    final app = RestoringApp();
    await app.save();
    await app.launch(tester);

    await app.playTo(tester, const Duration(minutes: 10));
    expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);

    app.harness.autoEndTimer.fire();
    await tester.pumpAndSettle();
    expect(timer, findsNothing);
    expect(selectionOf(tester).value, isNull);
  });

  group('#402 AC-34: closing the app leaves everything alone while', () {
    Future<void> expectUntouched(
      WidgetTester tester,
      RestoringApp app,
      Completer<void> waiting,
    ) async {
      await app.save(byNotification: {firstScare, secondScare});
      final savedAt = app.harness.wallClock.current;
      await app.launch(tester, away: seconds(58));
      await app.harness.unmount(tester);

      waiting.complete();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(app.buzzes, isEmpty);
      expect(app.scheduler.calls, isEmpty);
      final saved = await app.saved();
      expect(saved?.savedAt, savedAt);
      expect(saved?.warned.byNotification, {firstScare, secondScare});
    }

    testWidgets('the list is loading', (tester) async {
      final app = RestoringApp();
      final list = app.harness.reader.held = Completer();
      await expectUntouched(tester, app, list);
      expect(app.scheduler.takeBackCount, 0);
    });

    testWidgets('the notifications are taken back', (tester) async {
      final app = RestoringApp();
      final takeBack = app.scheduler.heldTakeBack = Completer();
      await expectUntouched(tester, app, takeBack);
      expect(app.scheduler.takeBackCount, 1);
    });
  });
}
