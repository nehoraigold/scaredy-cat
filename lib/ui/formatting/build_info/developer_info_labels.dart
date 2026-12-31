import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/build_info/build_mode.dart';
import 'package:scaredy_cat/domain/movies/movie_data_source.dart';
import 'package:scaredy_cat/ui/formatting/build_info/build_info_lines.dart';

/// The words for the values the Developer area of Settings shows.
abstract final class DeveloperInfoLabels {
  static const String unknown = 'Unknown';
  static const String dev = 'Dev';
  static const String release = 'Release';
  static const String bundled = 'Bundled';

  /// Such as "0.0.1 (1)", "0.0.1", or "Unknown".
  static String version(BuildInfo info) =>
      BuildInfoLines.versionAndBuild(info) ?? unknown;

  static String buildMode(BuildMode mode) => switch (mode) {
    BuildMode.dev => dev,
    BuildMode.release => release,
  };

  /// "Bundled", or the backend's host alone.
  static String dataSource(MovieDataSource source) =>
      source.backendHost ?? bundled;
}
