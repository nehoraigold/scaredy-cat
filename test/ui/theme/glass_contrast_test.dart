import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_tint.dart';
import 'package:scaredy_cat/ui/theme/app_color_scheme.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';

import 'contrast_ratio.dart';
import 'glass_backdrops.dart';

const _scheme = AppColorScheme.dark;
const _minimum = 4.5;

/// WCAG's minimum for large text (bold 14 pt and up), which the 26 dp bold
/// now-playing time is.
const _largeTextMinimum = 3.0;

/// Every foreground drawn on each tint, with the contrast it needs: the tab
/// labels and glyphs, the white glyphs and search text, the search hint, and
/// the now-playing bar's title, time, label, finished check and imminent
/// time.
final _foregrounds = <GlassTint, Map<String, (Color, double)>>{
  GlassTint.plain: {
    'tabSelected': (AppGlassColors.tabSelected, _minimum),
    'tabUnselected': (AppGlassColors.tabUnselected, _minimum),
    'onSurface': (_scheme.onSurface, _minimum),
    'hint (onSurfaceVariant)': (_scheme.onSurfaceVariant, _minimum),
  },
  GlassTint.accent: {
    'onSurface': (_scheme.onSurface, _minimum),
    'onAccentMuted': (AppGlassColors.onAccentMuted, _minimum),
    'secondary': (_scheme.secondary, _minimum),
    'imminent time (error)': (_scheme.error, _largeTextMinimum),
  },
};

void main() {
  test('AC-33: text on every glass tint keeps its contrast over the '
      'brightest blurred content a tab can put behind it', () {
    for (final tint in GlassTint.values) {
      final backdrops = glassBackdropsOf(tint);
      expect(backdrops, hasLength(4), reason: '$tint');
      for (final MapEntry(key: name, value: (color, minimum))
          in _foregrounds[tint]!.entries) {
        for (final backdrop in backdrops) {
          final ratio = contrastRatio(color, backdrop);
          expect(
            ratio,
            greaterThanOrEqualTo(minimum),
            reason: '$name on $tint is ${ratio.toStringAsFixed(2)}:1',
          );
        }
      }
    }
  });

  test('AC-33: the check fails if brighter content got behind the glass', () {
    final brighter = Color.lerp(
      brightestBlurredContent,
      _scheme.onSurface,
      0.7,
    )!;
    for (final tint in GlassTint.values) {
      final translucent = glassBackdropsOf(tint, content: brighter).first;

      expect(
        contrastRatio(_scheme.onSurface, translucent),
        lessThan(_minimum),
        reason: '$tint',
      );
    }
  });

  test('AC-33: the translucent tints are see-through, the solid ones not', () {
    for (final tint in GlassTint.values) {
      for (final stop in tint.gradient.colors) {
        expect(stop.a, inExclusiveRange(0, 1));
      }
      for (final stop in tint.solidGradient.colors) {
        expect(stop.a, 1);
      }
    }
  });
}
