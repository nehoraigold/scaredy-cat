import 'package:material_ui/material_ui.dart';

/// Stretches a `RadialGradient(radius: 1)` circle into the CSS ellipse
/// [widthFactor] of the width by [heightFactor] of the height, around
/// [center]. Flutter sizes a radial gradient by the shortest side only, so
/// each axis is scaled by its own factor over that side.
class EllipseGradientTransform extends GradientTransform {
  const EllipseGradientTransform(
    this.center,
    this.widthFactor,
    this.heightFactor,
  );

  final Alignment center;
  final double widthFactor;
  final double heightFactor;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final origin = center.withinRect(bounds);
    final side = bounds.shortestSide;
    return Matrix4.identity()
      ..translateByDouble(origin.dx, origin.dy, 0, 1)
      ..scaleByDouble(
        widthFactor * bounds.width / side,
        heightFactor * bounds.height / side,
        1,
        1,
      )
      ..translateByDouble(-origin.dx, -origin.dy, 0, 1);
  }
}
