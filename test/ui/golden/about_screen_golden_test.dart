import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';
import 'golden_test_case.dart';

void main() {
  testGolden(
    'AC-8: the About screen, reached from its nav destination, matches',
    // The whole app: each tab paints in its own opacity layer (#228).
    goldenFile: 'goldens/about_screen.png',
    pumpState: (tester) async {
      await AppHarness(const []).pump(tester);
      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
    },
  );
}
