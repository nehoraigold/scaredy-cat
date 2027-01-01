import 'package:material_ui/material_ui.dart';

/// When each part of the bottom bar fades as search opens, as ranges of the
/// transition's progress from closed (0) to open (1). Closing runs them
/// backwards.
abstract final class AppSearchMotion {
  /// The Close glyph appears on the round button.
  static const Interval closeGlyphIn = Interval(0.15, 0.6);

  /// The search field's glass appears, then its hint or typed text.
  static const Interval fieldIn = Interval(0, 0.25);
  static const Interval textIn = Interval(0.5, 1);

  /// The tab bar and the now-playing bar leave.
  static const Interval closedBarsOut = Interval(0, 0.8);
}
