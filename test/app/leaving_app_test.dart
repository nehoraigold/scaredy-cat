import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/app/scaredy_cat_app.dart';
import 'package:scaredy_cat/application/keep_screen_on_preference.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/data/lifecycle_app_use.dart';
import 'package:scaredy_cat/data/lifecycle_app_visibility.dart';
import 'package:scaredy_cat/domain/warning_lead_time.dart';

import '../fakes/move_lifecycle.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/scare_at.dart';
import '../ui/app_harness.dart';
import '../ui/timer_harness.dart';
import '../ui/watch_movie.dart';
import 'startup_harness.dart';

const _scareA = Duration(minutes: 1, seconds: 40);
const _scareB = Duration(minutes: 3, seconds: 20);
final _movie = movieWithScaresAt('Movie A', [_scareA, _scareB]);

PlaybackController _playback(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

List<String?> _visibleTexts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    text.data ?? text.textSpan?.toPlainText(),
];

void main() {
  testWidgets('#419 AC-1: opening the app switcher schedules every scare once, '
      'keeps the screen on, and coming back cancels', (tester) async {
    moveLifecycleTo(tester, AppLifecycleState.resumed);
    final app = AppHarness([_movie])..usesRealLifecycle = true;
    await app.preferenceStore.writeBool(
      KeepScreenOnPreference.key,
      value: true,
    );
    await app.pump(tester);
    await app.openMovie(tester, _movie.title);
    await watchMovie(tester);
    await tickTo(tester, app, seconds(30));
    final scheduler = app.backgroundWarningScheduler;
    expect(scheduler.calls, [null]);

    moveLifecycleTo(tester, AppLifecycleState.inactive);

    final start = DateTime.now().subtract(seconds(30));
    final lead = WarningLeadTime.standard.duration;
    expect(scheduler.pending, hasLength(2));
    for (final (index, scare) in [_scareA, _scareB].indexed) {
      final offBy = scheduler.pending[index].difference(
        start.add(scare - lead),
      );
      expect(offBy.abs(), lessThan(seconds(1)), reason: '$scare');
    }
    expect(app.screenWakeLock.isHeld, isTrue);

    final callsOnceLeft = scheduler.calls.length;
    moveLifecycleTo(tester, AppLifecycleState.paused);
    moveLifecycleTo(tester, AppLifecycleState.inactive);
    expect(scheduler.calls, hasLength(callsOnceLeft));

    moveLifecycleTo(tester, AppLifecycleState.resumed);
    expect(scheduler.pending, isEmpty);
  });

  testWidgets('#419 AC-3: the shipped app follows the app lifecycle', (
    tester,
  ) async {
    await StartupHarness(bundledMovies: MoviePayloads.twoMovies).start(tester);
    final app = tester.widget<ScaredyCatApp>(find.byType(ScaredyCatApp));
    final appUse = app.createAppUse();
    final visibility = app.createAppVisibility();
    addTearDown(appUse.dispose);
    addTearDown(visibility.dispose);

    expect(appUse, isA<LifecycleAppUse>());
    expect(visibility, isA<LifecycleAppVisibility>());
  });

  testWidgets('#419 AC-17: where notifications cannot arrive, the app warns '
      'once for each scare while away', (tester) async {
    final app = await startWatching(tester, _movie);
    app.backgroundWarningScheduler.accept = (_) => const [];
    app.appUse.leave();
    await tester.pump();

    final lead = WarningLeadTime.standard.duration;
    for (final scare in [_scareA, _scareB]) {
      await tickTo(tester, app, scare - lead);
      await tickTo(tester, app, scare);
    }

    expect(app.alert.warned, _movie.jumpScares);
  });

  testWidgets('#419 AC-34: a scare left to a notification looks the same on '
      'the timer', (tester) async {
    final app = await startWatching(tester, _movie);
    await tickTo(tester, app, seconds(30));
    final playback = _playback(tester);
    final textsBefore = _visibleTexts(tester);
    final countdownBefore = playback.countdown?.remaining;

    app.appUse.leave();
    await tester.pumpAndSettle();

    expect(playback.warned.byNotification, {_scareA, _scareB});
    expect(playback.nextJumpScare?.time, _scareA);
    expect(playback.countdown?.remaining, countdownBefore);
    expect(listEquals(_visibleTexts(tester), textsBefore), isTrue);
  });
}
