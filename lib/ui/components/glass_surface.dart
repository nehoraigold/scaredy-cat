import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_tint.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';

/// A glass surface floating above scrolling content: it blurs what is
/// behind it under a translucent tint, with a thin light edge and a shadow.
/// The only widget that blurs or casts a shadow.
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

  final Widget child;
  final BorderRadius borderRadius;
  final GlassTint tint;

  /// When set, the whole shape is one silent tap target with its pressed
  /// state clipped to the shape.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isSolid = MediaQuery.highContrastOf(context);
    final fill = _fill(context, isSolid);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppElevation.floatingShadow,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: isSolid ? fill : _blurred(fill),
      ),
    );
  }

  Widget _blurred(Widget fill) => BackdropFilter.grouped(
    filter: ImageFilter.blur(
      sigmaX: AppElevation.glassBlurSigma,
      sigmaY: AppElevation.glassBlurSigma,
    ),
    child: fill,
  );

  Widget _fill(BuildContext context, bool isSolid) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: _gradient(isSolid),
      borderRadius: borderRadius,
      border: const Border.fromBorderSide(AppElevation.glassEdge),
    ),
    child: onTap == null ? child : _tappable(context),
  );

  Widget _tappable(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onTap,
      borderRadius: borderRadius,
      enableFeedback: false,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: child,
    ),
  );

  Gradient _gradient(bool isSolid) => switch ((tint, isSolid)) {
    (GlassTint.plain, false) => AppGradients.glass,
    (GlassTint.plain, true) => AppGradients.glassSolid,
    (GlassTint.accent, false) => AppGradients.glassAccent,
    (GlassTint.accent, true) => AppGradients.glassAccentSolid,
  };
}
