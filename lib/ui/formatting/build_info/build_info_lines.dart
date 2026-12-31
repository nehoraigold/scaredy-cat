import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/ui/formatting/build_info/format_build_time.dart';

/// The words for a [BuildInfo]: always three lines, version, commit and
/// build time, each saying "unknown" on its own when its value is missing.
abstract final class BuildInfoLines {
  static const int shortCommitLength = 7;

  static String of(BuildInfo info) =>
      [_version(info), _commit(info), _builtAt(info)].join('\n');

  /// The version alone, as the About row on Settings shows it.
  static String versionName(BuildInfo info) {
    final name = info.versionName;
    return name == null ? 'Version unknown' : 'Version $name';
  }

  /// Such as "0.0.1 (1)", or "0.0.1" with no build number. Null when the
  /// version name is unknown.
  static String? versionAndBuild(BuildInfo info) {
    final name = info.versionName;
    final number = info.buildNumber;
    if (name == null) return null;
    return number == null ? name : '$name ($number)';
  }

  static String _version(BuildInfo info) {
    final version = versionAndBuild(info);
    return version == null ? 'Version unknown' : 'Version $version';
  }

  static String _commit(BuildInfo info) {
    final commit = info.commit;
    return commit == null
        ? 'Commit unknown'
        : 'Commit ${commit.substring(0, shortCommitLength)}';
  }

  static String _builtAt(BuildInfo info) {
    final builtAt = info.builtAt;
    return builtAt == null
        ? 'Build time unknown'
        : 'Built ${formatBuildTime(builtAt)}';
  }
}
