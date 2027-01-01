import 'package:flutter/services.dart';

/// Where the native code hands over crashes. The names must match those in
/// `CrashHistory.kt` and `CrashReporter.swift`.
abstract final class CrashChannel {
  static const channel = MethodChannel('scaredycat/crashes');

  /// Called on the native code. Android answers with every crash it still
  /// remembers, and iOS begins to call [crash].
  static const start = 'start';

  /// Called by the iOS code with each crash.
  static const crash = 'crash';
}
