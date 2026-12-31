import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';

/// Each platform the app ships on, with the warning destination the
/// composition root decides for it.
abstract final class SettingsPlatforms {
  static const iOS = SettingsPlatform(
    platform: TargetPlatform.iOS,
    isWeb: false,
    warningDestination: WarningDestination.phoneOrWatch,
  );
  static const android = SettingsPlatform(
    platform: TargetPlatform.android,
    isWeb: false,
    warningDestination: WarningDestination.phone,
  );
  static const web = SettingsPlatform(
    platform: TargetPlatform.android,
    isWeb: true,
    warningDestination: WarningDestination.none,
  );
  static const macOS = SettingsPlatform(
    platform: TargetPlatform.macOS,
    isWeb: false,
    warningDestination: WarningDestination.none,
  );
}
