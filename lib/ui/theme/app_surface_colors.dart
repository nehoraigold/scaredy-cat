import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

/// The colors drawn on the raised surfaces (cards and buttons) that have no
/// `ColorScheme` role, from the redesign's exact values. Text on them uses
/// `onSurface` and `onSurfaceVariant`.
abstract final class AppSurfaceColors {
  /// The 1 dp line between a card's rows or cells.
  static const Color hairline = AppColors.hairline;

  /// The chevron at the end of a list row: decoration inside a labeled row.
  static const Color chevron = AppColors.chevron;

  /// A pressed row in a card. The mockups don't draw it, so it reuses the
  /// selected tab's fill.
  static const Color rowPressed = AppColors.tabPill;

  /// The secondary button's fill and its 1 dp edge.
  static const Color secondaryFill = AppColors.secondaryFill;
  static const Color secondaryEdge = AppColors.secondaryEdge;

  /// The Switch movie sheet's body text, and the scrim behind the sheet.
  static const Color sheetBody = AppColors.sheetBody;
  static const Color scrim = AppColors.scrim;

  /// Ready's instruction: the same color as the sheet body.
  static const Color instruction = AppColors.sheetBody;

  /// About's body text.
  static const Color aboutBody = AppColors.aboutBody;

  /// The Material bottom sheet's own fill: none, so only the raised surface
  /// floating inside it draws.
  static const Color sheetFill = Colors.transparent;

  /// The primary button's own fill: none, so its press overlay paints over
  /// the gradient of the raised surface beneath it.
  static const Color raisedButtonFill = Colors.transparent;
}
