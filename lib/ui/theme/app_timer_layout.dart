import 'dart:ui';

/// The sizes of the timer's next-scare details, what makes room for them, the
/// jump scare marks and the knob on its ring, its skip arrows and their
/// `StepPicker`.
/// Apart from `AppSizes` only to keep that file within the size limit.
abstract final class AppTimerLayout {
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

  /// A skip arrow's round tap target, the arrow itself, and each of the dots
  /// under it that mark it as holdable.
  static const double skipButton = 88;
  static const double skipGlyph = 64;
  static const double skipHintDot = 5;

  /// A `StepPicker` option's round tap target, and the arrow in it.
  static const double skipOption = 64;
  static const double skipOptionGlyph = 48;

  /// Below this height inside the safe areas the `StepPicker` is compact, so
  /// it stays clear of the countdown.
  static const double compactPickerHeight = 680;

  /// A compact option's round tap target, and the arrow in it.
  static const double compactSkipOption = 48;
  static const double compactSkipOptionGlyph = 40;

  /// The box that the number stays inside, centered on the arc of an arrow
  /// [glyph] wide.
  static Rect skipNumberIn(double glyph) {
    final scale = glyph / skipGlyph;
    return Rect.fromLTWH(16 * scale, 18 * scale, 32 * scale, 32 * scale);
  }
}
