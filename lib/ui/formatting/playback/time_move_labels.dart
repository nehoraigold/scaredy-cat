import 'package:scaredy_cat/ui/formatting/durations/describe_duration.dart';
import 'package:scaredy_cat/ui/formatting/durations/format_duration.dart';

/// What screen readers hear about moving the timer. Only the time, never a
/// scare.
abstract final class TimeMoveLabels {
  /// A control that moves the timer by [offset]: "Back 5 seconds".
  static String by(Duration offset) =>
      '${offset.isNegative ? 'Back' : 'Forward'} '
      '${describeDuration(offset.abs())}';

  /// The timer moved to [position]: "Moved to 0:12:05".
  static String to(Duration position) => 'Moved to ${formatDuration(position)}';
}
