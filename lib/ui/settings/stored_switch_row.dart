import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';

/// An on/off setting's row: it shows [T]'s choice, and a tap saves the other
/// one.
class StoredSwitchRow<T extends StoredChoice<bool>> extends StatelessWidget {
  const StoredSwitchRow({
    required this.title,
    required this.helpText,
    required this.isOn,
    super.key,
  });

  final String title;
  final String helpText;

  /// What the setting's choice means, the default included.
  final bool Function(T setting) isOn;

  @override
  Widget build(BuildContext context) {
    final saveStatus = context.read<SettingsSaveStatus>();
    final setting = context.read<T>();
    return SettingsSwitchRow(
      title: title,
      helpText: helpText,
      value: isOn(context.watch<T>()),
      onChanged: (value) =>
          unawaited(saveStatus.save(() => setting.choose(value: value))),
    );
  }
}
