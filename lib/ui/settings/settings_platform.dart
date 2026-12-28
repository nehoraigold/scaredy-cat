import 'package:flutter/foundation.dart';

/// The platform the app runs on, given to each `SettingsAreaBuilder` so it
/// leaves out the settings that platform can't support. Builders get it as
/// data, never from globals, so tests can build every platform's menu.
final class SettingsPlatform {
  const SettingsPlatform({required this.platform, required this.isWeb});

  final TargetPlatform platform;
  final bool isWeb;
}
