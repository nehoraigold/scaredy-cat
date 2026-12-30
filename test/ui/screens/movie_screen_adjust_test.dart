import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';
import 'package:scaredy_cat/ui/components/elapsed_line.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/adjust_time_row_finders.dart';
import '../record_platform_messages.dart';
import '../watch_movie.dart';

/// The movie "ends" at its last scare, 2:00.
final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

Future<AppHarness> _watch(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await watchMovie(tester);
  return app;
}

Future<void> _tickAt(WidgetTester tester, AppHarness app, int second) async {
  app.clock.tickAt(seconds(second));
  await tester.pumpAndSettle();
}

List<bool> _states(WidgetTester tester) => [
  for (final label in adjustLabels) isAdjustEnabled(tester, label),
];

Finder _elapsed(String time) => find.text('${ElapsedLine.label} $time');

void main() {
  testWidgets('AC-3: a tap updates the time and countdown on the next frame', (
    tester,
  ) async {
    final app = await _watch(tester);
    await _tickAt(tester, app, 18);
    expect(_elapsed('0:00:18'), findsOneWidget);
    expect(find.text('00:42'), findsOneWidget);

    await tester.tap(find.text('+15 s'));
    await tester.pump();

    expect(_elapsed('0:00:33'), findsOneWidget);
    expect(find.text('00:27'), findsOneWidget);
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('AC-4: adjusting while paused keeps it paused', (tester) async {
    final app = await _watch(tester);
    await _tickAt(tester, app, 18);
    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pump();

    await tester.tap(find.text(adjustLabels[1]));
    await tester.pump();

    expect(_elapsed('0:00:03'), findsOneWidget);
    expect(app.clock.isRunning, isFalse);
    expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
  });

  testWidgets('AC-9: a tap announces only the new time', (tester) async {
    final announced = recordAnnouncements(tester);
    final app = await _watch(tester);
    await _tickAt(tester, app, 18);

    await tester.tap(find.text('+30 s'));
    await tester.pump();

    expect(announced, [AdjustTimeRow.movedTo(seconds(48))]);
    expect(announced.single, 'Moved to 0:00:48');
    // The next scare's description shows since #108; the later one's never.
    final later = _movie.jumpScares.last;
    expect(find.textContaining(later.description), findsNothing);
  });

  testWidgets('AC-12: no row before the movie starts', (tester) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);
    await app.openMovie(tester, _movie.title);

    expect(find.byType(AdjustTimeRow), findsNothing);
  });

  testWidgets('AC-12: minus disabled at 0:00, plus disabled at the end', (
    tester,
  ) async {
    final app = await _watch(tester);
    expect(_states(tester), [false, false, true, true]);

    await _tickAt(tester, app, 60);
    expect(_states(tester), [true, true, true, true]);

    await _tickAt(tester, app, 120);
    expect(_states(tester), [true, true, false, false]);
  });

  testWidgets('E-10: past the end the row stays, with plus disabled', (
    tester,
  ) async {
    final app = await _watch(tester);

    await _tickAt(tester, app, 150);

    expect(find.byType(AdjustTimeRow), findsOneWidget);
    expect(_states(tester), [true, true, false, false]);
  });

  testWidgets('the row sits above the control, in thumb reach', (tester) async {
    await _watch(tester);

    expect(
      tester.getRect(find.byType(AdjustTimeRow)).bottom,
      lessThan(tester.getRect(find.byType(PlaybackControl)).top),
    );
  });
}
