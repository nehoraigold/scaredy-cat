import 'package:scaredy_cat/domain/build_info.dart';

/// Reads the build stamp passed in with `--dart-define`. Unlike
/// `BACKEND_URL`, a missing or invalid value never throws: the stamp is
/// only shown, so a broken one mustn't stop the app. It becomes null for
/// that field alone.
abstract final class BuildInfoDefines {
  /// In pubspec form, such as `0.0.1+1`.
  static const String versionKey = 'APP_VERSION';
  static const String commitKey = 'GIT_COMMIT';

  /// ISO 8601 in UTC, such as `2026-12-27T08:00:00Z`.
  static const String builtAtKey = 'BUILD_TIME';

  static final _version = RegExp(r'^(\d+\.\d+\.\d+)(?:\+(\d+))?$');
  static final _commit = RegExp(r'^[0-9a-f]{7,40}$');
  static final _builtAt = RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$');
  static final _millis = RegExp(r'\.000(?=Z$)');

  static BuildInfo parse({
    required String version,
    required String commit,
    required String builtAt,
  }) {
    final versionMatch = _version.firstMatch(version);
    return BuildInfo(
      versionName: versionMatch?.group(1),
      buildNumber: _buildNumber(versionMatch),
      commit: _commit.hasMatch(commit) ? commit : null,
      builtAt: _parseBuiltAt(builtAt),
    );
  }

  static int? _buildNumber(RegExpMatch? versionMatch) {
    final digits = versionMatch?.group(2);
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
