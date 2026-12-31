import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';

import '../../fakes/fake_app_use.dart';
import '../../fakes/fake_app_visibility.dart';
import '../../fakes/fake_background_warning_permission.dart';
import '../../fakes/fake_one_shot_timer.dart';
import '../../fakes/fake_playback_clock.dart';
import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/recording_background_warning_scheduler.dart';
import '../../fakes/recording_haptic_device.dart';
import '../../fakes/recording_jump_scare_alert.dart';
import '../../fakes/recording_screen_wake_lock.dart';
import '../../fakes/recording_tap_feedback.dart';
import '../../fakes/recording_warning_test_sender.dart';
import '../../fakes/test_movie_list_sources.dart';

/// Pumps the whole app over any [reader], such as one that never answers,
/// and pumps one frame so its first load starts.
Future<void> pumpAppReading(WidgetTester tester, MovieReader reader) async {
  await tester.pumpWidget(
    ScaredyCatApp(
      movieListSources: TestMovieListSources.bundled(reader),
      createPlaybackClock: FakePlaybackClock.new,
      jumpScareAlert: RecordingJumpScareAlert(),
      hapticDevice: RecordingHapticDevice(),
      tapFeedback: RecordingTapFeedback(),
      backgroundWarningPermission: FakeBackgroundWarningPermission(),
      backgroundWarningScheduler: RecordingBackgroundWarningScheduler(),
      warningTestSender: RecordingWarningTestSender(),
      warningDestination: WarningDestination.none,
      createAppVisibility: FakeAppVisibility.new,
      createAppUse: FakeAppUse.new,
      createAutoEndTimer: FakeOneShotTimer.new,
      preferenceStore: InMemoryPreferenceStore(),
      screenWakeLock: RecordingScreenWakeLock(),
    ),
  );
  await tester.pump();
}
