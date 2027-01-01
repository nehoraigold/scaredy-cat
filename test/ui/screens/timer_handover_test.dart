import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/session_start.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../composition_root/restoring_app.dart';
import '../../fakes/platform_call_recorder.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../find_back_button.dart';
import '../navigation/now_playing_harness.dart';
import '../navigation/switch_movie_harness.dart';
import '../pump_each_frame.dart';
import '../record_platform_messages.dart';
import '../watch_movie.dart';
import 'settings_screen_harness.dart' show useReduceMotion;

const _secondTap = Duration(milliseconds: 200);

final _control = find.byType(PlaybackControl);

Future<AppHarness> _openMovie(WidgetTester tester) async {
  final app = AppHarness([otherMovie]);
  await app.pump(tester);
  await app.openMovie(tester, otherMovie.title);
  return app;
}

/// Taps [target] and pumps to [after] the timer's first frame.
Future<void> _startWith(
  WidgetTester tester,
  Finder target, {
  Duration after = _secondTap,
}) async {
  await tester.tap(target);
  await tester.pump();
  await tester.pump(after);
}

/// A tap where Pause is does nothing now, and pauses once the double tap is
/// over.
Future<void> _expectPauseWaits(WidgetTester tester) async {
  await tester.tap(_control, warnIfMissed: false);
  await tester.pump();
  expect(playbackOf(tester).isPlaying, isTrue);

  await tester.pump(kDoubleTapTimeout - _secondTap);
  await tester.tap(_control);
  await tester.pump();
  expect(playbackOf(tester).isPlaying, isFalse);
  await tester.pumpAndSettle();
}

/// [otherMovie]'s now-playing bar. The one on Movies, hidden under the Movie
/// screen, doesn't count.
final _ownBar = find.byWidgetPredicate(
  (widget) => widget is NowPlayingBar && widget.title == otherMovie.title,
);

void main() {
  testWidgets('#524 AC-9: two taps on Watch Movie in one frame start once, '
      'with one haptic and one announcement', (tester) async {
    final announced = recordAnnouncements(tester);
    final app = await _openMovie(tester);

    await tester.tap(watchButton);
    await tester.tap(watchButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(playbackOf(tester).isPlaying, isTrue);
    expect(app.tapFeedback.tapCount, 1);
    expect(announced, [SessionStart.announcement]);
  });

  testWidgets('#524 AC-9: two taps in one frame open one switch sheet', (
    tester,
  ) async {
    final app = await browseOtherWhilePlaying(tester);

    await tester.tap(watchButton);
    await tester.tap(watchButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(switchSheet, findsOneWidget);
    expect(app.tapFeedback.tapCount, 1);

    await chooseOnSwitchSheet(tester, label: SwitchMovieSheet.keepLabel);
    expect(switchSheet, findsNothing);
  });

  testWidgets('#524 AC-10: a second tap never reaches Pause', (tester) async {
    await _openMovie(tester);

    await _startWith(tester, watchButton);

    await _expectPauseWaits(tester);
  });

  testWidgets('#524 AC-11: nor does one on "Stop and watch this one"', (
    tester,
  ) async {
    await openSheetOverOther(tester);

    await _startWith(tester, find.text(SwitchMovieSheet.switchLabel));

    expect(playbackOf(tester).movie, same(otherMovie));
    await _expectPauseWaits(tester);
  });

  testWidgets('#524 AC-11: nor does one with reduce motion on', (tester) async {
    useReduceMotion(tester);
    await _openMovie(tester);

    await _startWith(tester, watchButton);

    await _expectPauseWaits(tester);
  });

  for (final (name, target) in [
    ('the back arrow', skipBack),
    ('the forward arrow', skipForward),
    ('the back button', screenBackButton),
  ]) {
    testWidgets('#524 AC-12: a tap on $name within 300 ms does nothing', (
      tester,
    ) async {
      await _openMovie(tester);
      await _startWith(tester, watchButton);

      await tester.tap(target.last, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(playbackOf(tester).elapsed, Duration.zero);
      expect(find.byType(MovieScreen), findsOneWidget);
    });
  }

  testWidgets('#524 AC-13: system Back within 300 ms leaves to Movies', (
    tester,
  ) async {
    final app = await _openMovie(tester);
    await _startWith(
      tester,
      watchButton,
      after: const Duration(milliseconds: 50),
    );

    await app.systemBack(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieScreen), findsNothing);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(playbackOf(tester).isPlaying, isTrue);
  });

  testWidgets('#524 AC-14: a timer opened from the now-playing bar pauses at '
      'once, and announces no start', (tester) async {
    await playThenLeave(tester);
    final announced = recordAnnouncements(tester);
    await tapBar(tester);

    await tester.tap(_control);
    await tester.pump();

    expect(playbackOf(tester).isPlaying, isFalse);
    expect(announced, isNot(contains(SessionStart.announcement)));
    await tester.pumpAndSettle();
  });

  testWidgets('#524 AC-14: a restored timer pauses at once, and announces no '
      'start', (tester) async {
    final announced = recordAnnouncements(tester);
    final app = RestoringApp();
    await app.save();
    await app.launch(tester);
    await tester.pumpAndSettle();
    expect(timer, findsOneWidget);

    await tester.tap(_control);
    await tester.pump();

    expect(playbackOf(tester).isPlaying, isFalse);
    expect(announced, isNot(contains(SessionStart.announcement)));
    await tester.pumpAndSettle();
  });

  testWidgets('#524 AC-15: no frame of the fade shows a bar for the movie '
      'that just started', (tester) async {
    await _openMovie(tester);

    await tester.tap(watchButton);
    await pumpEachFrame(tester, () => expect(_ownBar, findsNothing));
  });

  testWidgets('#524 AC-15: nor after a switch', (tester) async {
    await openSheetOverOther(tester);

    await tester.tap(find.text(SwitchMovieSheet.switchLabel));
    await pumpEachFrame(tester, () => expect(_ownBar, findsNothing));
    expectOtherPlaying(tester);
  });

  testWidgets('#524 AC-16: Back, then Watch Movie in the same frame, only '
      'goes back', (tester) async {
    final app = await _openMovie(tester);

    await tester.tap(screenBackButton);
    await tester.tap(watchButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieScreen), findsNothing);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(playbackOf(tester).hasStarted, isFalse);
    expect(app.tapFeedback.tapCount, 0);
  });

  testWidgets('#524 AC-17: starting announces "Timer started" once, with one '
      'tap haptic, no sound and no scare vibration', (tester) async {
    final announced = recordAnnouncements(tester);
    final calls = PlatformCallRecorder.start(tester);
    final app = await _openMovie(tester);

    await watchMovie(tester);

    expect(announced, ['Timer started']);
    expect(app.tapFeedback.tapCount, 1);
    expect(app.hapticDevice.vibrations, 0);
    expect(calls.sounds, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
