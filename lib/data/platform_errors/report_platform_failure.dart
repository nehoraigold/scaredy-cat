import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/data/platform_errors/platform_failure_details.dart';

/// Reports a failed platform call without rethrowing it, for side effects
/// that must never interrupt playback.
void reportPlatformFailure(
  Object error,
  StackTrace stack, {
  required String library,
  required String action,
  bool isWarningFailure = false,
}) => FlutterError.reportError(
  PlatformFailureDetails(
    exception: error,
    stack: stack,
    library: library,
    action: action,
    isWarningFailure: isWarningFailure,
  ),
);
