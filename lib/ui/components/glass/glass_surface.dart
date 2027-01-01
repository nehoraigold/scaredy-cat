import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/cards/top_edge_highlight_painter.dart';
import 'package:scaredy_cat/ui/components/glass/glass_fade.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tint.dart';
import 'package:scaredy_cat/ui/components/glass/saturation_matrix.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

/// A glass surface floating above scrolling content: it blurs and saturates
/// what is behind it under a translucent tint, with a thin edge, a light line
/// inside the top edge, and a shadow outside the shape. The only widget that
/// blurs; opaque raised surfaces are `RaisedSurface`. It fades only through a
/// [GlassFade] above it.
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
  static final ImageFilter backdrop = _backdropAt(1);

  final Widget child;
  final BorderRadius borderRadius;
  final GlassTint tint;

  /// When set, the whole shape is one silent tap target with its pressed
  /// state clipped to the shape. The surface adds no semantics for it: the
  /// caller wraps the surface in a labeled `Semantics` with the same [onTap].
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
    final isSolid = MediaQuery.highContrastOf(context);
    final opacity = GlassFade.of(context);
    // Inside the blur, never around it, and in the tree even at 1, so the
    // child keeps its state as a fade starts or ends.
    final fill = Opacity(
      opacity: opacity,
      alwaysIncludeSemantics: true,
      child: _fill(context, look, isSolid),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: _shadowAt(opacity, look),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: isSolid ? fill : _blurred(fill, opacity),
      ),
    );
  }

  static Widget _blurred(Widget fill, double opacity) => BackdropFilter.grouped(
    filter: opacity == 1 ? backdrop : _backdropAt(opacity),
    child: fill,
  );

  static ImageFilter _backdropAt(double opacity) {
    final sigma = AppElevation.glassBlurSigma * opacity;
    final saturation = lerpDouble(1, AppElevation.glassSaturation, opacity)!;
    return ImageFilter.compose(
      outer: ColorFilter.matrix(saturationMatrix(saturation)),
      inner: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
    );
  }

  static List<BoxShadow> _shadowAt(double opacity, AppLook look) => [
    for (final shadow in look.elevation.glass.shadow)
      shadow.copyWith(
        color: shadow.color.withValues(alpha: shadow.color.a * opacity),
      ),
  ];

  Widget _fill(BuildContext context, AppLook look, bool isSolid) {
    final edge = tint.edgeIn(look);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: isSolid ? tint.solidGradientIn(look) : tint.gradientIn(look),
        borderRadius: borderRadius,
        border: Border.fromBorderSide(edge),
      ),
      child: CustomPaint(
        foregroundPainter: TopEdgeHighlightPainter(
          borderRadius: borderRadius,
          color: look.elevation.glass.highlight,
          inset: edge.width,
        ),
        child: onTap == null ? child : _tappable(context),
      ),
    );
  }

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
