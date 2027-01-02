import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';

/// Whether the app sends crash reports. On until the user turns it off, but
/// off when a failure leaves the saved choice unknown, so a choice to opt out
/// is never overridden.
final class CrashReportsPreference extends StoredChoice<bool>
    implements ValueListenable<bool> {
  CrashReportsPreference(super.store)
    : super(key: key, format: PreferenceFormat.onOff, choiceWhenUnknown: false);

  static const String key = 'crash_reports';

  bool get isOn => choice ?? true;

  @override
  bool get value => isOn;
}
