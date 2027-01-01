import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';

/// Whether the app sends crash reports. On until the user turns it off, but a
/// failed read counts as off, so a choice to opt out is never overridden.
final class CrashReportsPreference extends StoredChoice<bool> {
  CrashReportsPreference(super.store)
    : super(key: key, format: PreferenceFormat.onOff);

  static const String key = 'crash_reports';

  bool _hasReadFailed = false;

  bool get isOn => choice ?? !_hasReadFailed;

  @override
  void onReadFailed() {
    _hasReadFailed = true;
    notifyListeners();
  }
}
