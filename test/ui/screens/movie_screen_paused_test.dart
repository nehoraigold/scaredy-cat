import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import '../timer_harness.dart';

final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

const _paused = PlaybackPhaseLabel.paused;
const _next = PlaybackPhaseLabel.next;
final _anyCountdown = find.textContaining(RegExp(r'^\d\d:\d\d$'));

void main() {
  testWidgets('AC-1: pausing holds the countdown and shows play', (
    tester,
  ) async {
    final app = await startWatching(tester, _movie);
    await tickTo(tester, app, seconds(18));

    await tapPlaybackControl(tester);
    await tickTo(tester, app, seconds(30));

    expect(find.text(_paused), findsOneWidget);
    expect(find.text('00:42'), findsOneWidget);
    expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
    expect(find.byTooltip(PlaybackControl.pauseLabel), findsNothing);
  });

  testWidgets('AC-2: playing again resumes the countdown and shows pause', (
    tester,
  ) async {
    final app = await startWatching(tester, _movie);
    await tickTo(tester, app, seconds(18));
    await tapPlaybackControl(tester);

    await tapPlaybackControl(tester);
    await tickTo(tester, app, seconds(20));

    expect(find.text(_next), findsOneWidget);
    expect(find.text('00:40'), findsOneWidget);
    expect(find.byTooltip(PlaybackControl.pauseLabel), findsOneWidget);
  });

  testWidgets('AC-4: paused with no scare left shows only the label', (
    tester,
  ) async {
    final app = await startWatching(tester, _movie);
    await tickTo(tester, app, seconds(121));

    await tapPlaybackControl(tester);

    expect(find.text(_paused), findsOneWidget);
    expect(_anyCountdown, findsNothing);
  });

  testWidgets('AC-27: pausing at a scare does not alert it again', (
    tester,
  ) async {
    final app = await startWatching(tester, _movie);
    await tickTo(tester, app, seconds(60));

    await tapPlaybackControl(tester);
    await tapPlaybackControl(tester);
    await tickTo(tester, app, seconds(61));

    expect(app.alert.warned.map((scare) => scare.time), [seconds(60)]);
  });

  testWidgets('AC-28: rapid taps end in the state of the last tap', (
    tester,
  ) async {
    final app = await startWatching(tester, _movie);
    await tickTo(tester, app, seconds(59));

    for (var tap = 0; tap < 7; tap++) {
      await tester.tap(find.byType(PlaybackControl));
      await tester.pump();
    }
    await tickTo(tester, app, seconds(61));

    expect(app.clock.isRunning, isFalse);
    expect(find.text(_paused), findsOneWidget);
    await tapPlaybackControl(tester);
    await tickTo(tester, app, seconds(61));
    expect(app.alert.warned.map((scare) => scare.time), [seconds(60)]);
  });
}
