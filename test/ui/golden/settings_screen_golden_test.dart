import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';
import 'package:scaredy_cat/ui/components/settings_switch_row.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';

import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};

// Test-only sample data: one row on and one off, as in the design mockup.
final _sections = [
  SettingsSection(
    title: 'Alerts',
    rows: [
      (_) => SettingsSwitchRow(
        title: 'Example setting',
        helpText: 'One line of muted help text',
        value: true,
        onChanged: (_) {},
      ),
    ],
  ),
  SettingsSection(
    title: 'Appearance',
    rows: [
      (_) => SettingsSwitchRow(
        title: 'Another setting',
        helpText: 'Off by default',
        value: false,
        onChanged: (_) {},
      ),
    ],
  ),
];

void _useTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      'AC-17: the empty Settings screen at text scale $scaleName',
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
      'AC-17: two sections, one on and one off, at text scale $scaleName',
      goldenFile: 'goldens/settings_screen_sections_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await pumpSettingsScreen(tester, _sections);
      },
    );
  }

  testGolden(
    'AC-17: the save error card above the sections',
    goldenFile: 'goldens/settings_screen_save_error.png',
    pumpState: (tester) async {
      final status = SettingsSaveStatus();
      addTearDown(status.dispose);
      await status.save(() async => throw const PreferenceWriteFailure());
      await pumpSettingsScreen(tester, _sections, status: status);
    },
  );
}
