/// The now-playing bar's spacing and sizes.
abstract final class AppNowPlayingLayout {
  /// Inside the now-playing bar: before the ring's tap box, after the time,
  /// above and below the text, and between the box, the text and the time.
  /// The 48 dp box adds 6 on each side of the 36 dp ring, so the ring and
  /// the text sit where they would with 12 before and after the ring.
  static const double nowPlayingStart = 6;
  static const double nowPlayingEnd = 20;
  static const double nowPlayingVertical = 6;
  static const double nowPlayingGap = 6;

  /// Between the now-playing bar's label and its title.
  static const double nowPlayingLabelGap = 1;

  /// A minimum: the bar grows with large text.
  static const double nowPlayingBarHeight = 58;

  /// The now-playing bar's progress ring: its box, the radius to the middle
  /// of its stroke, and the stroke.
  static const double nowPlayingRing = 36;
  static const double nowPlayingRingRadius = 15;
  static const double nowPlayingRingStroke = 4;

  /// The play/pause tap box centered on the now-playing ring, and its glyph.
  static const double nowPlayingToggle = 48;
  static const double nowPlayingToggleIcon = 20;
}
