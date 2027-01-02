import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/ui/settings/stored_switch_row.dart';

/// The Crash reports switch, on until the user turns it off.
class CrashReportsRow extends StatelessWidget {
  const CrashReportsRow({super.key});

  static const String title = 'Crash reports';
  static const String helpText =
      'Crashes and failed warnings. No personal or movie details';

  @override
  Widget build(BuildContext context) => StoredSwitchRow<CrashReportsPreference>(
    title: title,
    helpText: helpText,
    isOn: (setting) => setting.isOn,
  );
}
