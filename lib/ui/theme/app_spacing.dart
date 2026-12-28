/// Spacing tokens: the spacing scale and the layout roles built on it. The
/// values live only here: `docs/DESIGN.md` describes what each role is for.
abstract final class AppSpacing {
  static const double none = 0;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Space between a screen's edge and its content.
  static const double screenEdge = 20;

  /// Space between blocks stacked in a column or list.
  static const double stackGap = md;

  /// The least space between the bottom bars and the screen's bottom edge.
  static const double floatingBarGap = 12;

  /// Space between the bottom bars and each side of the screen.
  static const double dockEdge = md;

  /// Space between the now-playing bar and the tab bar, and between the tab
  /// bar and the round button beside it.
  static const double dockGap = 10;

  /// How far below the top of the home indicator inset the bottom bars sit
  /// on iOS, as the system's own floating bars do.
  static const double iosHomeIndicatorOverlap = 8;

  /// Inside the tab bar's edge, and between a tab's icon and its label.
  static const double tabBarPadding = xs;
  static const double tabIconGap = 2;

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

  /// Inside the search field's ends, and between its icon and its text.
  static const double searchFieldPadding = screenEdge;
  static const double searchFieldGap = 12;

  /// In `ScreenHeader`: between the back button and the title, above and
  /// below the title, and between the title and its detail lines.
  static const double headerGap = 14;
  static const double titleVertical = 7;
  static const double detailTop = 2;

  /// Between a button's glyph and its label.
  static const double buttonIconGap = 10;

  /// Below the top safe area, above the first content of a tab screen: the
  /// mockups' 60 minus their 47 dp status bar.
  static const double headerTop = 13;

  /// Between the cat and the name in `AppHeader`.
  static const double logoGap = 10;

  /// Above and below a section heading, and in from its start edge.
  static const double headingTop = 26;
  static const double headingBottom = 12;
  static const double headingInset = 4;

  /// Above a Settings card with no heading: the space a heading has above
  /// it, so each card sits as far below what comes before it.
  static const double sectionGap = headingTop;

  /// In a Movies row: in from the card's start and end edges, between the
  /// text and the chevron, and between the title and its detail.
  static const double rowStart = 18;
  static const double rowEnd = 16;
  static const double rowGap = 12;
  static const double rowTextGap = 3;

  /// In the Movies empty state: from the header to the cat, between the cat,
  /// the message and the action, and between the title and the detail.
  static const double statusTop = 110;
  static const double statusGap = 16;
  static const double statusDetailGap = 8;

  /// On Movie: from the header to the stats card, from Watch Movie to its
  /// hint and in from the hint's sides, and inside a stats cell above and
  /// below and between its number and label.
  static const double headerBottom = 22;
  static const double hintTop = 12;
  static const double hintInset = 24;
  static const double statVertical = 16;
  static const double statGap = 2;

  /// On Settings: above the tab title, inside a row above and below and in
  /// from its sides, and between its text and its control.
  static const double settingsTitleTop = sm;
  static const double settingRowVertical = 12;
  static const double settingRowSide = 18;
  static const double settingRowGap = 14;

  /// Between a Settings switch's track and its thumb.
  static const double switchPadding = 3;

  /// In a Settings row with a `ChoiceSelector`: above and below its content,
  /// between its text and the selector, and inside the selector's track.
  static const double selectorRowVertical = md;
  static const double selectorRowGap = rowGap;
  static const double selectorTrackPadding = xs;

  /// In a jump scare row: between its glyphs and texts.
  static const double scareRowGap = 14;

  /// The Switch movie sheet: from the screen's sides and bottom, inside its
  /// top, sides and bottom, between its blocks, in from the text's sides,
  /// and extra below the body.
  static const double sheetEdge = 8;
  static const double sheetTop = 28;
  static const double sheetSide = 20;
  static const double sheetBottom = 24;
  static const double sheetGap = 14;
  static const double sheetTextInset = 4;
  static const double sheetBodyBottom = 8;

  /// On Ready: above, beside and below the instruction, and between the
  /// status cards and Test vibration.
  static const double instructionTop = 16;
  static const double instructionInset = 4;
  static const double instructionBottom = 20;
  static const double readyStackGap = 14;

  /// In a status card: inside its edge, between its glyph and text and
  /// between its message and action, and between its two answer buttons.
  static const double statusCardPadding = md;
  static const double statusCardGap = 14;
  static const double statusAnswerGap = sm;

  /// On About: between the header and the body, between the body and the
  /// cat, and above the build info.
  static const double aboutBodyTop = 28;
  static const double aboutBodyBottom = 20;
  static const double aboutBuildInfoTop = xl;

  /// Below the timer's play/pause control, above the bottom safe area: the
  /// mockups' 44 minus their 34 dp home indicator.
  static const double timerBottom = 10;
}
