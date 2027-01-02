import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/settings/crash_reports_row.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';
import 'package:scaredy_cat/ui/settings/usage_data_row.dart';

/// The General area of Settings. It shows on every platform.
abstract final class GeneralArea {
  static const String title = 'General';
  static const String spoilerFreeSummary = 'Spoiler-free';
  static const String diagnosticsTitle = 'Share diagnostics';

  /// A `SettingsAreaBuilder`.
  static SettingsArea build(SettingsPlatform platform) => SettingsArea(
    title: title,
    glyph: AppGlyph.gear,
    sections: [
      SettingsSection(rows: [(_) => const SpoilerFreeRow()]),
      SettingsSection(
        title: diagnosticsTitle,
        rows: [
          if (platform.hasBackend) ...[
            (_) => const CrashReportsRow(),
            (_) => const UsageDataRow(),
          ],
        ],
      ),
    ],
    summary: (context) =>
        context.watch<SpoilerFreePreference>().isOn ? spoilerFreeSummary : null,
  );
}
