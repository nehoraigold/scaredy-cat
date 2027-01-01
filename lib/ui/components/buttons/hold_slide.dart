import 'dart:ui';

/// What the finger that held a control does until it lifts.
abstract interface class HoldSlide {
  void moveTo(Offset globalPosition);

  /// The finger lifted where it last moved to.
  void release();

  /// The system took the touch away.
  void cancel();
}

/// Called when a control is held. Null when nothing follows the finger.
typedef HoldStart = HoldSlide? Function();
