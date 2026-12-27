/// Spacing tokens: the spacing scale and the layout roles built on it. The
/// values live only here: `docs/DESIGN.md` describes what each role is for.
abstract final class AppSpacing {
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

  /// Inside the now-playing bar: before the ring, after the time, above and
  /// below, and between the ring, the text and the time.
  static const double nowPlayingStart = 12;
  static const double nowPlayingEnd = 20;
  static const double nowPlayingVertical = 6;
  static const double nowPlayingGap = 12;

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
}
