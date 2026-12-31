import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';

/// The Keep screen on switch, off until the user turns it on.
class KeepScreenOnRow extends StatelessWidget {
  const KeepScreenOnRow({super.key});

  static const String title = 'Keep screen on';
  static const String helpText =
      'Uses more battery and adds light in a dark theater';

  @override
  Widget build(BuildContext context) {
    final saveStatus = context.read<SettingsSaveStatus>();
    final preference = context.read<KeepScreenOnPreference>();
    return SettingsSwitchRow(
      title: title,
      helpText: helpText,
      value: context.watch<KeepScreenOnPreference>().isOn,
      onChanged: (value) =>
          unawaited(saveStatus.save(() => preference.choose(value: value))),
    );
  }
}
