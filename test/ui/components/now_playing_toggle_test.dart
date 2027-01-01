import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_progress_ring.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_title_block.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_toggle.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_now_playing_layout.dart';

import '../pressed_fill_probe.dart';
import '../record_platform_messages.dart';
import 'component_harness.dart';
import 'now_playing_bar_harness.dart';

final _toggle = find.byType(NowPlayingToggle);
final _playingStates = {
  'counting': secondsLeft(125),
  'imminent': secondsLeft(9),
  'no more warnings': null,
};

void main() {
  for (final MapEntry(key: name, value: countdown) in _playingStates.entries) {
    testWidgets('AC-1: $name shows the pause glyph, labeled Pause movie', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpBar(tester, PlaybackStatus.playing, countdown);

      expect(toggleGlyph(AppGlyph.pause), findsOneWidget);
      expect(toggleGlyph(AppGlyph.play), findsNothing);
      expect(find.bySemanticsLabel('Pause movie'), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('AC-2: paused shows the play glyph, labeled Resume movie', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.paused, secondsLeft(125));

    expect(toggleGlyph(AppGlyph.play), findsOneWidget);
    expect(toggleGlyph(AppGlyph.pause), findsNothing);
    expect(find.bySemanticsLabel(NowPlayingToggle.resumeLabel), findsOneWidget);
    expect(NowPlayingToggle.resumeLabel, 'Resume movie');
    semantics.dispose();
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('AC-6: at ${scale}x text the box is 48 dp and its corners '
        'toggle without opening the movie', (tester) async {
      var toggles = 0;
      var opens = 0;
      await pumpBar(
        tester,
        PlaybackStatus.playing,
        secondsLeft(125),
        textScale: scale,
        onTap: () => opens++,
        onToggle: () => toggles++,
      );
      final box = tester.getRect(_toggle);
      expect(box.size, const Size.square(AppNowPlayingLayout.nowPlayingToggle));

      const inset = Offset(2, 2);
      for (final corner in [
        box.topLeft + inset,
        box.topRight + const Offset(-2, 2),
        box.bottomLeft + const Offset(2, -2),
        box.bottomRight - inset,
      ]) {
        await tester.tapAt(corner);
      }

      expect((toggles, opens), (4, 0));
    });
  }

  testWidgets('AC-9: the ring and the label sit where they did before', (
    tester,
  ) async {
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));
    final card = tester.getRect(find.byType(GlassSurface));
    final edge = GlassTint.accent.edgeIn(AppLook.standard).width;

    final ring = tester.getRect(find.byType(NowPlayingProgressRing));
    expect(ring.center.dx - card.left, 30 + edge);
    expect(ring.center.dy, card.center.dy);
    expect(tester.getTopLeft(find.text(barTitle)).dx - card.left, 60 + edge);
    // The text and its padding set the height, as before: the toggle adds none.
    final text = tester.getSize(find.byType(NowPlayingTitleBlock)).height;
    expect(
      card.height,
      max(
        AppNowPlayingLayout.nowPlayingBarHeight,
        text + 2 * AppNowPlayingLayout.nowPlayingVertical + 2 * edge,
      ),
    );
  });

  testWidgets('E-6: tapping the toggle makes no sound or vibration', (
    tester,
  ) async {
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));
    final calls = recordPlatformCalls(tester);

    await tester.tap(_toggle);
    await tester.pumpAndSettle();

    expect(calls, isEmpty);
    expect(silentInkIn(tester, _toggle).enableFeedback, isFalse);
  });

  testWidgets('E-8: with a long title at 2x text the toggle stays 48 dp and '
      'centered on the ring', (tester) async {
    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      title: 'The Longest Haunted House Movie Title ' * 4,
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    final box = tester.getRect(_toggle);
    expect(box.size, const Size.square(AppNowPlayingLayout.nowPlayingToggle));
    final ring = tester.getRect(find.byType(NowPlayingProgressRing));
    expect(ring.center, box.center);
  });

  testWidgets('E-10: with no callback only the ring shows, with no button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      const Center(
        child: NowPlayingToggle(
          progress: 0.5,
          isPlaying: true,
          onPressed: null,
        ),
      ),
    );

    expect(find.byType(NowPlayingProgressRing), findsOneWidget);
    expect(find.byType(InkResponse), findsNothing);
    expect(toggleGlyph(AppGlyph.pause), findsNothing);
    expect(find.bySemanticsLabel('Pause movie'), findsNothing);
    expect(tester.getSize(_toggle), const Size.square(48));
    semantics.dispose();
  });
}
