import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';

import '../app_harness.dart';
import 'golden_test_case.dart';

void main() {
  testGolden(
    'AC-8: the About screen, reached from its nav destination, matches',
    goldenFile: 'goldens/about_screen.png',
    subject: find.byType(AboutScreen),
    pumpState: (tester) async {
      await AppHarness(const []).pump(tester);
      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
    },
  );
}
