import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';
import 'package:scaredy_cat/ui/theme/app_timer_typography.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

final _textTheme = AppTypography.textTheme;

void main() {
  test('AC-4: the text theme maps the spec roles onto Material slots', () {
    void expectRole(TextStyle? style, double size, FontWeight weight) {
      expect(style?.fontSize, size);
      expect(style?.fontWeight, weight);
      expect(style?.color, isNull, reason: 'colors come from the scheme');
    }

    expectRole(_textTheme.displaySmall, 36, FontWeight.w700);
    expectRole(_textTheme.headlineSmall, 24, FontWeight.w700);
    expectRole(_textTheme.titleLarge, 18, FontWeight.w600);
    expectRole(_textTheme.bodyLarge, 16, FontWeight.w400);
    expectRole(_textTheme.labelLarge, 13, FontWeight.w500);
    expect(_textTheme.labelLarge?.letterSpacing, 1.2);
  });

  test('#217 AC-5: the app name, screen title and section heading slots '
      'are the mockup type', () {
    final displaySmall = _textTheme.displaySmall!;
    expect(displaySmall.fontSize, 36);
    expect(displaySmall.fontWeight, FontWeight.w700);
    expect(displaySmall.letterSpacing, -0.8);
    expect(displaySmall.height, 1.1);
    final headlineLarge = _textTheme.headlineLarge!;
    expect(headlineLarge.fontSize, 32);
    expect(headlineLarge.fontWeight, FontWeight.w700);
    expect(headlineLarge.letterSpacing, -0.8);
    expect(headlineLarge.height! * 32, closeTo(34, 1e-9));
    final titleMedium = _textTheme.titleMedium!;
    expect(titleMedium.fontSize, 22);
    expect(titleMedium.fontWeight, FontWeight.w600);
    expect(titleMedium.letterSpacing, -0.3);
  });

  test('#217 AC-5: headlineSmall, titleLarge and labelLarge are unchanged', () {
    expect(
      _textTheme.headlineSmall,
      const TextStyle(
        fontFamily: AppTypography.displayFamily,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        fontVariations: [
          FontVariation.opticalSize(24),
          FontVariation.weight(700),
        ],
      ),
    );
    expect(
      _textTheme.titleLarge,
      const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    );
    expect(
      _textTheme.labelLarge,
      const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
      ),
    );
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
    final compact = AppTypography.countdownCompact;
    expect(compact.fontSize, 26);
    expect(compact.fontWeight, FontWeight.w700);
    expect(compact.letterSpacing, 0);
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

  test('#202 AC-15, AC-23, #245 AC-5: the countdown is 100/w700, h:mm:ss is '
      '80, both at -1 spacing, 1.12 high, with tabular figures', () {
    for (final (style, size) in [
      (AppTypography.countdown, 100.0),
      (AppTypography.countdownLong, 80.0),
    ]) {
      expect(style.fontFamily, AppTypography.displayFamily);
      expect(style.fontSize, size);
      expect(style.fontWeight, FontWeight.w700);
      expect(style.letterSpacing, -1);
      expect(style.height, 1.12);
      expect(style.fontFeatures, [const FontFeature.tabularFigures()]);
      expect(style.color, isNull, reason: 'the hero picks the color');
    }
  });

  test('#202 AC-15, AC-31: the timer label, elapsed and adjust labels', () {
    const label = AppTimerTypography.timerLabel;
    expect((label.fontSize, label.fontWeight), (18, FontWeight.w400));
    expect(label.height, 21 / 18);
    const elapsed = AppTimerTypography.elapsed;
    expect((elapsed.fontSize, elapsed.fontWeight), (17, FontWeight.w400));
    expect(elapsed.height, 20 / 17);
    const adjust = AppContentTypography.adjustLabel;
    expect((adjust.fontSize, adjust.fontWeight), (17, FontWeight.w600));
    expect(adjust.height, 20 / 17);
    for (final style in [label, elapsed, adjust]) {
      expect(style.fontFamily, isNull, reason: 'the system font');
      expect(style.color, isNull);
    }
  });

  test('#108: the scare description under the ring is 16/w400, 1.4 high', () {
    const description = AppTimerTypography.scareDescription;
    expect(
      (description.fontSize, description.fontWeight, description.height),
      (16, FontWeight.w400, 1.4),
    );
    expect(description.letterSpacing, 0);
    expect(description.fontFamily, isNull, reason: 'the system font');
    expect(AppSurfaceColors.scareDescription, const Color(0xFFE6DDF0));
    expect(AppSizes.timerScareIcon, 32);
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
