import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';

import '../navigation/now_playing_slot_motion_harness.dart';
import 'settings_area_fade_harness.dart';
import 'settings_screen_harness.dart';

const _phone = Size(360, 640);

const _nestedListKey = Key('nested list');

/// A test-only row that scrolls sideways inside its card.
Widget _nestedListRow(BuildContext context) => SizedBox(
  key: _nestedListKey,
  height: 60,
  child: ListView(
    scrollDirection: Axis.horizontal,
    children: [
      for (var i = 0; i < 20; i++) SizedBox(width: 80, child: Text('$i')),
    ],
  ),
);

final _areaWithNestedList = sampleArea(
  'Nested',
  sections: [
    const SettingsSection(rows: [_nestedListRow]),
    ...longArea.sections,
  ],
);

void main() {
  testWidgets('#302 E-6: scrolling a list inside a card leaves the fade '
      'alone', (tester) async {
    usePhone(tester, _phone);
    await openLongArea(tester, area: _areaWithNestedList);
    final before = areaFadeRect(tester).height;

    await tester.drag(find.byKey(_nestedListKey), const Offset(-300, 0));
    await tester.pumpAndSettle();

    expect(areaFadeRect(tester).height, before);
  });

  testWidgets('#302 E-7: with the save error card, the last card still ends '
      'above the fade', (tester) async {
    usePhone(tester, _phone);
    await openLongArea(tester, barShowing: true);
    await failSave(saveStatusOf(tester));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsSaveErrorCard), findsOneWidget);

    await scrollAreaToEnd(tester);

    expect(areaFadeRect(tester).height, areaBarArea(tester));
    expectLastCardClearOfFade(tester);
  });

  testWidgets('#302 E-8: the fade follows the bar leaving and coming back '
      'while the area is open', (tester) async {
    usePhone(tester, _phone);
    final app = await openLongArea(tester, barShowing: true);
    await scrollAreaToEnd(tester);
    final withBar = areaFadeRect(tester).height;
    final barAreaWithBar = areaBarArea(tester);

    await endSession(tester, app);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(areaFadeRect(tester).height, areaBarArea(tester));
    expect(areaFadeRect(tester).height, lessThan(withBar));

    // The bar's return grows the list's end padding, so more of it is below.
    await startSession(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(areaBarArea(tester), barAreaWithBar);
    expect(areaFadeRect(tester).height, expectedAreaFade(tester));
  });
}
