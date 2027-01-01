import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/playback/skip_button.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/session_start.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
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

Finder _elapsed(String time) => find.text('${ElapsedLine.label} $time');

void main() {
  testWidgets('AC-3: a tap updates the time and countdown on the next frame', (
    tester,
  ) async {
    final app = await _watch(tester);
    await _tickAt(tester, app, 18);
    expect(_elapsed('0:00:18'), findsOneWidget);
    expect(find.text('00:42'), findsOneWidget);

    await tester.tap(skipForward);
    await tester.pump();

    expect(_elapsed('0:00:23'), findsOneWidget);
    expect(find.text('00:37'), findsOneWidget);
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('AC-4: adjusting while paused keeps it paused', (tester) async {
    final app = await _watch(tester);
    await _tickAt(tester, app, 18);
    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pump();

    await tester.tap(skipBack);
    await tester.pump();

    expect(_elapsed('0:00:13'), findsOneWidget);
    expect(app.clock.isRunning, isFalse);
    expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
  });

  testWidgets('AC-9: a tap announces only the new time', (tester) async {
    final announced = recordAnnouncements(tester);
    final app = await _watch(tester);
    await _tickAt(tester, app, 18);

    await tester.tap(skipForward);
    await tester.pump();

    expect(announced, [SessionStart.announcement, 'Moved to 0:00:23']);
    // The next scare's description shows since #108; the later one's never.
    final later = _movie.jumpScares.last;
    expect(find.textContaining(later.description), findsNothing);
  });

  testWidgets('AC-12: no arrows before the movie starts', (tester) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);
    await app.openMovie(tester, _movie.title);

    expect(find.byType(SkipButton), findsNothing);
  });

  testWidgets('AC-12: back disabled at 0:00, forward disabled at the end', (
    tester,
  ) async {
    final app = await _watch(tester);
    expect(skipStates(tester), [false, true]);

    await _tickAt(tester, app, 60);
    expect(skipStates(tester), [true, true]);

    await _tickAt(tester, app, 120);
    expect(skipStates(tester), [true, false]);
  });

  testWidgets('E-10: past the end the arrows stay, with forward disabled', (
    tester,
  ) async {
    final app = await _watch(tester);

    await _tickAt(tester, app, 150);

    expect(skipStates(tester), [true, false]);
  });
}
