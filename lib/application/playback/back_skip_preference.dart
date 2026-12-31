import 'package:scaredy_cat/application/playback/skip_amount_preference.dart';

/// How far the back arrow moves the timer.
final class BackSkipPreference extends SkipAmountPreference {
  BackSkipPreference(super.store) : super(key: key);

  static const String key = 'skip_back_amount';
}
