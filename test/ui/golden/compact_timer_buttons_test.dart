import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../components/adjust_time_row_finders.dart';
import '../screens/compact_timer_harness.dart';

// Lives here for this folder's real fonts: the placeholder test font is far
// wider, so its labels scale down more.
void main() {
  for (final (:width, :textScale) in compactViews) {
    testWidgets('#476 AC-11: at ${textScale}x and $width wide the buttons '
        'share one row, big enough to tap, with whole labels', (tester) async {
      await showCompactTimer(tester, width: width, textScale: textScale);

      expect(adjustRowCount(tester), 1);
      final buttons = [
        for (final label in adjustLabels) tester.getRect(adjustButton(label)),
      ];
      final lefts = [for (final button in buttons) button.left];
      expect(lefts, orderedEquals([...lefts]..sort()));

      for (final (index, label) in adjustLabels.indexed) {
        final button = buttons[index];
        expect(button.width, greaterThanOrEqualTo(48));
        expect(button.height, greaterThanOrEqualTo(48));
        expect(
          button.expandToInclude(tester.getRect(find.text(label))),
          button,
        );
        final text = tester.renderObject<RenderParagraph>(find.text(label));
        expect(text.maxLines, 1);
        expect(text.didExceedMaxLines, isFalse);
      }
    });
  }
}
