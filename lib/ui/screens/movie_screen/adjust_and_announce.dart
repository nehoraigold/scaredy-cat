import 'package:flutter/widgets.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/ui/components/screen_parts/announce_if_current.dart';
import 'package:scaredy_cat/ui/formatting/playback/time_move_labels.dart';

/// Moves [playback] by [offset] and, if it moved, tells screen readers where
/// to.
void adjustAndAnnounce(
  BuildContext context,
  PlaybackController playback,
  Duration offset,
) {
  if (!playback.adjustBy(offset)) return;
  announceIfCurrent(context, TimeMoveLabels.to(playback.elapsed));
}
