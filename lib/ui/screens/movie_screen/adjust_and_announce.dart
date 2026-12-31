import 'package:flutter/widgets.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';
import 'package:scaredy_cat/ui/components/announce_if_current.dart';

/// Moves [playback] by [offset] and, if it moved, tells screen readers where
/// to.
void adjustAndAnnounce(
  BuildContext context,
  PlaybackController playback,
  Duration offset,
) {
  if (!playback.adjustBy(offset)) return;
  announceIfCurrent(context, AdjustTimeRow.movedTo(playback.elapsed));
}
