import 'package:flutter_test/flutter_test.dart';

import '../../fakes/animation_limit_test_binding.dart';
import 'animation_length_harness.dart';

void main() {
  final binding = AnimationLimitTestBinding();

  for (final (choice, name) in [(null, 'Auto'), (true, 'On')]) {
    testWidgets('#555 AC-13: with the phone removing animations and $name, '
        'tabs and screens still cut', (tester) async {
      removeAnimations(tester);
      await pumpChoosing(tester, choice: choice);

      expect(binding.disableAnimations, isTrue);
      await expectTabCuts(tester, 'Settings');
      await expectAboutCuts(tester);
    });
  }

  testWidgets('#555 AC-14: with the phone setting off and On, a tab tap still '
      'cuts', (tester) async {
    await pumpChoosing(tester, choice: true);

    await expectTabCuts(tester, 'Settings');
  });

  testWidgets('#555 AC-15: with Off saved, the first tab tap after launch '
      'slides at full length', (tester) async {
    removeAnimations(tester);
    await pumpChoosing(tester, choice: false);

    await expectTabSlides(tester, 'Settings');
  });
}
