import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

/// Fakes the system insets the way the engine reports them: the view padding
/// keeps the whole home indicator inset, while the plain padding shrinks by
/// whatever part of it the keyboard covers.
void fakeSystemInsets(
  WidgetTester tester, {
  double top = 0,
  double homeIndicator = 0,
  double keyboard = 0,
}) {
  tester.view.viewPadding = FakeViewPadding(top: top, bottom: homeIndicator);
  tester.view.padding = FakeViewPadding(
    top: top,
    bottom: max(homeIndicator - keyboard, 0),
  );
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
}
