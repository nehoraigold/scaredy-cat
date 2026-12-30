import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/app/background_warning_providers.dart';
import 'package:scaredy_cat/app/keep_screen_on_providers.dart';
import 'package:scaredy_cat/app/movie_list_providers.dart';
import 'package:scaredy_cat/app/movie_list_sources.dart';
import 'package:scaredy_cat/app/playback_providers.dart';
import 'package:scaredy_cat/app/session_keeper_providers.dart';
import 'package:scaredy_cat/app/settings_providers.dart';
import 'package:scaredy_cat/application/background_warnings.dart';
import 'package:scaredy_cat/application/movie_search.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/session_auto_end.dart';
import 'package:scaredy_cat/domain/app_use.dart';
import 'package:scaredy_cat/domain/app_visibility.dart';
import 'package:scaredy_cat/domain/background_warning_permission.dart';
import 'package:scaredy_cat/domain/background_warning_scheduler.dart';
import 'package:scaredy_cat/domain/build_info.dart';
import 'package:scaredy_cat/domain/haptic_device.dart';
import 'package:scaredy_cat/domain/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/one_shot_timer.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';
import 'package:scaredy_cat/domain/preference_store.dart';
import 'package:scaredy_cat/domain/screen_wake_lock.dart';
import 'package:scaredy_cat/domain/tap_feedback.dart';
import 'package:scaredy_cat/domain/warning_destination.dart';
import 'package:scaredy_cat/domain/warning_test_sender.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/navigation/app_destinations.dart';
import 'package:scaredy_cat/ui/navigation/movie_search_button.dart';
import 'package:scaredy_cat/ui/navigation/movie_search_dock.dart';
import 'package:scaredy_cat/ui/navigation/now_playing_slot.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_override.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

class ScaredyCatApp extends StatelessWidget {
  const ScaredyCatApp({
    required this.movieListSources,
    required this.createPlaybackClock,
    required this.jumpScareAlert,
    required this.hapticDevice,
    required this.tapFeedback,
    required this.backgroundWarningPermission,
    required this.backgroundWarningScheduler,
    required this.warningTestSender,
    required this.warningDestination,
    required this.createAppVisibility,
    required this.createAppUse,
    required this.createAutoEndTimer,
    required this.preferenceStore,
    required this.screenWakeLock,
    this.buildInfo = BuildInfo.unknown,
    this.settingsMenu = SettingsMenu.empty,
    this.now = DateTime.now,
    super.key,
  });

  final MovieListSources movieListSources;

  /// A factory rather than an instance: [PlaybackController] disposes the
  /// clock it owns, so a remounted app must hand it a fresh one.
  final PlaybackClock Function() createPlaybackClock;
  final JumpScareAlert jumpScareAlert;
  final HapticDevice hapticDevice;
  final TapFeedback tapFeedback;
  final BackgroundWarningPermission backgroundWarningPermission;
  final BackgroundWarningScheduler backgroundWarningScheduler;
  final WarningTestSender warningTestSender;
  final WarningDestination warningDestination;

  /// A factory, like [createPlaybackClock]: each warning test disposes its own.
  final AppVisibility Function() createAppVisibility;

  /// A factory, like [createPlaybackClock]: [BackgroundWarnings] disposes it.
  final AppUse Function() createAppUse;

  /// A factory, like [createPlaybackClock]: [SessionAutoEnd] cancels it.
  final OneShotTimer Function() createAutoEndTimer;

  /// Where settings persist. Each setting's state holder is built from it
  /// here, so the one store created at startup is the only one.
  final PreferenceStore preferenceStore;
  final ScreenWakeLock screenWakeLock;

  /// Which build is running, shown on About.
  final BuildInfo buildInfo;

  /// The Settings areas for this platform, built once at startup.
  final SettingsMenu settingsMenu;

  /// Wall-clock time, for the movie list's age, warning tests and saves.
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<BuildInfo>.value(value: buildInfo),
        Provider<SettingsMenu>.value(value: settingsMenu),
        Provider<HapticDevice>.value(value: hapticDevice),
        Provider<TapFeedback>.value(value: tapFeedback),
        ChangeNotifierProvider(create: (_) => MovieSelection()),
        ...SettingsProviders.build(preferenceStore),
        ChangeNotifierProvider(create: (_) => MovieSearch()),
        ...PlaybackProviders.build(
          createClock: createPlaybackClock,
          alert: jumpScareAlert,
          createAutoEndTimer: createAutoEndTimer,
        ),
        ...SessionKeeperProviders.build(preferenceStore, now: now),
        ...KeepScreenOnProviders.build(
          preferenceStore: preferenceStore,
          wakeLock: screenWakeLock,
          createAppVisibility: createAppVisibility,
        ),
        ...BackgroundWarningProviders.build(
          permission: backgroundWarningPermission,
          scheduler: backgroundWarningScheduler,
          testSender: warningTestSender,
          destination: warningDestination,
          preferenceStore: preferenceStore,
          createAppVisibility: createAppVisibility,
          createAppUse: createAppUse,
          now: now,
        ),
        ...MovieListProviders.build(
          sources: movieListSources,
          createAppVisibility: createAppVisibility,
          now: now,
        ),
      ],
      child: MaterialApp(
        title: appName,
        theme: AppTheme.build(),
        builder: (_, child) => ReduceMotionOverride(child: child),
        home: AppShell(
          destinations: appDestinations,
          aboveNavigationBar: const NowPlayingSlot(),
          wrapBottomBar: (bar) => MovieSearchDock(closed: bar),
          dockAction: (home) => MovieSearchButton(home: home),
          canSwipe: (context) => !context.select((MovieSearch s) => s.isOpen),
        ),
      ),
    );
  }
}
