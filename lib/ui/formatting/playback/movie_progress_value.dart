import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/formatting/jump_scares/scare_noun.dart';

/// What screen readers hear as the timer ring's value.
abstract final class MovieProgressValue {
  /// "30%", or "30%, 19 jump scares ahead". [scaresAhead] is null when it's
  /// hidden.
  static String of(
    double progress, {
    required int? scaresAhead,
    required ScareFilter scareFilter,
  }) {
    final percent = '${(progress.clamp(0, 1) * 100).round()}%';
    if (scaresAhead == null) return percent;
    final count = scaresAhead == 0 ? 'no' : '$scaresAhead';
    final noun = scareNoun(scaresAhead, scareFilter: scareFilter);
    return '$percent, $count $noun ahead';
  }
}
