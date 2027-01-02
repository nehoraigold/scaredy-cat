import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/data/build_info/build_info_defines.dart';
import 'package:scaredy_cat/data/build_info/build_mode_define.dart';
import 'package:scaredy_cat/data/movies/backend_uri.dart';
import 'package:scaredy_cat/data/movies/background_movie_list_decoder.dart';
import 'package:scaredy_cat/data/movies/movie_list_decoder.dart';
import 'package:scaredy_cat/data/playback/timer_playback_clock.dart';
import 'package:scaredy_cat/domain/device/phone_animation_limit.dart';
import 'package:scaredy_cat/domain/playback/playback_clock.dart';

/// What the app is built from: the platform it runs on, the values set by
/// the Flutter tool or passed with `--dart-define`, and the few resources
/// tests can't use for real.
/// Everything else is built from these by `ScaredyCatAppFactory`.
class StartupInputs {
  const StartupInputs({
    required this.platform,
    required this.isWeb,
    required this.bundle,
    required this.createHttpClient,
    required this.decoder,
    required this.createPlaybackClock,
    required this.animationLimit,
    this.backendUrl = '',
    this.buildName,
    this.buildNumber,
    this.commit = '',
    this.builtAt = '',
    this.buildMode = '',
  });

  /// The values of the running build on this device.
  factory StartupInputs.fromPlatform(PhoneAnimationLimit animationLimit) =>
      StartupInputs(
        platform: defaultTargetPlatform,
        isWeb: kIsWeb,
        bundle: rootBundle,
        createHttpClient: http.Client.new,
        decoder: const BackgroundMovieListDecoder(),
        createPlaybackClock: TimerPlaybackClock.new,
        animationLimit: animationLimit,
        backendUrl: const String.fromEnvironment(BackendUri.environmentKey),
        buildName: appBuildName,
        buildNumber: appBuildNumber,
        commit: const String.fromEnvironment(BuildInfoDefines.commitKey),
        builtAt: const String.fromEnvironment(BuildInfoDefines.builtAtKey),
        buildMode: const String.fromEnvironment(BuildModeDefine.key),
      );

  final TargetPlatform platform;
  final bool isWeb;
  final AssetBundle bundle;
  final http.Client Function() createHttpClient;
  final MovieListDecoder decoder;
  final PlaybackClock Function() createPlaybackClock;
  final PhoneAnimationLimit animationLimit;

  /// Blank means no backend, so the bundled movie list is used.
  final String backendUrl;

  /// From `version:` in `pubspec.yaml`, such as `0.0.1` and `1`. Null when
  /// the Flutter tool didn't set them.
  final String? buildName;
  final String? buildNumber;
  final String commit;
  final String builtAt;

  /// Blank for a release build, `dev` for a dev build.
  final String buildMode;
}
