import 'package:material_ui/material_ui.dart';

abstract final class AppRadius {
  /// The redesign's raised cards.
  static const double raisedCard = 26;

  /// The tile behind a Settings menu row's glyph.
  static const double glyphTile = 12;

  /// A content label's tag.
  static const double contentLabel = 8;

  /// Every bottom sheet, on all four corners.
  static const double sheet = 38;

  /// Fully round ends: more than half of any height, so a capsule stays a
  /// capsule as it grows with large text.
  static const double capsule = 999;

  /// The selected tab's pill, inside the tab bar's capsule.
  static const double tabPill = 28;

  /// [tabPill] on all four corners, shared by the sliding pill and the tab's
  /// ink so the two always match.
  static const BorderRadius tabPillCorners = BorderRadius.all(
    Radius.circular(tabPill),
  );
}
