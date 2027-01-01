import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_drag_controller.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';

import '../fakes/long_movies.dart';
import '../fakes/scare_at.dart';
import '../ui/app_harness.dart';
import '../ui/components/skip_button_finders.dart';
import '../ui/screens/dot_drag_harness.dart';
import '../ui/timer_harness.dart';
import 'restoring_app.dart';
import 'saved_session_app.dart';

T _read<T>(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<T>();

PlaybackDragController _drags(WidgetTester tester) =>
    _read<PlaybackDragController>(tester);

/// Leaves the app while time runs on by [away] with no tick, as while
/// suspended, and comes back to a tick. The movie moves on only if it plays.
Future<void> _beAway(WidgetTester tester, AppHarness app, Duration away) async {
  leaveApp(app);
  await tester.pump();
  app.wallClock.advance(away);
  if (app.clock.isRunning) app.clock.seekTo(app.clock.elapsed + away);
  comeBackToApp(app);
  app.clock.emitTick();
  await tester.pumpAndSettle();
}

/// Everything a viewer can do that moves or changes which scares are ahead.
final _actions = <String, Future<void> Function(WidgetTester, AppHarness)>{
  'skipping forward past a scare': (tester, _) => skipBy(tester, 30),
  'skipping back past a scare': (tester, _) => skipBy(tester, -60),
  'dragging forward past a scare': (tester, _) async => _drags(tester)
    ..grab()
    ..turnBy(0.1)
    ..release(),
  'dragging back past a scare': (tester, _) async => _drags(tester)
    ..grab()
    ..turnBy(-0.25)
    ..release(),
  'a longer lead time': (tester, _) =>
      _read<WarningLeadTimePreference>(tester)
          .chooseLeadTime(WarningLeadTime.tenSeconds),
  'another scare filter': (tester, _) async {
    final filter = _read<ScareFilterPreference>(tester);
    await filter.chooseFilter(ScareFilter.majorOnly);
    await filter.chooseFilter(ScareFilter.all);
  },
  'pausing, leaving and playing again': (tester, app) async {
    await tapPlaybackControl(tester);
    await _beAway(tester, app, minutes(20));
    await tapPlaybackControl(tester);
  },
};

void main() {
  testWidgets('#544 AC-42: a scare that passes while the dot is held is no '
      'skip', (tester) async {
    final app = await startWatching(tester, longMovie);
    await tickTo(tester, app, minutes(9, 50));
    _drags(tester).grab();
    await tickTo(tester, app, minutes(10, 30));

    _drags(tester).release();
    await tickTo(tester, app, minutes(10, 31));

    expect(app.alert.warned, isEmpty);
    expect(app.missedWarnings.reported, isEmpty);
  });

  for (final isAllowed in [true, false]) {
    testWidgets('#544 AC-42: leaving while the dot is held and staying away '
        'past a scare is no skip, notifications '
        '${isAllowed ? '' : 'not '}allowed', (tester) async {
      final app = await startWatching(tester, longMovie);
      if (!isAllowed) {
        app.backgroundWarningScheduler.accept = (_) => const [];
      }
      await tickTo(tester, app, minutes(9, 50));
      _drags(tester).grab();

      await _beAway(tester, app, minutes(1));

      expect(app.clock.elapsed, minutes(10, 50));
      expect(app.missedWarnings.reported, isEmpty);
    });
  }

  for (final MapEntry(key: name, value: act) in _actions.entries) {
    testWidgets('#544 AC-43: $name is no skip', (tester) async {
      final app = await startWatching(tester, longMovie);
      for (final time in [minutes(10), minutes(29, 40)]) {
        await tickTo(tester, app, time);
      }

      await act(tester, app);
      await tester.pumpAndSettle();
      await tickTo(tester, app, app.clock.elapsed + seconds(1));

      expect(app.clock.isRunning, isTrue);
      expect(app.missedWarnings.reported, isEmpty);
    });
  }

  for (final (name, byNotification) in [
    ('notifications took', {firstScare, secondScare}),
    ('no notification took', <Duration>{}),
  ]) {
    for (final undelivered in [0, 1, 2, null]) {
      testWidgets('#544 AC-44: a scare that $name and that passed while the '
          'app was closed is no skip (undelivered: $undelivered)', (
        tester,
      ) async {
        final app = RestoringApp();
        await app.save(byNotification: byNotification);
        app.scheduler.undelivered = () => undelivered;

        await app.launch(tester, away: const Duration(minutes: 2));
        await app.playTo(tester, secondScare);

        expect(app.harness.clock.elapsed, secondScare);
        expect(app.harness.missedWarnings.reported, isEmpty);
      });
    }
  }

  testWidgets('#544 AC-37: remounting the app disposes the app use of the '
      'check for skipped warnings', (tester) async {
    final app = AppHarness([longMovie]);
    await app.pump(tester);
    final checkAppUse = app.createdAppUses.first;

    await app.remount(tester);

    expect(checkAppUse.isDisposed, isTrue);
  });
}
