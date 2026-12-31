import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';

/// The light line just inside a surface's top edge, following its corners:
/// the shape minus itself moved down by the line's width, like the mockups'
/// CSS `inset 0 1px 0` shadow.
class TopEdgeHighlightPainter extends CustomPainter {
  const TopEdgeHighlightPainter({
    required this.borderRadius,
    required this.color,
    this.inset = 0,
  });

  final BorderRadius borderRadius;
  final Color color;

  /// The width of the border the line sits inside, if any.
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final inner = borderRadius.toRRect(Offset.zero & size).deflate(inset);
    final shape = Path()..addRRect(inner);
    final lowered = shape.shift(AppElevation.highlightOffset);
    canvas.drawPath(
      Path.combine(PathOperation.difference, shape, lowered),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(TopEdgeHighlightPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.color != color ||
      oldDelegate.inset != inset;
}
