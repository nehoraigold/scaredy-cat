import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'tab_motion_harness.dart';
import 'tab_swipe_harness.dart';

Duration ms(int milliseconds) => Duration(milliseconds: milliseconds);

/// Where the pages are, in tabs: 0 is Movies in place, 1 is Settings. Read
/// from Settings, whose screen is the same whatever state Movies is in.
double pagePosition(WidgetTester tester) =>
    1 - screenLeft(tester, 'Settings') / pageWidth(tester);

/// Where the pill is, in tabs, between the Movies and the Settings cell.
double pillPosition(WidgetTester tester) {
  final movies = cellRect(tester, 'Movies').left;
  final settings = cellRect(tester, 'Settings').left;
  return (pillRect(tester).left - movies) / (settings - movies);
}

/// Where a slide [from] one position [to] another is [elapsed] after it
/// started.
double slidePosition(Duration elapsed, {double from = 0, double to = 1}) {
  final fraction = elapsed.inMicroseconds / AppMotion.move.inMicroseconds;
  return from + (to - from) * AppMotion.standard.transform(fraction);
}

Matcher atPosition(double position) =>
    moreOrLessEquals(position, epsilon: 1e-6);

/// The pages and the pill are both at [position].
void expectSlidAt(WidgetTester tester, double position) {
  expect(pagePosition(tester), atPosition(position), reason: 'pages');
  expect(pillPosition(tester), atPosition(position), reason: 'pill');
}

/// Taps [tab] and stops [elapsed] into the slide.
Future<void> slideFor(WidgetTester tester, String tab, Duration elapsed) async {
  await startSwitchTo(tester, tab);
  await tester.pump(elapsed);
}

/// Taps [tab] mid-movement and checks that nothing jumps in that frame.
/// Returns where the pages were.
Future<double> switchWithoutJump(WidgetTester tester, String tab) async {
  final before = pagePosition(tester);
  await startSwitchTo(tester, tab);
  expectSlidAt(tester, before);
  return before;
}

/// Moves a finger already on the pages sideways by [fraction] of their width,
/// in steps, too slowly to count as a fling.
Future<void> dragOn(
  WidgetTester tester,
  TestGesture gesture,
  double fraction,
) async {
  for (var step = 0; step < 4; step++) {
    await gesture.moveBy(Offset(fraction * pageWidth(tester) / 4, 0));
    await tester.pump();
  }
}

/// A point on the pages, [across] and [down] as fractions of their size.
Offset pagesPoint(WidgetTester tester, double across, double down) {
  final pages = tester.getRect(swipePages);
  return pages.topLeft + Offset(pages.width * across, pages.height * down);
}

/// Whether [tab]'s label color is between unselected and selected.
bool isLabelBlending(WidgetTester tester, String tab) => isBetween(
  tester.widget<Text>(inBar(find.text(tab))).style!.color!.r,
  AppLook.standard.glass.tabUnselected.r,
  AppLook.standard.glass.tabSelected.r,
);
