import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/composition_root/app_home.dart';
import 'package:scaredy_cat/composition_root/background_warning_ports.dart';
import 'package:scaredy_cat/composition_root/background_warning_providers.dart';
import 'package:scaredy_cat/composition_root/device_ports.dart';
import 'package:scaredy_cat/composition_root/diagnostics_ports.dart';
import 'package:scaredy_cat/composition_root/diagnostics_providers.dart';
import 'package:scaredy_cat/composition_root/haptic_ports.dart';
import 'package:scaredy_cat/composition_root/keep_screen_on_providers.dart';
import 'package:scaredy_cat/composition_root/movie_list_providers.dart';
import 'package:scaredy_cat/composition_root/movie_list_sources.dart';
import 'package:scaredy_cat/composition_root/playback_providers.dart';
import 'package:scaredy_cat/composition_root/playback_timers.dart';
import 'package:scaredy_cat/composition_root/reduce_motion_providers.dart';
import 'package:scaredy_cat/composition_root/saved_session_providers.dart';
import 'package:scaredy_cat/composition_root/settings_providers.dart';
import 'package:scaredy_cat/composition_root/usage_data_providers.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/haptics/haptic_device.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning_reporter.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_override.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

class ScaredyCatApp extends StatelessWidget {
  const ScaredyCatApp({
    required this.movieListSources,
    required this.playbackTimers,
    required this.haptics,
    required this.device,
    required this.backgroundWarnings,
    required this.missedWarnings,
    required this.preferenceStore,
    this.diagnostics,
    this.buildInfo = BuildInfo.unknown,
    this.settingsMenu = SettingsMenu.empty,
    this.now = DateTime.now,
    super.key,
  });

  final MovieListSources movieListSources;
  final PlaybackTimers playbackTimers;
  final HapticPorts haptics;
  final DevicePorts device;
  final BackgroundWarningPorts backgroundWarnings;
  final MissedWarningReporter missedWarnings;

  /// Where settings persist. Each setting's state holder is built from it
  /// here, so the one store created at startup is the only one.
  final PreferenceStore preferenceStore;

  /// Null in a build with no backend, which makes no reports.
  final DiagnosticsPorts? diagnostics;

  /// Which build is running, shown on About.
  final BuildInfo buildInfo;

  /// The Settings areas for this platform, built once at startup.
  final SettingsMenu settingsMenu;

  /// Wall-clock time, for the movie list's age, warnings, the saved session
  /// and which crashes may be sent.
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<BuildInfo>.value(value: buildInfo),
        Provider<SettingsMenu>.value(value: settingsMenu),
        Provider<HapticDevice>.value(value: haptics.device),
        Provider<TapFeedback>.value(value: haptics.tapFeedback),
        ChangeNotifierProvider(create: (_) => MovieSelection()),
        ...SettingsProviders.build(preferenceStore),
        ...ReduceMotionProviders.build(
          preferenceStore: preferenceStore,
          animationLimit: device.animationLimit,
        ),
        ChangeNotifierProvider(create: (_) => MovieSearch()),
        ...PlaybackProviders.build(
          timers: playbackTimers,
          alert: haptics.jumpScareAlert,
          tapFeedback: haptics.tapFeedback,
          createAppUse: device.createAppUse,
          missedWarnings: missedWarnings,
        ),
        if (diagnostics case final ports?)
          ...DiagnosticsProviders.build(
            ports: ports,
            preferenceStore: preferenceStore,
            createAppVisibility: device.createAppVisibility,
            now: now,
          ),
        ...KeepScreenOnProviders.build(
          preferenceStore: preferenceStore,
          wakeLock: device.screenWakeLock,
          createAppVisibility: device.createAppVisibility,
        ),
        if (diagnostics case final ports?)
          ...UsageDataProviders.build(
            ports: ports,
            createAppVisibility: device.createAppVisibility,
          ),
        ...BackgroundWarningProviders.build(
          ports: backgroundWarnings,
          preferenceStore: preferenceStore,
          createAppVisibility: device.createAppVisibility,
          createAppUse: device.createAppUse,
          now: now,
        ),
        ...MovieListProviders.build(
          sources: movieListSources,
          createAppVisibility: device.createAppVisibility,
          now: now,
        ),
        ...SavedSessionProviders.build(
          preferenceStore: preferenceStore,
          scheduler: backgroundWarnings.scheduler,
          now: now,
        ),
      ],
      child: MaterialApp(
        title: appName,
        theme: AppTheme.build(),
        builder: (_, child) => ReduceMotionOverride(child: child),
        home: const AppHome(),
      ),
    );
  }
}
