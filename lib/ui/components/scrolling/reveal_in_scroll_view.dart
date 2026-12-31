import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Scrolls the nearest scroll view the least amount that shows all of
/// [context]'s box above [scrollEndClearance]. Doesn't scroll if it is
/// already shown, and never pushes its top out of view.
void revealInScrollView(BuildContext context) {
  final box = context.findRenderObject();
  final position = Scrollable.maybeOf(context)?.position;
  if (box is! RenderBox || !box.hasSize || position == null) return;
  // Capped at the viewport so a box taller than the screen stays aligned to
  // its top, where the viewer tapped.
  final height = min(
    box.size.height + scrollEndClearance(context),
    position.viewportDimension,
  );
  box.showOnScreen(
    rect: Rect.fromLTWH(0, 0, box.size.width, height),
    duration: AppMotion.duration(context, AppMotion.move),
    curve: AppMotion.standard,
  );
}
