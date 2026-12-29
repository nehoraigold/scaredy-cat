import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Captures every error reported through `FlutterError.reportError` for the
/// rest of the current test.
List<FlutterErrorDetails> captureReports() {
  final reported = <FlutterErrorDetails>[];
  final originalOnError = FlutterError.onError;
  FlutterError.onError = reported.add;
  addTearDown(() => FlutterError.onError = originalOnError);
  return reported;
}
