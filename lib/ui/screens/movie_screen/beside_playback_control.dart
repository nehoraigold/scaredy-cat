import 'package:flutter/widgets.dart';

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
