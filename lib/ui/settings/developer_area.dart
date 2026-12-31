import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/build_info/build_mode.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/settings/settings_info_row.dart';
import 'package:scaredy_cat/ui/formatting/build_info/developer_info_labels.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';

/// The Developer area of Settings: read-only facts about this build. Only a
/// dev build has its rows, so a release build's menu drops the area.
abstract final class DeveloperArea {
  static const String title = 'Developer';
  static const String summary = 'Dev build';
  static const String thisBuildTitle = 'This build';
  static const String versionTitle = 'Version';
  static const String buildModeTitle = 'Build mode';
  static const String dataSourceTitle = 'Data source';

  /// A `SettingsAreaBuilder`.
  static SettingsArea build(SettingsPlatform platform) => SettingsArea(
    title: title,
    glyph: AppGlyph.wrench,
    sections: [
      SettingsSection(
        title: thisBuildTitle,
        rows: platform.buildMode == BuildMode.dev ? _rows(platform) : const [],
      ),
    ],
    summary: (_) => summary,
  );

  static List<WidgetBuilder> _rows(SettingsPlatform platform) => [
    (context) => SettingsInfoRow(
      title: versionTitle,
      value: DeveloperInfoLabels.version(context.read<BuildInfo>()),
    ),
    (_) => SettingsInfoRow(
      title: buildModeTitle,
      value: DeveloperInfoLabels.buildMode(platform.buildMode),
    ),
    (_) => SettingsInfoRow(
      title: dataSourceTitle,
      value: DeveloperInfoLabels.dataSource(platform.dataSource),
    ),
  ];
}
