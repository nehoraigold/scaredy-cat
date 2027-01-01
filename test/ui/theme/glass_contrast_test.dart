import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import 'contrast_ratio.dart';
import 'glass_backdrops.dart';

final _scheme = AppLook.standard.colorScheme;
const _minimum = 4.5;

/// The owner's exception for the imminent now-playing time only: it keeps the
/// mockup's red and glass and scores 3.65:1, so this floor stops it getting
/// worse. It's large text (26 dp bold), above WCAG's 3:1 for that.
const _imminentTimeMinimum = 3.6;

/// Every foreground drawn on each tint, with the contrast it needs: the tab
/// labels and glyphs, the white glyphs and search text, the search hint, and
/// the now-playing bar's title, time, label, finished check and imminent
/// time.
final _foregrounds = <GlassTint, Map<String, (Color, double)>>{
  GlassTint.plain: {
    'tabSelected': (AppLook.standard.glass.tabSelected, _minimum),
    'tabUnselected': (AppLook.standard.glass.tabUnselected, _minimum),
    'onSurface': (_scheme.onSurface, _minimum),
    'hint (onSurfaceVariant)': (_scheme.onSurfaceVariant, _minimum),
    // #266 AC-50: the refresh failure notice's glyph and words.
    'refresh notice (error)': (_scheme.error, _minimum),
  },
  GlassTint.accent: {
    'onSurface': (_scheme.onSurface, _minimum),
    'onAccentMuted': (AppLook.standard.glass.onAccentMuted, _minimum),
    'secondary': (_scheme.secondary, _minimum),
    'imminent time (error)': (_scheme.error, _imminentTimeMinimum),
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
      for (final stop in tint.gradientIn(AppLook.standard).colors) {
        expect(stop.a, inExclusiveRange(0, 1));
      }
      for (final stop in tint.solidGradientIn(AppLook.standard).colors) {
        expect(stop.a, 1);
      }
    }
  });
}
