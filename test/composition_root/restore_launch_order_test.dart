import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';

import '../fakes/held_read_preference_store.dart';
import '../fakes/scare_at.dart';
import '../ui/screens/end_movie_harness.dart';
import 'restoring_app.dart';
import 'saved_session_app.dart';

void _expectNothingCancelledOrScheduled(RestoringApp app) {
  expect(app.scheduler.calls, isEmpty);
  expect(app.scheduler.takeBackCount, 0);
}

void main() {
  testWidgets('#402 AC-20: leaving and returning before the list arrives '
      'leaves the pending warnings and the saved session alone', (
    tester,
  ) async {
    final app = RestoringApp();
    app.harness.reader.held = Completer();
    await app.save();
    final savedAt = (await app.saved())?.savedAt;
    await app.launch(tester, away: seconds(30));

    for (var i = 0; i < 3; i++) {
      await app.harness.reopenAfter(tester, seconds(5));
    }

    expect(loadingView, findsOneWidget);
    _expectNothingCancelledOrScheduled(app);
    expect((await app.saved())?.savedAt, savedAt);
  });

  testWidgets('#402 AC-21: a failed list keeps the session, and a later Try '
      'again restores it', (tester) async {
    final app = RestoringApp();
    app.harness.reader.failNext(const MovieNetworkFailure());
    await app.save();
    await app.launch(tester, away: seconds(30));
    await tester.pumpAndSettle();
    final retry = find.text(MovieLoadErrorView.retryLabel);
    expect(retry, findsOneWidget);

    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(retry, findsOneWidget);
    _expectNothingCancelledOrScheduled(app);
    expect(await app.saved(), isNotNull);

    app.harness.reader.returnNext([sessionMovie]);
    app.harness.wallClock.advance(seconds(20));
    await tester.tap(retry);
    await tester.pumpAndSettle();

    expect(timer, findsOneWidget);
    expect(elapsedLine(seconds(110)), findsOneWidget);
    expect(app.scheduler.takeBackCount, 1);
    await app.harness.systemBack(tester);
    expect(find.byType(MovieRow), findsOneWidget);
  });

  testWidgets('#402 AC-22: a list that arrives while away schedules the '
      'remaining warnings again', (tester) async {
    final app = RestoringApp();
    final list = app.harness.reader.held = Completer();
    await app.save(byNotification: {firstScare, secondScare});
    final savedAt = app.harness.wallClock.current;
    await app.launch(tester);
    app.scheduler.undelivered = () => 2;

    app.harness.appUse.leave();
    app.harness.wallClock.advance(seconds(30));
    list.complete();
    await tester.pump();

    // Playback was at 1:00 when saved, and they warn at 1:57 and 4:57.
    expect(app.scheduler.pending, [
      savedAt.add(seconds(57)),
      savedAt.add(seconds(237)),
    ]);
    expect(playbackOf(tester).warned.byNotification, {firstScare, secondScare});

    app.harness.appUse.comeBack();
    expect(app.scheduler.pending, isEmpty);
    await app.playTo(tester, secondScare);
    expect(app.buzzes, [
      (firstScare, seconds(117)),
      (secondScare, seconds(297)),
    ]);
  });

  testWidgets('#402 AC-23: a session waits for Major only, so a minor scare '
      'never buzzes', (tester) async {
    final movie = movieWithTypedScares({
      firstScare.inSeconds: JumpScareType.minor,
      secondScare.inSeconds: JumpScareType.major,
    });
    final store = HeldReadPreferenceStore(ScareFilterPreference.key);
    await store.writeBool(ScareFilterPreference.key, value: true);
    final app = RestoringApp(movies: [movie], store: store);
    await app.save(movieId: movie.id);

    await app.launch(tester, away: seconds(58));
    expect(loadingView, findsOneWidget);
    expect(selectionOf(tester).value, isNull);
    _expectNothingCancelledOrScheduled(app);

    store.release();
    await tester.pump();
    expect(elapsedLine(seconds(118)), findsOneWidget);
    await app.playTo(tester, firstScare + seconds(5));
    expect(app.buzzes, isEmpty);
  });

  testWidgets('#402 AC-24: a session waits for the lead time, so a scare '
      'within it buzzes at once', (tester) async {
    final store = HeldReadPreferenceStore(WarningLeadTimePreference.key);
    await store.writeInt(
      WarningLeadTimePreference.key,
      value: WarningLeadTime.tenSeconds.duration.inSeconds,
    );
    final app = RestoringApp(store: store);
    await app.save();

    await app.launch(tester, away: seconds(52));
    expect(app.buzzes, isEmpty);

    store.release();
    await tester.pump();
    expect(app.buzzes, [(firstScare, seconds(112))]);
    await app.playTo(tester, firstScare);
    expect(app.buzzes, hasLength(1));
  });

  testWidgets('#402 AC-25: settings that cannot be read restore with the '
      'defaults', (tester) async {
    final app = RestoringApp();
    app.harness.preferenceStore.failingReads.addAll([
      WarningLeadTimePreference.key,
      ScareFilterPreference.key,
    ]);
    await app.save();

    await app.launch(tester, away: seconds(30));

    expect(elapsedLine(seconds(90)), findsOneWidget);
    expect(playbackOf(tester).leadTime, WarningLeadTime.standard.duration);
    await app.playTo(tester, firstScare);
    expect(app.buzzes, [(firstScare, seconds(117))]);
  });
}
