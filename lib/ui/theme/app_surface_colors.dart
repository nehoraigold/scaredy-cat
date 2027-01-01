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

  /// The tile behind a Settings menu row's glyph.
  static const Color glyphTile = AppColors.glyphTile;

  /// The fill of a content label's tag. The label itself is `secondary`.
  static const Color contentLabelFill = AppColors.glyphTile;

  /// The secondary button's fill and its 1 dp edge.
  static const Color secondaryFill = AppColors.secondaryFill;
  static const Color secondaryEdge = AppColors.secondaryEdge;

  /// The Switch movie sheet's body text, and the scrim behind the sheet.
  static const Color sheetBody = AppColors.sheetBody;
  static const Color scrim = AppColors.scrim;

  /// The warning test's instruction: the same color as the sheet body.
  static const Color instruction = AppColors.sheetBody;

  /// A `ChoiceSelector`'s track, the edge just inside it, and the label of
  /// an option that isn't selected. The selected label is `onPrimary`, on
  /// the `primary` pill.
  static const Color selectorTrack = AppColors.selectorTrack;
  static const Color selectorEdge = AppColors.cardHighlight;
  static const Color selectorLabel = AppColors.sheetBody;

  /// About's body text.
  static const Color aboutBody = AppColors.aboutBody;

  /// The next jump scare's description on the timer: the same color as
  /// About's body text.
  static const Color scareDescription = AppColors.aboutBody;

  /// The warning test's secondary lines and help text, the same color as
  /// the sheet body, and the badge behind a step's number. The number is
  /// `secondary`.
  static const Color testDetail = AppColors.sheetBody;
  static const Color stepBadge = AppColors.stepBadge;

  /// The Material bottom sheet's own fill: none, so only the raised surface
  /// floating inside it draws.
  static const Color sheetFill = Colors.transparent;

  /// The primary button's own fill: none, so its pressed fill paints over
  /// the gradient of the raised surface beneath it.
  static const Color raisedButtonFill = Colors.transparent;

  /// Material's own ink highlight and pressed overlay: none, because
  /// `PressedFill` draws every pressed state.
  static const Color noInkHighlight = Colors.transparent;

  /// The pressed fills of the primary and secondary buttons: their white
  /// label color at 10%, the pressed overlay Material painted before.
  static const Color primaryPressed = AppColors.buttonPressed;
  static const Color secondaryPressed = AppColors.buttonPressed;
}
