import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'compact_timer_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'timer_fade_harness.dart';

void main() {
  for (final (height, size) in [
    (679.0, compactPicker),
    (680.0, regularPicker),
  ]) {
    testWidgets('#517 AC-9: with no bars, the picker is $size at 390×$height', (
      tester,
    ) async {
      await startSkippingAt(tester, seconds(90));
      await showOn(tester, Size(390, height), textScale: 1);

      await holdArrow(tester, skipBack);

      expect(tester.getSize(stepPicker), size);
    });
  }

  for (final (height, size) in [
    (751.0, compactPicker),
    (752.0, regularPicker),
  ]) {
    testWidgets('#517 AC-10: the bars do not count, so with 72 of them the '
        'picker is $size at 390×$height', (tester) async {
      await startSkippingAt(tester, seconds(90));
      fakeSystemBars(tester);
      await showOn(tester, Size(390, height), textScale: 1);

      await holdArrow(tester, skipBack);

      expect(tester.getSize(stepPicker), size);
    });
  }

  for (final (screen, size) in [
    (const Size(320, 844), regularPicker),
    (const Size(430, 640), compactPicker),
  ]) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('#517 AC-11: neither width nor text size matters, so the '
          'picker is $size on $screen at ${textScale}x', (tester) async {
        await startSkippingAt(tester, seconds(90));
        await showOn(tester, screen, textScale: textScale);

        await holdArrow(tester, skipBack);

        expect(tester.getSize(stepPicker), size);
      });
    }
  }

  for (final (index, (name, arrow)) in skipArrows.indexed) {
    testWidgets('#517 AC-17: the open $name picker changes size with the '
        'screen, and stays open and usable', (tester) async {
      final app = await startSkippingAt(tester, seconds(90));
      await showOn(tester, const Size(390, 844), textScale: 1);
      final before = timerState(tester, app);
      final announced = recordAnnouncements(tester);
      await holdArrow(tester, arrow);

      for (final (screen, size) in [
        (const Size(390, 844), regularPicker),
        (const Size(320, 568), compactPicker),
        (const Size(390, 844), regularPicker),
      ]) {
        await showOn(tester, screen, textScale: 1);
        expect(tester.getSize(stepPicker), size);
        expectOpenOver(tester, arrow);
      }
      expect(app.tapFeedback.tapCount, 1);
      expect(announced, isEmpty);
      expect(timerState(tester, app), before);

      await tester.tap(stepOption(15));
      await tester.pumpAndSettle();
      expect(stepPicker, findsNothing);
      expect(skipNumbers(tester), ['5', '5']..[index] = '15');
    });
  }
}
