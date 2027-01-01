import 'package:scaredy_cat/data/platform_errors/report_platform_failure.dart';

/// The `catchError` handler for a haptic call: the failure is reported, not
/// rethrown, because a missed haptic must never interrupt playback.
void Function(Object, StackTrace) reportHapticFailure(
  String action, {
  bool isWarningFailure = false,
}) =>
    (error, stack) => reportPlatformFailure(
      error,
      stack,
      library: 'haptics',
      action: action,
      isWarningFailure: isWarningFailure,
    );
