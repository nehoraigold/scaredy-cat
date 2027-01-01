import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/domain/playback/skip_direction.dart';
import 'package:scaredy_cat/ui/components/screen_parts/announce_if_current.dart';
import 'package:scaredy_cat/ui/formatting/playback/skip_amount_labels.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/skip_amount_of.dart';

/// Saves [amount] for the arrow for [direction] and tells screen readers, or
/// does nothing if the arrow already has it.
void chooseSkipAndAnnounce(
  BuildContext context,
  SkipDirection direction,
  SkipAmount amount,
) {
  final preference = readSkipAmount(context, direction);
  if (preference.amount == amount) return;
  unawaited(preference.chooseAmount(amount));
  announceIfCurrent(context, SkipAmountLabels.chosen(direction, amount));
}
