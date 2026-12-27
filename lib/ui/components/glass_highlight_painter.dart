import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';

/// The light line just inside a glass surface's top edge, following its
/// corners: the shape minus itself moved down by the line's width, like the
/// mockups' CSS `inset 0 1px 0` shadow.
class GlassHighlightPainter extends CustomPainter {
  const GlassHighlightPainter({
    required this.borderRadius,
    required this.inset,
  });

  final BorderRadius borderRadius;

  /// The width of the border the line sits inside.
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final inner = borderRadius.toRRect(Offset.zero & size).deflate(inset);
    final shape = Path()..addRRect(inner);
    final lowered = shape.shift(AppElevation.glassHighlightOffset);
    canvas.drawPath(
      Path.combine(PathOperation.difference, shape, lowered),
      Paint()..color = AppElevation.glassHighlight,
    );
  }

  @override
  bool shouldRepaint(GlassHighlightPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius || oldDelegate.inset != inset;
}
