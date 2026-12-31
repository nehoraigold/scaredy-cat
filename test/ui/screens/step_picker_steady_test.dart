import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/playback/skip_hint_dots.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/timer/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'next_scare_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

double _opacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.ancestor(of: stepPicker, matching: find.byType(Opacity)).first,
    )
    .opacity;

/// Holds the back arrow until its picker's first frame.
Future<void> _openFirstFrame(WidgetTester tester) async {
  final finger = await tester.press(skipBack);
  await tester.pump(kLongPressTimeout);
  await finger.up();
}

void main() {
  for (final (name, arrow) in skipArrows) {
    testWidgets('#403 AC-26: nothing else moves for the $name picker', (
      tester,
    ) async {
      await startSkippingAt(tester, seconds(90));
      List<Rect> places() => [
        for (final part in [
          find.byType(ScreenHeader),
          find.byType(TimerRing),
          find.text('00:30'),
          find.byType(NextScareDetails),
          skipBack,
          find.byType(PlaybackControl),
          skipForward,
        ])
          tester.getRect(part),
      ];
      final before = places();

      final finger = await tester.press(arrow);
      await tester.pump(kLongPressTimeout);
      await tester.pump(AppMotion.quick ~/ 2);
      expect(places(), before);
      await finger.up();
      await tester.pumpAndSettle();
      expect(places(), before);
      await tester.tap(stepOption(5));
      await tester.pump(AppMotion.quick ~/ 2);
      expect(places(), before);
      await tester.pumpAndSettle();
      expect(places(), before);
    });
  }

  testWidgets('#403 AC-27: the picker fades and rises in over quick, and takes '
      'no taps while it leaves', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    await _openFirstFrame(tester);
    expect(_opacity(tester), 0);
    final start = tester.getTopLeft(stepPicker).dy;

    await tester.pump(AppMotion.quick ~/ 2);
    expect(_opacity(tester), inExclusiveRange(0, 1));
    await tester.pump(AppMotion.quick ~/ 2);
    expect(_opacity(tester), 1);
    expect(start - tester.getTopLeft(stepPicker).dy, AppMotion.rise);

    await tester.pumpAndSettle();
    final option = tester.getCenter(stepOption(30));
    final before = timerState(tester, app);
    await tester.tap(stepOption(5));
    await tester.pump();
    await tester.pump(AppMotion.quick ~/ 2);
    expect(stepPicker, findsOneWidget);
    await tester.tapAt(option);
    await tester.pumpAndSettle();
    expect(timerState(tester, app), before);
  });

  testWidgets("#403 AC-36: the picker's arrows have no dots", (tester) async {
    await startSkippingAt(tester, seconds(90));
    await holdArrow(tester, skipBack);

    expect(
      find.descendant(of: stepPicker, matching: find.byType(SkipHintDots)),
      findsNothing,
    );
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('#403 AC-27: with $name the picker comes and goes at once', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await startSkippingAt(tester, seconds(90));

      await _openFirstFrame(tester);
      await tester.pump();
      expect(_opacity(tester), 1);

      await tester.tap(stepOption(5));
      await tester.pump();
      await tester.pump();
      expect(stepPicker, findsNothing);
    });
  }

  testWidgets('#403 AC-35: the picker is the same wherever the scares are and '
      'in both spoiler-free modes, and says nothing about them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final announced = recordAnnouncements(tester);
    final looks = <List<Object>>[];

    for (final spoilerFree in [false, true]) {
      final app = await startTimerAt(tester, 10, spoilerFree: spoilerFree);
      for (final (second, label) in [
        (10, PlaybackPhaseLabel.next),
        (25, PlaybackPhaseLabel.imminent),
        (100, PlaybackPhaseLabel.noMore),
      ]) {
        await tickToSecond(tester, app, second);
        expect(find.text(label), findsOneWidget);
        announced.clear();
        await holdArrow(tester, skipBack);
        looks.add([
          tester.getRect(stepPicker),
          tester.getSemantics(stepPicker).toStringDeep().contains('scare'),
          selectedStep(tester),
        ]);
        await tester.tap(stepOption(15));
        await tester.pumpAndSettle();
        await pickStep(tester, skipBack, 5);
        expect(announced, [
          'Back button skips 15 seconds',
          'Back button skips 5 seconds',
        ]);
      }
      await app.unmount(tester);
    }

    for (final look in looks) {
      expect(look, looks.first);
    }
    expect(looks.first[1], isFalse);
    semantics.dispose();
  });
}
