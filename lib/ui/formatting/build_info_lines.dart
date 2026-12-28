import 'package:scaredy_cat/domain/build_info.dart';
import 'package:scaredy_cat/ui/formatting/format_build_time.dart';

/// The words for a [BuildInfo]: always three lines, version, commit and
/// build time, each saying "unknown" on its own when its value is missing.
abstract final class BuildInfoLines {
  static const int shortCommitLength = 7;

  static String of(BuildInfo info) =>
      [_version(info), _commit(info), _builtAt(info)].join('\n');

  static String _version(BuildInfo info) {
    final name = info.versionName;
    if (name == null) return 'Version unknown';
    final number = info.buildNumber;
    return number == null ? 'Version $name' : 'Version $name ($number)';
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
