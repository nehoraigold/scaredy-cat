import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';

import '../../fakes/platform_call_recorder.dart';
import 'component_harness.dart';

const _title = 'Example setting';

void main() {
  testWidgets('taps on the row and on the switch play no sound or vibration', (
    tester,
  ) async {
    final calls = PlatformCallRecorder.start(tester);
    await pumpComponent(
      tester,
      SettingsSwitchRow(title: _title, value: false, onChanged: (_) {}),
    );

    await tester.tap(find.text(_title));
    await tester.tap(find.byType(SettingsSwitch));
    await tester.pumpAndSettle();

    expect(calls.sounds, 0);
    expect(calls.haptics, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
