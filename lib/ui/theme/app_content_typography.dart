import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// The system-font text on the redesigned screens and their cards and
/// buttons, from the redesign's exact values. Sizes, weights and line heights
/// only: each widget adds its color from the `ColorScheme`. Where the mockup
/// sets no line height, `height` is its rendered line box over the font size,
/// so none inherits Material's 1.43.
abstract final class AppContentTypography {
  /// A movie's detail lines under its title in `ScreenHeader`.
  static const TextStyle detailLine = TextStyle(
    fontSize: 16,
    height: 1.45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// A Movies row's title and its "year · N jump scares" detail.
  static const TextStyle rowTitle = TextStyle(
    fontSize: 17,
    height: 20 / 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  static const TextStyle rowDetail = TextStyle(
    fontSize: 15,
    height: 18 / 15,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// A loading, error or empty state's title, in the display font, whose own
  /// line box is 1.2 of its size, and its detail.
  static const TextStyle statusTitle = TextStyle(
    fontFamily: AppTypography.displayFamily,
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const TextStyle statusDetail = TextStyle(
    fontSize: 17,
    height: 20 / 17,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// The primary and secondary buttons' labels.
  static const TextStyle button = TextStyle(
    fontSize: 18,
    height: 21 / 18,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  /// [button] on the theme's body text. A button's `textStyle` replaces the
  /// ambient text style instead of merging with it, so without the body
  /// style the label would lose the platform's system font.
  static TextStyle buttonLabel(ThemeData theme) =>
      theme.textTheme.bodyLarge!.merge(button);
}
