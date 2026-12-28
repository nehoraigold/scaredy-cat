import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/app/background_warnings_factory.dart';
import 'package:scaredy_cat/app/movie_reader_factory.dart';
import 'package:scaredy_cat/app/scaredy_cat_app.dart';
import 'package:scaredy_cat/data/backend_uri.dart';
import 'package:scaredy_cat/data/build_info_defines.dart';
import 'package:scaredy_cat/data/haptic_jump_scare_alert.dart';
import 'package:scaredy_cat/data/haptic_tap_feedback.dart';
import 'package:scaredy_cat/data/lifecycle_app_visibility.dart';
import 'package:scaredy_cat/data/platform_haptic_device.dart';
import 'package:scaredy_cat/data/timer_playback_clock.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final movieReader = MovieReaderFactory.create(
    backendUrl: const String.fromEnvironment(BackendUri.environmentKey),
    bundle: rootBundle,
    createHttpClient: http.Client.new,
  );
  final hapticDevice = PlatformHapticDevice(
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
  );
  final backgroundWarnings = BackgroundWarningsFactory.create(
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
  );
  runApp(
    ScaredyCatApp(
      movieReader: movieReader,
      createPlaybackClock: TimerPlaybackClock.new,
      jumpScareAlert: HapticJumpScareAlert(hapticDevice),
      hapticDevice: hapticDevice,
      tapFeedback: const HapticTapFeedback(),
      backgroundWarningPermission: backgroundWarnings.permission,
      backgroundWarningScheduler: backgroundWarnings.scheduler,
      createAppVisibility: LifecycleAppVisibility.new,
      buildInfo: BuildInfoDefines.parse(
        version: const String.fromEnvironment(BuildInfoDefines.versionKey),
        commit: const String.fromEnvironment(BuildInfoDefines.commitKey),
        builtAt: const String.fromEnvironment(BuildInfoDefines.builtAtKey),
      ),
    ),
  );
}
