import 'dart:async';

import 'package:flutter/services.dart';

import 'package:scaredy_cat/data/haptics/report_haptic_failure.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';

/// A light impact: the platform's standard "button confirmed" haptic, far
/// lighter than the full vibration `PlatformHapticDevice` uses for scares.
class HapticTapFeedback implements TapFeedback {
  const HapticTapFeedback();

  @override
  void confirmTap() => unawaited(
    HapticFeedback.lightImpact().catchError(
      reportHapticFailure('confirming a tap'),
    ),
  );
}
