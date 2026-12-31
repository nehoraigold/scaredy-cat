import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_toggle.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../../fakes/scare_at.dart';
import '../components/now_playing_bar_harness.dart';
import 'now_playing_harness.dart';
import 'switch_movie_harness.dart';
import 'tab_state_harness.dart';

final _toggle = find.byType(NowPlayingToggle);

Future<void> _tapToggle(WidgetTester tester) async {
  await tester.tap(_toggle);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, elapsed) in [
    ('the start', Duration.zero),
    ('the last scare', seconds(4000)),
  ]) {
    testWidgets('E-2: toggling at $name follows the controller', (
      tester,
    ) async {
      await playThenLeave(tester, elapsed: elapsed);

      await _tapToggle(tester);
      expect(playbackOf(tester).status, PlaybackStatus.paused);
      expect(toggleGlyph(AppGlyph.play), findsOneWidget);

      await _tapToggle(tester);
      expect(tester.takeException(), isNull);
      expect(playbackOf(tester).status, PlaybackStatus.playing);
      expect(toggleGlyph(AppGlyph.pause), findsOneWidget);
    });
  }

  testWidgets('E-2: pausing at a scare and resuming warns only once', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    app.clock.tickAt(seconds(130));
    await tester.pump();
    final warnings = app.alert.warned.length;

    await _tapToggle(tester);
    await _tapToggle(tester);
    app.clock.tickAt(seconds(131));
    await tester.pump();

    expect(app.alert.warned.length, warnings);
  });

  testWidgets('E-4: on another movie\'s screen the toggle keeps the screen '
      'and the selection', (tester) async {
    await browseOtherWhilePlaying(tester);

    await _tapToggle(tester);

    expect(playbackOf(tester).status, PlaybackStatus.paused);
    expect(shownMovie(tester), same(otherMovie));
    expect(selectionOf(tester).value, same(nowPlayingMovie));
  });

  testWidgets('E-4: on Settings the toggle keeps the tab', (tester) async {
    await playThenLeave(tester);
    await tapTab(tester, 'Settings');

    await _tapToggle(tester);

    expect(playbackOf(tester).status, PlaybackStatus.paused);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(MovieScreen), findsNothing);
  });

  testWidgets('E-5: a pause from the bar shows on the timer, and the reverse', (
    tester,
  ) async {
    final app = await playThenLeave(tester);

    await _tapToggle(tester);
    await tapBar(tester);
    expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);

    await tester.tap(find.byTooltip(PlaybackControl.playLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pumpAndSettle();
    await app.systemBack(tester);

    expect(toggleGlyph(AppGlyph.play), findsOneWidget);
    expect(
      tester.widget<NowPlayingToggle>(_toggle).isPlaying,
      isFalse,
      reason: 'labeled ${NowPlayingToggle.resumeLabel}',
    );
  });
}
