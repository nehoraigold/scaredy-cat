import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/ui/components/settings/settings_action_row.dart';
import 'package:scaredy_cat/ui/formatting/warnings/warning_test_result_label.dart';
import 'package:scaredy_cat/ui/navigation/routes/warning_test_route.dart';

/// The Warnings row that opens the background warning test, with the last
/// result as its second line.
class WarningTestRow extends StatelessWidget {
  const WarningTestRow({super.key});

  static const title = 'Test background warning';

  @override
  Widget build(BuildContext context) => SettingsActionRow(
    title: title,
    helpText: WarningTestResultLabel.of(
      context.watch<WarningTestResultPreference>().result,
    ),
    onTap: () => WarningTestRoute.open(context),
  );
}
