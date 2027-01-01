import 'dart:async';

import 'package:flutter/services.dart';

import 'package:scaredy_cat/data/haptics/report_haptic_failure.dart';
import 'package:scaredy_cat/domain/haptics/haptic_device.dart';

/// The vibration motor, reached through Flutter's platform haptics.
///
/// Flutter can't ask whether a motor exists, so availability comes from the
/// platform alone and is reported only when it certainly has none.
class PlatformHapticDevice implements HapticDevice {
  const PlatformHapticDevice({required this.platform, required this.isWeb});

  final TargetPlatform platform;
  final bool isWeb;

  @override
  bool get isUnavailable => switch (platform) {
    TargetPlatform.windows ||
    TargetPlatform.linux ||
    TargetPlatform.macOS => true,
    // Every iOS browser runs WebKit, which has no Vibration API.
    TargetPlatform.iOS => isWeb,
    TargetPlatform.android || TargetPlatform.fuchsia => false,
  };

  @override
  void vibrate() => unawaited(
    HapticFeedback.vibrate().catchError(
      reportHapticFailure('vibrating', isWarningFailure: true),
    ),
  );
}
