import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

final _scheme = AppLook.standard.colorScheme;

/// The tech plan's role-to-palette mapping.
final _mapping = <String, (Color, Color)>{
  'primary': (_scheme.primary, AppColors.accentFill),
  'onPrimary': (_scheme.onPrimary, AppColors.textPrimary),
  'secondary': (_scheme.secondary, AppColors.accent),
  'onSecondary': (_scheme.onSecondary, AppColors.background),
  'tertiary': (_scheme.tertiary, AppColors.nameAccent),
  'onTertiary': (_scheme.onTertiary, AppColors.background),
  'error': (_scheme.error, AppColors.error),
  'onError': (_scheme.onError, AppColors.background),
  'surface': (_scheme.surface, AppColors.background),
  'surfaceContainerLowest': (
    _scheme.surfaceContainerLowest,
    AppColors.background,
  ),
  'surfaceContainerLow': (_scheme.surfaceContainerLow, AppColors.surface),
  'surfaceContainer': (_scheme.surfaceContainer, AppColors.surface),
  'surfaceContainerHigh': (_scheme.surfaceContainerHigh, AppColors.surface),
  'surfaceContainerHighest': (
    _scheme.surfaceContainerHighest,
    AppColors.surfaceHigh,
  ),
  'onSurface': (_scheme.onSurface, AppColors.textPrimary),
  'onSurfaceVariant': (_scheme.onSurfaceVariant, AppColors.textMuted),
  'outline': (_scheme.outline, AppColors.outline),
  'outlineVariant': (_scheme.outlineVariant, AppColors.outline),
};

/// Roles the plan leaves to the [ColorScheme] constructor's fallbacks.
final _unmappedRoles = <String, Color>{
  'primaryContainer': _scheme.primaryContainer,
  'onPrimaryContainer': _scheme.onPrimaryContainer,
  'secondaryContainer': _scheme.secondaryContainer,
  'onSecondaryContainer': _scheme.onSecondaryContainer,
  'tertiaryContainer': _scheme.tertiaryContainer,
  'onTertiaryContainer': _scheme.onTertiaryContainer,
  'errorContainer': _scheme.errorContainer,
  'onErrorContainer': _scheme.onErrorContainer,
  'surfaceDim': _scheme.surfaceDim,
  'surfaceBright': _scheme.surfaceBright,
  'inverseSurface': _scheme.inverseSurface,
  'onInverseSurface': _scheme.onInverseSurface,
  'inversePrimary': _scheme.inversePrimary,
};

final _palette = {
  AppColors.background,
  AppColors.surface,
  AppColors.surfaceHigh,
  AppColors.outline,
  AppColors.accentFill,
  AppColors.accent,
  AppColors.nameAccent,
  AppColors.textPrimary,
  AppColors.textMuted,
  AppColors.error,
};

void main() {
  test('AC-2, #199 AC-3: every mapped role holds its AppColors value', () {
    expect(_scheme.brightness, Brightness.dark);
    _mapping.forEach((role, pair) {
      expect(pair.$1, pair.$2, reason: role);
    });
  });

  test('AC-2 and E-4: surfaceTint and shadow are fully transparent', () {
    expect(_scheme.surfaceTint.a, 0);
    expect(_scheme.shadow.a, 0);
  });

  test('E-1: no unmapped role falls back to a color outside the palette', () {
    _unmappedRoles.forEach((role, color) {
      expect(_palette, contains(color), reason: role);
    });
  });

  test('AC-3: AppTheme uses Material 3, the scheme and the text theme', () {
    final theme = AppTheme.build();
    final text = theme.textTheme;
    final expected = AppTypography.textTheme;

    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme, _scheme);
    expect(text.displaySmall?.fontSize, expected.displaySmall?.fontSize);
    expect(text.headlineSmall?.fontWeight, expected.headlineSmall?.fontWeight);
    expect(text.titleLarge?.fontSize, expected.titleLarge?.fontSize);
    expect(text.bodyLarge?.fontSize, expected.bodyLarge?.fontSize);
    expect(text.labelLarge?.letterSpacing, expected.labelLarge?.letterSpacing);
    expect(text.bodyLarge?.color, _scheme.onSurface);
  });
}
