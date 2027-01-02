import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/ui/settings/stored_switch_row.dart';

/// The Keep screen on switch, off until the user turns it on.
class KeepScreenOnRow extends StatelessWidget {
  const KeepScreenOnRow({super.key});

  static const String title = 'Keep screen on';
  static const String helpText =
      'Uses more battery and adds light in a dark theater';

  @override
  Widget build(BuildContext context) => StoredSwitchRow<KeepScreenOnPreference>(
    title: title,
    helpText: helpText,
    isOn: (setting) => setting.isOn,
  );
}
