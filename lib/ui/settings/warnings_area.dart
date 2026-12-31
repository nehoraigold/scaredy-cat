import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/formatting/warnings/warnings_summary.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/settings/warn_about_selector_row.dart';
import 'package:scaredy_cat/ui/settings/warn_me_selector_row.dart';
import 'package:scaredy_cat/ui/settings/warning_test_row.dart';

/// The Warnings area of Settings: when and how each jump scare is warned
/// about. It shows on every platform, and the background warning test only
/// where background warnings can arrive.
abstract final class WarningsArea {
  static const String title = 'Warnings';

  /// A `SettingsAreaBuilder`.
  static SettingsArea build(SettingsPlatform platform) => SettingsArea(
    title: title,
    glyph: AppGlyph.vibrate,
    sections: [
      SettingsSection(
        rows: [
          (_) => const WarnMeSelectorRow(),
          (_) => const WarnAboutSelectorRow(),
        ],
      ),
      SettingsSection(
        rows: [
          if (platform.warningDestination != WarningDestination.none)
            (_) => const WarningTestRow(),
        ],
      ),
    ],
    summary: (context) => WarningsSummary.of(
      context.watch<WarningLeadTimePreference>().leadTime,
      context.watch<ScareFilterPreference>().value,
    ),
  );
}
