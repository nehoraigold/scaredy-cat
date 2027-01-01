import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/playback/scare_mark.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../theme/contrast_ratio.dart';
import 'drawn_ring.dart';

const _major = JumpScareType.major;
const _minor = JumpScareType.minor;

TimerRingPainter _painter(List<ScareMark> marks, {double progress = 0.4}) =>
    TimerRingPainter(
      progress: progress,
      isImminent: false,
      look: AppLook.standard,
      marks: marks,
    );

DrawnRing _drawn(
  List<ScareMark> marks, {
  double progress = 0.4,
  double side = 350,
}) => DrawnRing(_painter(marks, progress: progress), side: side);

ScareMark _mark(double position, [JumpScareType type = _major]) =>
    ScareMark(position: position, type: type);

/// Each type's mark on a 350 ring: its ends' radii and its width.
const _looks = {
  JumpScareType.major: (152.0, 174.0, 4.0),
  JumpScareType.unknown: (152.0, 174.0, 4.0),
  JumpScareType.minor: (157.0, 169.0, 2.5),
};

void main() {
  for (final MapEntry(key: type, value: (inner, outer, width))
      in _looks.entries) {
    test('#405 AC-9: a ${type.name} mark is a flat white line from $inner to '
        '$outer, $width wide, at its place on the ring', () {
      for (final position in [0.0, 0.25, 0.5, 0.75]) {
        final ring = _drawn([_mark(position, type)]);

        final line = ring.lines.single;
        expectLine(
          line,
          from: ring.pointAt(position, inner),
          to: ring.pointAt(position, outer),
          width: width,
        );
        expect(line.paint.color, const Color(0xFFFFFFFF));
        expect(line.paint.strokeCap, StrokeCap.butt);
      }
    });

    for (final side in [175.0, AppTimerLayout.timerRingMin]) {
      test('#405 AC-10: on a ring of $side a ${type.name} mark scales', () {
        final ring = _drawn([_mark(0.25, type)], side: side);

        final scale = side / 350;
        expectLine(
          ring.lines.single,
          from: ring.pointAt(0.25, inner * scale),
          to: ring.pointAt(0.25, outer * scale),
          width: width * scale,
        );
      });
    }
  }

  test('#405 AC-11: marks are over the arc and under the dot, the same behind '
      'and ahead of its tip', () {
    final ring = _drawn([_mark(0.25), _mark(0.75)], progress: 0.5);

    expect(ring.shapes, [
      #drawCircle,
      #drawArc,
      #drawLine,
      #drawLine,
      #drawCircle,
    ]);
    final [behind, ahead] = ring.lines;
    expect(behind.paint.color, ahead.paint.color);
    expect(behind.paint.strokeWidth, ahead.paint.strokeWidth);
    expect(
      (behind.end - behind.start).distance,
      closeTo((ahead.end - ahead.start).distance, 0.01),
    );
  });

  test('#405 AC-11: at the start every mark is drawn, with no arc', () {
    final ring = _drawn([_mark(0.25), _mark(0.75)], progress: 0);

    expect(ring.shapes, [#drawCircle, #drawLine, #drawLine, #drawCircle]);
  });

  for (final (name, marks) in [
    ('1 s apart in 2 h', [_mark(0.5), _mark(0.5 + 1 / 7200)]),
    ('at the same place', [_mark(0.5), _mark(0.5)]),
    ('a major and a minor at once', [_mark(0.5), _mark(0.5, _minor)]),
    ('24 bunched', [for (var i = 0; i < 24; i++) _mark(0.5 + i / 1000)]),
  ]) {
    test('#405 AC-12: marks $name each get a line', () {
      expect(_drawn(marks).lines, hasLength(marks.length));
    });
  }

  test('#405 AC-13: with no marks there are no lines', () {
    expect(_drawn(const []).lines, isEmpty);
  });

  test('#405 AC-14: only different marks repaint the ring', () {
    final painter = _painter([_mark(0.25), _mark(0.5)]);

    bool repaints(List<ScareMark> marks) =>
        _painter(marks).shouldRepaint(painter);
    expect(repaints([_mark(0.25), _mark(0.5)]), isFalse);
    expect(repaints([_mark(0.25), _mark(0.6)]), isTrue);
    expect(repaints([_mark(0.25), _mark(0.5, _minor)]), isTrue);
    expect(repaints([_mark(0.25)]), isTrue);
  });

  test('#405 AC-15: a mark stands out from the arc and from the track', () {
    for (final color in AppLook.standard.gradients.timerRing.colors) {
      expect(
        contrastRatio(AppLook.standard.timer.mark, color),
        greaterThanOrEqualTo(4),
      );
    }
    expect(
      contrastRatio(AppLook.standard.timer.mark, AppLook.standard.timer.track),
      greaterThanOrEqualTo(14),
    );
  });
}
