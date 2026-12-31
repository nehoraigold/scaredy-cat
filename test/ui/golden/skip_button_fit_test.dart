import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/playback/skip_button.dart';

import '../../fakes/scare_at.dart';
import '../components/component_harness.dart';
import '../find_glyph.dart';

/// From the arc's center to the inner edge of its stroke.
const _insideRadius = 25.0 - 2;

// Lives here for this folder's real fonts, which decide what fits.
void main() {
  for (final textScale in [1.0, 2.0, 3.1]) {
    for (final number in [5, 15, 30]) {
      testWidgets('#505 AC-26: at ${textScale}x $number stays on one line, '
          'inside the arrow', (tester) async {
        await pumpComponent(
          tester,
          SkipButton(offset: seconds(-number), onPressed: () {}, onHold: () {}),
          textScale: textScale,
        );

        final text = find.text('$number');
        final paragraph = tester.renderObject<RenderParagraph>(text);
        final drawn = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: '$number'.length),
        );
        expect(drawn, hasLength(1));
        expect(paragraph.didExceedMaxLines, isFalse);

        final arrow = tester.getRect(findGlyph(AppGlyph.skipBack));
        final arc = arrow.topLeft + const Offset(32, 34);
        final box = tester.getRect(text);
        for (final corner in [
          box.topLeft,
          box.topRight,
          box.bottomLeft,
          box.bottomRight,
        ]) {
          expect((corner - arc).distance, lessThan(_insideRadius));
        }
      });
    }
  }
}
