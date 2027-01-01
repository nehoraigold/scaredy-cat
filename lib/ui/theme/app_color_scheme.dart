import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_palette.dart';

/// A look's [ColorScheme], built role by role from its [AppPalette] and
/// never seeded, so no Material default drifts to a seed-derived color.
///
/// `primary` is the violet fill behind white text. Accent text and icons
/// use `secondary`, because violet text on near-black misses 4.5:1.
abstract final class AppColorScheme {
  /// No elevation tint and no Material shadows: depth comes from surface
  /// steps, and the one floating surface uses `AppElevation`.
  static const Color _none = Color(0x00000000);

  static ColorScheme from(AppPalette palette) => ColorScheme(
    brightness: Brightness.dark,
    primary: palette.accentFill,
    onPrimary: palette.textPrimary,
    secondary: palette.accent,
    onSecondary: palette.background,
    tertiary: palette.nameAccent,
    onTertiary: palette.background,
    error: palette.error,
    onError: palette.background,
    surface: palette.background,
    surfaceContainerLowest: palette.background,
    surfaceContainerLow: palette.surface,
    surfaceContainer: palette.surface,
    surfaceContainerHigh: palette.surface,
    surfaceContainerHighest: palette.surfaceHigh,
    onSurface: palette.textPrimary,
    onSurfaceVariant: palette.textMuted,
    outline: palette.outline,
    outlineVariant: palette.outline,
    surfaceTint: _none,
    shadow: _none,
  );
}
