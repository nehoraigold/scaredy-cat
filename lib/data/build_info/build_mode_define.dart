import 'package:scaredy_cat/domain/build_info/build_mode.dart';

/// Reads the build mode passed with `--dart-define=BUILD_MODE=dev`. Unlike
/// the build stamp, an unknown value throws, so a typo fails fast instead of
/// quietly giving a release build.
abstract final class BuildModeDefine {
  static const String key = 'BUILD_MODE';
  static const String devValue = 'dev';

  /// Blank is [BuildMode.release] and exactly `dev` is [BuildMode.dev].
  static BuildMode parse(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return BuildMode.release;
    if (value == devValue) return BuildMode.dev;
    throw ArgumentError.value(
      raw,
      key,
      'must be blank for a release build or exactly "$devValue". '
      'Pass --dart-define=$key=$devValue',
    );
  }
}
