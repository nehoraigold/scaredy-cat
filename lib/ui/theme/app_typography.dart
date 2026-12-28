import 'package:material_ui/material_ui.dart';

/// Text style tokens: the design's type roles mapped onto Material 3 slots.
/// Sizes, weights and families only, because [ThemeData] merges in the
/// scheme's text colors. Upper-casing `label` text is the widget's job,
/// since [TextStyle] can't transform case.
abstract final class AppTypography {
  /// The bundled display font. Must match the `family:` in `pubspec.yaml`,
  /// or Flutter silently falls back to the system font.
  static const String displayFamily = 'BricolageGrotesque';

  static const TextTheme textTheme = TextTheme(
    displaySmall: TextStyle(
      fontFamily: displayFamily,
      fontSize: 36,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      height: 1.1,
    ),
    headlineLarge: TextStyle(
      fontFamily: displayFamily,
      fontSize: 32,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      height: 34 / 32,
    ),
    headlineSmall: TextStyle(
      fontFamily: displayFamily,
      fontSize: 24,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(fontSize: _titleSize, fontWeight: _titleWeight),
    titleMedium: TextStyle(
      fontFamily: displayFamily,
      fontSize: 22,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
      height: _displayLineBox,
    ),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.2,
    ),
  );

  /// The display font's own line box over its size: the browser's `normal`
  /// line height, for display text the mockups give no line height.
  static const double _displayLineBox = 1.2;

  static const double _titleSize = 18;
  static const FontWeight _titleWeight = FontWeight.w600;

  /// Tabular figures keep every digit the same width, so the countdown
  /// doesn't jitter as it ticks.
  static const TextStyle countdown = TextStyle(
    fontFamily: displayFamily,
    fontSize: 100,
    fontWeight: FontWeight.w700,
    letterSpacing: -1,
    height: 1.12,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// [countdown] from an hour up: `h:mm:ss` is about a third wider than
  /// `mm:ss`, so it's smaller to fit inside the timer ring unscaled.
  static const TextStyle countdownLong = TextStyle(
    fontFamily: displayFamily,
    fontSize: 80,
    fontWeight: FontWeight.w700,
    letterSpacing: -1,
    height: 1.12,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The now-playing bar's time, with tabular figures like [countdown].
  static const TextStyle countdownCompact = TextStyle(
    fontFamily: displayFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// A loading, error or empty state's title.
  static const TextStyle statusTitle = TextStyle(
    fontFamily: displayFamily,
    fontSize: 24,
    height: _displayLineBox,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );

  /// A stats cell's number on Movie.
  static const TextStyle statNumber = TextStyle(
    fontFamily: displayFamily,
    fontSize: 32,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  /// The Switch movie sheet's heading.
  static const TextStyle sheetHeading = TextStyle(
    fontFamily: displayFamily,
    fontSize: 25,
    height: _displayLineBox,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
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
}
