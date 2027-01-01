import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';

/// The Spoiler-free switch, on until the user turns it off. Each flip
/// confirms the tap.
class SpoilerFreeRow extends StatelessWidget {
  const SpoilerFreeRow({super.key});

  static const String title = 'Spoiler-free';
  static const String helpText =
      'Show only what you need to brace for the next scare';

  @override
  Widget build(BuildContext context) => SettingsSwitchRow(
    title: title,
    helpText: helpText,
    value: context.watch<SpoilerFreePreference>().isOn,
    onChanged: (value) => _choose(context, value: value),
  );

  void _choose(BuildContext context, {required bool value}) {
    context.read<TapFeedback>().confirmTap();
    final preference = context.read<SpoilerFreePreference>();
    unawaited(
      context.read<SettingsSaveStatus>().save(
        () => preference.choose(value: value),
      ),
    );
  }
}
