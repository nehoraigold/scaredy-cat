import 'dart:math';
import 'dart:ui';

/// Places round a progress ring in turns: 0 at 12 o'clock, 1 a whole turn
/// clockwise.
abstract final class RingTurns {
  static const double top = -pi / 2;

  /// From the ring's center toward [position], with a length of 1.
  static Offset direction(double position) =>
      Offset.fromDirection(top + 2 * pi * position);

  /// The turns from [from] to [to], both relative to the ring's center, the
  /// short way round: negative is counterclockwise.
  static double between(Offset from, Offset to) {
    final cross = from.dx * to.dy - from.dy * to.dx;
    final dot = from.dx * to.dx + from.dy * to.dy;
    return atan2(cross, dot) / (2 * pi);
  }
}
