import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';

import '../find_glyph.dart';
import 'component_harness.dart';

const _white = Color(0xFFFFFFFF);

void main() {
  final strokes = {AppGlyph.bell: 1.8, AppGlyph.vibrate: 2.0};
  for (final MapEntry(key: glyph, value: stroke) in strokes.entries) {
    for (final side in [24.0, 30.0]) {
      testWidgets('#254 AC-11: ${glyph.name} paints at $side dp, stroked '
          '$stroke wide', (tester) async {
        await pumpComponent(
          tester,
          GlyphIcon(glyph, color: _white, size: Size.square(side)),
        );

        expect(tester.getSize(findGlyph(glyph)), Size.square(side));
        // The painted width is a 32-bit float, so the enum holds the check.
        expect(glyph.strokeWidth, stroke);
        expect(
          find.descendant(
            of: findGlyph(glyph),
            matching: find.byType(CustomPaint),
          ),
          paints
            ..scale(x: side / 24)
            ..path(color: _white, style: PaintingStyle.stroke),
        );
      });
    }
  }

  test('#254 AC-11: the paths span the mockup SVG bounds', () {
    expect(
      AppGlyph.bell.path.getBounds(),
      const Rect.fromLTRB(4.5, 5, 19.5, 20.5),
    );
    expect(
      AppGlyph.vibrate.path.getBounds(),
      const Rect.fromLTRB(4.5, 4, 19.5, 20),
    );
  });
}
