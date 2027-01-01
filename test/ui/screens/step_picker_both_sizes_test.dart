import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import '../record_platform_messages.dart';
import 'compact_timer_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

const _announcements = [
  'Back button skips 15 seconds',
  'Forward button skips 15 seconds',
];

void main() {
  for (final (id, screen, size) in [
    ('AC-15', const Size(320, 568), compactPicker),
    ('AC-16', const Size(390, 844), regularPicker),
  ]) {
    for (final (index, (name, arrow)) in skipArrows.indexed) {
      testWidgets('#517 $id: on $screen the $name picker opens over its arrow '
          'and picks', (tester) async {
        final app = await startSkippingAt(tester, seconds(90));
        await showOn(tester, screen, textScale: 1);
        final before = timerState(tester, app);
        final announced = recordAnnouncements(tester);

        await holdArrow(tester, arrow);
        expect(tester.getSize(stepPicker), size);
        expectOpenOver(tester, arrow);
        expect(app.tapFeedback.tapCount, 1);
        expect(timerState(tester, app), before);

        await tester.tap(stepOption(15));
        await tester.pumpAndSettle();
        expect(stepPicker, findsNothing);
        expect(timerState(tester, app), [
          seconds(90),
          true,
          ['5', '5']..[index] = '15',
        ]);
        expect(announced, [_announcements[index]]);
      });

      testWidgets('#517 $id: on $screen the current number, a tap elsewhere '
          'and system Back close the $name picker', (tester) async {
        final app = await startSkippingAt(tester, seconds(90));
        await showOn(tester, screen, textScale: 1);
        final before = timerState(tester, app);
        final announced = recordAnnouncements(tester);

        for (final close in <Future<void> Function()>[
          () => tester.tap(stepOption(5)),
          () => tester.tap(find.text(withRuntime.title), warnIfMissed: false),
          () => app.systemBack(tester),
        ]) {
          await holdArrow(tester, arrow);
          expect(stepPicker, findsOneWidget);
          await close();
          await tester.pumpAndSettle();
          expect(stepPicker, findsNothing);
          expect(timerState(tester, app), before);
        }
        expect(announced, isEmpty);
      });
    }
  }
}
