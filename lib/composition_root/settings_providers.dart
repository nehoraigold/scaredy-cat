import 'dart:async';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

/// The Settings state holders that depend on nothing but the store, and the
/// [ScareVisibility] that Spoiler-free sets.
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
    // Read at startup, not when the first Movie page opens, or that page
    // would flash its spoiler-free look with the setting off.
    ChangeNotifierProvider(
      lazy: false,
      create: (_) => _loaded(SpoilerFreePreference(preferenceStore)),
    ),
    ProxyProvider<SpoilerFreePreference, ScareVisibility>(
      update: (_, preference, _) => preference.visibility,
    ),
  ];

  static T _loaded<T extends StoredChoice<Object>>(T preference) {
    unawaited(preference.load());
    return preference;
  }
}
