import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_toggle.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/scare_at.dart';
import '../navigation/now_playing_harness.dart';
import '../navigation/tab_state_harness.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

// Tall enough for the bar and its margins at 2x text, where the label wraps.
const _surfaceSize = Size(360, 240);
const _title = 'The Conjuring';
const _progress = 0.3;

ScareCountdown _left(int value) =>
    ScareCountdown.until(seconds(value), elapsed: Duration.zero);

final _cases = <String, (PlaybackPhase, ScareCountdown?, String, double)>{
  'playing': (PlaybackPhase.counting, _left(125), _title, 1),
  'imminent': (PlaybackPhase.imminent, _left(7), _title, 1),
  'paused': (PlaybackPhase.paused, _left(125), _title, 1),
  'no_more_warnings': (PlaybackPhase.noMoreWarnings, null, _title, 1),
  'finished': (PlaybackPhase.finished, null, _title, 1),
  'long_title': (
    PlaybackPhase.counting,
    _left(3725),
    'The Texas Chainsaw Massacre: The Beginning of the End',
    1,
  ),
  'playing_2x': (PlaybackPhase.counting, _left(125), _title, 2),
};

// Padded below the bar's own margin, so the shadow isn't cut off.
Widget _atBottom(Widget bar) => Padding(
  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
  child: Align(alignment: Alignment.bottomCenter, child: bar),
);

Future<void> _pumpBar(
  WidgetTester tester,
  (PlaybackPhase, ScareCountdown?, String, double) state, {
  ScareFilter scareFilter = ScareFilter.all,
}) {
  final (phase, countdown, title, scale) = state;
  return tester.pumpWidget(
    GoldenFrame(
      _atBottom(
        NowPlayingBar(
          title: title,
          phase: phase,
          countdown: countdown,
          scareFilter: scareFilter,
          progress: _progress,
          onTap: () {},
          onTogglePlayback: phase == PlaybackPhase.finished ? null : () {},
        ),
      ),
      textScale: scale,
    ),
  );
}

void main() {
  for (final MapEntry(key: name, value: state) in _cases.entries) {
    testGolden(
      'G-1, G-2, #252 AC-9: the now-playing bar, $name',
      goldenFile: 'goldens/components/now_playing_bar_$name.png',
      surface: _surfaceSize,
      pumpState: (tester) => _pumpBar(tester, state),
    );
  }

  testGolden(
    '#249 AC-21: the now-playing bar counting to the next major scare',
    goldenFile: 'goldens/components/now_playing_bar_playing_major.png',
    surface: _surfaceSize,
    pumpState: (tester) => _pumpBar(
      tester,
      _cases['playing']!,
      scareFilter: ScareFilter.majorOnly,
    ),
  );

  testGolden(
    '#252 AC-9: the now-playing bar with its toggle pressed',
    goldenFile: 'goldens/components/now_playing_bar_pressed.png',
    surface: _surfaceSize,
    pumpState: (tester) async {
      await _pumpBar(tester, _cases['playing']!);
      final press = await tester.startGesture(
        tester.getCenter(find.byType(NowPlayingToggle)),
      );
      addTearDown(press.up);
      await tester.pump(kPressTimeout);
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    'G-3: the movie list with the bar above the nav bar',
    goldenFile: 'goldens/movies_list_now_playing.png',
    pumpState: (tester) async {
      await playThenLeave(tester);
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    'AC-16: Settings with the bar above the nav bar and search button',
    goldenFile: 'goldens/settings_now_playing.png',
    pumpState: (tester) async {
      await playThenLeave(tester);
      await tapTab(tester, 'Settings');
    },
  );
}
