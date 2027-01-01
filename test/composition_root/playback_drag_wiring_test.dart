import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/playback_drag_controller.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';

import '../fakes/long_movies.dart';
import '../fakes/move_lifecycle.dart';
import '../ui/app_harness.dart';
import '../ui/timer_harness.dart';
import '../ui/watch_movie.dart';

T _read<T>(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<T>();

PlaybackDragController _drags(WidgetTester tester) =>
    _read<PlaybackDragController>(tester);

void _leave(AppHarness app) {
  for (final appUse in app.createdAppUses) {
    appUse.leave();
  }
}

/// When the notifications for the scares at [scareTimes] are due.
List<DateTime> _warningsFor(AppHarness app, List<Duration> scareTimes) {
  final start = app.wallClock.current.subtract(app.clock.elapsed);
  final lead = WarningLeadTime.standard.duration;
  return [for (final time in scareTimes) start.add(time - lead)];
}

/// Plays `longMovie` from 9:50 to [leaveAt], held and turned on the way when
/// [isHeld], and leaves the app. Returns what is pending, and the alerts.
Future<(List<DateTime>, int)> _leaveAfter(
  WidgetTester tester, {
  required Duration leaveAt,
  required bool isHeld,
}) async {
  moveLifecycleTo(tester, AppLifecycleState.resumed);
  final app = AppHarness([longMovie])..usesRealLifecycle = true;
  await app.pump(tester);
  await app.openMovie(tester, longMovie.title);
  await watchMovie(tester);
  await tickTo(tester, app, minutes(9, 50));
  if (isHeld) {
    _drags(tester)
      ..grab()
      ..turnBy(0.3);
  }
  await tickTo(tester, app, leaveAt);

  moveLifecycleTo(tester, AppLifecycleState.inactive);
  final pending = app.backgroundWarningScheduler.pending;
  expect(_read<PlaybackController>(tester).isHeld, isFalse);

  _drags(tester)
    ..turnBy(0.1)
    ..release();
  expect(app.clock.elapsed, leaveAt);
  expect(app.backgroundWarningScheduler.pending, pending);
  await app.unmount(tester);
  moveLifecycleTo(tester, AppLifecycleState.resumed);
  return (pending, app.alert.warned.length);
}

void main() {
  testWidgets('AC-26: after a release forward, notifications are pending only '
      'for the scares ahead', (tester) async {
    final app = await startWatching(tester, longMovie);
    await tickTo(tester, app, minutes(5));
    _drags(tester)
      ..grab()
      ..turnBy(0.35)
      ..release();

    _leave(app);

    expect(app.clock.elapsed, minutes(40));
    expect(
      app.backgroundWarningScheduler.pending,
      _warningsFor(app, [minutes(50)]),
    );
  });

  testWidgets('AC-26: after a release back, the scares it re-armed are '
      'pending too', (tester) async {
    final app = await startWatching(tester, longMovie);
    await tickTo(tester, app, minutes(29, 57));
    await tickTo(tester, app, minutes(35));
    expect(app.alert.warned, hasLength(1));
    _drags(tester)
      ..grab()
      ..turnBy(-0.15)
      ..release();

    _leave(app);

    expect(
      app.backgroundWarningScheduler.pending,
      _warningsFor(app, [minutes(30), minutes(50)]),
    );
  });

  for (final (leaveAt, pendingCount) in [
    (minutes(9, 50), 3),
    (minutes(10, 5), 2),
  ]) {
    testWidgets('AC-27: leaving the app at $leaveAt while held leaves the '
        'same warnings as without the grab', (tester) async {
      final (pending, _) = await _leaveAfter(
        tester,
        leaveAt: leaveAt,
        isHeld: false,
      );
      final (heldPending, heldAlerts) = await _leaveAfter(
        tester,
        leaveAt: leaveAt,
        isHeld: true,
      );

      expect(pending, hasLength(pendingCount));
      expect(heldPending, pending);
      expect(heldAlerts, 0);
    });
  }

  testWidgets('AC-32: unmounting while held throws nothing', (tester) async {
    final app = await startWatching(tester, longMovie);
    _drags(tester)
      ..grab()
      ..turnBy(0.1);

    await app.unmount(tester);

    expect(tester.takeException(), isNull);
    expect(app.createdAppUses.every((appUse) => appUse.isDisposed), isTrue);
  });

  testWidgets('AC-34: the drag\'s own AppUse exists from launch and comes '
      'before the one that plans warnings, so the hold is cancelled '
      'first', (tester) async {
    final app = AppHarness([longMovie]);
    await app.pump(tester);
    // The first belongs to the check for skipped warnings (#544).
    final [_, dragAppUse, planningAppUse] = app.createdAppUses;
    await app.openMovie(tester, longMovie.title);
    await watchMovie(tester);
    _drags(tester)
      ..grab()
      ..turnBy(0.4);
    final scheduler = app.backgroundWarningScheduler;

    dragAppUse.leave();
    expect(_read<PlaybackController>(tester).isHeld, isFalse);
    expect(scheduler.scheduled, isEmpty);

    planningAppUse.leave();
    expect(scheduler.scheduled, hasLength(1));
    expect(scheduler.pending, hasLength(3));

    await app.remount(tester);
    expect(app.createdAppUses.map((appUse) => appUse.isDisposed), [
      ...[true, true, true],
      ...[false, false, false],
    ]);
  });
}
