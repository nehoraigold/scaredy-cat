import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app_factory.dart';
import 'package:scaredy_cat/composition_root/startup_inputs.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';

import '../fakes/fake_asset_bundle.dart';
import '../fakes/fake_notification_platform.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/inline_movie_list_decoder.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/recording_phone_animation_limit.dart';
import '../fakes/use_shared_preferences_platform.dart';

/// Builds the app the way main() does, from [StartupInputs] whose platform
/// resources are fakes: an in-memory bundle, a mock HTTP client, a fake
/// clock and in-memory preferences.
class StartupHarness {
  StartupHarness({
    this.platform = TargetPlatform.android,
    this.isWeb = false,
    this.backendUrl = '',
    List<int>? bundledMovies,
    MockClientHandler? backend,
    this.savedPreferences = const {},
  }) : bundle = FakeAssetBundle({
         BundledMovieReader.defaultAssetKey: ?bundledMovies,
       }),
       _backend = backend ?? _unreachable;

  final TargetPlatform platform;
  final bool isWeb;
  final String backendUrl;
  final FakeAssetBundle bundle;
  final MockClientHandler _backend;

  /// What an earlier version of the app left in the phone's preferences.
  final Map<String, Object> savedPreferences;

  /// The build stamp: the Flutter tool's version values and the
  /// `--dart-define` commit and time. Set it before [start].
  String? buildName;
  String? buildNumber;
  String commit = '';
  String builtAt = '';

  /// The `--dart-define=BUILD_MODE` value. Set it before [start].
  String buildMode = '';

  final animationLimit = RecordingPhoneAnimationLimit();

  /// Every request the app sent to the backend, oldest first.
  final requests = <http.BaseRequest>[];

  /// Every clock the app has asked for, oldest first.
  final createdClocks = <FakePlaybackClock>[];

  FakePlaybackClock get clock => createdClocks.last;

  StartupInputs get inputs => StartupInputs(
    platform: platform,
    isWeb: isWeb,
    bundle: bundle,
    createHttpClient: () => MockClient((request) {
      requests.add(request);
      return _backend(request);
    }),
    decoder: const InlineMovieListDecoder(),
    createPlaybackClock: () {
      final clock = FakePlaybackClock();
      createdClocks.add(clock);
      return clock;
    },
    animationLimit: animationLimit,
    backendUrl: backendUrl,
    buildName: buildName,
    buildNumber: buildNumber,
    commit: commit,
    builtAt: builtAt,
    buildMode: buildMode,
  );

  /// The notification plugin's native side, on Android and iOS phones only.
  FakeNotificationPlatform? notifications;

  bool _isPlatformReady = false;

  /// Builds a new app from [inputs] and pumps it until the list settles. The
  /// first call installs [savedPreferences], and later calls keep whatever is
  /// saved by then, as an app restart does.
  Future<void> start(WidgetTester tester) async {
    if (!_isPlatformReady) await _setUpPlatform();
    await tester.pumpWidget(ScaredyCatAppFactory.create(inputs));
    await tester.pumpAndSettle();
  }

  Future<void> _setUpPlatform() async {
    _isPlatformReady = true;
    useSharedPreferencesPlatform(
      InMemorySharedPreferencesAsync.withData({...savedPreferences}),
    );
    await initializeDateFormatting();
    final isPhone =
        platform == TargetPlatform.android || platform == TargetPlatform.iOS;
    if (isPhone && !isWeb) {
      notifications = FakeNotificationPlatform.start(platform);
    }
  }

  static Future<http.Response> _unreachable(http.Request request) =>
      throw StateError('No backend in this test: ${request.url}');
}

/// The `{ "movies": [...] }` payload of one movie titled [title].
List<int> oneMovieTitled(String title) => MoviePayloads.encodeMovies([
  {'title': title},
]);
