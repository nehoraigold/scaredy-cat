import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_toggle.dart';

import '../../fakes/scare_at.dart';
import 'component_harness.dart';

const barTitle = 'The Haunting';

ScareCountdown secondsLeft(int value) =>
    ScareCountdown.until(seconds(value), elapsed: Duration.zero);

/// The bar's semantics label while playing with 2:05 to the next scare.
const playingLabel =
    'Now playing: $barTitle. Next scare in, 2 minutes 5 seconds. '
    'Opens the movie.';

/// Every bar state, by name, for tests that must hold in all of them.
final barStates = <String, (PlaybackStatus, ScareCountdown?)>{
  'playing': (PlaybackStatus.playing, secondsLeft(125)),
  'imminent': (PlaybackStatus.playing, secondsLeft(9)),
  'paused': (PlaybackStatus.paused, secondsLeft(125)),
  'no more warnings': (PlaybackStatus.playing, null),
  'finished': (PlaybackStatus.finished, null),
};

/// Pumps a [NowPlayingBar] whose phase is derived from [status] and
/// [countdown] the way the app derives it.
Future<void> pumpBar(
  WidgetTester tester,
  PlaybackStatus status,
  ScareCountdown? countdown, {
  String title = barTitle,
  VoidCallback? onTap,
  VoidCallback? onToggle,
  double textScale = 1.0,
  double progress = 0.5,
  ScareFilter scareFilter = ScareFilter.all,
}) {
  final phase = PlaybackPhase.of(status, countdown);
  return pumpComponent(
    tester,
    NowPlayingBar(
      title: title,
      phase: phase,
      countdown: countdown,
      scareFilter: scareFilter,
      progress: progress,
      onTap: onTap ?? () {},
      onTogglePlayback: phase == PlaybackPhase.finished
          ? null
          : onToggle ?? () {},
    ),
    textScale: textScale,
  );
}

/// The [glyph] drawn inside the now-playing ring.
Finder toggleGlyph(AppGlyph glyph) => find.descendant(
  of: find.byType(NowPlayingToggle),
  matching: find.byWidgetPredicate(
    (widget) => widget is GlyphIcon && widget.glyph == glyph,
  ),
);

Color? textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color ??
    DefaultTextStyle.of(tester.element(find.text(text))).style.color;

ColorScheme barScheme(WidgetTester tester) =>
    appTheme(tester, find.byType(NowPlayingBar)).colorScheme;
