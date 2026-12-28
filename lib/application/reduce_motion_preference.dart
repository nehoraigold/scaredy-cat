import 'package:scaredy_cat/application/stored_choice.dart';
import 'package:scaredy_cat/domain/preference_store.dart';

/// The user's in-app Reduce motion choice. It never reads the phone's value:
/// that is UI data, which the root override passes through while [choice] is
/// null, meaning "follow the phone".
final class ReduceMotionPreference extends StoredChoice {
  ReduceMotionPreference(PreferenceStore store) : super(store, key: key);

  static const String key = 'reduce_motion';
}
