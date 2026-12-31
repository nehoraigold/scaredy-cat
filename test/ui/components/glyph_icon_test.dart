import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../find_glyph.dart';
import 'component_harness.dart';

const _white = Color(0xFFFFFFFF);

void main() {
  testWidgets('#217 AC-7: a glyph draws at dockIcon by default', (
    tester,
  ) async {
    await pumpComponent(tester, const GlyphIcon(AppGlyph.back, color: _white));

    expect(
      tester.getSize(findGlyph(AppGlyph.back)),
      const Size.square(AppSizes.dockIcon),
    );
  });

  testWidgets('#217 AC-7: Play draws at 20 dp from its 24×24 view box', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const GlyphIcon(
        AppGlyph.play,
        color: _white,
        size: Size.square(AppSizes.buttonIcon),
      ),
    );

    expect(tester.getSize(findGlyph(AppGlyph.play)), const Size.square(20));
    expect(AppGlyph.play.viewBox, const Size.square(24));
    expect(
      find.descendant(
        of: findGlyph(AppGlyph.play),
        matching: find.byType(CustomPaint),
      ),
      paints
        ..scale()
        ..path(color: _white, style: PaintingStyle.fill),
    );
  });

  testWidgets('#217 AC-7: Back is stroked 2.4 wide with round caps', (
    tester,
  ) async {
    await pumpComponent(tester, const GlyphIcon(AppGlyph.back, color: _white));

    expect(AppGlyph.back.viewBox, const Size.square(24));
    expect(
      find.descendant(
        of: findGlyph(AppGlyph.back),
        matching: find.byType(CustomPaint),
      ),
      paints
        ..scale()
        ..something((method, arguments) {
          if (method != #drawPath) return false;
          final paint = arguments[1] as Paint;
          return paint.style == PaintingStyle.stroke &&
              (paint.strokeWidth - 2.4).abs() < 1e-6 &&
              paint.strokeCap == StrokeCap.round &&
              paint.strokeJoin == StrokeJoin.round &&
              paint.color == _white;
        }),
    );
  });

  test('#217 AC-7: Back and Play follow the mockup paths', () {
    final back = AppGlyph.back.path;
    expect(back.getBounds(), const Rect.fromLTRB(7.5, 5, 14.5, 19));
    final play = AppGlyph.play.path;
    expect(play.contains(const Offset(12, 12)), isTrue);
    expect(play.contains(const Offset(6.5, 12)), isFalse);
    // SVG sweep flag 0 rounds each tip outward: the right tip reaches past
    // x = 20 (to about 20.56), where the wrong sweep would cut it short.
    expect(play.contains(const Offset(20.3, 12)), isTrue);
    expect(play.contains(const Offset(20.7, 12)), isFalse);
  });
}
