import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scroll_extents_builder.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';

/// Fades [child], a scroll view, at its top and bottom edges while more of
/// its content is hidden there. Each fade is as high as what's hidden, up to
/// [extent], so it grows and shrinks with the scroll and is gone at the end.
class ScrollEdgeFade extends StatelessWidget {
  const ScrollEdgeFade({required this.extent, required this.child, super.key});

  final double extent;
  final Widget child;

  /// The most of the height one fade may take, so the two never overlap.
  static const _maxFraction = 0.5;

  // The mask stays even with nothing to fade: adding it later would rebuild
  // the scroll view and lose its position.
  @override
  Widget build(BuildContext context) => ScrollExtentsBuilder(
    builder: (before, after, child) => ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => AppGradients.verticalEdgeFade(
        top: _fraction(before, bounds.height),
        bottom: _fraction(after, bounds.height),
      ).createShader(bounds),
      child: child,
    ),
    child: child,
  );

  double _fraction(double hidden, double height) => height <= 0
      ? 0
      : math.min(math.min(hidden, extent) / height, _maxFraction);
}
