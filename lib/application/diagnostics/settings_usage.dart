import 'package:scaredy_cat/application/diagnostics/usage_source.dart';
import 'package:scaredy_cat/application/settings/saved_setting.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_event.dart';

/// Turns each saved change of a setting into an event that names it.
class SettingsUsage implements UsageSource {
  SettingsUsage(List<SavedSetting> settings) {
    for (final setting in settings) {
      setting.onSaved = () =>
          _onEvent?.call(UsageEvent.settingChanged(setting.name));
    }
  }

  void Function(UsageEvent event)? _onEvent;

  @override
  set onEvent(void Function(UsageEvent event) listener) => _onEvent = listener;

  @override
  void dispose() => _onEvent = null;
}
