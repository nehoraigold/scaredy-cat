import 'dart:async';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/reduce_motion_preference.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/domain/preference_store.dart';

/// The Settings state holders that depend on nothing but the store.
abstract final class SettingsProviders {
  static List<SingleChildWidget> build(PreferenceStore preferenceStore) => [
    ChangeNotifierProvider(create: (_) => SettingsSaveStatus()),
    ChangeNotifierProvider(
      create: (_) {
        final preference = ReduceMotionPreference(preferenceStore);
        unawaited(preference.load());
        return preference;
      },
    ),
  ];
}
