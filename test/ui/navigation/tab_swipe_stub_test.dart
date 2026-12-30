import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'tab_motion_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';
import 'tab_swipe_stub_harness.dart';

void main() {
  late TabSwipeStubHarness harness;
  setUp(() => harness = TabSwipeStubHarness());

  testWidgets('AC-9: Settings controls still tap, and a drag that starts on '
      'the switch moves the page without toggling it', (tester) async {
    await harness.pump(tester);
    await slowSwipe(tester, -0.6);
    expect(selectedTab(tester), 1);

    await tester.tap(stubSwitch);
    await tester.tap(find.text(stubChoices[1]));
    await tester.pumpAndSettle();
    expect([harness.switchOn, harness.choice], [true, 1]);
    expect(selectedTab(tester), 1);

    await tester.timedDrag(
      stubSwitch,
      Offset(pageWidth(tester) * 0.6, 0),
      const Duration(seconds: 2),
    );
    await tester.pumpAndSettle();

    expect(selectedTab(tester), 0);
    expect(harness.switchOn, isTrue);
  });

  testWidgets('AC-12: a swipe away and back keeps the switch as set', (
    tester,
  ) async {
    await harness.pump(tester);
    await slowSwipe(tester, -0.6);
    await tester.tap(stubSwitch);
    await tester.pumpAndSettle();

    await slowSwipe(tester, 0.6);
    await slowSwipe(tester, -0.6);

    expect(harness.switchOn, isTrue);
    expect(selectedTab(tester), 1);
  });

  testWidgets('E-1: a hidden page is out of semantics and taps where it '
      'would be do nothing', (tester) async {
    final semantics = tester.ensureSemantics();
    await harness.pump(tester);
    await slowSwipe(tester, -0.6);
    final switchSpot = tester.getCenter(stubSwitch);
    await slowSwipe(tester, 0.6);

    expect(find.bySemanticsLabel(RegExp(stubSwitchTitle)), findsNothing);
    await tester.tapAt(switchSpot);
    await tester.pumpAndSettle();
    expect(harness.switchOn, isFalse);

    final buttonSpot = tester.getCenter(find.text(moviesButton));
    await slowSwipe(tester, -0.6);
    expect(find.bySemanticsLabel(moviesButton), findsNothing);
    await tester.tapAt(buttonSpot);
    await tester.pumpAndSettle();
    expect(harness.moviesTaps, 0);
    semantics.dispose();
  });

  testWidgets('E-6: in RTL, Settings comes in from the left on a drag right, '
      'and the pill follows', (tester) async {
    await harness.pump(tester, direction: TextDirection.rtl);
    final width = pageWidth(tester);

    final gesture = await holdSwipe(tester, 0.5);
    final settingsLeft = tester.getTopLeft(stubSwitch).dx;
    expect(settingsLeft, lessThan(width / 2));
    final pill = pillRect(tester).center.dx;
    expect(
      isBetween(
        pill,
        cellRect(tester, 'Movies').center.dx,
        cellRect(tester, 'Settings').center.dx,
      ),
      isTrue,
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 1);
    expect(pillRect(tester), cellRect(tester, 'Settings'));

    await slowSwipe(tester, -0.6);
    expect(selectedTab(tester), 0);
    await slowSwipe(tester, -0.6);
    expect(selectedTab(tester), 0, reason: 'nothing to the right of Movies');
  });
}
