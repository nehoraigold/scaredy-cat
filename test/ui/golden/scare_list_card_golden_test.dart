import 'package:material_ui/material_ui.dart';

import '../screens/scare_list_harness.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

void main() {
  testGolden(
    '#509 G-1: the open scare list at 2x text on 320 dp, every row wrapped',
    goldenFile: 'goldens/jump_scare_list_2x_320.png',
    surface: const Size(320, 440),
    pumpState: (tester) => tester.pumpWidget(
      GoldenFrame(mixedListCard(showsTimes: true), textScale: 2),
    ),
  );
}
