import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/top_edge_highlight_painter.dart';
import 'package:scaredy_cat/ui/theme/surface_depth.dart';

/// An opaque raised shape: a [gradient] fill clipped to [borderRadius], with
/// [depth]'s shadow outside it and its light line inside the top edge. It
/// draws no blur and no border; see-through glass is `GlassSurface`.
class RaisedSurface extends StatelessWidget {
  const RaisedSurface({
    required this.gradient,
    required this.depth,
    required this.borderRadius,
    required this.child,
    super.key,
  });

  final Gradient gradient;
  final SurfaceDepth depth;
  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: borderRadius,
      boxShadow: depth.shadow,
    ),
    child: ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: gradient),
        child: CustomPaint(
          foregroundPainter: TopEdgeHighlightPainter(
            borderRadius: borderRadius,
            color: depth.highlight,
          ),
          child: child,
        ),
      ),
    ),
  );
}
