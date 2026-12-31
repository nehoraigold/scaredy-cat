import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/ui/components/settings/settings_selector_row.dart';

/// The Reduce motion choice: Auto (follow the phone), On or Off. It shows
/// the stored choice, not the effective value, because Auto and On look the
/// same while the phone's setting is on.
class ReduceMotionSelectorRow extends StatelessWidget {
  const ReduceMotionSelectorRow({super.key});

  static const String title = 'Reduce motion';
  static const String helpText = 'Auto matches your system settings';
  static const String autoLabel = 'Auto';
  static const String onLabel = 'On';
  static const String offLabel = 'Off';

  // In the order of the labels; null is Auto, stored as no value.
  static const List<bool?> _choices = [null, true, false];
  static const List<String> _labels = [autoLabel, onLabel, offLabel];

  @override
  Widget build(BuildContext context) {
    final saveStatus = context.read<SettingsSaveStatus>();
    final preference = context.read<ReduceMotionPreference>();
    return SettingsSelectorRow(
      title: title,
      helpText: helpText,
      labels: _labels,
      selectedIndex: _choices.indexOf(
        context.watch<ReduceMotionPreference>().choice,
      ),
      onSelected: (index) => unawaited(
        saveStatus.save(() => preference.choose(value: _choices[index])),
      ),
    );
  }
}
