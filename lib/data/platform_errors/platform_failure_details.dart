import 'package:flutter/foundation.dart';

/// A failure the app reports itself, with what it was doing in a form that
/// holds only text written in code.
class PlatformFailureDetails extends FlutterErrorDetails {
  PlatformFailureDetails({
    required super.exception,
    required super.stack,
    required super.library,
    required this.action,
    required this.isWarningFailure,
  }) : super(context: ErrorDescription('while $action'));

  final String action;

  /// Whether a jump scare warning may not have reached the viewer.
  final bool isWarningFailure;
}
