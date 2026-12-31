import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_slot.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/sample_movies.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import 'now_playing_harness.dart';

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

AnimatedSwitcher _slotSwitcher(WidgetTester tester) => tester.widget(
  find
      .descendant(
        of: find.byType(NowPlayingSlot),
        matching: find.byType(AnimatedSwitcher),
      )
      .first,
);

void main() {
  testWidgets('AC-1: no bar while nothing is playing', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);

    expect(find.byType(NowPlayingSlot), findsOneWidget);
    expect(nowPlayingBar, findsNothing);
  });

  testWidgets('AC-1: the bar shows above the nav bar on every tab', (
    tester,
  ) async {
    await playThenLeave(tester);
    final navigationBar = find.byType(GlassTabBar);
    expect(nowPlayingBar, findsOneWidget);
    expect(
      tester.getBottomLeft(nowPlayingBar).dy,
      tester.getTopLeft(navigationBar).dy,
    );

    await _tapTab(tester, 'Settings');
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(nowPlayingBar, findsOneWidget);
  });

  testWidgets('AC-3: the time ticks with the clock', (tester) async {
    final app = await playThenLeave(tester);
    expect(find.text('Next scare in'), findsOneWidget);
    expect(find.text('02:05'), findsOneWidget);

    app.clock.tickAt(seconds(6));
    await tester.pump();

    expect(find.text('02:04'), findsOneWidget);
  });

  testWidgets('AC-2: pausing shows "Paused" and keeps the time', (
    tester,
  ) async {
    await playThenLeave(tester);

    playbackOf(tester).pause();
    await tester.pumpAndSettle();

    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('02:05'), findsOneWidget);
  });

  testWidgets('AC-5: after the last scare it says no more warnings', (
    tester,
  ) async {
    await playThenLeave(tester, elapsed: seconds(4001));

    expect(find.text('No more warnings'), findsOneWidget);
  });

  testWidgets('AC-6: a finished movie keeps the bar on the list', (
    tester,
  ) async {
    final app = await playThenLeave(tester);

    app.clock.tickAt(seconds(5000));
    await tester.pumpAndSettle();

    expect(find.text('The movie is over'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
  });

  testWidgets('E-2: play, pause and resume in a row leave no stale label', (
    tester,
  ) async {
    await playThenLeave(tester);
    final playback = playbackOf(tester);

    playback
      ..pause()
      ..start()
      ..pause()
      ..start();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Next scare in'), findsOneWidget);
    expect(find.text('Paused'), findsNothing);
  });

  // A movie with no scares can't be started (#307), so the bar's empty case
  // is a movie whose only scare has passed.
  testWidgets('E-3: with every scare passed the bar says no more warnings', (
    tester,
  ) async {
    await playThenLeave(tester, movie: movieWithScaresAt('Calm', [seconds(0)]));

    expect(tester.takeException(), isNull);
    expect(find.text('No more warnings'), findsOneWidget);
  });

  testWidgets('E-5: opening another movie keeps playback and the bar', (
    tester,
  ) async {
    final app = await playThenLeave(tester);

    await app.openMovie(tester, otherMovie.title);
    await app.systemBack(tester);

    expect(nowPlayingBar, findsOneWidget);
    expect(find.text('02:05'), findsOneWidget);
  });

  testWidgets('E-9: switching tabs keeps the bar and its state', (
    tester,
  ) async {
    await playThenLeave(tester);

    await _tapTab(tester, 'Settings');
    await _tapTab(tester, 'Movies');

    expect(find.text('02:05'), findsOneWidget);
  });

  testWidgets('AC-14: the bar fades with AppMotion, or not at all', (
    tester,
  ) async {
    await playThenLeave(tester);
    expect(_slotSwitcher(tester).duration, AppMotion.fade);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();

    expect(_slotSwitcher(tester).duration, Duration.zero);
  });
}
