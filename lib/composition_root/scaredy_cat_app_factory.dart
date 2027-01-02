import 'package:scaredy_cat/composition_root/background_warnings_factory.dart';
import 'package:scaredy_cat/composition_root/device_ports.dart';
import 'package:scaredy_cat/composition_root/diagnostics_ports_factory.dart';
import 'package:scaredy_cat/composition_root/haptic_ports.dart';
import 'package:scaredy_cat/composition_root/movie_list_sources.dart';
import 'package:scaredy_cat/composition_root/movie_list_sources_factory.dart';
import 'package:scaredy_cat/composition_root/movie_payload_store_factory.dart';
import 'package:scaredy_cat/composition_root/playback_timers.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/composition_root/startup_inputs.dart';
import 'package:scaredy_cat/data/build_info/build_info_defines.dart';
import 'package:scaredy_cat/data/build_info/build_mode_define.dart';
import 'package:scaredy_cat/data/device/lifecycle_app_use.dart';
import 'package:scaredy_cat/data/device/lifecycle_app_visibility.dart';
import 'package:scaredy_cat/data/device/wakelock_plus_screen_wake_lock.dart';
import 'package:scaredy_cat/data/haptics/haptic_jump_scare_alert.dart';
import 'package:scaredy_cat/data/haptics/haptic_tap_feedback.dart';
import 'package:scaredy_cat/data/haptics/platform_haptic_device.dart';
import 'package:scaredy_cat/data/movies/backend_uri.dart';
import 'package:scaredy_cat/data/playback/async_one_shot_timer.dart';
import 'package:scaredy_cat/data/storage/shared_preferences_store.dart';
import 'package:scaredy_cat/data/warnings/no_missed_warnings.dart';
import 'package:scaredy_cat/data/warnings/reported_missed_warnings.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Connects the real platform pieces to [ScaredyCatApp]. It returns the
/// widget instead of running it, so a test can build the app main() runs.
abstract final class ScaredyCatAppFactory {
  static ScaredyCatApp create(StartupInputs inputs) {
    final backgroundWarnings = BackgroundWarningsFactory.create(
      platform: inputs.platform,
      isWeb: inputs.isWeb,
    );
    final preferenceStore = SharedPreferencesStore(
      SharedPreferencesAsync(),
      isWeb: inputs.isWeb,
    );
    final buildInfo = _buildInfo(inputs);
    return ScaredyCatApp(
      movieListSources: _movieListSources(inputs),
      playbackTimers: PlaybackTimers(
        createClock: inputs.createPlaybackClock,
        createAutoEndTimer: AsyncOneShotTimer.new,
      ),
      haptics: _haptics(inputs),
      device: DevicePorts(
        createAppVisibility: LifecycleAppVisibility.new,
        createAppUse: LifecycleAppUse.new,
        screenWakeLock: const WakelockPlusScreenWakeLock(),
        animationLimit: inputs.animationLimit,
      ),
      backgroundWarnings: backgroundWarnings,
      missedWarnings: backgroundWarnings.destination == WarningDestination.none
          ? const NoMissedWarnings()
          : const ReportedMissedWarnings(),
      preferenceStore: preferenceStore,
      diagnostics: DiagnosticsPortsFactory.create(
        inputs,
        preferenceStore: preferenceStore,
        buildInfo: buildInfo,
      ),
      settingsMenu: _settingsMenu(inputs, backgroundWarnings.destination),
      buildInfo: buildInfo,
    );
  }

  static MovieListSources _movieListSources(StartupInputs inputs) =>
      MovieListSourcesFactory.create(
        backendUrl: inputs.backendUrl,
        bundle: inputs.bundle,
        createHttpClient: inputs.createHttpClient,
        decoder: inputs.decoder,
        createStore: () => MoviePayloadStoreFactory.create(isWeb: inputs.isWeb),
        now: DateTime.now,
      );

  static HapticPorts _haptics(StartupInputs inputs) {
    final device = PlatformHapticDevice(
      platform: inputs.platform,
      isWeb: inputs.isWeb,
    );
    return HapticPorts(
      device: device,
      jumpScareAlert: HapticJumpScareAlert(device),
      tapFeedback: const HapticTapFeedback(),
    );
  }

  static SettingsMenu _settingsMenu(
    StartupInputs inputs,
    WarningDestination warningDestination,
  ) => SettingsMenu.of(
    settingsAreaBuilders,
    SettingsPlatform(
      platform: inputs.platform,
      isWeb: inputs.isWeb,
      warningDestination: warningDestination,
      buildMode: BuildModeDefine.parse(inputs.buildMode),
      dataSource: BackendUri.dataSourceOf(inputs.backendUrl),
    ),
  );

  static BuildInfo _buildInfo(StartupInputs inputs) => BuildInfoDefines.parse(
    buildName: inputs.buildName,
    buildNumber: inputs.buildNumber,
    commit: inputs.commit,
    builtAt: inputs.builtAt,
  );
}
