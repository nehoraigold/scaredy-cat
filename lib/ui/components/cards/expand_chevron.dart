import 'dart:math' show pi;

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// The expand glyph at the end of a row, turning a half turn as [animation]
/// runs from 0 (collapsed) to 1 (expanded). Decoration only: the row around
/// it carries the expanded state.
class ExpandChevron extends StatelessWidget {
  const ExpandChevron({required this.animation, super.key});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) =>
      AnimatedBuilder(animation: animation, builder: (_, _) => _frame());

  // At rest it draws each state's own glyph unturned, so a resting chevron is
  // exactly the approved glyph; only in between is the collapsed one turned.
  Widget _frame() => switch (animation.value) {
    0.0 => _glyph(AppGlyph.expand),
    1.0 => _glyph(AppGlyph.collapse),
    final value => Transform.rotate(
      angle: AppMotion.standard.transform(value) * pi,
      child: _glyph(AppGlyph.expand),
    ),
  };

  static Widget _glyph(AppGlyph glyph) => GlyphIcon(
    glyph,
    color: AppSurfaceColors.chevron,
    size: const Size.square(AppSizes.expandIcon),
  );
}
