/// The cut in every animation's length while the phone removes animations.
abstract interface class PhoneAnimationLimit {
  /// Follows the phone again, as at launch. Must not throw.
  void apply();

  /// Runs animations at full length, whatever the phone asks. Must not throw.
  void lift();
}
