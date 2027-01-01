import 'dart:ui';

/// The timer's spacing and sizes: its ring with the readout, jump scare marks
/// and knob, the next scare's details and what makes room for them, its
/// controls and their `StepPicker`, and its header's End movie menu.
abstract final class AppTimerLayout {
  /// The timer ring on a 390-wide phone: its square box, the radius to the
  /// middle of its stroke, the stroke, and the dot at its tip. A smaller box
  /// scales all of them, and [timerReadout], like an SVG view box.
  static const double timerRing = 350;
  static const double timerRingRadius = 163;
  static const double timerRingStroke = 12;
  static const double timerDotRadius = 10;

  /// The box for the label, countdown and elapsed time, centered in the
  /// ring: the largest rectangle of the readout's shape inside the stroke.
  static const Size timerReadout = Size(270, 160);

  /// Below this, the timer ring stops shrinking and the space scrolls.
  static const double timerRingMin = 240;

  /// The next jump scare's icon inside the timer ring.
  static const double timerScareIcon = 32;

  /// The check shown when the movie is over.
  static const double statusIcon = 48;

  /// The box for the next scare's icon and word inside the ring. Fixed: it
  /// doesn't scale with the ring or the text, so it always clears the stroke.
  static const Size typeBox = Size(112, 32);

  /// How many lines of description the ring leaves room for under it.
  static const int descriptionLines = 2;

  /// How many lines the title takes before it ellipsizes.
  static const int titleMaxLines = 2;

  /// How far the title grows with the text size: its normal size, so a long
  /// one fits and the description keeps its room.
  static const double titleMaxTextScale = 1;

  /// The fade over the bottom edge while there's more to scroll to.
  static const double detailsFade = 32;

  /// A jump scare's mark: its width along the ring by its length across it,
  /// scaled with the ring like its stroke. A major mark reaches past both
  /// sides of the track, and a minor one stays inside it.
  static const Size majorMark = Size(4, 22);
  static const Size minorMark = Size(2.5, 12);

  /// The dot when it can be dragged, the stroke centered on its edge, and the
  /// halo round it while it's held. They scale with the ring.
  static const double knobRadius = 14;
  static const double knobRim = 3;
  static const double knobHalo = 30;

  /// Across the circle where a press grabs the knob, on a ring of any size.
  static const double knobTarget = 64;

  /// How far a finger may stray before the grab. Less than Flutter's own
  /// allowance, which would let a slow swipe across the knob grab it.
  static const double knobSlop = 8;

  /// The round play/pause button, and the glyph in it.
  static const double playbackControl = 88;
  static const double playbackControlIcon = 40;

  /// Below the timer's play/pause control, above the bottom safe area: the
  /// mockups' 44 minus their 34 dp home indicator.
  static const double timerBottom = 10;

  /// A skip arrow's round tap target, the arrow itself, and each of the dots
  /// under it that mark it as holdable.
  static const double skipButton = 88;
  static const double skipGlyph = 64;
  static const double skipHintDot = 5;

  /// A `StepPicker` option's round tap target, and the arrow in it.
  static const double skipOption = 64;
  static const double skipOptionGlyph = 48;

  /// How much bigger an option is drawn under a sliding finger, and the ring
  /// just outside its circle, which grows with it.
  static const double skipOptionGrowth = 1.25;
  static const double skipOptionRing = 3;

  /// Below this height inside the safe areas the `StepPicker` is compact, so
  /// it stays clear of the countdown.
  static const double compactPickerHeight = 680;

  /// A compact option's round tap target, and the arrow in it.
  static const double compactSkipOption = 48;
  static const double compactSkipOptionGlyph = 40;

  /// The timer header's "…" button opened into its End movie capsule. Its
  /// label scales down to fit at any text size.
  static const double endMovieMenuWidth = 124;

  /// How far the title fades out just before the opened End movie capsule.
  static const double menuTitleFade = 28;

  /// The box that the number stays inside, centered on the arc of an arrow
  /// [glyph] wide.
  static Rect skipNumberIn(double glyph) {
    final scale = glyph / skipGlyph;
    return Rect.fromLTWH(16 * scale, 18 * scale, 32 * scale, 32 * scale);
  }
}
