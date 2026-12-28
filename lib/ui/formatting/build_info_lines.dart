import 'package:scaredy_cat/domain/build_info.dart';
import 'package:scaredy_cat/ui/formatting/format_build_time.dart';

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

  static String _version(BuildInfo info) {
    final number = info.buildNumber;
    final isKnown = info.versionName != null && number != null;
    return isKnown ? '${versionName(info)} ($number)' : versionName(info);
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
