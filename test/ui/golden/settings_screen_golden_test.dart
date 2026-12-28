import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};

void _useTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      'AC-9: the empty Settings screen at text scale $scaleName',
      goldenFile: 'goldens/settings_screen_empty_$scaleName.png',
      subject: find.byType(SettingsScreen),
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await AppHarness(const []).pump(tester);
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
      },
    );

    testGolden(
      'AC-1: the mockup rows, one off and one on, at text scale $scaleName',
      goldenFile: 'goldens/settings_screen_sections_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await pumpSettingsScreen(tester, mockupSettingsSections);
      },
    );
  }

  testGolden(
    'AC-10: the save error card above the sections',
    goldenFile: 'goldens/settings_screen_save_error.png',
    pumpState: (tester) async {
      final status = SettingsSaveStatus();
      addTearDown(status.dispose);
      await status.save(() async => throw const PreferenceWriteFailure());
      await pumpSettingsScreen(tester, mockupSettingsSections, status: status);
    },
  );

  testGolden(
    'AC-11: a pressed row shows the pressed fill and no splash',
    goldenFile: 'goldens/settings_screen_row_pressed.png',
    pumpState: (tester) async {
      await pumpSettingsScreen(tester, mockupSettingsSections);
      final press = await tester.startGesture(
        tester.getCenter(find.text(mockupDimTitle)),
      );
      addTearDown(press.up);
      await tester.pump(kPressTimeout);
      await tester.pumpAndSettle();
    },
  );
}
