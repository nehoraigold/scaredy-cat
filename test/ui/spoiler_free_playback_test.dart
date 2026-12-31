import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../fakes/scare_at.dart';
import 'app_harness.dart';
import 'screens/movie_page_harness.dart';
import 'screens/settings_screen_harness.dart';
import 'settings/display_motion_harness.dart';
import 'settings/general_harness.dart';
import 'timer_harness.dart';
import 'watch_movie.dart';

/// What a viewer saw and was warned about while watching [mixedMovie].
typedef _Watch = ({
  List<String?> ready,
  List<String?> timer,
  List<String?> bar,
  List<JumpScare> alerts,
  List<Duration> plan,
});

/// How long until each background warning, if the viewer left the app now.
Future<List<Duration>> _planOnLeaving(
  WidgetTester tester,
  AppHarness app,
) async {
  app.appUse.leave();
  await tester.pump();
  final now = DateTime.now();
  final plan = [
    for (final time in app.backgroundWarningScheduler.pending)
      time.difference(now),
  ];
  app.appUse.comeBack();
  await tester.pump();
  return plan;
}

/// Background warnings are planned on the real clock, so they may differ by
/// the time the test itself takes.
void _expectSamePlan(List<Duration> plan, List<Duration> expected) {
  expect(expected, isNotEmpty);
  expect(plan, hasLength(expected.length));
  for (final (index, time) in plan.indexed) {
    expect((time - expected[index]).abs(), lessThan(seconds(1)));
  }
}

/// Watches [mixedMovie] past its first scare with spoiler-free as given.
Future<_Watch> _watchThrough(
  WidgetTester tester, {
  required bool spoilerFree,
}) async {
  final app = await openMoviePage(tester, mixedMovie, spoilerFree: spoilerFree);
  await openReadyScreen(tester);
  final ready = textsIn(tester, find.byType(ReadyScreen));
  await tester.tap(find.text(ReadyScreen.startLabel));
  await tester.pumpAndSettle();
  final timer = <String?>[];
  for (final second in [5, 28, 30, 40]) {
    app.clock.tickAt(seconds(second));
    await tester.pumpAndSettle();
    timer.addAll(textsIn(tester, find.byType(MovieScreen)));
  }
  final plan = await _planOnLeaving(tester, app);
  await app.systemBack(tester);
  final bar = textsIn(tester, find.byType(NowPlayingBar));
  await app.unmount(tester);
  return (
    ready: ready,
    timer: timer,
    bar: bar,
    alerts: app.alert.warned,
    plan: plan,
  );
}

/// Plays [mixedMovie] past its first scare, then opens General over it.
Future<AppHarness> _openGeneralWhilePlaying(WidgetTester tester) async {
  final app = AppHarness([mixedMovie])..settingsMenu = shippedMenu;
  await app.pump(tester);
  await app.openMovie(tester, mixedMovie.title);
  await watchMovie(tester);
  await tickTo(tester, app, seconds(28));
  await tickTo(tester, app, seconds(40));
  await app.systemBack(tester);
  await tapBarTab(tester, 'Settings');
  await openArea(tester, 'General');
  return app;
}

void main() {
  testWidgets('#422 AC-32, #108 AC-30: only the timer differs between the '
      'modes, and only by the descriptions', (tester) async {
    final off = await _watchThrough(tester, spoilerFree: false);
    final on = await _watchThrough(tester, spoilerFree: true);

    expect(off.ready, isNotEmpty);
    expect(on.ready, off.ready);
    final descriptions = {
      for (final scare in mixedMovie.jumpScares) scare.description,
    };
    expect(off.timer.where(descriptions.contains), [
      'Ghost in mirror',
      'Ghost in mirror',
      'Door slams',
      'Door slams',
    ]);
    expect(on.timer, [
      for (final text in off.timer)
        if (!descriptions.contains(text)) text,
    ]);
    expect(off.bar, isNotEmpty);
    expect(on.bar, off.bar);
    expect(off.alerts, hasLength(1));
    expect(on.alerts, off.alerts);
    _expectSamePlan(on.plan, off.plan);
  });

  testWidgets('#422 AC-33: flipping it mid-movie leaves the time, the alerts '
      'and the background plan alone', (tester) async {
    final app = await _openGeneralWhilePlaying(tester);
    final plan = await _planOnLeaving(tester, app);
    final warned = app.alert.warned;
    final calls = app.backgroundWarningScheduler.calls.length;
    expect(warned, hasLength(1));

    for (final isOn in [true, false]) {
      await tapSpoilerFree(tester);

      expect(spoilerFreeValue(tester), isOn);
      expect(app.clock.elapsed, seconds(40));
      expect(app.clock.isRunning, isTrue);
      expect(app.alert.warned, warned);
      expect(app.backgroundWarningScheduler.calls, hasLength(calls));
    }
    _expectSamePlan(await _planOnLeaving(tester, app), plan);
  });
}
