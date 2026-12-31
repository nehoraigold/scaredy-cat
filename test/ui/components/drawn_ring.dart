import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';

/// A line as the painter drew it.
typedef DrawnLine = ({Offset start, Offset end, Paint paint});

/// What a [TimerRingPainter] draws on a square of [side], recorded call by
/// call.
class DrawnRing {
  DrawnRing(TimerRingPainter painter, {this.side = 350}) {
    painter.paint(_canvas, Size.square(side));
  }

  final double side;
  final _canvas = TestRecordingCanvas();

  Iterable<Invocation> get _calls =>
      _canvas.invocations.map((recorded) => recorded.invocation);

  /// The shapes it draws, in order, by their canvas method.
  List<Symbol> get shapes => [
    for (final call in _calls)
      if (const [#drawCircle, #drawArc, #drawLine].contains(call.memberName))
        call.memberName,
  ];

  List<DrawnLine> get lines => [
    for (final call in _calls)
      if (call.memberName == #drawLine)
        (
          start: call.positionalArguments[0] as Offset,
          end: call.positionalArguments[1] as Offset,
          paint: call.positionalArguments[2] as Paint,
        ),
  ];

  /// The point [radius] from the center, at [position] clockwise from the top.
  Offset pointAt(double position, double radius) {
    final angle = 2 * pi * position;
    return Offset(side / 2, side / 2) +
        Offset(sin(angle), -cos(angle)) * radius;
  }
}

/// Checks that [line] runs between [from] and [to], in either direction, and
/// is [width] wide.
void expectLine(
  DrawnLine line, {
  required Offset from,
  required Offset to,
  required double width,
}) {
  final startsAtFrom =
      (line.start - from).distance < (line.start - to).distance;
  final (start, end) = startsAtFrom ? (from, to) : (to, from);
  expect(line.start, within(distance: 0.01, from: start));
  expect(line.end, within(distance: 0.01, from: end));
  expect(line.paint.strokeWidth, closeTo(width, 0.01));
}
