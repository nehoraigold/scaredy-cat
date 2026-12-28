import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The dark fade at the bottom of a screen, over the scrolling content and
/// under the floating bottom bar, so the glass stays readable over bright
/// rows. It never takes a tap.
class BottomFade extends StatelessWidget {
  const BottomFade({super.key}) : _barAreaOnly = false, contentBelow = 0;

  /// Covers the bottom bar's area (the body's bottom padding under
  /// `Scaffold.extendBody`), grown by [contentBelow] up to
  /// [AppSizes.bottomFadeHeight]. So the fade is full while plenty of the
  /// list is still below the screen, and shrinks to the bar area as the
  /// list's end scrolls in, where the last row ends clear of it.
  const BottomFade.barArea({super.key, this.contentBelow = 0})
    : _barAreaOnly = true;

  /// How far the scrolling content still reaches below the screen.
  final double contentBelow;

  final bool _barAreaOnly;

  // Read here, inside the body: only there does the padding include the bar.
  double _height(BuildContext context) {
    if (!_barAreaOnly) return AppSizes.bottomFadeHeight;
    final barArea = MediaQuery.paddingOf(context).bottom;
    final grown = math.min(
      barArea + math.max(contentBelow, 0),
      AppSizes.bottomFadeHeight,
    );
    return math.max(barArea, grown);
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomCenter,
    child: IgnorePointer(
      child: SizedBox(
        width: double.infinity,
        height: _height(context),
        child: const DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.bottomFade),
        ),
      ),
    ),
  );
}
