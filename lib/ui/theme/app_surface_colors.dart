import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_palette.dart';

/// The colors drawn on the raised surfaces (cards and buttons) that have no
/// `ColorScheme` role, from the redesign's exact values. Text on them uses
/// `onSurface` and `onSurfaceVariant`.
final class AppSurfaceColors {
  const AppSurfaceColors(this._palette);

  final AppPalette _palette;

  /// The 1 dp line between a card's rows or cells.
  Color get hairline => _palette.hairline;

  /// The chevron at the end of a list row: decoration inside a labeled row.
  Color get chevron => _palette.chevron;

  /// A pressed row in a card. The mockups don't draw it, so it reuses the
  /// selected tab's fill.
  Color get rowPressed => _palette.tabPill;

  /// The tile behind a Settings menu row's glyph.
  Color get glyphTile => _palette.glyphTile;

  /// The fill of a content label's tag. The label itself is `secondary`.
  Color get contentLabelFill => _palette.glyphTile;

  /// The secondary button's fill and its 1 dp edge.
  Color get secondaryFill => _palette.secondaryFill;
  Color get secondaryEdge => _palette.secondaryEdge;

  /// The Switch movie sheet's body text, and the scrim behind the sheet.
  Color get sheetBody => _palette.sheetBody;
  Color get scrim => _palette.scrim;

  /// The warning test's instruction: the same color as the sheet body.
  Color get instruction => _palette.sheetBody;

  /// A `ChoiceSelector`'s track, the edge just inside it, and the label of
  /// an option that isn't selected. The selected label is `onPrimary`, on
  /// the `primary` pill.
  Color get selectorTrack => _palette.selectorTrack;
  Color get selectorEdge => _palette.cardHighlight;
  Color get selectorLabel => _palette.sheetBody;

  /// About's body text.
  Color get aboutBody => _palette.aboutBody;

  /// The next jump scare's description on the timer: the same color as
  /// About's body text.
  Color get scareDescription => _palette.aboutBody;

  /// The warning test's secondary lines and help text, the same color as
  /// the sheet body, and the badge behind a step's number. The number is
  /// `secondary`.
  Color get testDetail => _palette.sheetBody;
  Color get stepBadge => _palette.stepBadge;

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
  Color get primaryPressed => _palette.buttonPressed;
  Color get secondaryPressed => _palette.buttonPressed;
}
