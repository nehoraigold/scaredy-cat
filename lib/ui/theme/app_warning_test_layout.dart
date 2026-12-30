/// The background warning test screen's spacing and sizes, from its mockups.
/// Apart from `AppSpacing` and `AppSizes` only to keep those files within the
/// size limit.
abstract final class AppWarningTestLayout {
  /// The Start steps card: inside its top and bottom, inside its sides, and
  /// between its steps.
  static const double stepsVertical = 16;
  static const double stepsSide = 18;
  static const double stepGap = 12;

  /// A step's round number badge, and the space between it and the step.
  static const double stepBadge = 24;
  static const double stepBadgeGap = 12;

  /// The Focus and Do Not Disturb note under the steps: above, and in from
  /// each side.
  static const double noteTop = 10;
  static const double noteSide = 18;

  /// Waiting: from the header to the ring, and between the ring, the title
  /// block and the keep-locked line, which wraps within [waitingTextWidth].
  static const double waitingTop = 56;
  static const double waitingGap = 28;
  static const double waitingTextWidth = 290;

  /// The countdown ring: its square box, the radius to the middle of its
  /// stroke, and the stroke. It has no dot.
  static const double ring = 240;
  static const double ringRadius = 112;
  static const double ringStroke = 12;

  /// How far in from the ring's box the seconds may reach before they
  /// scale down: clear of the stroke, with a stroke's width to spare.
  static const double ringDigitInset = 24;

  /// The cat steps (Did you feel it, You're set): from the header to the
  /// cat, and the width the detail wraps within.
  static const double catTop = 96;
  static const double catTextWidth = 300;

  /// A Things to check row: its minimum height (it grows with text), above
  /// and below its title, and between its help lines.
  static const double fixRowHeight = 56;
  static const double fixRowVertical = 8;
  static const double fixLineGap = 10;
}
