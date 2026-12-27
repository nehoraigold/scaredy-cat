abstract final class AppSizes {
  static const double statusIcon = 48;
  static const double primaryActionHeight = 56;
  static const double playbackControl = 72;
  static const double playbackControlIcon = 40;
  static const double progressBar = 6;
  static const double statusCardIcon = 32;
  static const double logoMark = 56;
  static const double logoHero = 120;
  static const double settingsRowHeight = 72;

  /// A minimum: the bar grows with large text.
  static const double nowPlayingBarHeight = 58;

  /// The now-playing bar's progress ring: its box, the radius to the middle
  /// of its stroke, and the stroke.
  static const double nowPlayingRing = 36;
  static const double nowPlayingRingRadius = 15;
  static const double nowPlayingRingStroke = 4;

  /// The height of the floating tab bar and the round glass buttons beside
  /// it, which are this wide too. A minimum: the tab bar grows with text.
  static const double dock = 64;

  /// The glyphs in the tab bar, the round glass buttons and the search field.
  static const double dockIcon = 24;

  /// How far the dark fade behind the bottom bars reaches up the screen.
  static const double bottomFadeHeight = 200;

  /// Below this width, scaled with the text, the adjust-time buttons wrap to
  /// two rows of two.
  static const double adjustTimeButtonMinWidth = 64;
}
