import 'dart:ui';

/// The sizes of the timer's next-scare details and what makes room for them.
/// Apart from `AppSizes` only to keep that file within the size limit.
abstract final class AppTimerLayout {
  /// The box for the next scare's icon and word inside the ring. Fixed: it
  /// doesn't scale with the ring or the text, so it always clears the stroke.
  static const Size typeBox = Size(112, 32);

  /// How many lines of description the ring leaves room for under it.
  static const int descriptionLines = 2;

  /// Under this height inside the safe areas, the title keeps to 1 line.
  static const double shortHeight = 600;

  /// The fade over the bottom edge while there's more to scroll to.
  static const double detailsFade = 32;
}
