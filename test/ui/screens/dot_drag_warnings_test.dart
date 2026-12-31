import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';

import '../../fakes/long_movies.dart';
import '../app_harness.dart';
import '../timer_harness.dart';
import 'dot_drag_harness.dart';
import 'timer_ring_harness.dart';

/// When the notifications for the scares at [scareTimes] are due.
List<DateTime> _notificationsFor(AppHarness app, List<Duration> scareTimes) {
  final start = app.wallClock.current.subtract(app.clock.elapsed);
  final lead = WarningLeadTime.standard.duration;
  return [for (final time in scareTimes) start.add(time - lead)];
}

void main() {
  testWidgets('#404 AC-13: nothing warns while held, and after a release only '
      'the scares ahead do', (tester) async {
    final app = await startOnPhone(tester, minutes(9, 50));
    final finger = await DotFinger.hold(tester);
    await tickTo(tester, app, minutes(10, 5));
    await finger.turn(0.45);
    await tickTo(tester, app, minutes(10, 10));
    await finger.turn(-0.15);
    expect(warnedTimes(app), isEmpty);
    expect(timerPlayback(tester).status, PlaybackStatus.playing);

    await finger.turn((minutes(40) - minutes(40, 5)).inSeconds / 6000);
    await finger.release();
    expect(app.clock.elapsed, minutes(40));
    expect(warnedTimes(app), isEmpty);

    await tickTo(tester, app, minutes(49, 56));
    expect(warnedTimes(app), isEmpty);
    await tickTo(tester, app, minutes(49, 57));
    await tickTo(tester, app, minutes(50, 5));
    expect(warnedTimes(app), [minutes(50)]);
  });

  testWidgets('#404 AC-13: a release within the lead warns at once', (
    tester,
  ) async {
    final app = await startOnPhone(tester, minutes(25));
    final finger = await DotFinger.hold(tester);
    await finger.turn((minutes(49, 58) - minutes(25)).inSeconds / 6000);
    expect(warnedTimes(app), isEmpty);

    await finger.release();
    expect(app.clock.elapsed, minutes(49, 58));
    expect(warnedTimes(app), [minutes(50)]);
  });

  testWidgets('#404 AC-14: after a release, leaving the app schedules only the '
      'scares ahead', (tester) async {
    final app = await startOnPhone(tester, minutes(5));
    final finger = await DotFinger.hold(tester);
    await finger.turn(0.35);
    await finger.release();
    leaveApp(app);

    expect(
      app.backgroundWarningScheduler.pending,
      _notificationsFor(app, [minutes(50)]),
    );
  });

  testWidgets('#404 AC-14: a release back before a scare that warned schedules '
      'it again', (tester) async {
    final app = await startOnPhone(tester, minutes(25));
    await tickTo(tester, app, minutes(29, 57));
    await tickTo(tester, app, minutes(35));
    expect(warnedTimes(app), [minutes(30)]);
    final finger = await DotFinger.hold(tester);
    await finger.turn(-0.15);
    await finger.release();
    leaveApp(app);

    expect(
      app.backgroundWarningScheduler.pending,
      _notificationsFor(app, [minutes(30), minutes(50)]),
    );
  });
}
