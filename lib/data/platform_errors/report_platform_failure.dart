import 'package:flutter/foundation.dart';

/// Reports a failed platform call without rethrowing it, for side effects
/// that must never interrupt playback.
void reportPlatformFailure(
  Object error,
  StackTrace stack, {
  required String library,
  required String action,
}) => FlutterError.reportError(
  FlutterErrorDetails(
    exception: error,
    stack: stack,
    library: library,
    context: ErrorDescription('while $action'),
  ),
);
