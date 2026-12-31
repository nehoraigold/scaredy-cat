import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_slot.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../app_harness.dart';
import 'now_playing_harness.dart';
import 'now_playing_slot_motion_harness.dart';

/// Plays, leaves, ends the session and lets the bar go, so the next start
/// shows the bar entering. Returns the bar's resting top and slot height.
Future<(AppHarness, double top, double height)> _endedSession(
  WidgetTester tester,
) async {
  final app = await playThenLeave(tester);
  final rest = (barTop(tester), slotHeight(tester));
  await endSession(tester, app);
  await tester.pumpAndSettle();
  return (app, rest.$1, rest.$2);
}

void main() {
  testWidgets('AC-13: the bar fades in rising, and is usable at once', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final (_, restingTop, restingHeight) = await _endedSession(tester);
    expect(slotHeight(tester), 0);

    await startSession(tester);
    expect(barSemantics, findsOneWidget);
    await tester.pump(halfFade);
    expect(barOpacity(tester), inExclusiveRange(0, 1));
    expect(barTop(tester), inExclusiveRange(restingTop, restingTop + 8));

    await tester.pump(halfFade);
    expect(barOpacity(tester), 1);
    expect(barTop(tester), restingTop);
    expect(slotHeight(tester), restingHeight);
    await tester.tap(nowPlayingBar);
    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('AC-14: the bar leaves by fading only and takes no taps', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final app = await playThenLeave(tester);
    final restingRect = tester.getRect(nowPlayingBar);

    await endSession(tester, app);
    expect(barSemantics, findsNothing);
    for (var step = 0; step < 3; step++) {
      await tester.pump(AppMotion.fade ~/ 4);
      expect(tester.getRect(nowPlayingBar).bottomLeft, restingRect.bottomLeft);
      expect(tester.getSize(nowPlayingBar).width, restingRect.width);
    }
    await tester.tap(nowPlayingBar, warnIfMissed: false);
    await tester.pump(AppMotion.fade ~/ 4);
    expect(slotHeight(tester), 0);

    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsNothing);
    expect(nowPlayingBar, findsNothing);
    semantics.dispose();
  });

  testWidgets('AC-15: the margin grows and collapses with the slot', (
    tester,
  ) async {
    final (app, _, restingHeight) = await _endedSession(tester);
    final barHeight = restingHeight;

    await startSession(tester);
    await tester.pump(halfFade);
    expect(slotHeight(tester), inExclusiveRange(0, barHeight));
    await tester.pump(halfFade);
    expect(slotHeight(tester), restingHeight);
    expect(slotHeight(tester), tester.getSize(nowPlayingBar).height);

    await endSession(tester, app);
    await tester.pump(halfFade);
    expect(slotHeight(tester), inExclusiveRange(0, barHeight));
    await tester.pump(halfFade);
    expect(slotHeight(tester), 0);
  });

  testWidgets('#243 AC-7: the slot resizes over fade, bottom-aligned, '
      'unclipped', (tester) async {
    await playThenLeave(tester);

    final size = tester.widget<AnimatedSize>(
      find
          .descendant(
            of: find.byType(NowPlayingSlot).first,
            matching: find.byType(AnimatedSize),
          )
          .first,
    );
    expect(size.duration, AppMotion.fade);
    expect(size.alignment, Alignment.bottomCenter);
    expect(size.clipBehavior, Clip.none);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-16: with $name, the bar comes and goes at once', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      final (app, restingTop, restingHeight) = await _endedSession(tester);

      await startSession(tester);
      expect(barOpacity(tester), 1);
      expect(barTop(tester), restingTop);
      expect(slotHeight(tester), restingHeight);
      expect(tester.hasRunningAnimations, isFalse);

      await endSession(tester, app);
      expect(nowPlayingBar, findsNothing);
      expect(slotHeight(tester), 0);
    });
  }

  testWidgets('AC-17: a pushed movie screen shows the bar at rest', (
    tester,
  ) async {
    await playThenLeave(tester);
    expect(nowPlayingBar, findsOneWidget);

    await tester.tap(find.widgetWithText(MovieRow, otherMovie.title));
    while (find.byType(MovieScreen).evaluate().isEmpty) {
      await tester.pump(const Duration(milliseconds: 1));
    }

    final pushedBar = nowPlayingBar.last;
    expect(nowPlayingBar, findsNWidgets(2));
    expect(barOpacity(tester, pushedBar), 1);
    expect(barAnimation(tester, pushedBar).isCompleted, isTrue);
  });
}
