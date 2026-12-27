import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_tint.dart';
import 'package:scaredy_cat/ui/theme/app_color_scheme.dart';

import 'contrast_ratio.dart';
import 'glass_backdrops.dart';

const _scheme = AppColorScheme.dark;
const _minimum = 4.5;

/// Every foreground drawn on each tint: the tab bar's selected and unselected
/// tabs, the search field's text, hint and icon, the round buttons' icons,
/// and the now-playing bar's title, time, label and imminent time.
final _foregrounds = <GlassTint, Map<String, Color>>{
  GlassTint.plain: {
    'secondary': _scheme.secondary,
    'onSurfaceVariant': _scheme.onSurfaceVariant,
    'onSurface': _scheme.onSurface,
  },
  GlassTint.accent: {
    'onSurface': _scheme.onSurface,
    'onSurfaceVariant': _scheme.onSurfaceVariant,
    'secondary': _scheme.secondary,
    'error': _scheme.error,
  },
};

void main() {
  test('AC-33: text on every glass tint keeps 4.5:1, even over white', () {
    for (final tint in GlassTint.values) {
      final backdrops = glassBackdropsOf(tint);
      expect(backdrops, hasLength(4), reason: '$tint');
      for (final MapEntry(key: name, value: color)
          in _foregrounds[tint]!.entries) {
        for (final backdrop in backdrops) {
          final ratio = contrastRatio(color, backdrop);
          expect(
            ratio,
            greaterThanOrEqualTo(_minimum),
            reason: '$name on $tint is ${ratio.toStringAsFixed(2)}:1',
          );
        }
      }
    }
  });

  test('AC-33: the check fails if a tint gets more see-through', () {
    for (final tint in GlassTint.values) {
      final (translucent, _) = glassGradients[tint]!;
      final thinner = translucent.colors.first.withValues(alpha: 0.6);
      final backdrop = Color.alphaBlend(thinner, worstBackdrop);

      expect(
        contrastRatio(_scheme.onSurface, backdrop),
        lessThan(_minimum),
        reason: '$tint',
      );
    }
  });

  test('AC-33: the translucent tints are see-through, the solid ones not', () {
    for (final (translucent, solid) in glassGradients.values) {
      for (final stop in translucent.colors) {
        expect(stop.a, inExclusiveRange(0, 1));
      }
      for (final stop in solid.colors) {
        expect(stop.a, 1);
      }
    }
  });
}
