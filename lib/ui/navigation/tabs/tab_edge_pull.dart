import 'dart:math';

import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// How far the tab pages give way to a finger that has gone past the first or
/// last tab. Distances are in dp, and their sign is the direction.
abstract final class TabEdgePull {
  static const double _limit = AppMotion.slideOffset;

  // A pull on pages that have since grown wider can be past the limit, which
  // no finger distance gives.
  static const double _farthestPull = _limit - 1e-4;

  /// How far the pages move for a finger [pastEnd] past the end: 1:1 at first,
  /// then less and less, and never as far as the limit.
  static double pagesFor(double pastEnd) =>
      _limit * pastEnd / (pastEnd.abs() + _limit);

  /// How far past the end a finger is when the pages have moved by [pull].
  static double fingerFor(double pull) {
    final distance = min(pull.abs(), _farthestPull);
    return pull.sign * _limit * distance / (_limit - distance);
  }
}
