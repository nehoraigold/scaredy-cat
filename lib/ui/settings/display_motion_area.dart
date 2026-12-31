import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/settings/keep_screen_on_row.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_selector_row.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The Display & Motion area of Settings. It shows on every platform.
abstract final class DisplayMotionArea {
  static const String title = 'Display & Motion';
  static const String reducedSummary = 'Reduce motion on';
  static const String duringMovieTitle = 'During the movie';

  /// A `SettingsAreaBuilder`.
  static SettingsArea build(SettingsPlatform platform) => SettingsArea(
    title: title,
    glyph: AppGlyph.moon,
    sections: [
      SettingsSection(rows: [(_) => const ReduceMotionSelectorRow()]),
      SettingsSection(
        title: duringMovieTitle,
        rows: [(_) => const KeepScreenOnRow()],
      ),
    ],
    summary: (context) => AppMotion.isReduced(context) ? reducedSummary : null,
  );
}
