import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/elapsed_line.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../components/adjust_time_row_finders.dart';
import '../find_glyph.dart';
import '../record_platform_messages.dart';
import '../timer_harness.dart';
import 'movie_timer_harness.dart';

final _runtime = seconds(180);
final _scares = [seconds(60), seconds(120)];
final _withRuntime = movieWithScaresAt('R', _scares, runtime: _runtime);
final _noRuntime = movieWithScaresAt('N', _scares);

List<bool> _states(WidgetTester tester) => [
  for (final label in adjustLabels) isAdjustEnabled(tester, label),
];

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Finder _elapsed(String time) => find.text('${ElapsedLine.label} $time');

void main() {
  testWidgets('AC-2: after the last scare plus works, with one haptic each', (
    tester,
  ) async {
    final app = await startWatching(tester, _withRuntime);
    await tickTo(tester, app, seconds(125));
    expect(_states(tester), [true, true, true, true]);

    await _tap(tester, '+15 s');
    expect(_elapsed('0:02:20'), findsOneWidget);
    await _tap(tester, '+30 s');
    expect(_elapsed('0:02:50'), findsOneWidget);

    expect(app.tapFeedback.tapCount, 2);
    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
  });

  testWidgets('AC-4: a tap past the runtime shows the finished state', (
    tester,
  ) async {
    final app = await startWatching(tester, _withRuntime);
    await tickTo(tester, app, _runtime - seconds(10));
    final announced = recordAnnouncements(tester);

    await _tap(tester, '+30 s');

    expect(announced, [AdjustTimeRow.movedTo(_runtime)]);
    expect(announced.single, 'Moved to 0:03:00');
    expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
    expect(findGlyph(AppGlyph.checkCircle), findsOneWidget);
    expect(find.text(MovieTimerLayout.backToMoviesLabel), findsOneWidget);
    expect(find.byType(AdjustTimeRow), findsNothing);
    expect(find.byType(PlaybackControl), findsNothing);
  });

  testWidgets('AC-6: with no runtime plus is disabled at the last scare', (
    tester,
  ) async {
    final app = await startWatching(tester, _noRuntime);
    await tickTo(tester, app, seconds(120));
    expect(_states(tester), [true, true, false, false]);

    await tester.tap(find.text('+15 s'));
    await tester.pumpAndSettle();

    expect(app.tapFeedback.tapCount, 0);
    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expect(find.text(PlaybackPhaseLabel.finished), findsNothing);
    expect(_elapsed('0:02:00'), findsOneWidget);
  });

  for (final (kind, movie) in [
    ('a runtime', _withRuntime),
    ('no runtime', _noRuntime),
  ]) {
    testWidgets('AC-7: with $kind, minus is off at 0:00 and on after', (
      tester,
    ) async {
      final app = await startWatching(tester, movie);
      expect(_states(tester).take(2), [false, false]);

      await tickTo(tester, app, seconds(130));
      final announced = recordAnnouncements(tester);
      await _tap(tester, '−30 s');

      expect(_elapsed('0:01:40'), findsOneWidget);
      expect(announced, ['Moved to 0:01:40']);
      expect(app.tapFeedback.tapCount, 1);
    });
  }

  testWidgets('E-12: at 2x text the enabled plus buttons still fit', (
    tester,
  ) async {
    useSurface(tester, phone);
    await startTimer(tester, _withRuntime, elapsed: seconds(125));

    expect(tester.takeException(), isNull);
    expect(_states(tester), [true, true, true, true]);
  });
}
