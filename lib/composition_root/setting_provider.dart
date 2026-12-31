import 'dart:async';

import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

/// Provides a setting's state holder, which starts reading its saved choice
/// as soon as it's created.
abstract final class SettingProvider {
  static ChangeNotifierProvider<T> of<T extends StoredChoice<Object>>(
    T Function(PreferenceStore store) create, {
    required PreferenceStore store,
    bool lazy = true,
  }) => ChangeNotifierProvider<T>(
    lazy: lazy,
    create: (_) {
      final setting = create(store);
      unawaited(setting.load());
      return setting;
    },
  );
}
