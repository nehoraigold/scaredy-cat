import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/app/background_warnings_factory.dart';
import 'package:scaredy_cat/app/movie_list_sources_factory.dart';
import 'package:scaredy_cat/app/movie_payload_store_factory.dart';
import 'package:scaredy_cat/app/scaredy_cat_app.dart';
import 'package:scaredy_cat/data/async_one_shot_timer.dart';
import 'package:scaredy_cat/data/backend_uri.dart';
import 'package:scaredy_cat/data/background_movie_list_decoder.dart';
import 'package:scaredy_cat/data/build_info_defines.dart';
import 'package:scaredy_cat/data/haptic_jump_scare_alert.dart';
import 'package:scaredy_cat/data/haptic_tap_feedback.dart';
import 'package:scaredy_cat/data/lifecycle_app_visibility.dart';
import 'package:scaredy_cat/data/platform_haptic_device.dart';
import 'package:scaredy_cat/data/shared_preferences_store.dart';
import 'package:scaredy_cat/data/timer_playback_clock.dart';
import 'package:scaredy_cat/data/wakelock_plus_screen_wake_lock.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final movieListSources = MovieListSourcesFactory.create(
    backendUrl: const String.fromEnvironment(BackendUri.environmentKey),
    bundle: rootBundle,
    createHttpClient: http.Client.new,
    decoder: const BackgroundMovieListDecoder(),
    createStore: () => MoviePayloadStoreFactory.create(isWeb: kIsWeb),
    now: DateTime.now,
  );
  final hapticDevice = PlatformHapticDevice(
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
  );
  final backgroundWarnings = BackgroundWarningsFactory.create(
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
  );
  final preferenceStore = SharedPreferencesStore(
    SharedPreferencesAsync(),
    isWeb: kIsWeb,
  );
  final settingsMenu = SettingsMenu.of(
    settingsAreaBuilders,
    SettingsPlatform(platform: defaultTargetPlatform, isWeb: kIsWeb),
  );
  runApp(
    ScaredyCatApp(
      movieListSources: movieListSources,
      createPlaybackClock: TimerPlaybackClock.new,
      jumpScareAlert: HapticJumpScareAlert(hapticDevice),
      hapticDevice: hapticDevice,
      tapFeedback: const HapticTapFeedback(),
      backgroundWarningPermission: backgroundWarnings.permission,
      backgroundWarningScheduler: backgroundWarnings.scheduler,
      createAppVisibility: LifecycleAppVisibility.new,
      createAutoEndTimer: AsyncOneShotTimer.new,
      preferenceStore: preferenceStore,
      screenWakeLock: const WakelockPlusScreenWakeLock(),
      settingsMenu: settingsMenu,
      buildInfo: BuildInfoDefines.parse(
        version: const String.fromEnvironment(BuildInfoDefines.versionKey),
        commit: const String.fromEnvironment(BuildInfoDefines.commitKey),
        builtAt: const String.fromEnvironment(BuildInfoDefines.builtAtKey),
      ),
    ),
  );
}
