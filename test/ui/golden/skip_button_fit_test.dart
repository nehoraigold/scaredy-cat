import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/skip_button.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker_option.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker_size.dart';

import '../../fakes/scare_at.dart';
import '../components/component_harness.dart';
import 'number_in_arrow.dart';

// Lives here for this folder's real fonts, which decide what fits.
void main() {
  for (final number in [5, 15, 30]) {
    for (final textScale in [1.0, 2.0, 3.1]) {
      testWidgets('#505 AC-26: at ${textScale}x $number stays on one line, '
          'inside the arrow', (tester) async {
        await pumpComponent(
          tester,
          SkipButton(
            offset: seconds(-number),
            onPressed: () {},
            onHold: () => null,
          ),
          textScale: textScale,
        );

        expectInsideBackArrow(tester, '$number');
      });
    }

    for (final textScale in [1.0, 2.0]) {
      testWidgets('#517 AC-14: at ${textScale}x $number stays on one line, '
          'inside the arrow of a compact option', (tester) async {
        await pumpComponent(
          tester,
          StepPickerOption(
            offset: seconds(-number),
            label: '$number seconds',
            isSelected: false,
            size: StepPickerSize.compact,
            onTap: () {},
          ),
          textScale: textScale,
        );

        expectInsideBackArrow(tester, '$number');
      });
    }
  }
}
