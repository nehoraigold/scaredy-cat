import 'dart:ui';

abstract final class AppSizes {
  static const double statusIcon = 48;
  static const double adjustTimeButtonHeight = 56;

  /// Minimums: the primary and secondary buttons grow with large text.
  static const double actionButton = 58;

  /// The secondary button's height inside a status card. A minimum too.
  static const double secondaryActionInCard = 48;

  /// A text-weight action's minimum height, such as Ready's "Not now".
  static const double textAction = 44;

  /// The glyph beside a primary button's label, and a secondary button's.
  static const double buttonIcon = 20;
  static const double secondaryButtonIcon = 22;

  /// The line between a card's rows or cells.
  static const double hairline = 1;

  /// The round glass back button in `ScreenHeader`.
  static const double backButton = 48;

  /// The timer header's "…" button opened into its End movie capsule. Its
  /// label scales down to fit at any text size.
  static const double endMovieMenuWidth = 124;

  /// How far the title fades out just before the opened End movie capsule.
  static const double menuTitleFade = 28;

  /// The strip along a pushed screen's start edge where the iOS back swipe
  /// begins, as wide as Cupertino's.
  static const double backSwipeEdge = 20;
  static const double playbackControl = 88;
  static const double playbackControlIcon = 40;
  static const double statusCardIcon = 30;
  static const double logoMark = 56;

  /// The cat at the top of About.
  static const double logoHero = 152;

  /// The cat in the Movies loading, error and empty states.
  static const double logoStatus = 128;

  /// A minimum: a Movies row grows with large text.
  static const double movieRowMinHeight = 70;

  /// A jump scare row in the Movie card, counting the hairline above it as
  /// the mockup's border-box rows do. A minimum: it grows with large text.
  static const double scareRowHeight = 62;

  /// A jump scare row's type glyph and its expand or collapse glyph.
  static const double scareIcon = 24;
  static const double expandIcon = 20;

  /// The chevron at the end of a Movies row, at its view box size.
  static const Size rowChevron = Size(9, 15);

  /// A Settings row, counting the hairline above it as the mockup's
  /// border-box rows do. A minimum: it grows with large text.
  static const double settingRowHeight = 78;

  /// The tile at the start of a Settings menu row, and the glyph in it.
  static const double glyphTile = 40;
  static const double glyphTileIcon = 24;

  /// The on/off switch in a Settings row: its track, its edge drawn inside
  /// the track, and its thumb. Fixed: they don't grow with large text.
  static const Size switchTrack = Size(60, 32);
  static const double switchEdge = 1;
  static const Size switchThumb = Size(36, 26);

  /// One option of a `ChoiceSelector`, and the edge drawn inside its track.
  /// The option height is a minimum: it grows with large text.
  static const double selectorOption = 44;
  static const double selectorEdge = 1;

  /// A `SelectableCapsule`'s height (a minimum too), and the glyph in it.
  static const double choicePill = 48;
  static const double choiceGlyph = 20;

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

  /// The pull-to-refresh arrow, how far a pull arms it, and the space the
  /// list stays pushed down by while it refreshes.
  static const double refreshIcon = 28;
  static const double refreshTrigger = 64;
  static const double refreshHold = 48;

  /// The failure notice at the top of Movies: its minimum height (it grows
  /// with text) and how far up a swipe dismisses it.
  static const double noticeMinHeight = 48;
  static const double noticeSwipeDismiss = 32;

  /// How far a tab swipe must carry the page, as a fraction of its width,
  /// and how fast a release must be, in dp/s, to settle on the next tab.
  static const double tabSwipeCommit = 0.5;
  static const double tabSwipeFlingVelocity = 700;

  /// How far a finger may stray sideways on the tab pages, in dp, and still
  /// count as a still touch. Android's default touch slop: with Flutter's
  /// larger one, a short fling there could pass for a still touch.
  static const double tabSwipeSlop = 8;
}
