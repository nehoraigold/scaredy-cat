import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warning_lead_time_preference.dart';
import 'package:scaredy_cat/data/preference_saved_session_store.dart';
import 'package:scaredy_cat/domain/warning_lead_time.dart';

import '../fakes/saved_session_builder.dart';
import '../fakes/scare_at.dart';
import '../ui/screens/end_movie_harness.dart';
import 'saved_session_app.dart';

void _expectNoSession(WidgetTester tester) {
  expect(selectionOf(tester).value, isNull);
  expect(nowPlayingBars, findsNothing);
}

void main() {
  testWidgets('AC-18: launching and browsing leave an earlier session saved', (
    tester,
  ) async {
    final app = SavedSessionApp();
    await PreferenceSavedSessionStore(app.store)
        .write(buildSavedSession(movieId: sessionMovie.id));
    app.store.calls.clear();
    // Not the default, so loading it makes playback notify.
    await app.store.writeInt(
      WarningLeadTimePreference.key,
      value: WarningLeadTime.tenSeconds.duration.inSeconds,
    );

    await app.harness.pump(tester);
    await tester.pumpAndSettle();
    expect(playbackOf(tester).leadTime, WarningLeadTime.tenSeconds.duration);
    await app.harness.reopenAfter(tester, const Duration(minutes: 5));
    await app.harness.openMovie(tester, sessionMovie.title);

    expect(app.store.calls, isEmpty);
    expect((await app.saved())?.movieId, sessionMovie.id);
    _expectNoSession(tester);
  });

  for (final isPaused in [false, true]) {
    testWidgets('AC-19: closing the app keeps the session saved '
        '(paused: $isPaused)', (tester) async {
      final app = await SavedSessionApp.watching(tester);
      await app.playTo(tester, seconds(60));
      if (isPaused) await app.tapPlayPause(tester);
      app.store.calls.clear();

      await app.harness.unmount(tester);
      expect((await app.saved())?.isPlaying, !isPaused);

      await app.harness.pump(tester);
      await tester.pumpAndSettle();

      expect(app.store.calls, isEmpty);
      expect((await app.saved())?.movieId, sessionMovie.id);
      _expectNoSession(tester);
    });
  }
}
