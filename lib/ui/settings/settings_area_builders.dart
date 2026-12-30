import 'package:scaredy_cat/ui/settings/developer_area.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builder.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

/// Every Settings area, in menu order. A new area is one file exporting a
/// [SettingsAreaBuilder] plus one entry here.
const List<SettingsAreaBuilder> settingsAreaBuilders = [
  GeneralArea.build,
  WarningsArea.build,
  DisplayMotionArea.build,
  DeveloperArea.build,
];
