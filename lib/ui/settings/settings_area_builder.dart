import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';

/// What an area's file exports: it builds the area for the platform, leaving
/// out the rows that platform can't support.
typedef SettingsAreaBuilder = SettingsArea Function(SettingsPlatform platform);
