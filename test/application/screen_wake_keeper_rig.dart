import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/device/screen_wake_keeper.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';

import '../fakes/fake_app_visibility.dart';
import '../fakes/fake_playback_status_source.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_screen_wake_lock.dart';

/// [ScreenWakeKeeper] over a fake playback status, visibility and wake lock,
/// with a real preference over an in-memory store.
class ScreenWakeKeeperRig {
  ScreenWakeKeeperRig() {
    addTearDown(preference.dispose);
  }

  final playback = FakePlaybackStatusSource();
  final store = InMemoryPreferenceStore();
  late final preference = KeepScreenOnPreference(store);
  final visibility = FakeAppVisibility();
  final wakeLock = RecordingScreenWakeLock();

  /// Builds the keeper, so tests can set the state it starts from first.
  ScreenWakeKeeper start() {
    final keeper = ScreenWakeKeeper(
      playback: playback,
      keepScreenOn: preference,
      wakeLock: wakeLock,
      visibility: visibility,
    );
    addTearDown(keeper.dispose);
    return keeper;
  }

  /// Turns the setting on, then builds the keeper.
  Future<ScreenWakeKeeper> startOn() async {
    await preference.choose(value: true);
    return start();
  }
}
