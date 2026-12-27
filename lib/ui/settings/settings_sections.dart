import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_setting_row.dart';

/// The Settings screen's sections, in display order. A new setting is one
/// entry here; while the list is empty the screen shows its empty state.
final List<SettingsSection> settingsSections = [
  SettingsSection(
    title: 'While watching',
    rows: [(_) => const SpoilerFreeSettingRow()],
  ),
];
