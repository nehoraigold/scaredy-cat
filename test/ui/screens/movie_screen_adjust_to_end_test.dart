import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/playback/skip_button.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../find_glyph.dart';
import '../record_platform_messages.dart';
import '../timer_harness.dart';
import 'movie_timer_harness.dart';

final _runtime = seconds(180);
final _scares = [seconds(60), seconds(120)];
final _withRuntime = movieWithScaresAt('R', _scares, runtime: _runtime);
final _noRuntime = movieWithScaresAt('N', _scares);

Future<void> _tap(WidgetTester tester, Finder arrow) async {
  await tester.tap(arrow);
  await tester.pumpAndSettle();
}

Finder _elapsed(String time) => find.text('${ElapsedLine.label} $time');

void main() {
  testWidgets('AC-2: after the last scare forward works, with one haptic '
      'each', (tester) async {
    final app = await startWatching(tester, _withRuntime);
    await tickTo(tester, app, seconds(125));
    expect(skipStates(tester), [true, true]);

    await _tap(tester, skipForward);
    expect(_elapsed('0:02:10'), findsOneWidget);
    await _tap(tester, skipForward);
    expect(_elapsed('0:02:15'), findsOneWidget);

    expect(app.tapFeedback.tapCount, 2);
    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
  });

  for (final isPaused in [false, true]) {
    testWidgets('AC-4, #505 AC-7: ${isPaused ? 'paused' : 'playing'}, a tap '
        'past the runtime shows the finished state', (tester) async {
      final app = await startWatching(tester, _withRuntime);
      await tickTo(tester, app, _runtime - seconds(3));
      if (isPaused) await tapPlaybackControl(tester);
      app.tapFeedback.reset();
      final warnings = app.alert.warned.length;
      final announced = recordAnnouncements(tester);

      await _tap(tester, skipForward);

      expect(announced, ['Moved to 0:03:00']);
      expect(app.tapFeedback.tapCount, 1);
      expect(app.alert.warned, hasLength(warnings));
      expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
      expect(findGlyph(AppGlyph.checkCircle), findsOneWidget);
      expect(find.text(MovieTimerLayout.backToMoviesLabel), findsOneWidget);
      expect(find.byType(SkipButton), findsNothing);
      expect(find.byType(PlaybackControl), findsNothing);
    });
  }

  testWidgets('AC-6: with no runtime forward is disabled at the last scare', (
    tester,
  ) async {
    final app = await startWatching(tester, _noRuntime);
    await tickTo(tester, app, seconds(120));
    expect(skipStates(tester), [true, false]);

    await _tap(tester, skipForward);

    expect(app.tapFeedback.tapCount, 0);
    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expect(find.text(PlaybackPhaseLabel.finished), findsNothing);
    expect(_elapsed('0:02:00'), findsOneWidget);
  });

  testWidgets('AC-7: with a runtime, back is off at 0:00 and on after', (
    tester,
  ) async {
    final app = await startWatching(tester, _withRuntime);
    expect(isSkipEnabled(tester, skipBack), isFalse);

    await tickTo(tester, app, seconds(130));
    final announced = recordAnnouncements(tester);
    await _tap(tester, skipBack);

    expect(_elapsed('0:02:05'), findsOneWidget);
    expect(announced, ['Moved to 0:02:05']);
    expect(app.tapFeedback.tapCount, 1);
  });

  testWidgets('AC-7, #505 AC-9: with no runtime, back from past the last '
      'scare goes to the last scare, then on by 5 s', (tester) async {
    final app = await startWatching(tester, _noRuntime);
    expect(isSkipEnabled(tester, skipBack), isFalse);

    await tickTo(tester, app, seconds(150));
    expect(skipStates(tester), [true, false]);
    final announced = recordAnnouncements(tester);
    await _tap(tester, skipBack);
    expect(_elapsed('0:02:00'), findsOneWidget);
    await _tap(tester, skipBack);

    expect(_elapsed('0:01:55'), findsOneWidget);
    expect(announced, ['Moved to 0:02:00', 'Moved to 0:01:55']);
    expect(app.tapFeedback.tapCount, 2);
  });

  testWidgets('E-12: at 2x text the enabled forward arrow still fits', (
    tester,
  ) async {
    useSurface(tester, phone);
    await startTimer(tester, _withRuntime, elapsed: seconds(125));

    expect(tester.takeException(), isNull);
    expect(skipStates(tester), [true, true]);
  });
}
