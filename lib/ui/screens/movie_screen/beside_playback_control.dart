import 'package:flutter/widgets.dart';
import 'package:scaredy_cat/domain/playback/skip_direction.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// Lays out one row of the timer's bottom block: [back] and [forward], each
/// centered in the space on its side of [middle]. What floats over the row
/// uses it too, so a `StepPicker` always stands over its arrow.
class BesidePlaybackControl extends StatelessWidget {
  const BesidePlaybackControl({
    required this.back,
    required this.middle,
    required this.forward,
    super.key,
  });

  /// Only [child], over the arrow for [direction].
  const BesidePlaybackControl.over(
    SkipDirection direction, {
    required Widget child,
    super.key,
  }) : back = direction == SkipDirection.back ? child : null,
       middle = const SizedBox(width: AppTimerLayout.playbackControl),
       forward = direction == SkipDirection.forward ? child : null;

  final Widget? back;

  /// As wide as the playback control.
  final Widget middle;
  final Widget? forward;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Center(child: back)),
      middle,
      Expanded(child: Center(child: forward)),
    ],
  );
}
