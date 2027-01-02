import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/usage_data_preference.dart';
import 'package:scaredy_cat/ui/settings/stored_switch_row.dart';

/// The Usage data switch, off until the user turns it on.
class UsageDataRow extends StatelessWidget {
  const UsageDataRow({super.key});

  static const String title = 'Usage data';
  static const String helpText =
      'Timer and settings actions. No personal or movie details';

  @override
  Widget build(BuildContext context) => StoredSwitchRow<UsageDataPreference>(
    title: title,
    helpText: helpText,
    isOn: (setting) => setting.isOn,
  );
}
