import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings_row.dart';

/// An on/off setting. A tap on the row or on the switch flips [value] once.
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.helpText,
    super.key,
  });

  final String title;
  final String? helpText;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SettingsRow(
    title: title,
    helpText: helpText,
    onTap: () => onChanged(!value),
    trailing: Switch(value: value, onChanged: onChanged),
  );
}
