import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/scare_visibility_settings.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/ui/components/settings_switch_row.dart';

/// The spoiler-free switch. A failed save is reported only through
/// [SettingsSaveStatus], after the holder has put the switch back.
class SpoilerFreeSettingRow extends StatelessWidget {
  const SpoilerFreeSettingRow({super.key});

  static const title = 'Spoiler-free';
  static const helpText =
      'Show only the next warning while you watch. '
      'Turn off to also see its description.';

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ScareVisibilitySettings>();
    return SettingsSwitchRow(
      title: title,
      helpText: helpText,
      value: settings.isSpoilerFree,
      onChanged: (value) => unawaited(
        context.read<SettingsSaveStatus>().save(
          () => settings.setSpoilerFree(value: value),
        ),
      ),
    );
  }
}
