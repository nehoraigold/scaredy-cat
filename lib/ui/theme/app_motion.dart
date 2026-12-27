import 'package:flutter/animation.dart';

import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Motion tokens. Motion is short, quiet and never decorative: opacity and
/// small position shifts only, with no bounce. Widgets drop every duration
/// when the platform asks for reduced motion.
abstract final class AppMotion {
  /// Content swaps, cards and bars appearing, and things leaving.
  static const Duration fade = Duration(milliseconds: 150);

  /// Pressed-state color and switches.
  static const Duration quick = Duration(milliseconds: 120);

  /// Tab and route position changes, expand and collapse.
  static const Duration move = Duration(milliseconds: 250);

  /// Modal sheet in and out.
  static const Duration sheet = Duration(milliseconds: 300);

  /// Everything entering or moving.
  static const Curve standard = Curves.easeOutCubic;

  /// Things leaving.
  static const Curve exit = Curves.easeInCubic;

  /// The only translation distance in the app.
  static const double slideOffset = AppSpacing.lg;
}
