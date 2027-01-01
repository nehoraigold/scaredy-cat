import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/search_transition.dart';

/// Progress at every boundary of the design's fade ranges, and inside each,
/// with the opacity of the close glyph, the field, its text, and the tab bar
/// and now-playing bar.
const _fades = [
  (0.0, 0.0, 0.0, 0.0, 1.0),
  (0.1, 0.0, 0.4, 0.0, 0.875),
  (0.15, 0.0, 0.6, 0.0, 0.8125),
  (0.2, 1 / 9, 0.8, 0.0, 0.75),
  (0.25, 2 / 9, 1.0, 0.0, 0.6875),
  (0.375, 0.5, 1.0, 0.0, 0.53125),
  (0.5, 7 / 9, 1.0, 0.0, 0.375),
  (0.6, 1.0, 1.0, 0.2, 0.25),
  (0.7, 1.0, 1.0, 0.4, 0.125),
  (0.8, 1.0, 1.0, 0.6, 0.0),
  (0.9, 1.0, 1.0, 0.8, 0.0),
  (1.0, 1.0, 1.0, 1.0, 0.0),
];

void main() {
  for (final (progress, closeGlyph, field, text, closedBars) in _fades) {
    for (final isOpen in [true, false]) {
      test('#546 AC-3: at $progress, ${isOpen ? 'opening' : 'closing'}, each '
          'part has its opacity', () {
        final transition = SearchTransition(progress, isOpen: isOpen);

        expect(transition.closeGlyphOpacity, closeTo(closeGlyph, 1e-9));
        expect(transition.fieldOpacity, closeTo(field, 1e-9));
        expect(transition.textOpacity, closeTo(text, 1e-9));
        expect(transition.closedBarsOpacity, closeTo(closedBars, 1e-9));
      });
    }
  }

  test('#546: parts come in the first frame of a change and go only once it '
      'has ended', () {
    for (final (progress, isOpen, hasField, hasClosedBars) in [
      (0.0, false, false, true),
      (0.0, true, true, true),
      (0.5, true, true, true),
      (1.0, true, true, false),
      (1.0, false, true, true),
      (0.5, false, true, true),
    ]) {
      final transition = SearchTransition(progress, isOpen: isOpen);
      final reason = 'at $progress, isOpen: $isOpen';

      expect(transition.hasField, hasField, reason: reason);
      expect(transition.hasClosedBars, hasClosedBars, reason: reason);
    }
  });
}
