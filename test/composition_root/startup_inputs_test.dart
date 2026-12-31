import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/composition_root/startup_inputs.dart';
import 'package:scaredy_cat/data/movies/background_movie_list_decoder.dart';
import 'package:scaredy_cat/data/playback/timer_playback_clock.dart';

import '../../tool/coverage/coverage_config.dart';

void main() {
  test('AC-7: fromPlatform gives the real platform, resources and defines', () {
    final inputs = StartupInputs.fromPlatform();
    final client = inputs.createHttpClient();
    addTearDown(client.close);
    final clock = inputs.createPlaybackClock();
    addTearDown(clock.dispose);

    expect(inputs.platform, defaultTargetPlatform);
    expect(inputs.isWeb, kIsWeb);
    expect(inputs.bundle, same(rootBundle));
    expect(client, isA<http.Client>());
    expect(inputs.decoder, isA<BackgroundMovieListDecoder>());
    expect(clock, isA<TimerPlaybackClock>());
    // Tests run with no --dart-define, so every define of ours is blank.
    expect(
      [inputs.backendUrl, inputs.commit, inputs.builtAt, inputs.buildMode],
      everyElement(isEmpty),
      reason: '#373 AC-28: BUILD_MODE too',
    );
  });

  test('#367 AC-8: fromPlatform takes the version the Flutter tool set', () {
    final inputs = StartupInputs.fromPlatform();

    expect(inputs.buildName, appBuildName);
    expect(inputs.buildNumber, appBuildNumber);
  });

  test('#367 AC-9: inputs built without build values have none', () {
    final inputs = StartupInputs(
      platform: TargetPlatform.android,
      isWeb: false,
      bundle: rootBundle,
      createHttpClient: http.Client.new,
      decoder: const BackgroundMovieListDecoder(),
      createPlaybackClock: TimerPlaybackClock.new,
    );

    expect(inputs.buildName, isNull);
    expect(inputs.buildNumber, isNull);
  });

  test('AC-7: main() only runs the app the factory builds from the '
      'platform', () {
    final main = File('lib/main.dart').readAsStringSync();
    final body = main.substring(main.indexOf('{') + 1, main.lastIndexOf('}'));

    expect(body.trim().split('\n').map((line) => line.trim()), [
      'WidgetsFlutterBinding.ensureInitialized();',
      'await initializeDateFormatting();',
      'runApp(ScaredyCatAppFactory.create(StartupInputs.fromPlatform()));',
    ]);
  });

  test('AC-7: main.dart stays inside the coverage gate', () {
    expect(excludedFromCoverage, isNot(contains('main.dart')));
  });
}
