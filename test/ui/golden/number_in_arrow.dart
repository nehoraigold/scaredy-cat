import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';

import '../find_glyph.dart';

/// The skip glyph as it's drawn on its own canvas: how wide it is, its arc's
/// center, and from there to the inner edge of the arc's stroke.
const _glyphWidth = 64.0;
const _arcCenter = Offset(32, 34);
const _insideRadius = 25.0 - 2;

/// Checks that [number] is on one line inside the back arrow, whatever size
/// the arrow is drawn at.
void expectInsideBackArrow(WidgetTester tester, String number) {
  final text = find.text(number);
  final paragraph = tester.renderObject<RenderParagraph>(text);
  final drawn = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: number.length),
  );
  expect(drawn, hasLength(1));
  expect(paragraph.didExceedMaxLines, isFalse);

  final arrow = tester.getRect(findGlyph(AppGlyph.skipBack));
  final scale = arrow.width / _glyphWidth;
  final arc = arrow.topLeft + _arcCenter * scale;
  final box = tester.getRect(text);
  for (final corner in [
    box.topLeft,
    box.topRight,
    box.bottomLeft,
    box.bottomRight,
  ]) {
    expect((corner - arc).distance, lessThan(_insideRadius * scale));
  }
}
