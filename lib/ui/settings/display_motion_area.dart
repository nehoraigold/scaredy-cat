import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_row.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The Display & Motion area of Settings. It shows on every platform.
abstract final class DisplayMotionArea {
  static const String title = 'Display & Motion';
  static const String reducedSummary = 'Reduce motion on';

  /// A `SettingsAreaBuilder`.
  static SettingsArea build(SettingsPlatform platform) => SettingsArea(
    title: title,
    glyph: AppGlyph.moon,
    sections: [
      SettingsSection(rows: [(_) => const ReduceMotionRow()]),
    ],
    summary: (context) => AppMotion.isReduced(context) ? reducedSummary : null,
  );
}
