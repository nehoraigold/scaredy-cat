import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/raised_surface.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../find_glyph.dart';
import 'component_harness.dart';

final _control = find.byType(PlaybackControl);
final _play = findGlyph(AppGlyph.play);
final _pause = findGlyph(AppGlyph.pause);

Future<void> _pumpControl(
  WidgetTester tester, {
  required bool isPlaying,
  VoidCallback? onPressed,
  double textScale = 1.0,
}) => pumpComponent(
  tester,
  PlaybackControl(isPlaying: isPlaying, onPressed: onPressed),
  textScale: textScale,
);

void _expectShowsPlay({required bool play}) {
  expect(_play, play ? findsOneWidget : findsNothing);
  expect(_pause, play ? findsNothing : findsOneWidget);
  final label = play ? PlaybackControl.playLabel : PlaybackControl.pauseLabel;
  expect(find.byTooltip(label), findsOneWidget);
}

void _expectSizes(WidgetTester tester) {
  expect(
    tester.getSize(_control),
    const Size.square(AppTimerLayout.playbackControl),
  );
  expect(
    tester.getSize(find.byType(GlyphIcon)),
    const Size.square(AppTimerLayout.playbackControlIcon),
  );
  final button = tester.widget<IconButton>(find.byType(IconButton));
  expect(button.style!.shape!.resolve({}), const CircleBorder());
}

void main() {
  testWidgets('AC-9: when paused it offers Play', (tester) async {
    await _pumpControl(tester, isPlaying: false, onPressed: () {});

    _expectShowsPlay(play: true);
    expect(PlaybackControl.playLabel, 'Play movie');
  });

  testWidgets('AC-10: when playing it offers Pause', (tester) async {
    await _pumpControl(tester, isPlaying: true, onPressed: () {});

    _expectShowsPlay(play: false);
    expect(PlaybackControl.pauseLabel, 'Pause movie');
  });

  testWidgets('AC-11: icon and label follow isPlaying on every tap', (
    tester,
  ) async {
    var isPlaying = false;
    var taps = 0;
    final shown = <bool>[];
    for (var i = 0; i < 3; i++) {
      await _pumpControl(
        tester,
        isPlaying: isPlaying,
        onPressed: () {
          taps++;
          isPlaying = !isPlaying;
        },
      );
      // #229: the old glyph fades out first.
      await tester.pumpAndSettle();
      shown.add(_play.evaluate().isNotEmpty);
      await tester.tap(_control);
    }

    expect(taps, 3);
    expect(shown, [true, false, true]);
  });

  testWidgets('AC-12, #202 AC-35: an 88 dp circle with a 40 dp glyph', (
    tester,
  ) async {
    await _pumpControl(tester, isPlaying: false, onPressed: () {});

    _expectSizes(tester);
    expect(AppTimerLayout.playbackControl, 88);
  });

  testWidgets('AC-12: keeps its size at 2x text', (tester) async {
    await _pumpControl(tester, isPlaying: true, onPressed: () {}, textScale: 2);

    _expectSizes(tester);
  });

  testWidgets('#202 AC-35: a raised primaryButton circle with a white glyph', (
    tester,
  ) async {
    await _pumpControl(tester, isPlaying: true, onPressed: () {});

    final surface = tester.widget<RaisedSurface>(find.byType(RaisedSurface));
    expect(surface.gradient, AppGradients.primaryButton);
    expect(surface.depth, AppElevation.button);
    final glyph = tester.widget<GlyphIcon>(_pause);
    expect(glyph.color, appTheme(tester, _control).colorScheme.onPrimary);
  });
}
