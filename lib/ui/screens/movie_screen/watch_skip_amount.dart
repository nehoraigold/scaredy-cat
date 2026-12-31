import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/back_skip_preference.dart';
import 'package:scaredy_cat/application/playback/forward_skip_preference.dart';
import 'package:scaredy_cat/application/playback/skip_amount_preference.dart';
import 'package:scaredy_cat/domain/playback/skip_direction.dart';

/// The saved amount of the arrow for [direction]. [context] rebuilds when it
/// changes.
SkipAmountPreference watchSkipAmount(
  BuildContext context,
  SkipDirection direction,
) => switch (direction) {
  SkipDirection.back => context.watch<BackSkipPreference>(),
  SkipDirection.forward => context.watch<ForwardSkipPreference>(),
};
