import 'dart:async';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/reduce_motion_preference.dart';
import 'package:scaredy_cat/application/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/application/stored_choice.dart';
import 'package:scaredy_cat/application/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/preference_store.dart';

/// The Settings state holders that depend on nothing but the store.
abstract final class SettingsProviders {
  static List<SingleChildWidget> build(PreferenceStore preferenceStore) => [
    ChangeNotifierProvider(create: (_) => SettingsSaveStatus()),
    ChangeNotifierProvider(
      create: (_) => _loaded(ReduceMotionPreference(preferenceStore)),
    ),
    ChangeNotifierProvider(
      create: (_) => _loaded(WarningLeadTimePreference(preferenceStore)),
    ),
    ChangeNotifierProvider(
      create: (_) => _loaded(ScareFilterPreference(preferenceStore)),
    ),
  ];

  static T _loaded<T extends StoredChoice<Object>>(T preference) {
    unawaited(preference.load());
    return preference;
  }
}
