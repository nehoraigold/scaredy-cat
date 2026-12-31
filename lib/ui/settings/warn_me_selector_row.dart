import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';
import 'package:scaredy_cat/ui/components/settings/settings_selector_row.dart';
import 'package:scaredy_cat/ui/formatting/warnings/warning_lead_time_label.dart';

/// The "Warn me" choice: how long before each jump scare the warning comes.
class WarnMeSelectorRow extends StatelessWidget {
  const WarnMeSelectorRow({super.key});

  static const String title = 'Warn me';
  static const String helpText = 'How long before each jump scare';

  static const List<WarningLeadTime> _choices = WarningLeadTime.values;

  @override
  Widget build(BuildContext context) {
    final saveStatus = context.read<SettingsSaveStatus>();
    final preference = context.read<WarningLeadTimePreference>();
    return SettingsSelectorRow(
      title: title,
      helpText: helpText,
      labels: _choices.map(WarningLeadTimeLabel.option).toList(),
      selectedIndex: _choices.indexOf(
        context.watch<WarningLeadTimePreference>().leadTime,
      ),
      onSelected: (index) => unawaited(
        saveStatus.save(() => preference.chooseLeadTime(_choices[index])),
      ),
    );
  }
}
