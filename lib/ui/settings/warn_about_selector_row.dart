import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/settings/settings_selector_row.dart';
import 'package:scaredy_cat/ui/formatting/warnings/scare_filter_label.dart';

/// The "Warn me about" choice: every jump scare, or only the major ones.
class WarnAboutSelectorRow extends StatelessWidget {
  const WarnAboutSelectorRow({super.key});

  static const String title = 'Warn me about';
  static const String helpText = 'Major only skips the minor ones';

  static const List<ScareFilter> _choices = ScareFilter.values;

  @override
  Widget build(BuildContext context) {
    final saveStatus = context.read<SettingsSaveStatus>();
    final preference = context.read<ScareFilterPreference>();
    return SettingsSelectorRow(
      title: title,
      helpText: helpText,
      labels: _choices.map(ScareFilterLabel.option).toList(),
      selectedIndex: _choices.indexOf(
        context.watch<ScareFilterPreference>().value,
      ),
      onSelected: (index) => unawaited(
        saveStatus.save(() => preference.chooseFilter(_choices[index])),
      ),
    );
  }
}
