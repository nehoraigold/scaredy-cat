import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builder.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';

/// The areas the Settings menu shows on this platform, in order. Built once
/// at startup.
final class SettingsMenu {
  const SettingsMenu(this.areas);

  /// Builds every area for [platform], then drops each section with no rows
  /// and each area left with no sections, keeping the order of [builders].
  factory SettingsMenu.of(
    List<SettingsAreaBuilder> builders,
    SettingsPlatform platform,
  ) => SettingsMenu([
    for (final build in builders) ?_withRows(build(platform)),
  ]);

  static const SettingsMenu empty = SettingsMenu([]);

  final List<SettingsArea> areas;

  static SettingsArea? _withRows(SettingsArea area) {
    final sections = [
      for (final section in area.sections)
        if (section.rows.isNotEmpty) section,
    ];
    return sections.isEmpty ? null : area.withSections(sections);
  }
}
