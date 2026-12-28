import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';

import '../app_harness.dart';
import '../screens/about_screen_harness.dart';
import 'golden_test_case.dart';

void main() {
  testGolden(
    'AC-8, #248 AC-12: the About screen, opened from Settings, matches',
    goldenFile: 'goldens/about_screen.png',
    subject: find.byType(AboutScreen),
    pumpState: (tester) async {
      await AppHarness(const []).pump(tester);
      await openAboutFromSettings(tester);
    },
  );
}
