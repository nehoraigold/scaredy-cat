import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/keep_screen_on_preference.dart';
import 'package:scaredy_cat/application/screen_wake_keeper.dart';

import '../fakes/fake_app_visibility.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_screen_wake_lock.dart';
import '../fakes/scare_at.dart';
import 'playback_rig.dart';

/// [ScreenWakeKeeper] over a [PlaybackRig] for a movie with scares at 10 s
/// and 20 s that ends at 30 s, with a fake visibility and wake lock.
class ScreenWakeKeeperRig {
  ScreenWakeKeeperRig() : this._ending(runtime);

  /// A movie whose runtime is its last scare, so reaching it finishes.
  ScreenWakeKeeperRig.endingAtLastScare() : this._ending(scareTimes.last);

  ScreenWakeKeeperRig._ending(Duration end)
    : playback = PlaybackRig(
        movieWithScaresAt('Movie', scareTimes, runtime: end),
      ) {
    addTearDown(preference.dispose);
  }

  static const scareTimes = [Duration(seconds: 10), Duration(seconds: 20)];
  static const runtime = Duration(seconds: 30);

  final PlaybackRig playback;
  final store = InMemoryPreferenceStore();
  late final preference = KeepScreenOnPreference(store);
  final visibility = FakeAppVisibility();
  final wakeLock = RecordingScreenWakeLock();

  /// Builds the keeper, so tests can set the state it starts from first.
  ScreenWakeKeeper start() {
    final keeper = ScreenWakeKeeper(
      playback: playback.controller,
      preference: preference,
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
