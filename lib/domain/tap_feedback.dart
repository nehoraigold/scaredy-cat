/// Confirms a deliberate tap without sound. Must feel clearly lighter than a
/// jump scare alert so it is never mistaken for a warning.
abstract interface class TapFeedback {
  /// Fire-and-forget and must not throw.
  void confirmTap();
}
