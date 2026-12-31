import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import 'movie_timer_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

void main() {
  for (final size in [phone, shortPhone, landscapePhone]) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('#403 AC-37: on $size at ${textScale}x every option is on '
          'screen, big enough and can be picked', (tester) async {
        await startSkippingAt(tester, seconds(90));
        useSurface(tester, size, textScale: textScale);
        await tester.pumpAndSettle();

        for (final (index, (_, arrow)) in skipArrows.indexed) {
          for (final step in [30, 15, 5]) {
            await holdArrow(tester, arrow);
            final option = stepOption(step);
            expectFullyOnScreen(tester, option);
            expect(
              tester.getSize(option).shortestSide,
              greaterThanOrEqualTo(kMinInteractiveDimension),
            );
            await tester.tap(option);
            await tester.pumpAndSettle();
            expect(skipNumbers(tester)[index], '$step');
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
