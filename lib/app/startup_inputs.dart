import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/data/backend_uri.dart';
import 'package:scaredy_cat/data/background_movie_list_decoder.dart';
import 'package:scaredy_cat/data/build_info_defines.dart';
import 'package:scaredy_cat/data/movie_list_decoder.dart';
import 'package:scaredy_cat/data/timer_playback_clock.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';

/// What the app is built from: the platform it runs on, the values passed
/// with `--dart-define`, and the few resources tests can't use for real.
/// Everything else is built from these by `ScaredyCatAppFactory`.
class StartupInputs {
  const StartupInputs({
    required this.platform,
    required this.isWeb,
    required this.bundle,
    required this.createHttpClient,
    required this.decoder,
    required this.createPlaybackClock,
    this.backendUrl = '',
    this.version = '',
    this.commit = '',
    this.builtAt = '',
  });

  /// The values of the running build on this device.
  factory StartupInputs.fromPlatform() => StartupInputs(
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
    bundle: rootBundle,
    createHttpClient: http.Client.new,
    decoder: const BackgroundMovieListDecoder(),
    createPlaybackClock: TimerPlaybackClock.new,
    backendUrl: const String.fromEnvironment(BackendUri.environmentKey),
    version: const String.fromEnvironment(BuildInfoDefines.versionKey),
    commit: const String.fromEnvironment(BuildInfoDefines.commitKey),
    builtAt: const String.fromEnvironment(BuildInfoDefines.builtAtKey),
  );

  final TargetPlatform platform;
  final bool isWeb;
  final AssetBundle bundle;
  final http.Client Function() createHttpClient;
  final MovieListDecoder decoder;
  final PlaybackClock Function() createPlaybackClock;

  /// Blank means no backend, so the bundled movie list is used.
  final String backendUrl;
  final String version;
  final String commit;
  final String builtAt;
}
