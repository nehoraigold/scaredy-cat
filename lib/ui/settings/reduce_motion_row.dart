import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/reduce_motion_preference.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/ui/components/settings_switch_row.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The Reduce motion switch. It shows the effective value from [AppMotion],
/// so before the user chooses it follows the phone.
class ReduceMotionRow extends StatelessWidget {
  const ReduceMotionRow({super.key});

  static const String title = 'Reduce motion';
  static const String helpText = 'Matches your phone until you change it';

  @override
  Widget build(BuildContext context) {
    final saveStatus = context.read<SettingsSaveStatus>();
    final preference = context.read<ReduceMotionPreference>();
    return SettingsSwitchRow(
      title: title,
      helpText: helpText,
      value: AppMotion.isReduced(context),
      onChanged: (value) =>
          unawaited(saveStatus.save(() => preference.choose(reduced: value))),
    );
  }
}
