import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/bottom_fade.dart';

/// The [BottomFade] inside [screen].
Finder fadeIn(Finder screen) =>
    find.descendant(of: screen, matching: find.byType(BottomFade));

/// The painted fade inside [screen], not the full-screen [Align] around it.
Rect fadeRectIn(WidgetTester tester, Finder screen) => tester.getRect(
  find.descendant(of: fadeIn(screen), matching: find.byType(DecoratedBox)),
);

/// The body's bottom padding under `extendBody` inside [screen]: the bar
/// area.
double barAreaIn(WidgetTester tester, Finder screen) =>
    MediaQuery.paddingOf(tester.element(fadeIn(screen))).bottom;

void usePhone(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
