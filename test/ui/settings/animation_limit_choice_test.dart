import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/animation_limit_test_binding.dart';
import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';
import 'animation_length_harness.dart';
import 'display_motion_harness.dart';

/// Pumps the app with the choice saved as [choice] and opens Display &
/// Motion.
Future<AppHarness> _openDisplayMotion(
  WidgetTester tester, {
  required bool? choice,
}) async {
  final app = await pumpChoosing(tester, choice: choice);
  await tapBarTab(tester, 'Settings');
  await openArea(tester, DisplayMotionArea.title);
  return app;
}

void main() {
  final binding = AnimationLimitTestBinding();

  testFullLength('#555 AC-9: picking Off slides the selector pill itself at '
      'full length', (tester) async {
    await _openDisplayMotion(tester, choice: null);

    await tester.tap(reduceMotionOption(offOption));
    await tester.pump();
    return {
      'pill': await sampleMotion(
        tester,
        AppMotion.move,
        () => pillRect(tester).center.dx,
      ),
    };
  });

  testWidgets('#555 AC-9: after picking Off, the next tab tap slides at full '
      'length', (tester) async {
    removeAnimations(tester);
    final app = await _openDisplayMotion(tester, choice: null);

    await chooseReduceMotion(tester, offOption);
    await app.systemBack(tester);

    await expectTabSlides(tester, 'Movies');
  });

  for (final option in [onOption, autoOption]) {
    testWidgets('#555 AC-10: after picking $option over Off, the next tab tap '
        'and screen push cut', (tester) async {
      removeAnimations(tester);
      final app = await _openDisplayMotion(tester, choice: false);

      await chooseReduceMotion(tester, option);
      await app.systemBack(tester);

      await expectTabCuts(tester, 'Movies');
      await expectTabCuts(tester, 'Settings');
      await expectAboutCuts(tester);
    });
  }

  for (final (taps, isFull) in [
    ([offOption, onOption, offOption, autoOption], false),
    ([offOption, onOption, offOption], true),
  ]) {
    testWidgets('#555 AC-11: after quick taps on ${taps.join(', ')}, the last '
        'one decides', (tester) async {
      removeAnimations(tester);
      final app = await _openDisplayMotion(tester, choice: null);

      for (final option in taps) {
        await tester.tap(reduceMotionOption(option));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      await app.systemBack(tester);

      expect(binding.disableAnimations, !isFull);
      await (isFull ? expectTabSlides : expectTabCuts)(tester, 'Movies');
    });
  }

  testWidgets('#555 AC-12: with Off, turning the phone setting on while the '
      'app is open changes nothing', (tester) async {
    await pumpChoosing(tester, choice: false);

    removeAnimations(tester);
    await tester.pumpAndSettle();

    await expectTabSlides(tester, 'Settings');
  });

  testWidgets('#555 AC-12: with Auto, tab taps follow the phone setting as it '
      'changes', (tester) async {
    await pumpChoosing(tester, choice: null);

    removeAnimations(tester);
    await tester.pumpAndSettle();
    await expectTabCuts(tester, 'Settings');

    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pumpAndSettle();
    await expectTabSlides(tester, 'Movies');
  });
}
