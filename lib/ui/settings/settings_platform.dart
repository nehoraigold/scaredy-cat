import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/warning_destination.dart';

/// The platform the app runs on, given to each `SettingsAreaBuilder` so it
/// leaves out the settings that platform can't support. Builders get it as
/// data, never from globals, so tests can build every platform's menu.
final class SettingsPlatform {
  const SettingsPlatform({
    required this.platform,
    required this.isWeb,
    required this.warningDestination,
  });

  final TargetPlatform platform;
  final bool isWeb;

  /// Where background warnings arrive, as the composition root decided. A
  /// background-warning row is left out through this, never the platform.
  final WarningDestination warningDestination;
}
