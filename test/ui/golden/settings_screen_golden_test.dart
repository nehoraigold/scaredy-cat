import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../app_harness.dart';
import '../screens/settings_mockup_menu.dart';
import '../screens/settings_screen_harness.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};

void _useTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The mockup menu with a Warnings title long enough to wrap at 2x.
final _longTitleMenu = SettingsMenu([
  sampleArea(
    'Warnings before every jump scare',
    summary: '3 s before · All scares',
  ),
  ...mockupSettingsMenu.areas.skip(1),
]);

Future<void> _press(WidgetTester tester, Finder target) async {
  final press = await tester.startGesture(tester.getCenter(target));
  addTearDown(press.up);
  await tester.pump(kPressTimeout);
  await tester.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      '#71 AC-9, #248 AC-12: Settings with no areas, only About, at text '
      'scale $scaleName',
      goldenFile: 'goldens/settings_screen_no_areas_$scaleName.png',
      subject: find.byType(SettingsScreen),
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await AppHarness(const []).pump(tester);
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
      },
    );

    testGolden(
      'AC-14, E-4: the Settings menu at text scale $scaleName',
      goldenFile: 'goldens/settings_menu_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await pumpSettings(tester, _longTitleMenu);
      },
    );

    testGolden(
      'AC-14: an area screen, one off and one on, at text scale $scaleName',
      goldenFile: 'goldens/settings_area_sections_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await pumpSettings(tester, mockupSettingsMenu);
        await openArea(tester, mockupDisplayTitle);
      },
    );
  }

  testGolden(
    'AC-14: the save error card above the area\'s sections',
    goldenFile: 'goldens/settings_area_save_error.png',
    pumpState: (tester) async {
      await pumpSettings(tester, mockupSettingsMenu);
      await openArea(tester, mockupDisplayTitle);
      await failSave(saveStatusOf(tester));
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#470 AC-14 (#71 AC-11): a pressed switch row shows no pressed fill and '
    'no splash',
    goldenFile: 'goldens/settings_area_row_pressed.png',
    pumpState: (tester) async {
      await pumpSettings(tester, mockupSettingsMenu);
      await openArea(tester, mockupDisplayTitle);
      await _press(tester, find.text(mockupReduceMotionTitle));
    },
  );

  testGolden(
    'AC-14: a pressed menu row shows the pressed fill and no splash',
    goldenFile: 'goldens/settings_menu_row_pressed.png',
    pumpState: (tester) async {
      await pumpSettings(tester, mockupSettingsMenu);
      await _press(tester, find.widgetWithText(SettingsAreaRow, 'Spoilers'));
    },
  );
}
