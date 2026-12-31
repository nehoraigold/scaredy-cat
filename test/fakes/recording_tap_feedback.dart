import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';

/// Counts confirmed taps.
class RecordingTapFeedback implements TapFeedback {
  int _tapCount = 0;

  int get tapCount => _tapCount;

  @override
  void confirmTap() => _tapCount++;

  void reset() => _tapCount = 0;
}
