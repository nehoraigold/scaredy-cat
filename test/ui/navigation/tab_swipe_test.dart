import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'tab_motion_harness.dart';
import 'tab_swipe_harness.dart';

Color _labelColor(WidgetTester tester, String tab) =>
    tester.widget<Text>(inBar(find.text(tab))).style!.color!;

bool _colorIsBetween(Color color) =>
    isBetween(
      color.r,
      AppLook.standard.glass.tabUnselected.r,
      AppLook.standard.glass.tabSelected.r,
    ) &&
    color != AppLook.standard.glass.tabUnselected &&
    color != AppLook.standard.glass.tabSelected;

void main() {
  testWidgets('AC-1: dragging left past half on Movies settles on Settings', (
    tester,
  ) async {
    await pumpSwipeApp(tester);

    await slowSwipe(tester, -0.6);

    expectAtRestOn(tester, 'Settings');
  });

  testWidgets('AC-2: dragging right past half on Settings settles on Movies', (
    tester,
  ) async {
    await pumpSwipeApp(tester);
    await slowSwipe(tester, -0.6);

    await slowSwipe(tester, 0.6);

    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('AC-3: halfway through a drag both pages show, moved 1:1, and '
      'the pill and labels are halfway', (tester) async {
    await pumpSwipeApp(tester);
    final width = pageWidth(tester);
    final movies = cellRect(tester, 'Movies');
    final settings = cellRect(tester, 'Settings');

    final gesture = await holdSwipe(tester, -0.5);

    expect(shownTabs(), ['Movies', 'Settings']);
    expect(screenLeft(tester, 'Movies'), moreOrLessEquals(-width / 2));
    expect(screenLeft(tester, 'Settings'), moreOrLessEquals(width / 2));
    expect(
      pillRect(tester).left,
      moreOrLessEquals((movies.left + settings.left) / 2),
    );
    expect(_colorIsBetween(_labelColor(tester, 'Movies')), isTrue);
    expect(_colorIsBetween(_labelColor(tester, 'Settings')), isTrue);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('AC-4: a slow drag short of half springs back to Movies', (
    tester,
  ) async {
    await pumpSwipeApp(tester);

    await slowSwipe(tester, -0.4);

    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('AC-5: a short fling left past 700 dp/s shows Settings', (
    tester,
  ) async {
    await pumpSwipeApp(tester);

    await flingPages(tester, -80, 1000);

    expectAtRestOn(tester, 'Settings');
  });

  testWidgets('AC-5: a fling right on Movies stays there', (tester) async {
    await pumpSwipeApp(tester);

    await flingPages(tester, 80, 1000);

    expectAtRestOn(tester, 'Movies');
  });

  testWidgets('AC-6: a drag toward nothing gives only a little and never '
      'changes the tab', (tester) async {
    await pumpSwipeApp(tester);

    var gesture = await holdSwipe(tester, 0.6);
    expect(
      screenLeft(tester, 'Movies'),
      inExclusiveRange(0, AppMotion.slideOffset),
    );
    expect(shownTabs(), ['Movies']);
    await gesture.up();
    await tester.pumpAndSettle();
    expectAtRestOn(tester, 'Movies');

    await slowSwipe(tester, -0.6);
    gesture = await holdSwipe(tester, -0.6);
    expect(
      screenLeft(tester, 'Settings'),
      inExclusiveRange(-AppMotion.slideOffset, 0),
    );
    expect(shownTabs(), ['Settings']);
    await gesture.up();
    await tester.pumpAndSettle();
    expectAtRestOn(tester, 'Settings');

    await flingPages(tester, -80, 1000);
    expectAtRestOn(tester, 'Settings');
  });

  testWidgets('E-10: a drag under touch slop does nothing', (tester) async {
    await pumpSwipeApp(tester);
    final gesture = await tester.startGesture(tester.getCenter(swipePages));

    await gesture.moveBy(const Offset(-8, 0));
    await tester.pump();
    expect(screenLeft(tester, 'Movies'), 0);
    await gesture.up();
    await tester.pumpAndSettle();

    expectAtRestOn(tester, 'Movies');
  });
}
