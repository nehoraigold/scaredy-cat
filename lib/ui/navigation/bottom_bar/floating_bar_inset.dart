import 'dart:math';

import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// How far above the screen's bottom edge the floating bottom bar sits.
abstract final class FloatingBarInset {
  /// One continuous `max` rather than a switch on keyboard visibility, so the
  /// bar never dips below its resting gap or jumps while the keyboard slides.
  /// [systemBottom] must be the view padding, which the keyboard leaves
  /// unchanged, since the engine shrinks plain padding under the keyboard.
  /// On iOS the bar overlaps the home indicator inset, as system bars do.
  static double resolve({
    required double keyboard,
    required double systemBottom,
    required bool isIOS,
  }) {
    final overlap = isIOS ? AppSpacing.iosHomeIndicatorOverlap : 0.0;
    final restingGap = max(systemBottom - overlap, AppSpacing.floatingBarGap);
    return max(keyboard + AppSpacing.sm, restingGap);
  }
}
