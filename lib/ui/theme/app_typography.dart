import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/display_axes.dart';

/// Text style tokens: the design's type roles mapped onto Material 3 slots.
/// Sizes, weights and families only, because [ThemeData] merges in the
/// scheme's text colors. Upper-casing `label` text is the widget's job,
/// since [TextStyle] can't transform case.
abstract final class AppTypography {
  /// The bundled display font. Must match the `family:` in `pubspec.yaml`,
  /// or Flutter silently falls back to the system font.
  static const String displayFamily = 'BricolageGrotesque';

  static final TextTheme textTheme = TextTheme(
    displaySmall: _display(
      36,
      FontWeight.w700,
      letterSpacing: -0.8,
      height: 1.1,
    ),
    headlineLarge: _display(
      32,
      FontWeight.w700,
      letterSpacing: -0.8,
      height: 34 / 32,
    ),
    headlineSmall: _display(24, FontWeight.w700),
    titleLarge: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    titleMedium: _display(
      22,
      FontWeight.w600,
      letterSpacing: -0.3,
      height: _displayLineBox,
    ),
    bodyLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
    labelLarge: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.2,
    ),
  );

  /// The display font's own line box over its size: the browser's `normal`
  /// line height, for display text the mockups give no line height.
  static const double _displayLineBox = 1.2;

  /// Tabular figures keep every digit the same width, so the countdown
  /// doesn't jitter as it ticks.
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static final TextStyle countdown = _countdownAt(100);

  /// [countdown] from an hour up: `h:mm:ss` is about a third wider than
  /// `mm:ss`, so it's smaller to fit inside the timer ring unscaled.
  static final TextStyle countdownLong = _countdownAt(80);

  /// The now-playing bar's time, with tabular figures like [countdown].
  static final TextStyle countdownCompact = _display(
    26,
    FontWeight.w700,
    letterSpacing: 0,
    fontFeatures: _tabular,
  );

  /// A tab screen's title, such as "Settings".
  static final TextStyle tabTitle = _display(
    40,
    FontWeight.w700,
    letterSpacing: -1,
    height: 1.05,
  );

  /// A loading, error or empty state's title.
  static final TextStyle statusTitle = _display(
    24,
    FontWeight.w600,
    letterSpacing: 0,
    height: _displayLineBox,
  );

  /// A stats cell's number on Movie.
  static final TextStyle statNumber = _display(
    32,
    FontWeight.w700,
    letterSpacing: 0,
    height: 1.1,
  );

  /// The Switch movie sheet's heading.
  static final TextStyle sheetHeading = _display(
    25,
    FontWeight.w700,
    letterSpacing: -0.4,
    height: _displayLineBox,
  );

  /// From this text scale, layouts switch to their compact large-text variant.
  static const double largeTextScale = 1.5;

  /// Secondary body text: hints, labels and descriptions.
  static TextStyle muted(ThemeData theme) => theme.textTheme.bodyLarge!
      .copyWith(color: theme.colorScheme.onSurfaceVariant);

  /// The `label` role: small muted text, upper-cased by the widget.
  static TextStyle label(ThemeData theme) => theme.textTheme.labelLarge!
      .copyWith(color: theme.colorScheme.onSurfaceVariant);

  /// A section heading above a group of content, in sentence case.
  static TextStyle sectionHeading(ThemeData theme) =>
      theme.textTheme.titleMedium!.copyWith(color: theme.colorScheme.onSurface);

  static TextStyle _countdownAt(double fontSize) => _display(
    fontSize,
    FontWeight.w700,
    letterSpacing: -1,
    height: 1.12,
    fontFeatures: _tabular,
  );

  /// Every display style is built here, so its variable-font axes come from
  /// the same size and weight and can't go stale.
  static TextStyle _display(
    double fontSize,
    FontWeight fontWeight, {
    double? letterSpacing,
    double? height,
    List<FontFeature>? fontFeatures,
  }) => TextStyle(
    fontFamily: displayFamily,
    fontSize: fontSize,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    height: height,
    fontFeatures: fontFeatures,
    fontVariations: DisplayAxes.of(fontSize: fontSize, fontWeight: fontWeight),
  );
}
