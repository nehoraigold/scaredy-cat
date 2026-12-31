import 'package:scaredy_cat/application/playback/skip_amount_preference.dart';

/// How far the forward arrow moves the timer.
final class ForwardSkipPreference extends SkipAmountPreference {
  ForwardSkipPreference(super.store) : super(key: key);

  static const String key = 'skip_forward_amount';
}
