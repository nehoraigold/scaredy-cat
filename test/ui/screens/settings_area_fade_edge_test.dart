import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import 'settings_area_fade_harness.dart';
import 'settings_screen_harness.dart';

const _phone = Size(360, 640);

void main() {
  testWidgets('#302 E-1: scrolling to the middle and back, the fade stays '
      'between the bar area and full height', (tester) async {
    usePhone(tester, _phone);
    await openLongArea(tester, barShowing: true);
    await scrollAreaToEnd(tester);
    final barArea = areaBarArea(tester);
    final heights = <double>[];

    for (final step in const <double>[40, 40, 200, -200, -40, -40]) {
      // From a fixed point near the top, like scrollAreaToEnd, so each drag
      // starts on the same row whatever the bar's height.
      final start = tester.getRect(areaScrollable).topCenter;
      await tester.dragFrom(start + const Offset(0, 120), Offset(0, step));
      await tester.pumpAndSettle();
      heights.add(areaFadeRect(tester).height);
      expect(areaFadeRect(tester).height, expectedAreaFade(tester));
    }

    expect(
      heights,
      everyElement(inInclusiveRange(barArea, AppSizes.bottomFadeHeight)),
    );
    expect(heights[1], greaterThan(heights[0]));
    expect(heights.last, barArea);
  });

  testWidgets('#302 E-2: an area that doesn\'t scroll has only the bar-area '
      'fade, from the first frame', (tester) async {
    usePhone(tester, _phone);
    await openLongArea(tester, barShowing: true, area: sampleArea('Short'));

    expect(areaPosition(tester).maxScrollExtent, 0);
    expect(areaFadeRect(tester).height, areaBarArea(tester));
    expectLastCardClearOfFade(tester);
  });

  testWidgets('#302 E-3: fast flings throw nothing and leave the fade '
      'matching the offset', (tester) async {
    usePhone(tester, _phone);
    await openLongArea(tester, barShowing: true);

    await tester.fling(areaScrollable, const Offset(0, -400), 3000);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.fling(areaScrollable, const Offset(0, 300), 3000);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.fling(areaScrollable, const Offset(0, -200), 2000);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(areaFadeRect(tester).height, expectedAreaFade(tester));
  });

  testWidgets('#302 E-4: exactly at the end, the fade is the bar area', (
    tester,
  ) async {
    usePhone(tester, _phone);
    await openLongArea(tester, barShowing: true);

    final position = areaPosition(tester);
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();

    expect(areaFadeRect(tester).height, areaBarArea(tester));
  });

  testWidgets('#302 E-5: rows under the fade still take taps', (tester) async {
    usePhone(tester, _phone);
    await openLongArea(tester);
    final fade = areaFadeRect(tester);

    final rows = find.byType(SettingsSwitchRow);
    final underFade = [
      for (final row in rows.evaluate())
        if (fade.contains(tester.getCenter(find.byWidget(row.widget)))) row,
    ];

    expect(underFade, isNotEmpty);
    final tappable = rows.hitTestable().evaluate().toSet();
    expect(tappable, containsAll(underFade));
  });
}
