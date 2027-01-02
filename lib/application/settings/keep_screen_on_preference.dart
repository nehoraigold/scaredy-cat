import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';

/// Whether the screen stays on while the movie plays. Off until the user
/// turns it on, because it uses battery and adds light in a dark theater.
final class KeepScreenOnPreference extends StoredChoice<bool>
    implements ValueListenable<bool> {
  KeepScreenOnPreference(super.store)
    : super(key: key, format: PreferenceFormat.onOff);

  static const String key = 'keep_screen_on';

  bool get isOn => choice ?? false;

  @override
  bool get value => isOn;
}
