import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

const _textTheme = AppTypography.textTheme;

void main() {
  test('AC-4: the text theme maps the spec roles onto Material slots', () {
    void expectRole(TextStyle? style, double size, FontWeight weight) {
      expect(style?.fontSize, size);
      expect(style?.fontWeight, weight);
      expect(style?.color, isNull, reason: 'colors come from the scheme');
    }

    expectRole(_textTheme.displaySmall, 28, FontWeight.w700);
    expectRole(_textTheme.headlineSmall, 24, FontWeight.w700);
    expectRole(_textTheme.titleLarge, 18, FontWeight.w600);
    expectRole(_textTheme.bodyLarge, 16, FontWeight.w400);
    expectRole(_textTheme.labelLarge, 13, FontWeight.w500);
    expect(_textTheme.displaySmall?.letterSpacing, 1.5);
    expect(_textTheme.labelLarge?.letterSpacing, 1.2);
  });

  test('#199 AC-14: the display roles use the bundled family', () {
    final displayRoles = {
      'displaySmall': _textTheme.displaySmall,
      'headlineLarge': _textTheme.headlineLarge,
      'headlineSmall': _textTheme.headlineSmall,
      'titleMedium': _textTheme.titleMedium,
      'countdown': AppTypography.countdown,
      'countdownCompact': AppTypography.countdownCompact,
    };

    displayRoles.forEach((role, style) {
      expect(style?.fontFamily, AppTypography.displayFamily, reason: role);
    });
  });

  test('#199 AC-14: the new display roles have their sizes', () {
    expect(_textTheme.headlineLarge?.fontSize, 32);
    expect(_textTheme.headlineLarge?.fontWeight, FontWeight.w700);
    expect(_textTheme.titleMedium?.fontSize, 20);
    expect(_textTheme.titleMedium?.fontWeight, FontWeight.w700);
    const compact = AppTypography.countdownCompact;
    expect(compact.fontSize, _textTheme.titleLarge?.fontSize);
    expect(compact.fontWeight, _textTheme.titleLarge?.fontWeight);
    expect(compact.fontFeatures, [const FontFeature.tabularFigures()]);
  });

  test('#199 AC-15: running text stays on the system font', () {
    final theme = AppTheme.build();
    final systemRoles = {
      'label': AppTypography.label(theme),
      'muted': AppTypography.muted(theme),
      'titleLarge': theme.textTheme.titleLarge,
      'body': theme.textTheme.bodyLarge,
    };

    systemRoles.forEach((role, style) {
      expect(
        style?.fontFamily,
        isNot(AppTypography.displayFamily),
        reason: role,
      );
    });
  });

  test('#199: the section heading is titleMedium in onSurface', () {
    final theme = AppTheme.build();

    final style = AppTypography.sectionHeading(theme);

    expect(style.fontFamily, AppTypography.displayFamily);
    expect(style.fontSize, theme.textTheme.titleMedium?.fontSize);
    expect(style.color, theme.colorScheme.onSurface);
  });

  test('#105: the countdown is 72/w600 with tabular figures', () {
    const style = AppTypography.countdown;

    expect(style.fontSize, 72);
    expect(style.fontWeight, FontWeight.w600);
    expect(style.fontFeatures, [const FontFeature.tabularFigures()]);
    expect(style.color, isNull, reason: 'the hero picks the color');
  });

  test('the label style is labelLarge in onSurfaceVariant', () {
    final theme = AppTheme.build();

    final style = AppTypography.label(theme);

    expect(style.fontSize, theme.textTheme.labelLarge?.fontSize);
    expect(style.letterSpacing, theme.textTheme.labelLarge?.letterSpacing);
    expect(style.color, theme.colorScheme.onSurfaceVariant);
  });

  test('the muted style is bodyLarge in onSurfaceVariant', () {
    final theme = AppTheme.build();

    final style = AppTypography.muted(theme);

    expect(style.fontSize, theme.textTheme.bodyLarge?.fontSize);
    expect(style.fontWeight, theme.textTheme.bodyLarge?.fontWeight);
    expect(style.color, theme.colorScheme.onSurfaceVariant);
  });
}
