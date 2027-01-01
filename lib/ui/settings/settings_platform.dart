import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/build_info/build_mode.dart';
import 'package:scaredy_cat/domain/movies/movie_data_source.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';

/// What this build runs on and with, given to each `SettingsAreaBuilder` so
/// it leaves out the settings the build can't support. Builders get it as
/// data, never from globals, so tests can build every build's menu.
final class SettingsPlatform {
  const SettingsPlatform({
    required this.platform,
    required this.isWeb,
    required this.warningDestination,
    this.buildMode = BuildMode.release,
    this.dataSource = const MovieDataSource.bundled(),
  });

  final TargetPlatform platform;
  final bool isWeb;

  /// Where background warnings arrive, as the composition root decided. A
  /// background-warning row is left out through this, never the platform.
  final WarningDestination warningDestination;

  /// Dev-only areas and rows are left out through this. The defaults are
  /// the release-safe values.
  final BuildMode buildMode;

  /// Where the movie list comes from, as the composition root decided.
  final MovieDataSource dataSource;

  /// Rows about what the app sends are left out through this.
  bool get hasBackend => dataSource.backendHost != null;
}
