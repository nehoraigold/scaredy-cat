import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/movie_card.dart';
import 'package:scaredy_cat/ui/components/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';

import '../fakes/platform_call_recorder.dart';
import '../fakes/scare_at.dart';
import 'app_harness.dart';
import 'expand_scare_list.dart';
import 'watch_movie.dart';

final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

final _android = TargetPlatformVariant.only(TargetPlatform.android);

void _expectSilent(PlatformCallRecorder calls) {
  expect(calls.sounds, 0, reason: 'no system click');
  expect(calls.plainVibrations, 0, reason: 'no scare-like buzz');
  expect(calls.haptics, isEmpty, reason: 'the tap haptic is faked here');
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// From the error state, through the list and the Movie screen, to playback.
Future<void> _tapThroughTheApp(WidgetTester tester, AppHarness app) async {
  await _tap(tester, find.text(MovieLoadErrorView.retryLabel));
  await app.openMovie(tester, _movie.title);
  await _tap(tester, scareListHeader);
  await _tap(tester, find.byType(JumpScareTile).first);
  await watchMovie(tester);
  await _tap(tester, find.byTooltip(PlaybackControl.pauseLabel));
  for (final label in ['+15 s', '+30 s', '-15 s', '-30 s']) {
    await _tap(tester, find.text(label));
  }
  await _tap(tester, find.byType(BackButton));
}

void main() {
  // NavigationBar's ink well has no feedback switch, so its click is muted
  // natively in MainActivity, which a Dart test can't observe.
  testWidgets('AC-1: every button, tile and back tap is silent on Android', (
    tester,
  ) async {
    final calls = PlatformCallRecorder.start(tester);
    final app = AppHarness([_movie]);
    app.reader.failNext(const MovieNetworkFailure());
    await app.pump(tester);
    app.reader.returnNext([_movie]);

    await _tapThroughTheApp(tester, app);

    expect(find.widgetWithText(MovieCard, _movie.title), findsOneWidget);
    _expectSilent(calls);
  }, variant: _android);

  testWidgets(
    'AC-2: long-pressing play/pause shows its tooltip silently',
    (tester) async {
      final calls = PlatformCallRecorder.start(tester);
      final app = AppHarness([_movie]);
      await app.pump(tester);
      await app.openMovie(tester, _movie.title);
      await watchMovie(tester);

      await tester.longPress(find.byTooltip(PlaybackControl.pauseLabel));
      await tester.pump();

      expect(find.text(PlaybackControl.pauseLabel), findsOneWidget);
      _expectSilent(calls);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
