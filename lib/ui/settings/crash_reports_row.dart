import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';

/// The Crash reports switch, on until the user turns it off.
class CrashReportsRow extends StatelessWidget {
  const CrashReportsRow({super.key});

  static const String title = 'Crash reports';
  static const String helpText =
      'Crashes and failed warnings. No personal or movie details';

  @override
  Widget build(BuildContext context) {
    final saveStatus = context.read<SettingsSaveStatus>();
    final preference = context.read<CrashReportsPreference>();
    return SettingsSwitchRow(
      title: title,
      helpText: helpText,
      value: context.watch<CrashReportsPreference>().isOn,
      onChanged: (value) =>
          unawaited(saveStatus.save(() => preference.choose(value: value))),
    );
  }
}
