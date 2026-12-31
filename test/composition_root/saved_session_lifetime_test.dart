import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/data/playback/preference_saved_session_store.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';

import '../fakes/saved_session_builder.dart';
import '../fakes/scare_at.dart';
import '../ui/screens/end_movie_harness.dart';
import 'saved_session_app.dart';

void main() {
  // Its movie is missing from the list, so nothing is restored (#402).
  testWidgets('AC-18: launching and browsing leave an earlier session saved', (
    tester,
  ) async {
    const missingId = 'missing-movie';
    final app = SavedSessionApp();
    await PreferenceSavedSessionStore(app.store)
        .write(buildSavedSession(movieId: missingId));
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
    expect((await app.saved())?.movieId, missingId);
    expect(selectionOf(tester).value, isNull);
    expect(nowPlayingBars, findsNothing);
  });

  for (final isPaused in [false, true]) {
    testWidgets('AC-19, #402: closing the app keeps the session saved, and '
        'the next launch restores it (paused: $isPaused)', (tester) async {
      final app = await SavedSessionApp.watching(tester);
      await app.playTo(tester, seconds(60));
      if (isPaused) await app.tapPlayPause(tester);
      app.store.calls.clear();

      await app.harness.unmount(tester);
      expect((await app.saved())?.isPlaying, !isPaused);
      expect(app.store.calls, isEmpty);

      await app.harness.pump(tester);
      await tester.pumpAndSettle();

      expect((await app.saved())?.movieId, sessionMovie.id);
      expect(selectionOf(tester).value, sessionMovie);
      expect(playbackOf(tester).isPlaying, !isPaused);
      expect(playbackOf(tester).elapsed, seconds(60));
    });
  }
}
