import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_progress_ring.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_now_playing_layout.dart';

import 'component_harness.dart';
import 'now_playing_bar_harness.dart';

final _painted = find.descendant(
  of: find.byType(NowPlayingProgressRing),
  matching: find.byType(CustomPaint),
);

/// The track: the full circle in the faint color.
PaintPattern _track() => paints
  ..circle(
    radius: AppNowPlayingLayout.nowPlayingRingRadius,
    color: AppLook.standard.glass.ringTrack,
    strokeWidth: AppNowPlayingLayout.nowPlayingRingStroke,
    style: PaintingStyle.stroke,
  );

void _expectShown(double shown) {
  if (shown == 0) {
    expect(_painted, _track());
    expect(_painted, paintsExactlyCountTimes(#drawArc, 0));
    return;
  }
  expect(
    _painted,
    _track()..arc(
      startAngle: -pi / 2,
      sweepAngle: 2 * pi * shown,
      color: AppLook.standard.glass.onAccentMuted,
      strokeWidth: AppNowPlayingLayout.nowPlayingRingStroke,
      strokeCap: StrokeCap.round,
    ),
  );
}

void main() {
  const cases = [(0.0, 0.0), (0.5, 0.5), (1.0, 1.0), (-0.2, 0.0), (1.4, 1.0)];
  for (final (given, shown) in cases) {
    testWidgets('AC-26: progress $given shows as $shown, clockwise from the '
        'top on a faint track', (tester) async {
      await pumpComponent(tester, NowPlayingProgressRing(progress: given));

      _expectShown(shown);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('AC-26: the ring is small and never announced', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, const NowPlayingProgressRing(progress: 0.5));

    expect(
      tester.getSize(find.byType(NowPlayingProgressRing)),
      const Size.square(AppNowPlayingLayout.nowPlayingRing),
    );
    expect(
      find.descendant(
        of: find.byType(NowPlayingProgressRing),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  test('#200: the track is lighter than the bar, and fainter than the arc', () {
    expect(
      AppLook.standard.glass.ringTrack.a,
      lessThan(AppLook.standard.glass.onAccentMuted.a),
    );
    expect(
      AppLook.standard.glass.ringTrack.withValues(alpha: 1),
      AppLook.standard.glass.onAccentMuted,
    );
  });

  testWidgets('AC-24: the ring is on the left, before the title, and the '
      'chevron is gone', (tester) async {
    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      progress: 0.3,
    );

    final ring = tester.getRect(find.byType(NowPlayingProgressRing));
    expect(ring.right, lessThan(tester.getTopLeft(find.text(barTitle)).dx));
    _expectShown(0.3);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });
}
