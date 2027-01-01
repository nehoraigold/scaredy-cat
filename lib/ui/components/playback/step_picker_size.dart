import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// How big a `StepPicker` is: smaller on a short screen, where it would
/// otherwise cover the countdown.
enum StepPickerSize {
  regular(
    option: AppTimerLayout.skipOption,
    glyph: AppTimerLayout.skipOptionGlyph,
  ),
  compact(
    option: AppTimerLayout.compactSkipOption,
    glyph: AppTimerLayout.compactSkipOptionGlyph,
  );

  const StepPickerSize({required this.option, required this.glyph});

  /// For a screen with [height] inside the safe areas.
  factory StepPickerSize.forHeight(double height) =>
      height < AppTimerLayout.compactPickerHeight ? compact : regular;

  /// An option's round tap target.
  final double option;

  /// The arrow in an option.
  final double glyph;
}
