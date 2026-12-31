import 'package:scaredy_cat/domain/build_info/build_info.dart';

/// Reads the build stamp: the version set by the Flutter tool from
/// `pubspec.yaml`, and the commit and build time passed with
/// `--dart-define`. Unlike `BACKEND_URL`, a missing or invalid value never
/// throws: the stamp is only shown, so a broken one mustn't stop the app. It
/// becomes null for that field alone.
abstract final class BuildInfoDefines {
  static const String commitKey = 'GIT_COMMIT';

  /// ISO 8601 in UTC, such as `2026-12-27T08:00:00Z`.
  static const String builtAtKey = 'BUILD_TIME';

  static final _buildName = RegExp(r'^\d+\.\d+\.\d+$');
  static final _buildNumber = RegExp(r'^\d+$');
  static final _commit = RegExp(r'^[0-9a-f]{7,40}$');
  static final _builtAt = RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$');
  static final _millis = RegExp(r'\.000(?=Z$)');

  /// [buildName] is the semver part of `version:`, such as `0.0.1`, and
  /// [buildNumber] the part after the `+`, such as `1`.
  static BuildInfo parse({
    required String? buildName,
    required String? buildNumber,
    required String commit,
    required String builtAt,
  }) => BuildInfo(
    versionName: _matching(_buildName, buildName),
    buildNumber: _parseBuildNumber(buildNumber),
    commit: _matching(_commit, commit),
    builtAt: _parseBuiltAt(builtAt),
  );

  static String? _matching(RegExp pattern, String? raw) =>
      raw != null && pattern.hasMatch(raw) ? raw : null;

  static int? _parseBuildNumber(String? raw) {
    final digits = _matching(_buildNumber, raw);
    return digits == null ? null : int.tryParse(digits);
  }

  /// Only the exact `Z` form, and only a real moment: `DateTime` may roll an
  /// impossible date, such as month 13, over into a real one, which then
  /// doesn't print back the same.
  static DateTime? _parseBuiltAt(String raw) {
    if (!_builtAt.hasMatch(raw)) return null;
    final time = DateTime.tryParse(raw);
    final printed = time?.toIso8601String().replaceFirst(_millis, '');
    return printed == raw ? time : null;
  }
}
