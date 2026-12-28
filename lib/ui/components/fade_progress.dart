import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The opacity curve every fade in the app shares, so a screen and the
/// content inside it ease the same way.
abstract final class FadeProgress {
  /// Opacity at [value] of a linear 0..1 transition: entering eases with
  /// [AppMotion.standard], leaving with [AppMotion.exit] flipped, so a leave
  /// starts slow and speeds up as the value falls.
  static double opacity(double value, {required bool isLeaving}) => isLeaving
      ? AppMotion.exit.flipped.transform(value)
      : AppMotion.standard.transform(value);
}
