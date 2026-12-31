import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';

import 'adjust_time_row_finders.dart';
import 'component_harness.dart';

void main() {
  for (final (width, isCompact, rows) in [
    (216.0, true, 1),
    (215.0, true, 2),
    (320.0, false, 2),
  ]) {
    testWidgets('#476 AC-14: at 2x and $width wide, compact $isCompact, the '
        'buttons are in $rows row(s)', (tester) async {
      await pumpComponent(
        tester,
        SizedBox(
          width: width,
          child: AdjustTimeRow(
            canMoveBack: true,
            canMoveForward: true,
            onAdjust: (_) {},
            isCompact: isCompact,
          ),
        ),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      expect(adjustRowCount(tester), rows);
      for (final label in adjustLabels) {
        expect(
          tester.getSize(adjustButton(label)).width,
          greaterThanOrEqualTo(48),
        );
      }
    });
  }
}
