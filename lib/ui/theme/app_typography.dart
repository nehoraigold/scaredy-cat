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
      fontSize: 28,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.5,
    ),
    headlineLarge: TextStyle(
      fontFamily: displayFamily,
      fontSize: 32,
      fontWeight: FontWeight.w700,
    ),
    headlineSmall: TextStyle(
      fontFamily: displayFamily,
      fontSize: 24,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(fontSize: _titleSize, fontWeight: _titleWeight),
    titleMedium: TextStyle(
      fontFamily: displayFamily,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.2,
    ),
    labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    bodySmall: TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
  );

  static const double _titleSize = 18;
  static const FontWeight _titleWeight = FontWeight.w600;

  /// Tabular figures keep every digit the same width, so the countdown
  /// doesn't jitter as it ticks.
  static const TextStyle countdown = TextStyle(
    fontFamily: displayFamily,
    fontSize: 72,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The now-playing bar's time: `title` size and weight in the display
  /// font, with tabular figures like [countdown].
  static const TextStyle countdownCompact = TextStyle(
    fontFamily: displayFamily,
    fontSize: _titleSize,
    fontWeight: _titleWeight,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// From this text scale, layouts switch to their compact large-text variant.
  static const double largeTextScale = 1.5;

  /// Secondary body text: hints, labels and descriptions.
  static TextStyle muted(ThemeData theme) => theme.textTheme.bodyLarge!
      .copyWith(color: theme.colorScheme.onSurfaceVariant);

  /// The `label` role: small muted text, upper-cased by the widget.
  static TextStyle label(ThemeData theme) => theme.textTheme.labelLarge!
      .copyWith(color: theme.colorScheme.onSurfaceVariant);

  /// Small muted text in sentence case, such as the now-playing bar's label.
  static TextStyle caption(ThemeData theme) => theme.textTheme.bodySmall!
      .copyWith(color: theme.colorScheme.onSurfaceVariant);

  /// A section heading above a group of content, in sentence case.
  static TextStyle sectionHeading(ThemeData theme) =>
      theme.textTheme.titleMedium!.copyWith(color: theme.colorScheme.onSurface);
}
