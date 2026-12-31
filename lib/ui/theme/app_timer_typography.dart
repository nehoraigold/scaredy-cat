import 'package:material_ui/material_ui.dart';

/// The system-font text on the timer. Apart from `AppContentTypography` only
/// to keep that file within the size limit. Sizes, weights and line heights
/// only: each widget adds its color.
abstract final class AppTimerTypography {
  /// The label above the countdown, such as "Next scare in".
  static const TextStyle timerLabel = TextStyle(
    fontSize: 18,
    height: 21 / 18,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// The "Elapsed" line; its time adds weight and tabular figures.
  static const TextStyle elapsed = TextStyle(
    fontSize: 17,
    height: 20 / 17,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// The next jump scare's description, under the ring.
  static const TextStyle scareDescription = TextStyle(
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );

  /// The number inside a skip arrow.
  static const TextStyle skipAmount = TextStyle(
    fontSize: 20,
    height: 25 / 20,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The number inside a `StepPicker` option's smaller arrow.
  static const TextStyle skipOptionAmount = TextStyle(
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
