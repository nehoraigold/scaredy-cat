import 'dart:async';

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/device/screen_wake_keeper.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';
import 'package:scaredy_cat/domain/device/screen_wake_lock.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

/// The Keep screen on setting and the keeper that acts on it. They go below
/// the [PlaybackController] provider, which the keeper reads.
abstract final class KeepScreenOnProviders {
  static List<SingleChildWidget> build({
    required PreferenceStore preferenceStore,
    required ScreenWakeLock wakeLock,
    required AppVisibility Function() createAppVisibility,
  }) => [
    ChangeNotifierProvider(
      create: (_) {
        final preference = KeepScreenOnPreference(preferenceStore);
        unawaited(preference.load());
        return preference;
      },
    ),
    // Read by nothing: it lives for its side effects and its lifetime.
    Provider(
      lazy: false,
      create: (context) => ScreenWakeKeeper(
        playback: context.read<PlaybackController>(),
        preference: context.read<KeepScreenOnPreference>(),
        wakeLock: wakeLock,
        visibility: createAppVisibility(),
      ),
      dispose: (_, ScreenWakeKeeper keeper) => keeper.dispose(),
    ),
  ];
}
