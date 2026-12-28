import 'package:flutter_test/flutter_test.dart';

/// Each platform setting that asks for reduced motion. Tests of a
/// reduce-motion path run once per entry, so neither platform is missed.
const reduceMotionSettings = {
  'Remove animations (Android)': FakeAccessibilityFeatures(
    disableAnimations: true,
  ),
  'Reduce Motion (iOS)': FakeAccessibilityFeatures(reduceMotion: true),
};

/// Turns on [setting] for the rest of the test.
void useReduceMotionSetting(
  WidgetTester tester,
  FakeAccessibilityFeatures setting,
) {
  tester.platformDispatcher.accessibilityFeaturesTestValue = setting;
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}
