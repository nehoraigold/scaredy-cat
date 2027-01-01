import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_now_playing_layout.dart';

/// The now-playing bar's small ring showing how far the movie is: a light
/// arc, clockwise from the top with round caps, on a faint track.
///
/// Decoration only: the bar's own semantics label says what matters.
class NowPlayingProgressRing extends StatelessWidget {
  const NowPlayingProgressRing({required this.progress, super.key});

  /// From 0 to 1; anything outside is clamped.
  final double progress;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: AppNowPlayingLayout.nowPlayingRing,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress.clamp(0, 1).toDouble(),
          colors: AppLook.of(context).glass,
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.colors});

  final double progress;
  final AppGlassColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const radius = AppNowPlayingLayout.nowPlayingRingRadius;
    Paint stroke(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppNowPlayingLayout.nowPlayingRingStroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, stroke(colors.ringTrack));
    if (progress == 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      stroke(colors.onAccentMuted),
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.colors != colors;
}
