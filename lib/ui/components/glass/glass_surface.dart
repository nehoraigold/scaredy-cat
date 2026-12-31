import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/cards/top_edge_highlight_painter.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/components/glass/saturation_matrix.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';

/// A glass surface floating above scrolling content: it blurs and saturates
/// what is behind it under a translucent tint, with a thin edge, a light line
/// inside the top edge, and a shadow outside the shape. The only widget that
/// blurs; opaque raised surfaces are `RaisedSurface`.
///
/// When the platform asks for more contrast, it paints a solid fill instead,
/// since Flutter exposes no "reduce transparency" setting.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    required this.borderRadius,
    this.tint = GlassTint.plain,
    this.onTap,
    super.key,
  });

  /// Blur, then saturate, as the mockups' CSS `blur() saturate()` does.
  static final ImageFilter backdrop = ImageFilter.compose(
    outer: ColorFilter.matrix(saturationMatrix(AppElevation.glassSaturation)),
    inner: ImageFilter.blur(
      sigmaX: AppElevation.glassBlurSigma,
      sigmaY: AppElevation.glassBlurSigma,
    ),
  );

  final Widget child;
  final BorderRadius borderRadius;
  final GlassTint tint;

  /// When set, the whole shape is one silent tap target with its pressed
  /// state clipped to the shape. The surface adds no semantics for it: the
  /// caller wraps the surface in a labeled `Semantics` with the same [onTap].
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isSolid = MediaQuery.highContrastOf(context);
    final fill = _fill(context, isSolid);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppElevation.glass.shadow,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: isSolid
            ? fill
            : BackdropFilter.grouped(filter: backdrop, child: fill),
      ),
    );
  }

  Widget _fill(BuildContext context, bool isSolid) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: isSolid ? tint.solidGradient : tint.gradient,
      borderRadius: borderRadius,
      border: Border.fromBorderSide(tint.edge),
    ),
    child: CustomPaint(
      foregroundPainter: TopEdgeHighlightPainter(
        borderRadius: borderRadius,
        color: AppElevation.glass.highlight,
        inset: tint.edge.width,
      ),
      child: onTap == null ? child : _tappable(context),
    ),
  );

  Widget _tappable(BuildContext context) => SilentTapTarget(
    onTap: onTap,
    borderRadius: borderRadius,
    // The caller's Semantics owns the label and the tap; a second tap node
    // here would be unlabeled.
    excludeFromSemantics: true,
    builder: (context, isPressed) => PressedFill(
      isPressed: isPressed,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: borderRadius,
      child: child,
    ),
  );
}
