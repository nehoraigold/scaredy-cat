import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';

/// Whether the app sends how it's used. Off until the user turns it on, and
/// so also while the saved choice is unknown.
final class UsageDataPreference extends StoredChoice<bool> {
  UsageDataPreference(super.store)
    : super(key: key, format: PreferenceFormat.onOff);

  static const String key = 'usage_data';

  bool get isOn => choice ?? false;
}
