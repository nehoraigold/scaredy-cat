import 'dart:ui';

/// The sizes of the timer's next-scare details, what makes room for them, and
/// the jump scare marks and the knob on its ring.
/// Apart from `AppSizes` only to keep that file within the size limit.
abstract final class AppTimerLayout {
  /// The box for the next scare's icon and word inside the ring. Fixed: it
  /// doesn't scale with the ring or the text, so it always clears the stroke.
  static const Size typeBox = Size(112, 32);

  /// How many lines of description the ring leaves room for under it.
  static const int descriptionLines = 2;

  /// Under this height inside the safe areas, the title keeps to 1 line.
  static const double shortHeight = 600;

  /// How far the title grows with the text size under [shortHeight], so the
  /// description keeps its room.
  static const double shortTitleMaxTextScale = 1;

  /// Under this height inside the safe areas, the adjust-time buttons stay in
  /// one row at large text, so the description has room to show.
  static const double oneRowHeight = 624;

  /// The narrowest an adjust-time button gets before that row wraps.
  static const double oneRowButtonMinWidth = 48;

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
}
