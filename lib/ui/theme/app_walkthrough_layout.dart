import 'dart:ui';

/// The walkthrough's own sizes, from its mockups.
abstract final class AppWalkthroughLayout {
  /// One capsule of the step progress. Fixed: it doesn't grow with text.
  static const Size stepSegment = Size(24, 4);
}
