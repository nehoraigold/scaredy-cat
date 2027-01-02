import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/composition_root/background_warning_ports.dart';
import 'package:scaredy_cat/composition_root/device_ports.dart';
import 'package:scaredy_cat/composition_root/diagnostics_ports.dart';
import 'package:scaredy_cat/composition_root/haptic_ports.dart';
import 'package:scaredy_cat/composition_root/movie_list_sources.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/data/device/lifecycle_app_use.dart';
import 'package:scaredy_cat/data/device/lifecycle_app_visibility.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/device/phone_animation_limit.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list_reader.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../fakes/fake_app_use.dart';
import '../fakes/fake_app_visibility.dart';
import '../fakes/fake_background_warning_permission.dart';
import '../fakes/fake_movie_reader.dart';
import '../fakes/fake_one_shot_timer.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/fake_ports.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/recording_background_warning_scheduler.dart';
import '../fakes/recording_haptic_device.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/recording_missed_warning_reporter.dart';
import '../fakes/recording_phone_animation_limit.dart';
import '../fakes/recording_screen_wake_lock.dart';
import '../fakes/recording_tap_feedback.dart';
import '../fakes/recording_warning_test_sender.dart';
import '../fakes/test_movie_list_sources.dart';

/// [ScaredyCatApp] built over fakes, so tests control time and observe alerts.
/// Unless a test passes a store, the viewer has turned Spoiler-free off, so
/// every screen shows all it can. A fresh install is
/// `preferenceStore: InMemoryPreferenceStore()`.
class AppHarness {
  AppHarness(List<Movie> movies, {InMemoryPreferenceStore? preferenceStore})
    : this.reading(
        FakeMovieReader.returning(movies),
        preferenceStore: preferenceStore,
      );

  AppHarness.reading(this.reader, {InMemoryPreferenceStore? preferenceStore})
    : preferenceStore =
          preferenceStore ??
          InMemoryPreferenceStore({SpoilerFreePreference.key: false});

  final FakeMovieReader reader;
  final alert = RecordingJumpScareAlert();
  final hapticDevice = RecordingHapticDevice();
  final tapFeedback = RecordingTapFeedback();
  final backgroundWarningPermission = FakeBackgroundWarningPermission();
  final backgroundWarningScheduler = RecordingBackgroundWarningScheduler();
  final warningTestSender = RecordingWarningTestSender();
  final missedWarnings = RecordingMissedWarningReporter();

  /// Where background warnings arrive. Set it before [pump].
  WarningDestination warningDestination = WarningDestination.phone;

  final InMemoryPreferenceStore preferenceStore;
  final screenWakeLock = RecordingScreenWakeLock();

  /// Unused when the test binding is an `AnimationLimitTestBinding`, which the
  /// app then gets instead, as it gets its own binding when shipped. With this
  /// fake, Flutter cuts every animation while the phone removes them.
  final animationLimit = RecordingPhoneAnimationLimit();

  /// Shown on About. Set it before [pump].
  BuildInfo buildInfo = BuildInfo.unknown;

  /// The Settings areas. Set it before [pump].
  SettingsMenu settingsMenu = SettingsMenu.empty;

  /// Set it before [pump] to build a backend build that reads this saved
  /// list and refreshes on reopen. Null builds a bundled build.
  SavedMovieListReader? saved;

  /// The movie list's wall clock.
  final wallClock = FakeWallClock();

  /// Set it before [pump] to follow the test binding's app lifecycle, like
  /// the shipped app, instead of [visibility] and [appUse].
  bool usesRealLifecycle = false;

  /// How the app records and sends its errors. Null, as in a build with no
  /// backend, records nothing. Set it before [pump].
  DiagnosticsPorts? diagnostics;

  /// Set it before [pump] to vibrate, notify and report errors as this app
  /// does, instead of through the fakes.
  ScaredyCatApp? shipped;

  /// Every visibility the app has asked for, oldest first.
  final createdVisibilities = <FakeAppVisibility>[];

  FakeAppVisibility get visibility => createdVisibilities.last;

  /// Every app use the app has asked for, oldest first.
  final createdAppUses = <FakeAppUse>[];

  /// The app use the current mount's background warnings own.
  FakeAppUse get appUse => createdAppUses.last;

  /// Every clock the app has asked for, oldest first.
  final createdClocks = <FakePlaybackClock>[];

  /// The clock the current mount's controller owns.
  FakePlaybackClock get clock => createdClocks.last;

  /// Every auto-end timer the app has asked for, oldest first.
  final createdAutoEndTimers = <FakeOneShotTimer>[];

  /// The auto-end timer the current mount owns.
  FakeOneShotTimer get autoEndTimer => createdAutoEndTimers.last;

  FakePlaybackClock createClock() {
    final clock = FakePlaybackClock();
    createdClocks.add(clock);
    return clock;
  }

  ScaredyCatApp build() => ScaredyCatApp(
    movieListSources: _sources(),
    playbackTimers: FakePorts.playbackTimers(
      createClock: createClock,
      createAutoEndTimer: _createAutoEndTimer,
    ),
    haptics: shipped?.haptics ?? _haptics(),
    device: _device(),
    backgroundWarnings: shipped?.backgroundWarnings ?? _backgroundWarnings(),
    missedWarnings: shipped?.missedWarnings ?? missedWarnings,
    preferenceStore: preferenceStore,
    diagnostics: diagnostics ?? shipped?.diagnostics,
    buildInfo: buildInfo,
    settingsMenu: settingsMenu,
    now: wallClock.call,
  );

  HapticPorts _haptics() => FakePorts.haptics(
    device: hapticDevice,
    jumpScareAlert: alert,
    tapFeedback: tapFeedback,
  );

  BackgroundWarningPorts _backgroundWarnings() => FakePorts.backgroundWarnings(
    permission: backgroundWarningPermission,
    scheduler: backgroundWarningScheduler,
    testSender: warningTestSender,
    destination: warningDestination,
  );

  DevicePorts _device() => FakePorts.device(
    createAppVisibility: usesRealLifecycle
        ? LifecycleAppVisibility.new
        : _createVisibility,
    createAppUse: usesRealLifecycle ? LifecycleAppUse.new : _createAppUse,
    screenWakeLock: screenWakeLock,
    animationLimit: _animationLimit(),
  );

  PhoneAnimationLimit _animationLimit() => switch (WidgetsBinding.instance) {
    final PhoneAnimationLimit binding => binding,
    _ => animationLimit,
  };

  FakeOneShotTimer _createAutoEndTimer() {
    final timer = FakeOneShotTimer();
    createdAutoEndTimers.add(timer);
    return timer;
  }

  FakeAppVisibility _createVisibility() {
    final visibility = FakeAppVisibility();
    createdVisibilities.add(visibility);
    return visibility;
  }

  FakeAppUse _createAppUse() {
    final appUse = FakeAppUse();
    createdAppUses.add(appUse);
    return appUse;
  }

  MovieListSources _sources() {
    final saved = this.saved;
    return saved == null
        ? TestMovieListSources.bundled(reader)
        : TestMovieListSources.backend(reader, saved);
  }

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(build());
    await tester.pump();
  }

  /// Taps [title]'s card in the list, which builds the playback controller
  /// and so asks for its clock (providers are lazy), and waits for the movie
  /// route's transition to finish. The card, because the now-playing bar may
  /// show the same title.
  Future<void> openMovie(WidgetTester tester, String title) async {
    final row = find.widgetWithText(MovieRow, title);
    // At large text on a small phone, the row starts under the bottom bar.
    if (row.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
    }
    await tester.tap(row);
    await tester.pumpAndSettle();
  }

  /// Goes Back through the system back path (Android back, browser Back) and
  /// waits for the pop transition to finish.
  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  /// Hides the app for [away] on the movie list's wall clock, then shows it
  /// again, telling every visibility and app use the app asked for, in the
  /// platform's order.
  Future<void> reopenAfter(WidgetTester tester, Duration away) async {
    for (final appUse in createdAppUses) {
      appUse.leave();
    }
    for (final visibility in createdVisibilities) {
      visibility.hide();
    }
    wallClock.advance(away);
    for (final visibility in createdVisibilities) {
      visibility.show();
    }
    for (final appUse in createdAppUses) {
      appUse.comeBack();
    }
    await tester.pump();
  }

  /// Replaces the app with an empty tree, so its providers dispose.
  Future<void> unmount(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  /// Unmounts the app and pumps a new one built from the same harness.
  Future<void> remount(WidgetTester tester) async {
    await unmount(tester);
    await pump(tester);
  }
}
