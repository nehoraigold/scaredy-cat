import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_type_style.dart';
import 'package:scaredy_cat/ui/components/timer/ring_geometry.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_scare_type.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import 'golden_frame.dart';

const _readout = Key('readout');

Future<void> _pumpRing(
  WidgetTester tester,
  JumpScareType type, {
  required double side,
  required double textScale,
}) => tester.pumpWidget(
  GoldenFrame(
    Center(
      child: SizedBox.square(
        dimension: side,
        child: TimerRing(
          progress: 0.5,
          isImminent: false,
          semanticsValue: '50%',
          aboveReadout: TimerScareType(type),
          child: const SizedBox.expand(key: _readout),
        ),
      ),
    ),
    textScale: textScale,
  ),
);

/// The corner of [rect] farthest from [center], and how far that is.
double _reach(Rect rect, Offset center) => [
  rect.topLeft,
  rect.topRight,
  rect.bottomLeft,
  rect.bottomRight,
].map((corner) => (corner - center).distance).reduce((a, b) => a > b ? a : b);

// Lives here for this folder's real fonts: the placeholder test font draws
// every glyph as a full square, far wider than the real text.
void main() {
  for (final type in [JumpScareType.minor, JumpScareType.major]) {
    for (final side in [240.0, 350.0]) {
      for (final textScale in [1.0, 3.0]) {
        testWidgets('#460 AC-21, #405 AC-29: ${type.name} in a ring of $side '
            'at ${textScale}x stays in its box, inside the longest mark and '
            'clear of the readout', (tester) async {
          await _pumpRing(tester, type, side: side, textScale: textScale);

          expect(tester.takeException(), isNull);
          final box = tester.getRect(find.byType(TimerScareType));
          final drawn = tester
              .getRect(find.byType(GlyphIcon))
              .expandToInclude(
                tester.getRect(find.text(JumpScareTypeStyle.of(type).label)),
              );
          expect(box.size, AppTimerLayout.typeBox);
          expect(box.inflate(0.01).intersect(drawn), drawn);
          final scale = side / RingGeometry.timer.viewBox;
          final insideMarks =
              (RingGeometry.timer.radius -
                  AppTimerLayout.majorMark.height / 2) *
              scale;
          final center = tester.getRect(find.byType(TimerRing)).center;
          expect(_reach(drawn, center), lessThan(insideMarks));
          final readout = tester.getRect(find.byKey(_readout));
          expect(drawn.bottom, lessThanOrEqualTo(readout.top));
        });
      }
    }
  }
}
