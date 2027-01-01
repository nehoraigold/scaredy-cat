import 'package:material_ui/material_ui.dart';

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

  /// A movie's description, in its Summary card.
  static const TextStyle movieDescription = detailLine;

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

  /// A Settings row's title and its help text.
  static const TextStyle settingTitle = TextStyle(
    fontSize: 17,
    height: 20 / 17,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const TextStyle settingHelp = rowDetail;

  /// An option's label in a `ChoiceSelector`, such as "Auto".
  static final selectorLabel = rowDetail.copyWith(fontWeight: FontWeight.w600);

  /// A content label's tag, such as "gore".
  static final contentLabel = rowDetail.copyWith(fontWeight: FontWeight.w600);

  /// A jump scare's type, in its row and in the timer, and the time after it
  /// in its row.
  static const TextStyle scareLead = TextStyle(
    fontSize: 18,
    height: 21 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  static const TextStyle scareMeta = TextStyle(
    fontSize: 16,
    height: 19 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The label under a stats cell's number on Movie: the same type as a
  /// row's detail.
  static const TextStyle statLabel = rowDetail;

  /// The hint under Watch Movie.
  static const TextStyle hint = TextStyle(
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// The Switch movie sheet's body.
  static const TextStyle sheetBody = TextStyle(
    fontSize: 17,
    height: 1.45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// A loading, error or empty state's detail, under
  /// `AppTypography.statusTitle`.
  static const TextStyle statusDetail = TextStyle(
    fontSize: 17,
    height: 20 / 17,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// The label on a glass capsule: the timer menu's "End movie".
  static const TextStyle capsuleLabel = TextStyle(
    fontSize: 17,
    height: 20 / 17,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  /// The primary button's label, and the regular secondary button's.
  static const TextStyle button = TextStyle(
    fontSize: 18,
    height: 21 / 18,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  /// The smaller secondary buttons' labels: the actions in a status card.
  static const TextStyle secondaryButton = TextStyle(
    fontSize: 17,
    height: 20 / 17,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  /// A text-weight action's label, such as "Not now".
  static final textAction = scareMeta.copyWith(fontWeight: FontWeight.w600);

  /// The warning test's instruction under its header: the same type as
  /// [sheetBody].
  static const TextStyle instruction = sheetBody;

  /// A status card's message.
  static const TextStyle statusMessage = TextStyle(
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// [style] on the theme's body text. A button's `textStyle` replaces the
  /// ambient text style instead of merging with it, so without the body
  /// style the label would lose the platform's system font.
  static TextStyle buttonLabel(ThemeData theme, [TextStyle style = button]) =>
      theme.textTheme.bodyLarge!.merge(style);
}
