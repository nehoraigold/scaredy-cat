import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/platform_call_recorder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/switch_movie_harness.dart';
import '../watch_movie.dart';

final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

final _android = TargetPlatformVariant.only(TargetPlatform.android);

final _watchButton = find.text(MovieScreen.watchLabel);

Future<AppHarness> _openMovie(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  return app;
}

void main() {
  testWidgets('AC-1: Watch Movie confirms one tap and opens Ready', (
    tester,
  ) async {
    final app = await _openMovie(tester);

    await openReadyScreen(tester);

    expect(app.tapFeedback.tapCount, 1);
    expect(find.byType(ReadyScreen), findsOneWidget);
  });

  testWidgets('AC-2: Watch Movie plays no sound and no scare vibration', (
    tester,
  ) async {
    final calls = PlatformCallRecorder.start(tester);
    final app = await _openMovie(tester);

    await openReadyScreen(tester);

    expect(calls.sounds, 0);
    expect(calls.haptics, isEmpty, reason: 'the tap haptic is faked here');
    expect(app.tapFeedback.tapCount, 1);
  }, variant: _android);

  testWidgets('AC-3: the tap reaches the TapFeedback the app was given', (
    tester,
  ) async {
    final app = await _openMovie(tester);
    expect(app.tapFeedback.tapCount, 0);

    await tester.tap(_watchButton);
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

  testWidgets('E-3: Watch Movie off the current route gives no haptic', (
    tester,
  ) async {
    final app = await _openMovie(tester);
    await openReadyScreen(tester);
    app.tapFeedback.reset();

    final hidden = find.byType(MovieIdleLayout, skipOffstage: false);
    tester.widget<MovieIdleLayout>(hidden).onWatch();
    await tester.pumpAndSettle();

    expect(app.tapFeedback.tapCount, 0);
    expect(find.byType(ReadyScreen), findsOneWidget);
  });

  testWidgets('E-5: a double tap on Watch Movie confirms once', (tester) async {
    final app = await _openMovie(tester);

    await tester.tap(_watchButton);
    await tester.tap(_watchButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(app.tapFeedback.tapCount, 1);
    expect(find.byType(ReadyScreen), findsOneWidget);
  });
}
