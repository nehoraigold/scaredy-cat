import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/platform_call_recorder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/switch_movie_harness.dart';
import '../watch_movie.dart';
import 'movie_warning_cards_harness.dart';
import 'warning_test_harness.dart';

final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

final _android = TargetPlatformVariant.only(TargetPlatform.android);

Future<AppHarness> _openMovie(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  return app;
}

void main() {
  testWidgets('AC-1: Watch Movie confirms one tap and starts the timer', (
    tester,
  ) async {
    final app = await _openMovie(tester);

    await watchMovie(tester);

    expect(app.tapFeedback.tapCount, 1);
    expect(find.byType(MovieTimerLayout), findsOneWidget);
  });

  testWidgets('AC-2: Watch Movie plays no sound and no scare vibration', (
    tester,
  ) async {
    final calls = PlatformCallRecorder.start(tester);
    final app = await _openMovie(tester);

    await watchMovie(tester);

    expect(calls.sounds, 0);
    expect(calls.haptics, isEmpty, reason: 'the tap haptic is faked here');
    expect(app.hapticDevice.vibrations, 0);
    expect(app.tapFeedback.tapCount, 1);
  }, variant: _android);

  testWidgets('AC-3: the tap reaches the TapFeedback the app was given', (
    tester,
  ) async {
    final app = await _openMovie(tester);
    expect(app.tapFeedback.tapCount, 0);

    await tester.tap(watchButton);
    await tester.pump();

    expect(app.tapFeedback.tapCount, 1);
  });

  for (final label in [
    SwitchMovieSheet.keepLabel,
    SwitchMovieSheet.switchLabel,
  ]) {
    testWidgets('E-1, E-2: Watch Movie while another plays confirms once, '
        'and "$label" adds nothing', (tester) async {
      final app = await browseOtherWhilePlaying(tester);

      await openSwitchSheet(tester);
      expect(app.tapFeedback.tapCount, 1);
      expect(switchSheet, findsOneWidget);

      await chooseOnSwitchSheet(tester, label: label);
      expect(app.tapFeedback.tapCount, 1);
    });
  }

  testWidgets('E-3: Watch Movie off the current route gives no haptic and '
      'starts nothing', (tester) async {
    final app = await openWarnedMovie(
      tester,
      backgroundAccess: BackgroundWarningAccess.allowed,
    );
    await tapAndSettle(tester, testWarningsButton);
    expect(testScreen, findsOneWidget);

    final hidden = find.byType(MovieIdleLayout, skipOffstage: false);
    tester.widget<MovieIdleLayout>(hidden).onWatch();
    await tester.pumpAndSettle();

    expect(app.tapFeedback.tapCount, 0);
    expect(testScreen, findsOneWidget);
    expect(playbackOf(tester).hasStarted, isFalse);
  });

  testWidgets('E-5: a double tap on Watch Movie confirms once', (tester) async {
    final app = await _openMovie(tester);

    await tester.tap(watchButton);
    await tester.tap(watchButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(app.tapFeedback.tapCount, 1);
    expect(find.byType(MovieTimerLayout), findsOneWidget);
  });
}
