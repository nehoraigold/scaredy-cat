import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../timer_harness.dart';
import 'walkthrough_harness.dart';

/// Each way to close the walkthrough from its last step.
final _closes = <String, Future<void> Function(WidgetTester, AppHarness)>{
  'Done': (tester, app) => tapAndSettle(tester, doneButton),
  'Skip': (tester, app) async {
    await tapAndSettle(tester, headerBack);
    await tapAndSettle(tester, skipButton);
  },
  'system Back': (tester, app) async {
    for (final _ in WalkthroughStep.values) {
      await app.systemBack(tester);
    }
  },
};

void main() {
  for (final MapEntry(key: name, value: close) in _closes.entries) {
    testWidgets('#547 AC-23: a playing movie runs on through every step, Try '
        'and closing with $name', (tester) async {
      final app = await playThenLeave(tester);
      final resets = app.clock.resetCount;

      await openWalkthrough(tester);
      await tapAndSettle(tester, tryButton);
      await tickTo(tester, app, seconds(20));
      await goOnTo(tester, WalkthroughStep.spoilerFree);
      await close(tester, app);

      expectBackOnSettings();
      expect(playbackOf(tester).status, PlaybackStatus.playing);
      expect(playbackOf(tester).elapsed, seconds(20));
      await tickTo(tester, app, seconds(25));
      expect(playbackOf(tester).elapsed, seconds(25));
      expect(app.clock.resetCount, resets);
      expect(app.hapticDevice.vibrations, 1);
      expect(app.alert.warned, isEmpty);
    });
  }

  testWidgets('#547 AC-24: a scare reached while it\'s open warns exactly '
      'once', (tester) async {
    final app = await playThenLeave(tester, elapsed: seconds(120));
    await openWalkthrough(tester);
    await goOnTo(tester, WalkthroughStep.sync);

    await tickTo(tester, app, seconds(130));
    expect(app.alert.warned, [nowPlayingMovie.jumpScares.first]);

    await tapAndSettle(tester, skipButton);
    await tickTo(tester, app, seconds(131));
    await tickTo(tester, app, seconds(140));
    expect(app.alert.warned, [nowPlayingMovie.jumpScares.first]);
  });

  testWidgets('#547 AC-25: a movie paused at a scare stays there, with no '
      'second warning', (tester) async {
    final app = await playThenLeave(tester, elapsed: seconds(130));
    playbackOf(tester).pause();
    await tester.pumpAndSettle();
    expect(app.alert.warned, hasLength(1));

    await openWalkthrough(tester);
    app.clock.emitTick();
    await tapAndSettle(tester, skipButton);

    expect(playbackOf(tester).status, PlaybackStatus.paused);
    expect(playbackOf(tester).elapsed, seconds(130));
    expect(app.alert.warned, hasLength(1));
  });

  testWidgets('#547 AC-26: a movie that ends while it\'s open warns about its '
      'last scare once and leaves the step open', (tester) async {
    final app = await playThenLeave(tester, elapsed: seconds(3990));
    await openWalkthrough(tester);
    await goOnTo(tester, WalkthroughStep.sync);

    await tickTo(tester, app, seconds(4000));
    await tickTo(tester, app, seconds(5000));

    expect(playbackOf(tester).status, PlaybackStatus.finished);
    expect(app.alert.warned, [nowPlayingMovie.jumpScares.last]);
    expectStep(WalkthroughStep.sync);
    await tapAndSettle(tester, skipButton);
    expectBackOnSettings();
  });
}
