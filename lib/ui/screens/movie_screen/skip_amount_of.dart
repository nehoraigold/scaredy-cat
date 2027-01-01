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
) => _skipAmountOf(context, direction, listen: true);

/// The same without rebuilding [context], for callbacks.
SkipAmountPreference readSkipAmount(
  BuildContext context,
  SkipDirection direction,
) => _skipAmountOf(context, direction, listen: false);

SkipAmountPreference _skipAmountOf(
  BuildContext context,
  SkipDirection direction, {
  required bool listen,
}) => switch (direction) {
  SkipDirection.back => Provider.of<BackSkipPreference>(
    context,
    listen: listen,
  ),
  SkipDirection.forward => Provider.of<ForwardSkipPreference>(
    context,
    listen: listen,
  ),
};
