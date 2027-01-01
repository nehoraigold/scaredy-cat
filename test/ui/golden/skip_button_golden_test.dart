import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/skip_button.dart';

import '../../fakes/scare_at.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

/// Back and forward, enabled above disabled.
final _arrows = Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    for (final VoidCallback? onPressed in [() {}, null])
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final offset in [-5, 5])
            SkipButton(
              offset: seconds(offset),
              onPressed: onPressed,
              onHold: () => null,
            ),
        ],
      ),
  ],
);

void main() {
  for (final (textScale, suffix) in [(1.0, ''), (2.0, '_2x_text')]) {
    testGolden(
      '#505 AC-29: the skip arrows, enabled and disabled, at ${textScale}x',
      goldenFile: 'goldens/skip_button$suffix.png',
      surface: const Size(180, 180),
      pumpState: (tester) =>
          tester.pumpWidget(GoldenFrame(_arrows, textScale: textScale)),
    );
  }
}
