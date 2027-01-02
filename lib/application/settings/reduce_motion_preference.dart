import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';

/// The user's in-app Reduce motion choice. It never reads the phone's value:
/// that is UI data, which the root override passes through while [choice] is
/// null, meaning "follow the phone".
final class ReduceMotionPreference extends StoredChoice<bool>
    implements ValueListenable<bool?> {
  ReduceMotionPreference(super.store)
    : super(key: key, format: PreferenceFormat.onOff);

  static const String key = 'reduce_motion';

  @override
  bool? get value => choice;
}
