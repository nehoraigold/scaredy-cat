import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/ui/components/settings_switch_row.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../../fakes/sample_setting.dart';

/// A test-only switch row, bound the way real setting rows are: it watches
/// its holder and saves through [SettingsSaveStatus].
class SampleSettingRow extends StatelessWidget {
  const SampleSettingRow({super.key});

  static const title = 'Sample setting';
  static const helpText = 'Test-only help text';

  @override
  Widget build(BuildContext context) {
    final setting = context.watch<SampleSetting>();
    return SettingsSwitchRow(
      title: title,
      helpText: helpText,
      value: setting.isOn,
      onChanged: (value) => unawaited(
        context.read<SettingsSaveStatus>().save(
          () => setting.setOn(value: value),
        ),
      ),
    );
  }
}

/// A test-only section of [rowCount] fixed rows titled `$title row N`.
SettingsSection sampleSection(String title, {int rowCount = 1}) =>
    SettingsSection(
      title: title,
      rows: [
        for (var i = 1; i <= rowCount; i++)
          (_) => SettingsSwitchRow(
            title: '$title row $i',
            value: i.isOdd,
            onChanged: (_) {},
          ),
      ],
    );

const mockupDimTitle = 'Dim screen';

/// Test-only: `ASettings.dc.html`'s section, whose two rows are style
/// examples and not real settings.
final mockupSettingsSections = [
  SettingsSection(
    title: 'During the movie',
    rows: [
      (_) => SettingsSwitchRow(
        title: mockupDimTitle,
        helpText: 'Lower the brightness while the timer runs',
        value: false,
        onChanged: (_) {},
      ),
      (_) => SettingsSwitchRow(
        title: 'Haptic alerts',
        helpText: 'Vibrate at each jump scare',
        value: true,
        onChanged: (_) {},
      ),
    ],
  ),
];

/// Pumps [SettingsScreen] over [sections] with the app's theme and the given
/// [status] (a fresh one by default), plus [setting] when a row needs it.
Future<void> pumpSettingsScreen(
  WidgetTester tester,
  List<SettingsSection> sections, {
  SettingsSaveStatus? status,
  SampleSetting? setting,
  bool reduceMotion = false,
}) async {
  final saveStatus = status ?? SettingsSaveStatus();
  if (status == null) addTearDown(saveStatus.dispose);
  if (reduceMotion) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: saveStatus),
        if (setting != null) ChangeNotifierProvider.value(value: setting),
      ],
      child: MaterialApp(
        theme: AppTheme.build(),
        home: Scaffold(body: SettingsScreen(sections: sections)),
      ),
    ),
  );
}
