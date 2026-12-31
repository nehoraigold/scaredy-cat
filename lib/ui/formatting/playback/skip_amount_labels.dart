import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/domain/playback/skip_direction.dart';
import 'package:scaredy_cat/ui/formatting/durations/describe_duration.dart';

/// What screen readers hear about choosing how far a skip arrow moves.
abstract final class SkipAmountLabels {
  /// What holding an arrow does.
  static const change = 'change skip amount';

  /// The choice for one arrow: "Skip back by".
  static String choice(SkipDirection direction) => switch (direction) {
    SkipDirection.back => 'Skip back by',
    SkipDirection.forward => 'Skip forward by',
  };

  /// One option: "15 seconds".
  static String option(SkipAmount amount) => describeDuration(amount.duration);

  /// After a choice: "Back button skips 15 seconds".
  static String chosen(SkipDirection direction, SkipAmount amount) {
    final button = switch (direction) {
      SkipDirection.back => 'Back button',
      SkipDirection.forward => 'Forward button',
    };
    return '$button skips ${option(amount)}';
  }
}
