import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/warning_lead_time_preference.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/formatting/warning_lead_time_label.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/settings/warn_me_selector_row.dart';

/// The Warnings area of Settings: when and how each jump scare is warned
/// about. It shows on every platform.
abstract final class WarningsArea {
  static const String title = 'Warnings';

  /// A `SettingsAreaBuilder`.
  static SettingsArea build(SettingsPlatform platform) => SettingsArea(
    title: title,
    glyph: AppGlyph.vibrate,
    sections: [
      SettingsSection(rows: [(_) => const WarnMeSelectorRow()]),
    ],
    summary: (context) => WarningLeadTimeLabel.summary(
      context.watch<WarningLeadTimePreference>().leadTime,
    ),
  );
}
